#!/usr/bin/env bash
#assumptions: - SRA tools are installed and available. - SRR_Acc_List.txt was freshly downloaded from SRA Run Selector https://www.ncbi.nlm.nih.gov/Traces/study/.
#workingdir="FunCourse/workflows/scripts" && cd $workingdir

set -euo pipefail # setting bash to strict mode
# Define file locations
ACC_LIST_FILE="../../workflows/scripts/SRR_Acc_List.txt"
OUTPUT_DIR="../../studies/FunCourse"

# Move to the output directory
pushd "${OUTPUT_DIR}" 

# Export necessary variables for GNU parallel
export OUTPUT_DIR

# Parallel execution: prefetch -> fasterq-dump -> pigz -> cleanup
cat "${ACC_LIST_FILE}" | parallel -j 4 '
    echo "Processing {}"
    prefetch -r yes -O "${OUTPUT_DIR}" {} && \
    fasterq-dump --outdir "${OUTPUT_DIR}" --threads 4 {} && \
    pigz --fast --processes 4 "${OUTPUT_DIR}/"*.fastq && \
    rm -rf "${OUTPUT_DIR}/"{}
'

# Return to the original directory
popd 
