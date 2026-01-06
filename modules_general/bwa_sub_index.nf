process BWA_SUB_INDEX {
    memory '15 GB'
    tag "$fasta"
    label 'process_single'
    publishDir 'BWA_SUB_INDEX', mode: 'symlink'

    container 'quay.io/biocontainers/bwa:0.7.17--hed695b0_7'

    input:
    path fasta 

    output:
    path "bwa_index", emit: index

    when:
    task.ext.when == null || task.ext.when

    script:
    // prefix is just the fasta *file name*, e.g. hg38.fa
    def prefix = task.ext.prefix ?: "${fasta.name}"

    """
    mkdir -p bwa_index
    cp $fasta bwa_index
    bwa index -p bwa_index/${prefix} ${fasta}
    """
}