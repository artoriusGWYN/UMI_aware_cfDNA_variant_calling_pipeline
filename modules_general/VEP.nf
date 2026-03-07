process VEP {
    publishDir 'VEP', mode: "symlink"
    tag "VEP_${sample_id}_run"

    container "${ workflow.containerEngine == 'singularity' ?
        'https://depot.galaxyproject.org/singularity/ensembl-vep:110.1--pl5321h4a03649_0' :
        'ensemblorg/ensembl-vep:latest' }"
    containerOptions "--user \$(id -u):\$(id -g)"

    input:
    tuple val(sample_id), path(vcf_file)
    path cache_dir
    val(assembly)
    path(fasta)
    path clinvar_path
    path clinvar_path_tbi
    path gnomad_path
    path gnomad_index

    output:
    tuple val(sample_id), path("${sample_id}_output.vep.vcf"), emit: vep_annotated

    script:
    """
    vep \
        --input_file ${vcf_file} \
        --output_file ${sample_id}_output.vep.vcf \
        --fasta $fasta \
        --vcf \
        --cache \
        --dir_cache ${cache_dir} \
        --assembly $assembly \
        --force_overwrite \
        --pick \
        --canonical \
        --mane \
        --symbol \
        --protein \
        --hgvs \
        --fork 4 \
        --offline \
        --custom file=${clinvar_path},short_name=ClinVar,format=vcf,type=exact,coords=0,fields=CLNSIG%CLNREVSTAT%CLNDN1 \
        --custom file=${gnomad_path},short_name=gnomAD_exomes,format=vcf,type=exact,fields=AF
    """
}
