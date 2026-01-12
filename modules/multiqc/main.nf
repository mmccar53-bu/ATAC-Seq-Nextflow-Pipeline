#!/usr/bin/env nextflow

process MULTIQC {
    label 'process_medium'
    container 'ghcr.io/bf528/multiqc:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    path all_qc_files

    output:
    path 'multiqc_report.html'

    shell:
    """
    multiqc -f ${all_qc_files.join(' ')} -o .
    """

    stub:
    """
    touch multiqc_report.html
    """
}