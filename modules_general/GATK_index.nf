process GATK_INDEX {

    tag "GATK_INDEX_${sample_id}_run"

    publishDir "reference/", mode: 'symlink'
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"


    

    input:
    val(sample_id)
    path(index_dir)

    output:


    script:
    """
    REF=${index_dir}/*.fa

    gatk CreateSequenceDictionary \
        -R \$REF \
        -O ${sample_id}.dict

    mv ${sample_id}.dict ${index_dir}/
    """
}
