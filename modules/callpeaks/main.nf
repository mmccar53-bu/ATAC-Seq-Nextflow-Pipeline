#!/usr/bin/env nextflow

process CALL_PEAKS {
    label 'process_high'
    container 'macs2_2.2.9.1.sif'
    publishDir "${params.outdir}/peaks", mode: 'copy'

    input:
    tuple val(sample), path(filtered_bam)

    output:
    tuple val(sample), path("${sample}_peaks.narrowPeak")

    script:
    """
    macs2 callpeak \
        -t ${filtered_bam} \
        -f BAM \
        -n ${sample} \
        --nomodel \
        --keep-dup auto \
        --extsize 147 \
        -g mm \
        --outdir ./
    """
}