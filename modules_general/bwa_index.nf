process BWA_INDEX {
    tag "bwa_index_run"
    publishDir 'BWA_INDEX', mode: 'symlink'
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
    'https://depot.galaxyproject.org/singularity/bwa:0.7.17--hed695b0_7' :
    'quay.io/biocontainers/bwa:0.7.17--hed695b0_7' }"


    input:
    path genome_reference

    output:
    path "BWA_${genome_reference.baseName}_index", emit: index
    path "*.yml", emit: yml

    script:
    """
    cat <<- VERSION > bwa_index.yml
    ${task.process} :
    VERSION

    mkdir -p BWA_${genome_reference.baseName}_index
    bwa index -a bwtsw "${genome_reference}"
    mv *.amb *.ann *.bwt *.pac *.sa  BWA_${genome_reference.baseName}_index/
    cd BWA_${genome_reference.baseName}_index
    cp "${genome_reference}" .
    """
}
