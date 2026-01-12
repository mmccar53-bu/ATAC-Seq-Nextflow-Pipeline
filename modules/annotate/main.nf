process ANNOTATE {
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    path peaks_bed
    path genome
    path gtf

    output:
    path "annotated_peaks.txt"

    script:
    """
    annotatePeaks.pl ${peaks_bed} ${genome} -gtf ${gtf} > annotated_peaks.txt
    """
}
