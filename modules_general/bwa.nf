process BWA_PAIR {
    tag "bwa_${sample_id}_pair"
    publishDir 'BWA_AlIGN_PAIR', mode: 'symlink'

    container 'quay.io/biocontainers/bwa:0.7.17--hed695b0_7'

    input:
    tuple val(sample_id), path(r1), path(r2)
    path index_dir
    val ref_name

    output:
    path "${sample_id}_pair.sam", emit: sam

    script:
    """
    bwa mem -t 11 -M ${index_dir}/${ref_name} ${r1} ${r2} > ${sample_id}_pair.sam
    """
}
process BWA_MERGED {
    tag "bwa_${sample_id}_merged"
    label 'process_single'
    publishDir 'BWA_AlIGN', mode: 'symlink'

    container 'quay.io/biocontainers/bwa:0.7.17--hed695b0_7'

    input:
    tuple val(sample_id), path(merged_fastq)
    path index_dir   // this will be the "bwa_index" directory from BWA_INDEX
    val ref_name

    output:
    path "${sample_id}_merged.sam", emit: sam

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    bwa mem -M ${index_dir}/$ref_name ${merged_fastq} > ${sample_id}_merged.sam
    """
}
