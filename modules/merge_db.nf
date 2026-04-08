process merge_databases {
    publishDir "${params.outdir}", mode: 'copy'
    input:
    path predicted_non_canonical

    output:
    path "merged_${params.mode}_${params.strategy}.fasta"

    script:
    """
    cat ${params.contaminantsFasta} ${predicted_non_canonical} ${params.contaminantsFasta} > merged_${params.mode}_${params.strategy}.fasta
    """
}