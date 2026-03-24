#!/usr/bin/env bash

# Define file locations
ACC_LIST_FILE="../../workflows/scripts/SRR_Acc_List.txt"
OUTPUT_DIR="../../studies/FunCourse"

# Move to the output directory
pushd "${OUTPUT_DIR}" || exit 1

# Read each accession and process sequentially
while IFS= read -r SRR_ID; do
    echo "Processing ${SRR_ID}"

    # Fetch data and process if successful
    prefetch -r yes -O . "${SRR_ID}" && \
    fasterq-dump --outdir . --threads 4 "${SRR_ID}" && \
    pigz --fast --processes 4 "${SRR_ID}"/*.fastq && \
    rm -rf "${SRR_ID}/"

done < "${ACC_LIST_FILE}"

# Return to the original directory
popd || exit 1

