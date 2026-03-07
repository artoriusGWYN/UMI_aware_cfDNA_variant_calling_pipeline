process FGBIO_CONSENSUS {
    publishDir 'fgbio_consensus', mode: 'symlink'
    tag "fgbio_consensus_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/87/b4047e3e517b57fae311eab139a12f0887d898b7da5fceeb2a1029c73b9e3904/data' :
        'community.wave.seqera.io/library/fgbio:2.5.21--368dab1b4f308243' }"

    input:
    tuple val(sample_id), path(file_grouped)

    output:
    tuple val(sample_id), path("${sample_id}_consensus.bam"), emit: consensus

    script:
    """
    fgbio CallMolecularConsensusReads \
        -i ${file_grouped} \
        -o ${sample_id}_consensus.bam \
        -M 1 \
        -N 20 \
        -B true \
        -t MI \
        -p CONS \
        -R RG1
    """
}
