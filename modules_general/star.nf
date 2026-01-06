process STAR {
    publishDir 'results_STAR' , mode: 'copy' 
    container 'quay.io/biocontainers/star:2.7.10a--0'
    input: 
    path genome_fasta
    path annotated_gtf 

    output: 
    path "index"

    script: 
    """
    STAR --runMode genomeGenerate --genomeDir ./index --genomeFastaFiles $genome_fasta --sjdbGTFfile $annotated_gtf --sjdbOverhang 100 

    """

}