#!/usr/bin/env nextflow

process SAMTOOLS_FILTER_MT {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}.noMT.bam")

    script:
    """
    samtools view -h ${bam} \
        | awk '\$3 != "chrM" && \$3 != "MT" || \$1 ~ /^@/' \
        | samtools view -b - > ${sample_id}.noMT.bam
    """
}