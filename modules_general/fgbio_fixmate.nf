process FGBIO_FIXMATE {
    tag "fixmate_${sample_id}"
    publishDir "FGBIO_FIXMATE", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/87/b4047e3e517b57fae311eab139a12f0887d898b7da5fceeb2a1029c73b9e3904/data' :
        'community.wave.seqera.io/library/fgbio:2.5.21--368dab1b4f308243' }"

    input:
    tuple val(sample_id), path(sorted_bam)

    output:
    tuple val(sample_id), path("${sample_id}_fixmate.bam"), emit: bam

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    fgbio SetMateInformation \
        --i ${sorted_bam} \
        --o ${sample_id}_fixmate.bam
    """
}
