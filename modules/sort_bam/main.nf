#!/usr/bin/env nextflow

process SORT_BAM {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample), path(noMT_bam)

    output:
    tuple val(sample), path("${sample}.sorted.bam")

    script:
    """
    samtools sort ${noMT_bam} -o ${sample}.sorted.bam
    """
}
