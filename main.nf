include { FASTP } from './modules_general/fastp.nf'
include { FASTQC} from './modules_general/fastqc.nf'
include { BWA_INDEX } from './modules_general/index2.nf'
include { BWA_MEM } from './modules_general/align.nf'
include { SORTING } from './modules_general/sort.nf'
include { FGBIO_FIXMATE } from './modules_general/fgbio_fixmate.nf'
include { SAMTOOLS } from './modules_general/samtools.nf'
include { FGBIO_COPY } from './modules_general/fgbio_copy.nf'
include { FGBIO_GROUP } from './modules_general/fgbio_group.nf'
include { FGBIO_CONSENSUS} from './modules_general/fgbio_consensus_call.nf'
include { BAM_TO_FASTQ } from './modules_general/bam_to_fastq.nf'
include { BWA_MEM2 } from './modules_general/BWA2.nf'
include { GATK_METADATA  } from './modules_general/GATK_METADATA.nf'
include { SAMTOOLS_CONSENSUS } from './modules_general/samtools_consensus.nf'
include { SAMTOOLS_INDEX } from './modules_general/samtools_indexe.nf'
include { GATK_INDEX } from './modules_general/GATK_index.nf'
include { MUTECT2 } from './modules_general/GATK.nf'
include { GATK_FILTERING } from './modules_general/mutect_filter.nf'
include { VEP } from './modules_general/VEP.nf'
include { BCF_REPORT } from './modules_general/bcftools_report.nf'
include { REPORT } from './modules_general/report.nf'



// Parameter validation 

def checkParams() {
    assert params.pair       : "ERROR: --pair is required"
    assert params.genome_ref : "ERROR: --genome_ref is required"
    assert params.tumor_name : "ERROR: --tumor_name is required"
    assert params.cache      : "ERROR: --cache (VEP cache dir) is required"
    assert params.assembly   : "ERROR: --assembly is required"
    assert params.fasta      : "ERROR: --fasta is required"
    assert file(params.clinVar).exists()       : "ERROR: ClinVar file not found: ${params.clinVar}"
    assert file(params.clinVar_index).exists() : "ERROR: ClinVar index not found: ${params.clinVar_index}"
    assert file(params.gnomad).exists()        : "ERROR: gnomAD file not found: ${params.gnomad}"
    assert file(params.gnomad_index).exists()  : "ERROR: gnomAD index not found: ${params.gnomad_index}"
}

workflow {

    checkParams()

    
    // Reference genome — indexed once, shared across all samples
    
    genome_ch   = Channel.fromPath(params.genome_ref)
    index_ch    = BWA_INDEX(genome_ch)

    ref_name    = file(params.genome_ref).name      // e.g. hg38.fa
    ref_base    = file(params.genome_ref).baseName  // e.g. hg38

    // Index reference for samtools (.fai) and GATK (.dict)
    // Both run once and do not need to feed into per-sample channels
    SAMTOOLS_INDEX(ref_name, index_ch.index)
    GATK_INDEX(ref_base,     index_ch.index)

    
    // Per-sample input  [sample_id, [R1, R2]]
    
    reads_ch = Channel.fromFilePairs(params.pair)

    
    // QC & trimming
    
    // FASTP emits: tuple val(sample_id), path(R1), path(R2)
    fastp_out   = FASTP(reads_ch)

    // FASTQC expects: tuple val(sample_id), path([R1, R2])
    fastqc_in   = fastp_out.trimmed.map { sid, r1, r2 -> [ sid, [ r1, r2 ] ] }
    FASTQC(fastqc_in)

    
    // First alignment (raw reads)
    
    // BWA_MEM expects: tuple val(sample_id), path(r1), path(r2)
    bwa_out     = BWA_MEM(fastp_out.trimmed, index_ch.index, ref_name)

    
    // Sort by name (required by fgbio SetMateInformation)
    
    sort_out    = SORTING(bwa_out.sam)

    
    // UMI processing
    
    fixmate_out   = FGBIO_FIXMATE(sort_out.sorted)
    samtools_out  = SAMTOOLS(fixmate_out.bam)
    fgbio_copy_out = FGBIO_COPY(samtools_out.bam, params.field_delimiter)
    fgbio_group_out = FGBIO_GROUP(fgbio_copy_out.grouped)
    consensus_out  = FGBIO_CONSENSUS(fgbio_group_out.grouped)

    
    // Convert consensus BAM → FASTQ → realign
    
    fastq_out   = BAM_TO_FASTQ(consensus_out.consensus)
    bwa2_out    = BWA_MEM2(fastq_out.fq, index_ch.index, ref_name)

    
    // Add read group metadata (uses sample_id and tumor_name)
    metadata_out = GATK_METADATA(bwa2_out.sam, params.tumor_name)

    
    // Coordinate sort + index consensus BAM for GATK
    
    samtools_consensus_out = SAMTOOLS_CONSENSUS(metadata_out.metadata)

    
    // Variant calling
    
    mutect2_out = MUTECT2(
        samtools_consensus_out.bam,
        index_ch.index,
        ref_name,
        params.tumor_name
    )

    
    // Filter variants — pass vcf, index, and stats as separate tuples
    
    filtering_out = GATK_FILTERING(
        mutect2_out.vcf,
        mutect2_out.indexed,
        mutect2_out.stats,
        ref_name,
        index_ch.index
    )

    
    // Annotation
    
    vep_out = VEP(
        filtering_out.mutect_filtered,
        params.cache,
        params.assembly,
        params.fasta,
        params.clinVar,
        params.clinVar_index,
        params.gnomad,
        params.gnomad_index
    )

    
    // Reporting
    
    bcf_out    = BCF_REPORT(vep_out.vep_annotated)
    REPORT(bcf_out.report_tsv)
}
