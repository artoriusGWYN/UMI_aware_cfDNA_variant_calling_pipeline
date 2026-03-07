process BWA_MEM {
    tag "bwa_${sample_id}"
    publishDir "BWA_ALIGN", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/bwa:0.7.17--hed695b0_7' :
        'quay.io/biocontainers/bwa:0.7.17--hed695b0_7' }"

    input:
    tuple val(sample_id), path(r1_fastq), path(r2_fastq)
    path index_dir
    val ref_name

    output:
    tuple val(sample_id), path("${sample_id}.sam"), emit: sam

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    bwa mem -M ${index_dir}/${ref_name} ${r1_fastq} ${r2_fastq} \
    > ${sample_id}.sam
    """
}
