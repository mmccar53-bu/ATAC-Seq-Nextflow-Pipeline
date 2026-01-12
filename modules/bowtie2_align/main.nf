#!/usr/bin/env nextflow

process BOWTIE2_ALIGN {
    label 'process_high'
    container 'ghcr.io/bf528/bowtie2:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(fastq_file)
    tuple val(index_id), path(index_dir)

    output:
    tuple val(sample_id), path("${sample_id}.bam")

    script:
    """
    bowtie2 --very-sensitive \
        -x ${index_dir}/${index_id} \
        -U ${fastq_file} \
        --threads ${task.cpus} \
    | samtools view -bS - > ${sample_id}.bam
    """
}