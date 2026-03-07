process FASTQC {
    tag "fastqc_${sample_id}_run"
    publishDir 'fastqc_results', mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
    'https://depot.galaxyproject.org/singularity/fastqc:0.11.9--0' :
    'quay.io/biocontainers/fastqc:0.11.9--0' }"

    input:
    tuple val(sample_id), path(pair_file)

    output:
    tuple val(sample_id), path("${sample_id}_pair_file_qc_report"), emit: pair_file_QCreport

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    mkdir -p ${sample_id}_pair_file_qc_report
    fastqc -nogroup ${pair_file} -o ${sample_id}_pair_file_qc_report
    """
}
