process BCF_REPORT {
    publishDir 'BCFTOOLS_REPORT', mode: 'symlink'
    tag "bcftools_raport_${sample_id}_run"

    

    input:
    tuple val(sample_id), path(vcf_annotated)

    output:
    path "${sample_id}_report.tsv", emit: report_tsv

    script:

    """

    bcftools +split-vep $vcf_annotated \
  -f '%CHROM\t%POS\t%REF\t%ALT\t%SYMBOL\t%Gene\t%Feature\t%Consequence\t%IMPACT\t%HGVSc\t%HGVSp\t%ClinVar_CLNSIG\t%gnomAD_exomes_AF\n' \
  -o ${sample_id}.tsv
    column -t -s \$'\t' ${sample_id}.tsv > ${sample_id}_report.tsv


    """
    
}