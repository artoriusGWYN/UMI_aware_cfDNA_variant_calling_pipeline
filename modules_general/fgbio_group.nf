process FGBIO_GROUP {
    publishDir 'fgbio_group', mode: 'symlink'
    tag "fgbio_group_${sample_id}_run"

    container "${workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/87/b4047e3e517b57fae311eab139a12f0887d898b7da5fceeb2a1029c73b9e3904/data'
        : 'community.wave.seqera.io/library/fgbio:2.5.21--368dab1b4f308243'}"

    when:
    task.ext.when == null || task.ext.when

    input:
    tuple val(sample_id), path(file_RX_bam)

    output:
    tuple val(sample_id), path("${sample_id}_grouped.bam"),               emit: grouped
    tuple val(sample_id), path("${sample_id}_grouped.family_sizes.txt"),   emit: family_sizes
    tuple val(sample_id), path("${sample_id}_grouped.metrics.txt"),        emit: metrics

    script:
    """
    fgbio GroupReadsByUmi \
        --input=$file_RX_bam \
        --output=${sample_id}_grouped.bam \
        --family-size-histogram=${sample_id}_grouped.family_sizes.txt \
        --grouping-metrics=${sample_id}_grouped.metrics.txt \
        --raw-tag=RX \
        --assign-tag=MI \
        --strategy=adjacency \
        --edits=1 \
        --min-map-q=20
    """
}
