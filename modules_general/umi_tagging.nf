process UMI_TAGGING {
    publishDir 'UMI_TAGGING', mode: 'symlink'

    input:
    tuple val(sample_id), path(file_bam)

    output: 
    path "${sample_id}_tagged.bam"

    script: 
    """
    umi_tools tag --output-bam --umi-sequence-pattern="NNNNNNNNNNNN" -I aligned.bam -S ${sample_id}_tagged.bam

    """
}