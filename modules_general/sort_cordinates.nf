process SORTING_CORDINATES {
    tag "sort_${sample_id}"

    publishDir "SORTED__BAM_CORDINATES", mode: 'symlink'

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/samtools:1.17--h00cdaf9_0' :
        'quay.io/biocontainers/samtools:1.17--h00cdaf9_0' }"

    input:
    tuple val(sample_id), path(file_sam)

    output:
    path "${sample_id}_sorted.bam", emit: sorted

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    samtools sort  -o ${sample_id}_sorted.bam ${file_sam}
    """
}
