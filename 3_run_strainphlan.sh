#!/usr/bin/env bash

## Author: Adrian Barreno
## Last modified: 14/01/2026

## Script to perform strain-level annotation of a specific taxon/clade unsing StrainPhlan.
## Adapted from https://github.com/biobakery/biobakery/wiki/strainphlan4.

set -euo pipefail
cd ~/microbiota/3TR_SLE/Metagenomics

### Set script variables
METAPHLAN_OUTDIR="./2_metaphlan_out"
OUTDIR="./3_strainphlan_out"
THREADS=10
TAXON="g_Ruminococcus"   # Name of the clade to analyze SNPs

mkdir -p "${OUTDIR}"
LOGFILE="${OUTDIR}/strainphlan_run.log"
exec > >(tee -a "${LOGFILE}") 2>&1

echo "StrainPhlAn run started -- $(date)"

echo -e "\nProcessing samples: \n\n$(ls $METAPHLAN_OUTDIR/*sam.bz2)"

echo -e "\n\n========================"
echo        "  Running StrainPhlAn"
echo        "========================"

### STEP 1: Generate consensus of unique marker genes for each species found in the sample, which will be used for SNP profiling.
mkdir -p "${OUTDIR}/consensus_markers"
sample2markers.py \
  -i $METAPHLAN_OUTDIR/*.sam.bz2 \
  -o $OUTDIR/consensus_markers \
  --nproc $THREADS


### STEP 2: Extract clade markers for alignment
mkdir -p "$OUTDIR/clade_markers"
extract_markers.py -c $TAXON -o clade_markers


wait	## Wait until all background jobs are finished

## Merge all taxonomic profiles into a single table
merge_metaphlan_tables.py ${OUTDIR}/*_profile.txt > ${OUTDIR}/merged_profiles.txt

echo -e "\nAll MetaPhlAn jobs completed -- $(date)"

