process GATK_INDEX {
    tag "GATK_INDEX_${ref_base}_run"
    publishDir "reference/", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"

     container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"


    input:
    val(ref_base)
    path(index_dir)

    output:
    path(index_dir), emit: indexed_dir

    script:
    """
    REF=${index_dir}/*.fa

    gatk CreateSequenceDictionary \
        -R \$REF \
        -O ${index_dir}/${ref_base}.dict
    """
}
