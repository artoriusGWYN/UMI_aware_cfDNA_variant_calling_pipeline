process UMI_GROUP {
    publishDir 'UMI_group', mode: 'symlink'

    input: 
    tuple val(sample_id), path(file_bam), path(file_bai)

    output: 
    path "${sample_id}_merged.grouped", emit: merged_grouped

    script: 
    """
    umi_tools group --extract-umi-method=read_id --umi-separator=_ -I $file_bam --output-bam --log=merged_group.log > ${sample_id}_merged.grouped
    """
}