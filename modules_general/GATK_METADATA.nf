process GATK_METADATA {
    publishDir 'metadata_addition', mode: 'symlink'
    tag "GATK_METADATA_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"

        

    input:
    tuple val(sample_id), path(bam_file)
    val(tumor_name)

    output:
    tuple val(sample_id), path("${sample_id}_metadata.bam"), emit: metadata

    script:
    """
    gatk AddOrReplaceReadGroups \
        -I $bam_file \
        -O ${sample_id}_metadata.bam \
        -RGID ${sample_id} \
        -RGLB lib_${sample_id} \
        -RGPL ILLUMINA \
        -RGPU flowcell1.lane1 \
        -RGSM ${tumor_name}
    """
}
