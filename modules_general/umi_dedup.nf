process UMI_DEDUP {

    publishDir 'UMI_DEDUP', mode: 'symlink'


    input: 
    tuple val(sample_id), path(file_bam), path(file_bai)

    output: 
    path "${sample_id}_output_bam", emit: bam
    path "${sample_id}_LOG_FILE", emit: LOG 

    script:
    """
    umi_tools dedup --stdin="$file_bam" --log="${sample_id}_LOG_FILE" > ${sample_id}_output_bam 
    """
}