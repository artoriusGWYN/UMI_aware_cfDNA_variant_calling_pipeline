process BCF_REPORT {
    publishDir 'BCFTOOLS_REPORT', mode: 'symlink'
    tag "bcftools_report_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/bcftools:1.17--haef29d1_0' :
        'quay.io/biocontainers/bcftools:1.17--haef29d1_0' }"

    input:
    tuple val(sample_id), path(vcf_annotated)

    output:
    tuple val(sample_id), path("${sample_id}_report.tsv"), emit: report_tsv

    script:
    """
    bcftools +split-vep ${vcf_annotated} \
        -f '%CHROM\t%POS\t%REF\t%ALT\t%SYMBOL\t%Gene\t%Feature\t%Consequence\t%IMPACT\t%HGVSc\t%HGVSp\t%ClinVar_CLNSIG\t%gnomAD_exomes_AF\n' \
        -o ${sample_id}_report.tsv
    """
}
