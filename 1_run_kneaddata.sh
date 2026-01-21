#!/usr/bin/env bash

set -euo pipefail

# -------------------------
# User-configurable paths
# -------------------------
INPUT_DIR="./0_data/01.RawData"
OUTPUT_DIR="./1_data_preprocessed"
DB_DIR="./databases/homo_sapiens"
THREADS=10

# Create output directory
mkdir -p "${OUTPUT_DIR}"

# -------------------------
# Loop over samples
# -------------------------
for SAMPLE_DIR in "${INPUT_DIR}"/*; do
    SAMPLE=$(basename "${SAMPLE_DIR}")

( \
    echo "====================================="
    echo "Processing sample: ${SAMPLE}"
    echo "====================================="

    R1=$(ls "${SAMPLE_DIR}"/*_1.fq.gz)
    R2=$(ls "${SAMPLE_DIR}"/*_2.fq.gz)

    kneaddata \
        --input "${R1}" \
        --input "${R2}" \
        --output "${OUTPUT_DIR}/${SAMPLE}" \
        --reference-db "${DB_DIR}" \
        --threads "${THREADS}" \
        --verbose \
        --trimmomatic-options "SLIDINGWINDOW:4:20 MINLEN:50" \
        #--remove-intermediate-output \
        --log "${OUTPUT_DIR}/${SAMPLE}/${SAMPLE}_kneaddata.log"
        
    echo "Creating count table"
    kneaddata_read_count_table --input "${OUTPUT_DIR}/${SAMPLE}" --output "${OUTPUT_DIR}/${SAMPLE}/${SAMPLE}_kneaddata_count_table.tsv"
    echo "Finished sample: ${SAMPLE}"
    echo  \
)&
done

echo "All samples processed successfully."

