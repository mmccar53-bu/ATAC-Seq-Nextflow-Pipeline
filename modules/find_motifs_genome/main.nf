#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    path diff_expr_peaks  
    path genome

    output:
    path "motifs"

    script:
    """
    findMotifsGenome.pl ${diff_expr_peaks} ${genome} motifs/
    """


    stub:
    """
    mkdir motifs
    """
}