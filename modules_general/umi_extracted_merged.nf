process UMI_EXTRACT_MERGED {
    publishDir 'UMI_EXTRACT_output' , mode: 'symlink'
    tag "umi_${sample_id}_merged_extraction"

    input: 
    tuple val(sample_id), path(merged)

    output: 

    path "${sample_id}_merged_tagged"
    path "${sample_id}_merged_extract.log"


    script: 
    """
    umi_tools extract --bc-pattern='(?P<UMI>.{12})' stdin ${merged} stdout ${sample_id}_merged_tagged read-identifier-regex='(?P<id>.+)_(?P<UMI>.{12})' extract-method=tag
    """
} 