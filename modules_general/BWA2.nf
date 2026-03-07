process BWA_MEM2 {
    memory '15 GB'
    cpus 11

    tag "BWA2_${sample_id}_run"
    publishDir "BWA_ALIGN", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/bwa:0.7.17--hed695b0_7' :
        'quay.io/biocontainers/bwa:0.7.17--hed695b0_7' }"

    input:
    tuple val(sample_id), path(fastq)
    path index_dir
    val ref_name

    output:
    tuple val(sample_id), path("${sample_id}_consensus.sam"), emit: sam

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    bwa mem -M ${index_dir}/${ref_name} ${fastq} \
    > ${sample_id}_consensus.sam
    """
}
