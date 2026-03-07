process GATK_FILTERING {
    publishDir 'GATK_FILTERING', mode: 'symlink'
    tag "GATK_FILTERING_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"

    input:
    tuple val(sample_id), path(vcf_file)
    tuple val(sample_id), path(vcf_indexed)
    tuple val(sample_id), path(vcf_stats)
    val(ref_name)
    path(ref_dir)

    output:
    tuple val(sample_id), path("${sample_id}_mutect_filtered.vcf"), emit: mutect_filtered

    script:
    """
    gatk FilterMutectCalls \
        -R ${ref_dir}/${ref_name} \
        -V ${vcf_file} \
        --stats ${vcf_stats} \
        -O ${sample_id}_mutect_filtered.vcf
    """
}
