process FGBIO_COPY {
    publishDir 'fgbio_copy', mode: 'symlink'
    tag "fgbio_copy_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/87/b4047e3e517b57fae311eab139a12f0887d898b7da5fceeb2a1029c73b9e3904/data' :
        'community.wave.seqera.io/library/fgbio:2.5.21--368dab1b4f308243' }"

    when:
    task.ext.when == null || task.ext.when

    input:
    tuple val(sample_id), path(file_bam)
    val(field_delimiter)

    output:
    tuple val(sample_id), path("${sample_id}_fgbio_copy.bam"), emit: grouped

    script:
    """
    fgbio CopyUmiFromReadName \
        -i ${file_bam} \
        -o ${sample_id}_fgbio_copy.bam \
        --field-delimiter='$field_delimiter'
    """
}
