#!/usr/bin/env bash

## Author: Adrian Barreno
## Last modified: 14/01/2026

## Script to perform taxonomic profiling with Metaphlan4.
## This version is compatible with HUMAnN v4.0.0.alpha1 and requires database
## mpa_vOct22_CHOCOPhlAnSGB_202403 (https://docs.google.com/document/d/1rCx5JkuO7wCKWrL8_-UJx_FkopJAfcDFtZktgPspak0/edit?tab=t.0).
## Script adapted from https://github.com/biobakery/biobakery/wiki/metaphlan4.

set -euo pipefail
cd ~/microbiota/3TR_SLE/Metagenomics

### Set script variables
KNEAD_OUTDIR="./1_data_preprocessed"
OUTDIR="./2_metaphlan_out"
THREADS=10

mkdir -p "${OUTDIR}"
LOGFILE="${OUTDIR}/metaphlan_run.log"
exec > >(tee -a "${LOGFILE}") 2>&1

echo "MetaPhlAn run started -- $(date)"
echo "`metaphlan -v`"

## Install the database if not installed.
metaphlan --install --index mpa_vOct22_CHOCOPhlAnSGB_202403

for SAMPLE_DIR in ${KNEAD_OUTDIR}/*; do
(
    SAMPLE=$(basename "${SAMPLE_DIR}")
    R1=("${SAMPLE_DIR}/${SAMPLE}"*_kneaddata_paired_1.fastq)
    R2=("${SAMPLE_DIR}/${SAMPLE}"*_kneaddata_paired_2.fastq)

    #echo $SAMPLE_DIR
    #echo ${R1[0]} ${R2[0]}
    if [[ ! -f "${R1[0]}" || ! -f "${R2[0]}" ]]; then
        echo "Skipping ${SAMPLE}: paired files not found"
        exit 0
    fi
    echo "\n====================================="
    echo   "  Running MetaPhlAn on ${SAMPLE}"
    echo   "====================================="

    metaphlan \
      "${R1[0]},${R2[0]}" \
      --input_type fastq  \
      -t "rel_ab_w_read_stats"  \
      --nproc ${THREADS}  \
      --bowtie2out ${OUTDIR}/${SAMPLE}.bowtie2.bz2 \
      -s ${OUTDIR}/${SAMPLE}_aligned.sam  \
      -o ${OUTDIR}/${SAMPLE}_profile.txt
      
    bzip2 -kc ${OUTDIR}/${SAMPLE}_aligned.sam > ${OUTDIR}/${SAMPLE}_aligned.sam.bz2 \      
)&
done

wait	## Wait until all background jobs are finished

## Merge all taxonomic profiles into a single table
merge_metaphlan_tables.py ${OUTDIR}/*_profile.txt > ${OUTDIR}/merged_profiles.txt

echo -e "\nAll MetaPhlAn jobs completed -- $(date)"

