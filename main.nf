include {FASTQC} from './modules/fastqc'
include {MULTIQC} from './modules/multiqc'
include {BOWTIE2_BUILD} from './modules/bowtie2_build'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include { SAMTOOLS_FILTER_MT } from './modules/samtools_filter_mt'
include { SORT_BAM } from './modules/sort_bam'
include { INDEX_BAM } from './modules/index_bam'
include { BAMCOVERAGE} from './modules/bamcoverage'
include { TAGDIR } from './modules/tagdir'
include { FINDPEAKS } from './modules/findpeaks'
include { POS2BED } from './modules/pos2bed'
include { ANNOTATE } from './modules/annotate'
include { FIND_MOTIFS_GENOME } from './modules/find_motifs_genome'

workflow{
    
    // Single-end input channel
    Channel.fromPath(params.samplesheet).splitCsv(header:true).map { row -> tuple(row.name, file(row.path)) }
    | set { read_ch }

    // QUALITY CONTROL
    FASTQC(read_ch)

    // Build bowtie2 index
    BOWTIE2_BUILD(params.genome)

    // Align single-end reads with bowtie2
    BOWTIE2_ALIGN(read_ch, BOWTIE2_BUILD.out)

    // Get alignment stats
    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out)

    // Aggregate QC reports
    multiqc_input_ch = FASTQC.out.zip.map { it[1] }.flatten().mix(SAMTOOLS_FLAGSTAT.out.flagstat.map { it[1] }).collect()
    MULTIQC(multiqc_input_ch)

    // Remove mitochondrial reads
    SAMTOOLS_FILTER_MT(BOWTIE2_ALIGN.out)
    
    // Sort BAM files
    SORT_BAM(SAMTOOLS_FILTER_MT.out)

    // Index BAM files
    INDEX_BAM(SORT_BAM.out)

    // Generate coverage tracks
    bamcoverage_input_ch = SORT_BAM.out.join(INDEX_BAM.out)
    BAMCOVERAGE(bamcoverage_input_ch)

    // Make HOMER tag directories
    TAGDIR(SAMTOOLS_FILTER_MT.out)

    // Call peaks with HOMER
    FINDPEAKS(TAGDIR.out)

    // Convert HOMER peak files to BED
    findpeaks_bed = POS2BED(FINDPEAKS.out)

    // Annotate peaks with genome annotation (GTF)
    Channel.fromPath("significant_peaks.bed").set { sigpeaks_bed_ch }
    ANNOTATE(sigpeaks_bed_ch, params.genome, params.gtf)

    // Motif analysis
    FIND_MOTIFS_GENOME(sigpeaks_bed_ch, params.genome)
    
}