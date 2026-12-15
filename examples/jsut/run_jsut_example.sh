#!/usr/bin/env bash
# Worked example of the Japanese conversion and scoring pipeline on the public JSUT corpus.
#
# JSUT (ver1.1, basic5000) is read speech by one speaker. The jsut-label phone timings are
# automatic (Julius) alignments, not hand-corrected, so the output of this example measures
# agreement between two automatic aligners. It is a runnable check of the pipeline, not an
# accuracy evaluation. The accuracy results in the papers use the hand-corrected CSJ labels,
# which cannot be redistributed.
#
# Requirements: Montreal Forced Aligner 3.x on PATH (e.g. inside its conda environment) with the
# pretrained japanese_mfa acoustic model and dictionary downloaded
# (`mfa model download acoustic japanese_mfa`, `mfa model download dictionary japanese_mfa`),
# and the Python packages in requirements.txt.
#
# Usage:
#   JSUT_DIR=/path/to/jsut_ver1.1 JSUT_LABEL_DIR=/path/to/jsut-label \
#     bash examples/jsut/run_jsut_example.sh            # first 50 utterances
#   LIMIT=0 ... bash examples/jsut/run_jsut_example.sh    # all 5,000 utterances
set -euo pipefail

: "${JSUT_DIR:?Set JSUT_DIR to the jsut_ver1.1 directory}"
: "${JSUT_LABEL_DIR:?Set JSUT_LABEL_DIR to a checkout of https://github.com/sarulab-speech/jsut-label}"
MFA_MODEL_DIR="${MFA_MODEL_DIR:-$HOME/Documents/MFA/pretrained_models}"
export MFA_MODEL_DIR
LIMIT="${LIMIT:-50}"

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${OUT:-$ROOT/results/jsut_example}"
cd "$ROOT"
mkdir -p "$OUT"

echo "### 0/4 long-vowel spelling audit of the japanese_mfa dictionary (used in step 3)"
python3 src/convert/classify_vv_entries.py "$MFA_MODEL_DIR/dictionary/japanese_mfa.dict" \
  --out-classified results/vv_audit_classified.tsv --out-uncertain "$OUT/vv_audit_uncertain.tsv"

echo "### 1/4 jsut-label -> reference units"
python3 src/convert/jsut_label_to_units.py "$JSUT_LABEL_DIR/labels/basic5000" \
  --limit "$LIMIT" --out "$OUT/jsut_units.tsv"

echo "### 2/4 MFA alignment with japanese_mfa"
python3 src/align/run_mfa.py --wav-dir "$JSUT_DIR/basic5000/wav" \
  --transcript "$JSUT_DIR/basic5000/transcript_utf8.txt" --out-dir "$OUT/mfa" --limit "$LIMIT"

echo "### 3/4 MFA TextGrids -> hypothesis units"
python3 src/convert/mfa_textgrid_to_units.py "$OUT/mfa/aligned" \
  --corpus jsut --metric concordance --out "$OUT/mfa_jsut_units.tsv"

echo "### 4/4 sequence correspondence and four-type classification"
python3 src/evaluate/sequence_align.py --reference "$OUT/jsut_units.tsv" \
  --hypothesis "$OUT/mfa_jsut_units.tsv" --mapping jsut --out "$OUT/jsut_alignment.tsv"

echo "Done. Outputs in $OUT (metric_type = concordance: aligner agreement, not accuracy)."
