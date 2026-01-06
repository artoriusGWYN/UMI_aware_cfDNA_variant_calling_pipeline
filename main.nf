include {FASTP as FASTP} from './modules_general/fastp.nf'
include {FASTQC as FASTQC} from './modules_general/fastqc.nf'
include {BWA_INDEX as BWA_INDEX} from './modules_general/index2.nf'
include {BWA_MEM as BWA_MEM } from './modules_general/align.nf'
include {SORTING as SORTING} from './modules_general/sort.nf'
include {FGBIO_FIXMATE as FGBIO_FIXMATE } from './modules_general/fgbio_fixmate.nf'
include {SAMTOOLS as SAMTOOLS } from './modules_general/samtools.nf'
include {FGBIO_COPY as FGBIO_COPY } from './modules_general/fgbio_copy.nf'
include {FGBIO_GROUP as FGBIO_GROUP } from './modules_general/fgbio_group.nf'
include {FGBIO_CONSENSUS as FGBIO_CONSENSUS } from './modules_general/fgbio_consensus_call.nf' 
include {BAM_TO_FASTQ as BAM_TO_FASTQ } from './modules_general/bam_to_fastq.nf'
include {BWA_MEM2 as BWA_MEM_2 } from './modules_general/BWA2.nf'
include {GATK_METADATA as GATK_METADATA } from './modules_general/GATK_METADATA.nf'
include {SAMTOOLS_CONSENSUS as SAMTOOLS_CONSENSUS } from './modules_general/samtools_consensus.nf'
include {SAMTOOLS_INDEX as SAMTOOLS_INDEX } from './modules_general/samtools_indexe.nf'
include {GATK_INDEX as GATK_INDEX } from './modules_general/GATK_index.nf'
include {MUTECT2 as MUTECT2 } from './modules_general/GATK.nf'
include {GATK_FILTERING as GATK_FILTERING } from './modules_general/mutect_filter.nf'
include {VEP as VEP} from './modules_general/VEP.nf'
include {BCF_REPORT as BCF_REPORT} from './modules_general/bcftools_report.nf'
include {REPORT as REPORT} from './modules_general/report.nf'







workflow {
    // Get paired FASTQ files from the specified path

    fastp_input = Channel.fromFilePairs(params.pair)
    sample_id_ch = fastp_input.map{sample_id, reads -> sample_id}
    
    // Perform adapter trimming and quality filtering

    fastp_result = FASTP(fastp_input)

    // Prepare input for FastQC by combining sample IDs with trimmed reads

    fastQC_input = sample_id_ch.combine(fastp_result.pair_R1).combine(fastp_result.pair_R2).map{sample_id, pair1, pair2 -> [sample_id, [ pair1, pair2 ]]}
    fastqc_result = FASTQC(fastQC_input)
    
    // Index the reference genome for BWA

    genome_ch = Channel.fromPath(params.genome_ref)
    index_ch = BWA_INDEX(genome_ch)

    ref_name = file(params.genome_ref).name
    ref_base = file(params.genome_ref).baseName

     // Align reads to the reference genome using BWA MEM

    bwa_input = sample_id_ch.combine(fastp_result.pair_R1).combine(fastp_result.pair_R2)
    bwa_output = BWA_MEM(bwa_input, index_ch.index  , ref_name) 

    // Sort BAM files

    sort_input = sample_id_ch.combine(bwa_output.sam)
    sort_output = SORTING(sort_input)

    // Fix mate information in BAM files

    fgbio_setmate_input = sample_id_ch.combine(sort_output.sorted)
    fgbio_setmate_output = FGBIO_FIXMATE(fgbio_setmate_input)

    // Process BAM files with samtools (BAM + index)

    samtools_input = sample_id_ch.combine(fgbio_setmate_output.bam)
    samtools_output = SAMTOOLS(samtools_input)    // => bam, bai 

    // Copy and tag UMI information

    fgbio_copy_input = sample_id_ch.combine(samtools_output.bam)
    fgbio_copy_output = FGBIO_COPY(fgbio_copy_input, params.field_delimiter) // => RX tagged grouped

    // Group reads by UMI

    fgbio_group_input = sample_id_ch.combine(fgbio_copy_output.grouped)
    fgbio_group_output = FGBIO_GROUP(fgbio_group_input)

     // Generate consensus reads for each UMI group

    fgbio_consensus_input = sample_id_ch.combine(fgbio_group_output.grouped)
    fgbio_consensus_output = FGBIO_CONSENSUS(fgbio_consensus_input)

    // Convert consensus BAM back to FASTQ for realignment

    fastq_input = sample_id_ch.combine(fgbio_consensus_output.consensus)
    fastq_out = BAM_TO_FASTQ(fastq_input)

    // Realign consensus reads to the reference genome

    bwa2_input = sample_id_ch.combine(fastq_out)
    bwa2_output = BWA_MEM_2(bwa2_input, index_ch.index, ref_name) 

    // Add metadata for GATK processing

    metadata_addition_input = sample_id_ch.combine(bwa2_output.sam)
    metadata_addition_output = GATK_METADATA(metadata_addition_input) 

    // Index consensus BAM files for variant calling

    samtools_consensus_input = sample_id_ch.combine(metadata_addition_output.metadata)
    samtools_consensus_output = SAMTOOLS_CONSENSUS(samtools_consensus_input)

    samtools_output =   SAMTOOLS_INDEX(ref_name, index_ch.index )

    // Index reference genome (for GATK)

    gatk_index_output = GATK_INDEX(ref_base, index_ch.index )

    // Call somatic variants with Mutect2

    mutect2_input = sample_id_ch.combine(samtools_consensus_output.bam)
    mutect2_output = MUTECT2(mutect2_input, index_ch.index , ref_name, params.tumor_name)

    // Filter Mutect2 variants

    mutect2_filtering_input = sample_id_ch.combine(mutect2_output.vcf)
    mutect2_filtering_output = GATK_FILTERING(mutect2_filtering_input, ref_name, index_ch.index,mutect2_output.indexed, mutect2_output.stats )

    // Annotate filtered variants with VEP

    vep_input = sample_id_ch.combine(mutect2_filtering_output.mutect_filtered.map { file(it) })

    vep_output = VEP(vep_input, params.cache, params.assembly, params.fasta, params.clinVar, params.clinVar_index, params.gnomad, params.gnomad_index)

    // Generate tabular report of annotated variants

    bcftools_report_input = sample_id_ch.combine(vep_output.vep_annotated)
    bcftools_report_output = BCF_REPORT(bcftools_report_input)

    // Produce the final report

    final_report_input = sample_id_ch.combine(bcftools_report_output.report_tsv)
    final_report_output = REPORT(final_report_input)




}