process MULTIQC {
    publishDir 'Multiqc', mode:'symlink'

    input: 
    path pathqc_report

    output: 
    path "multiqc_report.html"
    path "multiqc_data"


    when:
    task.ext.when == null || task.ext.when

    script: 
    """
    multiqc ${pathqc_report} -o .

    """
}