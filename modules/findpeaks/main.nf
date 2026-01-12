#!/usr/bin/env nextflow

process FINDPEAKS {
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample), path(tagdir)

    output:
    tuple val(sample), path("${sample}_peaks.txt")

    script:
    """
    findPeaks ${tagdir} -style factor -o ${sample}_peaks.txt
    """
}