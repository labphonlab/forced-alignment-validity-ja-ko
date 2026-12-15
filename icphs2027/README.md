# ICPhS 2027 paper: online supplement

Supplementary material for:

T. Ishihara, "Forced-alignment error propagates to linguistic conclusions: a phone-class
analysis of the Montreal Forced Aligner in Japanese", *Proceedings of the 21st International
Congress of Phonetic Sciences (ICPhS 2027)*, Victoria, Canada.

- `supplement.md`: the online supplement cited in the paper (sensitivity of the
  correspondence step, full boundary-error table, signed errors behind the RQ2 shifts,
  talk-level random intercept, matched-token check, transcription preprocessing, the two
  rare classes, read-versus-spontaneous comparison, data and code availability).
- `table_s1_boundary_error.tsv`: Table S1 in machine-readable form.
- `rare_class_context.tsv`: counts behind the rare-class section
  (`src/review_icphs_2026-12/rare_class_context.py`).

All values are aggregates. The CSJ reference labels cannot be redistributed; a runnable
worked example of the same pipeline on the public JSUT corpus is in `examples/jsut/`.
