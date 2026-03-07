process FASTP {
    tag "fastp_${sample_id}_run"
    publishDir 'fastp_results', mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
    'https://depot.galaxyproject.org/singularity/fastp:0.20.1--0' :
    'biocontainers/fastp:v0.20.1_cv1' }"

    input:
    tuple val(sample_id), path(sample_path)

    output:
    tuple val(sample_id), path("${sample_id}_clean_R1.fq.gz"), path("${sample_id}_clean_R2.fq.gz"), emit: trimmed
    path "*_report*", emit: reports

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    fastp \
        -i ${sample_path[0]} \
        -I ${sample_path[1]} \
        -o ${sample_id}_clean_R1.fq.gz \
        -O ${sample_id}_clean_R2.fq.gz \
        --correction \
        --detect_adapter_for_pe \
        --qualified_quality_phred 20 \
        --unqualified_percent_limit 40 \
        --n_base_limit 5 \
        --length_required 30 \
        -h ${sample_id}_fastp_report.html \
        -j ${sample_id}_fastp_report.json
    """
}
