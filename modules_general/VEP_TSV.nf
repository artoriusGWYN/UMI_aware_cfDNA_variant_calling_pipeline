process VEP_TSV {
    publishDir 'VEP_TSV' , mode: "symlink"


    input: 
    tuple val(sample_id), path(annotated_vcf)

    output: 
    path "annotated_vcf.tsv", emit: tsv_file

    scirpt: 
    """

    /home/vy/ensembl-vep/vep \
  --input_file $annotated_vcf \
  --output_file annotated_vcf.tsv \
  --tab \
  --fields "Location,Gene,Consequence,IMPACT,CLIN_SIG,gnomAD_AF"
 

    """



}