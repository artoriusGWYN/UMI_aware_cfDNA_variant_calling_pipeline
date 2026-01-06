process FASTQC {
    tag "fastqc_${sample_id}_run"
    publishDir 'fastqc_results', mode: 'symlink'

    input:
    tuple val(sample_id), path(pair_file)

    output:
    path "${sample_id}_pair_file_qc_report", emit: pair_file_QCreport

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    mkdir -p ${sample_id}_pair_file_qc_report
    fastqc -nogroup ${pair_file} -o ${sample_id}_pair_file_qc_report
    """
}

