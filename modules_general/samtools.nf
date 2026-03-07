process SAMTOOLS {
    publishDir 'SAMTOOLS', mode: 'symlink'
    tag "samtools_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/samtools:1.17--h00cdaf9_0' :
        'quay.io/biocontainers/samtools:1.17--h00cdaf9_0' }"

    when:
    task.ext.when == null || task.ext.when

    input:
    tuple val(sample_id), path(file_sam)

    output:
    tuple val(sample_id), path("${sample_id}_filtered.bam"), emit: bam
    tuple val(sample_id), path("${sample_id}_sorted.bam"),   emit: sorted

    script:
    """
    # Filter unmapped reads, then sort by template coordinate for fgbio
    samtools view -b -F 4 "${file_sam}" | \
        samtools sort --template-coordinate -@ 8 -o ${sample_id}_sorted.bam

    # Quality filtering on the sorted BAM
    samtools view -b -f 1 -F 3848 -q 20 ${sample_id}_sorted.bam > ${sample_id}_filtered.bam
    """
}
