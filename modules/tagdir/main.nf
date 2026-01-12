#!/usr/bin/env nextflow

process TAGDIR {
    label 'process_low'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample), path(bam)

    output:
    tuple val(sample), path("${sample}_tagdir")  // HOMER creates a directory

    script:
    """
    makeTagDirectory ${sample}_tagdir ${bam} -format sam
    """
}