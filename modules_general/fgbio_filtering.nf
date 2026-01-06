process FGBIO_FILTERING {
    memory '15 GB'
    publishDir 'fgbio_filtering', mode: 'symlink'
        container "${workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/87/b4047e3e517b57fae311eab139a12f0887d898b7da5fceeb2a1029c73b9e3904/data'
        : 'community.wave.seqera.io/library/fgbio:2.5.21--368dab1b4f308243'}"
    
    
  input: 
  tuple val(sample_id), path(consensus)
  path(genome_ref)

  output: 
  path "${sample_id}_consensus_filtered.bam", emit: bam

  script: 
  """
  fgbio FilterConsensusReads \
    -i $consensus \
    -o ${sample_id}_consensus_filtered.bam \
    -r $genome_ref \
    -M 1 \
    -N 5 \
  """

}