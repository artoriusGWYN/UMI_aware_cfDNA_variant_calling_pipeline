process BAM_TO_FASTQ {
    publishDir 'BAM_TO_FASTQ', mode: 'symlink'
    tag "bam_to_fastq_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/samtools:1.17--h00cdaf9_0' :
        'quay.io/biocontainers/samtools:1.17--h00cdaf9_0' }"

    input:
    tuple val(sample_id), path(file_bam)

    output:
    tuple val(sample_id), path("${sample_id}_fq.fastq"), emit: fq

    script:
    """
    samtools fastq -n $file_bam > ${sample_id}_fq.fastq
    """
}
