process SAMTOOLS_INDEX {

    tag "SAMTOOLS_INDEX_${sample_id}_run"

    publishDir 'SAMTOOLS_index', mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/samtools:1.17--h00cdaf9_0' :
        'quay.io/biocontainers/samtools:1.17--h00cdaf9_0' }"


    

    input:
    val(sample_id)
    path(index_dir)

    output:

    script:
    """
    REF=${index_dir}/*.fa

    samtools faidx \$REF

    mv \${REF}.fai ${sample_id}.fai
    mv ${sample_id}.fai ${index_dir}/
    """
}
