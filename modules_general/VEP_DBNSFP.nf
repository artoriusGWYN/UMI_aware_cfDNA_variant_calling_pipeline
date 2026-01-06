process VEP_DBNSFP {


     publishDir 'VEP_DBNSFP' , mode: "symlink"

    input:
    tuple val(sample_id), path(core_vcf)

    output:
    path("${sample_id}_dbnsfp.vep.vcf")

    script:
    """
    /home/vy/ensembl-vep/vep \
  --input_file $core_vcf \
  --output_file ${sample_id}_dbnsfp.vep.vcf \
  --vcf \
  --mane \
  --canonical \
  --symbol \
  --pick \
  --no_stats \
  --database \
  --plugin dbNSFP,dbNSFP_web=true,fields=SIFT_score,Polyphen2_HDIV_score,CADD_phred,REVEL_score,MetaSVM_score,MetaLR_score

    """
}