#!/usr/bin/env nextflow

process BAMCOVERAGE {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(sorted_bam), path(bai)

    output:
    path("${sample_id}.bw"), emit: bigwig

    shell:
    """
    bamCoverage \
        -b ${sorted_bam} \
        -o ${sample_id}.bw \
        --binSize 10 \
        --normalizeUsing RPKM \
        --ignoreDuplicates \
        --numberOfProcessors ${task.cpus}
    """

    stub:
    """
    touch ${sample_id}.bw
    """
}