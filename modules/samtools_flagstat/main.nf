#!/usr/bin/env nextflow

process SAMTOOLS_FLAGSTAT {
    label 'process_medium'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${bam.baseName}.flagstat.txt"), emit: flagstat

    shell:
    """
    samtools flagstat ${bam} > ${bam.baseName}.flagstat.txt
    """

    stub:
    """
    touch ${sample_id}_flagstat.txt
    """
}