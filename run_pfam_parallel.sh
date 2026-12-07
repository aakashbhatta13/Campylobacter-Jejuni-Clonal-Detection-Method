#!/bin/bash
BASE="/home/aakas"
GENOME_DIR="$BASE/Input"
OUTPUT_DIR="$BASE/CutGaOutput"
HMMER_DIR="$BASE/hmmer-3.4"
PFAM_DB="$BASE/Pfam-A.hmm"
JOBS=3

mkdir -p "$OUTPUT_DIR"

# Auto-detect hmmsearch.exe vs hmmsearch
if [ -f "$HMMER_DIR/src/hmmsearch.exe" ]; then
    HMMSEARCH="$HMMER_DIR/src/hmmsearch.exe"
else
    HMMSEARCH="$HMMER_DIR/src/hmmsearch"
fi

chmod +x "$HMMSEARCH"
export HMMSEARCH PFAM_DB OUTPUT_DIR

find "$GENOME_DIR" -maxdepth 1 -name "*.faa" | xargs -P "$JOBS" -I{} bash -c '
    faa="$1"
    genome=$(basename "$faa" .faa)
    out="$OUTPUT_DIR/${genome}_pfams.domtblout"

    if [ -s "$out" ]; then
        exit 0
    fi

    echo "[start] $genome"
    err=$("$HMMSEARCH" --cut_ga --noali --cpu 2 --domtblout "$out" "$PFAM_DB" "$faa" 2>&1 >/dev/null)
    if [ $? -eq 0 ]; then
        echo "[done ] $genome"
    else
        echo "[FAIL ] $genome -> $err"
    fi
' _ {}

echo "All genomes processed. Results in: $OUTPUT_DIR"