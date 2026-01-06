process VCF_INDEX {
    publishDir 'VCF_INDEX', mode: 'symlink'

      container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/gatk4:4.6.1.0--py310hdfd78af_0' :
        'quay.io/biocontainers/gatk4:4.6.1.0--py310hdfd78af_0' }"

    input: 
    tuple val(sample_id), path(vcf_file)
    path(gatk_dir)

    output: 

    path "${sample_id}_indexed", emit: index
    path "$gatk_dir", emit: gatk_dir

    script: 
    """
    gatk IndexFeatureFile \
        -I ${sample_id}.unfiltered.vcf.gz
        -O ${sample_id}_indexed
    mv ${sample_id}_indexed $gatk_dir




    """


}