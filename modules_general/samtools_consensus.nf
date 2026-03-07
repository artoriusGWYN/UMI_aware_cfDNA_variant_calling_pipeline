process SAMTOOLS_CONSENSUS {
    tag "samtools_consensus_${sample_id}_run"
    publishDir "GATK_INPUT", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/samtools:1.17--h00cdaf9_0' :
        'quay.io/biocontainers/samtools:1.17--h00cdaf9_0' }"

    when:
    task.ext.when == null || task.ext.when

    input:
    tuple val(sample_id), path(file_bam)

    output:
    tuple val(sample_id), path("${sample_id}_GATK_INPUT"),                            emit: input_dir
    tuple val(sample_id), path("${sample_id}_GATK_INPUT/${sample_id}_sorted.bam"),     emit: bam
    tuple val(sample_id), path("${sample_id}_GATK_INPUT/${sample_id}_sorted.bam.bai"), emit: bai

    script:
    """
    mkdir -p ${sample_id}_GATK_INPUT/

    samtools sort -@ 8 \
        -o ${sample_id}_GATK_INPUT/${sample_id}_sorted.bam \
        ${file_bam}

    samtools index ${sample_id}_GATK_INPUT/${sample_id}_sorted.bam
    """
}
