# Worked example: the Japanese pipeline on JSUT

The accuracy results in the papers use the hand-corrected segmental labels of the Corpus of
Spontaneous Japanese (CSJ), which cannot be redistributed. This example runs the same
conversion, alignment, correspondence and four-type scoring code on public data:

- JSUT ver1.1 (`basic5000`), a read-speech corpus by one speaker: Sonobe, Takamichi &
  Saruwatari (2017), arXiv:1711.00354, https://sites.google.com/site/shinnosuketakamichi/publication/jsut
- jsut-label phone labels: https://github.com/sarulab-speech/jsut-label

**JSUT is not an accuracy reference.** The jsut-label phone symbols are hand-annotated, but
their timings come from automatic (Julius) alignment, so the output measures agreement
between two automatic aligners (`metric_type = concordance`). No accuracy claim is made
from it.

## Run

Requirements: Montreal Forced Aligner 3.x on `PATH` (the papers used 3.4.1), the pretrained
`japanese_mfa` acoustic model and dictionary (`mfa model download acoustic japanese_mfa`,
`mfa model download dictionary japanese_mfa`), and the Python packages in
`requirements.txt`.

```bash
JSUT_DIR=/path/to/jsut_ver1.1 JSUT_LABEL_DIR=/path/to/jsut-label \
  bash examples/jsut/run_jsut_example.sh
```

By default the script processes the first 50 utterances (about a minute and a half on a
laptop); set `LIMIT=0` for all 5,000. `MFA_MODEL_DIR` points to the pretrained models
(default `~/Documents/MFA/pretrained_models`); `OUT` sets the output directory (default
`results/jsut_example/`).

Steps:

0. `src/convert/classify_vv_entries.py`: lists dictionary entries whose long vowels are
   spelled as two vowels and marks which to merge (written to
   `results/vv_audit_classified.tsv`, which step 3 reads; it is regenerated from your copy of
   the dictionary rather than distributed here).
1. `src/convert/jsut_label_to_units.py`: jsut-label → reference units, using
   `mapping/jsut_mfa_map.tsv`.
2. `src/align/run_mfa.py`: builds the MFA corpus (Arabic numerals expanded to kanji
   readings), runs `mfa align`, and records the MFA version and model hashes in
   `run_metadata.json`.
3. `src/convert/mfa_textgrid_to_units.py`: MFA TextGrids → hypothesis units with phone
   classes from `mapping/mfa_phone_class.tsv`.
4. `src/evaluate/sequence_align.py`: sequence correspondence and classification into
   displacement, omission, insertion and substitution (`jsut_alignment.tsv`).

On the first 20 utterances, step 4 reported 777 pairs: 94.3% displacement, 0.4%
substitution, 5.3% omission, 0% insertion (MFA 3.4.1, japanese_mfa 3.0).
