process DEDUP_UMI {
    tag DEDUP_UMI_${sample_id}
    publishDir 'DEDUP_UMI', mode: 'symlink'
    input:
    path sample_id
}