process MUTECT2 {
    tag "GATK_${sample_id}_run"
    publishDir "results", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"

    when:
    task.ext.when == null || task.ext.when

    input:
    tuple val(sample_id), path(bam)
    path(index_dir)
    val(ref_name)
    val(tumor_name)

    output:
    tuple val(sample_id), path("${sample_id}.unfiltered.vcf.gz"),       emit: vcf
    tuple val(sample_id), path("${sample_id}.unfiltered.vcf.gz.tbi"),   emit: indexed
    tuple val(sample_id), path("${sample_id}.unfiltered.vcf.gz.stats"), emit: stats

    script:
    """
    gatk Mutect2 \
        -R ${index_dir}/$ref_name \
        -I ${bam} \
        --tumor-sample $tumor_name \
        -O ${sample_id}.unfiltered.vcf.gz

    gatk IndexFeatureFile \
        -I ${sample_id}.unfiltered.vcf.gz
    """
}
