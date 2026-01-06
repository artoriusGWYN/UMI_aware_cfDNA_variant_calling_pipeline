process POST_DEDUP_SAMTOOLS {
    publishDir 'POST_DEDUP_SAMTOOLS', mode: 'symlink'
    container 'quay.io/biocontainers/samtools:1.17--h00cdaf9_0'



    input: 
    tuple val(sample_id), path(dedup_bam)

    output:
    path "${sample_id}_dedup.sorted.bam", emit: bam
    path "${sample_id}_dedup.sorted.bam.bai", emit: bai

    script:
    """
    samtools sort -@ 8 -o ${sample_id}_dedup.sorted.bam ${dedup_bam}
    samtools index ${sample_id}_dedup.sorted.bam

    """
}