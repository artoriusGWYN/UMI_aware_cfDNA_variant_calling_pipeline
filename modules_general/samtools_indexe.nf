process SAMTOOLS_INDEX {
    tag "SAMTOOLS_INDEX_${ref_name}_run"
    publishDir 'SAMTOOLS_index', mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/samtools:1.17--h00cdaf9_0' :
        'quay.io/biocontainers/samtools:1.17--h00cdaf9_0' }"

    input:
    val(ref_name)
    path(index_dir)

    output:
    path(index_dir), emit: indexed_dir

    script:
    """
    REF=${index_dir}/*.fa

    samtools faidx \$REF
    """
}
