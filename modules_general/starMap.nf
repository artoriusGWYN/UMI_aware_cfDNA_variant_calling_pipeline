process STARMAP {
    publishDir'results_STAR' , mode:'copy'
    container 'quay.io/biocontainers/star:2.7.10a--0'
    input: 
    path dictionary 
    path readsR1
    path readsR2

    output: 
    path "mapped"

    script:
    """
    STAR --genomeDir $dictionary --readFilesIn $readsR1 $readsR2 --runThreadN 8 --outFileNamePrefix mapped/sample_ --outSAMtype BAM SortedByCoordinate

    """
    
}