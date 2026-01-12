# ATAC-seq Analysis Pipeline

# Overview
This Nextflow pipeline implements a comprehensive workflow for analyzing single-end ATAC-seq (Assay for Transposase-Accessible Chromatin using sequencing) data, from raw sequencing reads to annotated differential peaks and motif enrichment analyses. The pipeline is designed for reproducibility and scalability, leveraging containerization via Singularity and optional Conda environments. ATAC-seq is a powerful technique to profile open chromatin regions, revealing regulatory elements such as promoters, enhancers, and transcription factor binding sites. This workflow facilitates integrative analyses by combining genome-wide accessibility data with gene annotation and motif discovery, enabling downstream interpretation of regulatory dynamics in specific cell populations.

The pipeline requires as input a FASTA reference genome (ncbi_GRCm39_genomic.fna) and a corresponding GTF annotation file (genomic.gtf). Users must also provide a sample sheet in CSV format listing the sample identifiers and paths to the FASTQ files. The outputs include processed sequencing files (BAM, BigWig), peak calls (BED), annotated peaks, and motif analysis results. The workflow is compatible with high-performance computing clusters as well as local execution.

# Configuration
Workflow parameters are defined in nextflow.config, including reference genome paths, GTF annotation, sample sheet, output directory, and execution profiles. The pipeline supports multiple execution environments: Singularity containers for reproducible software environments, Conda for local package management, SGE clusters for distributed computing, and local execution for testing or small datasets. CPU allocation is specified per process label: process_single (1 CPU) for light tasks, process_low (4 CPUs) for moderate tasks, process_medium (8 CPUs) for computationally intensive steps, and process_high (16 CPUs) for high-demand processes such as alignment. The resume option ensures that completed steps are not redundantly executed upon workflow restart, facilitating iterative analyses and efficient resource usage.

# Quality Control
Initial quality assessment of raw sequencing reads is performed using FastQC, which evaluates metrics including base quality scores, sequence content, adapter contamination, and duplication levels. Each sample produces an HTML and ZIP report. These individual quality reports are then aggregated with MultiQC, which integrates FastQC and Samtools flagstat outputs to generate a comprehensive overview of sequencing quality and mapping statistics across all samples. Flagstat provides metrics such as total reads, mapped reads, and duplication rates, ensuring that low-quality or poorly aligned samples can be identified prior to downstream analyses.

# Alignment
Reads are aligned to the reference genome using Bowtie2 in --very-sensitive mode, which optimizes alignment accuracy for short reads typical of ATAC-seq libraries. The workflow generates BAM files containing mapped reads, which are subsequently evaluated with Samtools flagstat to quantify alignment quality. Reads mapping to mitochondrial DNA (chrM or MT) are removed using Samtools and AWK filtering to improve peak calling specificity, as mitochondrial reads do not inform nuclear chromatin accessibility. The filtered BAMs are then sorted and indexed to allow efficient downstream access and integration with peak calling and coverage visualization tools.

# Coverage Tracks
Normalized genome-wide coverage tracks are generated using deeptools bamCoverage. These tracks are stored as BigWig files, which can be visualized in genome browsers such as IGV. Coverage is calculated with a bin size of 10 bp, normalized using RPKM (Reads Per Kilobase per Million mapped reads), and excludes PCR duplicates to reduce bias. The BigWig outputs enable visual inspection of chromatin accessibility at loci of interest, such as promoters or enhancers, and facilitate comparative analyses between experimental conditions or cell types.

# Peak Calling
HOMER is employed for peak identification, a robust method optimized for detecting regions of enriched read density indicative of open chromatin. Tag directories are first generated from filtered BAM files, and peaks are called using the factor style to identify narrow regions of enrichment characteristic of transcription factor binding or nucleosome-free regions. Peak coordinates are converted to BED format for compatibility with downstream annotation and motif analysis, enabling integration with gene features and functional elements.

# Differential Accessibility Analysis with DiffBind
To identify peaks with statistically significant differential accessibility between conditions, the R package DiffBind is used. The workflow imports sample information from a CSV sheet and performs differential analysis using the dba.analyze() function. Significant peaks are extracted at a specified threshold (th = 0.15) using dba.report(). Each peak is assigned a unique PeakID for tracking across analyses. The full results table, including fold-change and genomic coordinates, is written to significant_peaks_full.txt. For compatibility with downstream annotation and visualization, a BED file is generated using the same PeakID values, with the score representing the absolute log2 fold-change multiplied by 100, stored as significant_peaks.bed. This approach ensures consistency between the statistical results and genomic intervals used for annotation and motif discovery.

# Annotation and Motif Analysis
Peak annotation is performed using HOMER's annotatePeaks.pl, which integrates genomic coordinates with the reference GTF to assign peaks to genes, calculate distances to transcription start sites, and categorize peaks by genomic context (promoter, intron, exon, intergenic). This produces a comprehensive table of annotated peaks (annotated_peaks.txt) that can be used for functional enrichment or integrative analyses with RNA-seq or other epigenomic data. Motif enrichment analysis is conducted using HOMER's findMotifsGenome.pl on differentially accessible peaks, identifying both known and de novo motifs. The results, organized in a motifs/ directory, provide insights into potential transcription factors and regulatory networks associated with observed chromatin accessibility changes.

# Running the Pipeline
The pipeline can be executed with the command nextflow run main.nf -profile singularity, though alternative profiles (Conda, local execution, or cluster execution) can be specified. The resume option ensures that steps already completed are not re-executed, saving computational resources. Users should verify sufficient disk space before execution, as intermediate files (BAM, BigWig, HOMER tag directories) can be large. The pipeline will not overwrite existing output files unless file names conflict, in which case Nextflow will issue a warning. For complete cleanup and rerunning from scratch, the nextflow clean -f command can be used to remove the working directory.

# Outputs
The pipeline produces a structured set of outputs including:

FASTQC HTML and ZIP reports for raw reads
MultiQC summary report integrating QC and alignment metrics
BAM files for mapped reads, sorted and indexed
BigWig coverage tracks for genome visualization
BED files of peaks called by HOMER
Annotated peak tables linking peaks to genes and genomic features
DiffBind outputs: significant_peaks_full.txt and significant_peaks.bed
Motif enrichment results in the motifs/ directory

These outputs collectively provide a robust framework for investigating chromatin accessibility, identifying regulatory elements, and linking accessibility changes to transcriptional regulation

# Parameters and Customization
Key parameters include the reference genome (genome), GTF file (gtf), sample sheet (samplesheet), and output directory (outdir). Users can adjust CPU allocation via process labels in nextflow.config to optimize resource usage for their computing environment. All containerized tools (FastQC, Bowtie2, Samtools, deeptools, HOMER) are specified via Singularity images, ensuring reproducibility across platforms. Thresholds for differential accessibility (DiffBind th parameter) and coverage normalization (bamCoverage --normalizeUsing) can be modified to suit experimental designs.
