#!/usr/bin/env nextflow

process INDEX_BAM {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode: 'copy'
    
    input:
    tuple val(sample), path(sorted_bam)

    output:
    tuple val(sample), path("${sorted_bam}.bai")
    script:
    """
    samtools index ${sorted_bam}
    """
}