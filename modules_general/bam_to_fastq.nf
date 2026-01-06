process BAM_TO_FASTQ {
    publishDir 'SAMTOOLS', mode: 'symlink'
    container 'quay.io/biocontainers/samtools:1.17--h00cdaf9_0'

    tag "bam_to_fastq_${sample_id}_run"

    input: 
    tuple val(sample_id), path(file_bam)

    output: 

    path "${sample_id}_fq.fastq", emit: fq

    script:
    """
    samtools fastq -n $file_bam > ${sample_id}_fq.fastq

    """
}