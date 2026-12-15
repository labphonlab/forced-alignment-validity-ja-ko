# Online Supplement

*Supplementary material for T. Ishihara, "Forced-alignment error propagates to
linguistic conclusions: a phone-class analysis of the Montreal Forced Aligner in
Japanese", Proceedings of ICPhS 2027. Section numbers (§) refer to that paper.*

Phone-class names in the code differ from the paper in two places: the paper's
*creaky-fused* vowels are `vocalfry_fused` (after CSJ's label name for vowel-final
creaky phonation), and *geminate (no closure)* is `geminate_no_closure`.

---

## Transcription preprocessing for alignment (§2.3)

MFA input was built from the *basic* (kanji–kana) form of the CSJ transcription,
not the katakana pronunciation form, because the `japanese_mfa` dictionary is keyed
on standard orthography. Tags were removed by a recursive parser, since CSJ tags can
be nested (`src/convert/csj_transcript.py`):

- tags whose content is spoken text, including fillers `(F …)` and fragments `(D …)`,
  are removed and their content kept;
- `(A reading;notation)` and `(K reading;notation)` keep the left-hand reading, so
  Arabic numerals enter as their kanji reading;
- `(? candidate1, candidate2)` keeps the first candidate; an empty `(?)` is dropped;
- `(R …)` (anonymized, with the audio replaced by noise) is dropped, and any
  inter-pausal unit containing it is excluded from evaluation;
- symbol tags such as `<H>`, `<Q>` and `<FV>` are removed from the text, and their
  positions are recorded (used to identify filler-final geminates, which are excluded;
  §2.2).

---

## Rare classes: closure-less geminates and creaky-fused vowels (§2.2, §3.2)

These two classes fall below the ≥4,000-boundary display threshold of Table 1 and
Figure 1 but are scored. The counts below describe the unit that follows each token
within the same inter-pausal unit (IPU; pauses ≥200 ms); `IPU end` means the token is
followed by a pause. Reproduced by `src/review_icphs_2026-12/rare_class_context.py`
(machine-readable output: `rare_class_context.tsv`).

| Class | Units | Followed by a fricative | IPU end | Other |
|---|---|---|---|---|
| geminate (no closure) | 1,443 | 1,132 (78.5%) | 177 (12.3%) | 134 (9.3%) |
| creaky-fused vowel | 1,990 | 203 (10.2%) | 760 (38.2%) | 1,027 (51.6%) |

**Closure-less geminates are mostly long fricatives.** CSJ gives the /Q/ of these
geminates its own span, without a closure label, before a fricative; `japanese_mfa`
outputs a single long fricative (for the 1,132 pre-fricative tokens the following
MFA phone is mostly [ɕː] 468 or [sː] 451). The /Q/ span therefore has no counterpart
and is scored as omission (1,300 of the class's 1,443 units), while the fricative is
scored as a substitution of [s] by [sː]. This is a correspondence mismatch, not
missing aligner output. The correspondence table maps a fused /Q,s/ label to
`geminate_fricative` ([sː]), but in this data the /Q/ reached the scorer as a
separate unit, so that mapping did not apply. Re-scoring with /Q/ and the following
fricative merged is left to later work; it touches about 0.1% of evaluated units and
leaves Table 1, Figure 1 and the RQ2 estimates unchanged.

**Creaky-fused vowels are local, vowel-final creak.** CSJ marks irregular phonation
after the periodic part of a vowel. Where labellers did not separate the creaky
stretch from the modal vowel, the vowel and the creak form one span. Over a third
of these vowels precede a pause. This is distinct from vowel devoicing, which CSJ
labels separately.

---

## Sensitivity: correspondence-algorithm parameters (NW threshold and scoring)

§2.4's sequence-correspondence step has two free parameters that directly
affect the four-type breakdown: the 150 ms time-proximity threshold that
decomposes a distant same-label pair into an omission + insertion rather than
a displacement, and the Needleman--Wunsch scoring weights (match $+2$,
mismatch $-1$, gap $-2$). We checked whether the main-text conclusions ---
that displacement dominates, and that devoicing-related classes are the
worst-aligned --- are robust to these choices, by re-running the full
main-analysis correspondence (177 lectures, 70 APS + 107 SPS, matching
§2.1) with the threshold at 100/150/200 ms and the gap penalty at $-1$/$-2$/$-3$.

| Condition | displacement | substitution | omission | insertion | N |
|---|---|---|---|---|---|
| default (150 ms, $+2$/$-1$/$-2$) | 84.80\% | 5.95\% | 7.10\% | 2.15\% | 1,362,502 |
| threshold = 100 ms | 84.05\% | 5.92\% | 7.48\% | 2.56\% | 1,368,226 |
| threshold = 200 ms | 85.10\% | 5.97\% | 6.95\% | 1.99\% | 1,360,224 |
| gap = $-1$ | 84.80\% | 5.83\% | 7.16\% | 2.21\% | 1,363,318 |
| gap = $-3$ | 84.80\% | 5.96\% | 7.10\% | 2.15\% | 1,362,465 |

(The default-parameter re-run here reproduces the main-text figures
[displacement 84.7%, omission 7.1%, substitution 6.0%, insertion 2.2%,
$n=1{,}363{,}484$] to within 0.1 percentage point and 982 pairs out of 1.36M
— a negligible, order-independent discrepancy we traced to file-selection
bookkeeping, not to any behavioral difference in the algorithm.)

Across the full 100--200 ms range and the $\pm1$ gap-penalty range,
displacement remains the overwhelming majority (84.05--85.10\%) and the other
three types stay within about half a percentage point of their default
values, trading mainly against each other (a tighter time window reclassifies
some displacements as omission+insertion pairs, and vice versa for a looser
window) rather than changing the qualitative picture. We also checked that
the phone-class ranking underlying Table 1/Figure 1 is stable: the
devoicing-related classes (`devoiced_fused`, `devoiced_fused_geminate`) remain
among the three worst-aligned classes at every threshold tested (100/150/200
ms), and the creaky-fused class (`vocalfry_fused`) is worst-3 at 150 ms and 200 ms (displaced by
`approximant` only at the narrowest 100 ms threshold, where more
long-distance pairs are broken up). We take this as confirming that the
main-text conclusions do not depend on the specific correspondence-algorithm
parameters chosen. Reproduced by
`src/evaluate/sequence_align_sensitivity.py` (a thin wrapper around
`sequence_align.py` that overrides the threshold/scoring constants via
environment variables, without modifying the main evaluation script).

---

## Table S1 — Full boundary-error table (all twelve phone classes)

Boundary error between hand-labeled CSJ boundaries and Montreal Forced Aligner
(`japanese_mfa`) output, by phone class and boundary type (onset/offset), for the
twelve phone classes with ≥4,000 boundaries — the complete version of the main
paper's Table 1 (which reports the six representative classes flap, stop, short
vowel, long vowel, moraic nasal /N/, and devoiced (fused)). Median, mean, RMSE,
MAD, and 95th percentile of absolute error (ms), and the proportion of boundaries
within 10/20/25/50 ms. N is the number of boundaries per class and boundary type.
Statistics are over the complete data (177 lectures, 2,472,980 boundaries); the
mixed model in §2.5 is fitted on a stratified subsample. Classes are ordered by
onset median error, matching the visual order of Figure 1.

| Phone class | Bd. | N | Med | Mean | RMSE | MAD | 95th | ≤10 | ≤20 | ≤25 | ≤50 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| flap | onset | 47,442 | 4.9 | 7.0 | 12.3 | 2.9 | 19.0 | 82.6 | 95.4 | 96.9 | 99.0 |
| flap | offset | 47,442 | 13.1 | 14.2 | 17.6 | 5.6 | 28.7 | 35.8 | 79.3 | 90.9 | 98.9 |
| nasal (onset) | onset | 116,248 | 5.6 | 9.3 | 15.2 | 3.7 | 29.6 | 71.2 | 88.7 | 92.4 | 98.7 |
| nasal (onset) | offset | 116,248 | 14.0 | 14.5 | 17.8 | 4.4 | 26.1 | 28.5 | 83.6 | 94.0 | 98.9 |
| affricate | onset | 13,689 | 7.4 | 11.5 | 19.4 | 4.4 | 36.9 | 63.8 | 87.9 | 91.2 | 96.7 |
| affricate | offset | 13,689 | 5.0 | 6.4 | 10.5 | 2.8 | 14.8 | 83.7 | 98.0 | 98.5 | 99.5 |
| stop | onset | 217,190 | 7.8 | 12.1 | 19.4 | 5.0 | 35.7 | 60.0 | 83.6 | 89.2 | 97.1 |
| stop | offset | 217,190 | 5.8 | 7.8 | 11.9 | 3.4 | 20.0 | 75.1 | 95.0 | 97.4 | 99.3 |
| fricative | onset | 75,828 | 8.2 | 13.3 | 21.0 | 5.3 | 44.4 | 57.9 | 81.1 | 86.3 | 96.0 |
| fricative | offset | 75,828 | 5.7 | 8.0 | 12.5 | 3.3 | 21.7 | 75.5 | 93.9 | 96.6 | 99.2 |
| short vowel | onset | 549,655 | 8.5 | 11.5 | 17.2 | 5.2 | 29.7 | 56.9 | 86.6 | 92.5 | 98.2 |
| short vowel | offset | 549,655 | 7.1 | 11.1 | 17.9 | 4.6 | 34.0 | 63.5 | 86.5 | 90.8 | 97.7 |
| geminate stop | onset | 16,629 | 8.8 | 14.2 | 25.6 | 4.9 | 47.2 | 56.1 | 85.8 | 90.0 | 95.2 |
| geminate stop | offset | 16,629 | 4.3 | 5.7 | 10.0 | 2.4 | 12.8 | 89.5 | 97.3 | 98.0 | 99.5 |
| approximant | onset | 36,013 | 10.0 | 13.5 | 19.0 | 6.2 | 35.8 | 50.1 | 78.9 | 86.5 | 98.1 |
| approximant | offset | 36,013 | 15.0 | 18.2 | 23.7 | 8.8 | 43.7 | 34.1 | 63.2 | 74.5 | 96.9 |
| long vowel | onset | 70,958 | 10.0 | 14.3 | 21.9 | 5.8 | 40.6 | 49.9 | 80.1 | 87.6 | 96.4 |
| long vowel | offset | 70,958 | 7.5 | 12.5 | 21.0 | 4.8 | 41.4 | 61.6 | 84.2 | 88.4 | 96.4 |
| moraic nasal (fused) | onset | 6,579 | 10.5 | 16.4 | 25.7 | 6.8 | 60.9 | 48.1 | 77.0 | 83.6 | 92.3 |
| moraic nasal (fused) | offset | 6,579 | 15.0 | 15.5 | 18.6 | 3.8 | 25.1 | 20.7 | 81.5 | 94.4 | 98.9 |
| moraic nasal /N/ | onset | 34,598 | 10.9 | 15.6 | 23.1 | 7.0 | 46.8 | 47.0 | 75.4 | 82.6 | 95.7 |
| moraic nasal /N/ | offset | 34,598 | 12.8 | 16.0 | 22.6 | 8.4 | 38.4 | 42.3 | 68.5 | 81.0 | 97.0 |
| devoiced (fused) | onset | 48,949 | 11.8 | 28.3 | 43.0 | 9.5 | 96.5 | 45.2 | 60.9 | 64.0 | 76.7 |
| devoiced (fused) | offset | 48,949 | 11.8 | 16.2 | 23.5 | 8.0 | 44.6 | 44.5 | 70.0 | 80.7 | 96.0 |

A machine-readable copy is provided as `table_s1_boundary_error.tsv`.

---

## Signed boundary and duration errors, by linguistic condition (RQ2 mechanism)

§3.2 reports *absolute* boundary error by phone class; it cannot show *why* the
RQ2 coefficient shifts run in the directions they do, since a class with large
absolute error could in principle shift a duration contrast in either direction.
This section reports the **signed** errors (MFA − manual, in ms; positive =
MFA boundary later than manual) for the matched short/long vowel tokens
underlying RQ2, split by the two conditions whose coefficients shift most
(accent-nucleus status, following-moraic-nasal status), together with the
signed duration difference this produces (hand − MFA; positive = MFA duration
shorter).

| Condition | n | onset error (mean / median, ms) | offset error (mean / median, ms) | duration, hand − MFA (mean / median, ms) |
|---|---|---|---|---|
| accent-nucleus vowel | 103,004 | +7.89 / +7.66 | −0.87 / −0.59 | +8.76 / +8.78 |
| non-nucleus vowel | 517,609 | +6.35 / +6.20 | +1.04 / +0.69 | +5.30 / +5.50 |
| before moraic nasal | 33,840 | +6.07 / +6.17 | **−9.20 / −7.80** | +15.27 / +15.04 |
| elsewhere | 586,773 | +6.63 / +6.45 | +1.30 / +0.82 | +5.34 / +5.61 |

(Duration difference = offset error − onset error, up to rounding; onset/offset
errors are computed on matched — displacement or substitution — tokens only,
from `results/csj_alignment_main.tsv` joined to `results/csj_units.tsv`;
duration differences are from the same population as the RQ2 model,
`results/rq3_vowel_table.tsv`. Reproduced by `src/evaluate/signed_error_by_condition.py`,
released with the pipeline.)

**Following-nasal effect.** The mechanism here is structural, not merely
statistical: the vowel's *offset* boundary is, to a first approximation, the
same physical boundary as the following nasal's *onset* — and §3.2 already
shows moraic-nasal onsets are among the hardest boundaries to place (Table 1,
onset median 10.9 ms, ≤10 ms accuracy 47.0%). Consistent with this, the offset
error for a pre-nasal vowel (−9.2 ms mean) is nearly an order of magnitude
larger, and of opposite sign, to the offset error elsewhere (+1.3 ms). MFA
systematically pulls this shared boundary earlier, shortening the vowel by
~15 ms on average versus ~5 ms elsewhere — directly contaminating the
duration contrast RQ2 tests with the same alignment difficulty already
documented in RQ1. The near-elimination of the following-nasal effect in
Figure 2 is a direct consequence of this shared-boundary error, not an
independent finding.

**Accent-nucleus effect.** The mechanism is less structurally direct — the
onset and offset of an accent-bearing vowel are not shared with any other
predictor's own segmentation difficulty — but the signed pattern is still
systematic: nucleus vowels lose duration from *both* ends relative to
non-nucleus vowels (onset delayed by ~1.5 ms more, and offset shifts earlier
rather than later), for a combined duration loss of 8.8 ms versus 5.3 ms
elsewhere. This asymmetry-of-direction (not just magnitude) across accent
conditions is what produces the near-doubling of the accent-nucleus
coefficient under MFA boundaries.

---

## Sensitivity: adding a talk-level (`(1|file_id)`) random intercept to the RQ2 model

The RQ2 paired model (§2.5) uses `(1|token) + (1|speaker) + (1|vowel)`, without
an explicit talk-level (`file_id`) random intercept, even though robustness is
separately confirmed by a cluster bootstrap over speakers *and* talks. We
checked whether adding `(1|file_id)` to the model itself changes the three
propagation interactions of interest, by refitting with
`+ (1|file_id)` added to the same specification.

The extended model converged without a singular fit. The talk-level variance
component is small relative to token, vowel, and speaker (talk variance
0.0023 vs. token 0.203, vowel 0.048, speaker 0.010) — expected, since
`boundary_source` is a within-token factor, so its interactions are estimated
from within-token contrasts that any talk-level intercept, being constant
within a token pair, cannot absorb. Consistent with this, all three
propagation interactions are numerically **identical to five decimal places**
to the main model:

| term | estimate (main) | estimate (+talk) | 95% CI (main) | 95% CI (+talk) |
|---|---|---|---|---|
| `source:is_nuc` (accent) | −0.03825 | −0.03825 | [−0.0403, −0.0362] | [−0.0403, −0.0362] |
| `source:nasal_following` | −0.15363 | −0.15363 | [−0.1570, −0.1503] | [−0.1570, −0.1503] |
| `source:length_class` | −0.02785 | −0.02785 | [−0.0303, −0.0255] | [−0.0303, −0.0255] |

We take this as confirming that the omission of an explicit talk-level random
intercept from the main model does not affect the propagation estimates,
consistent with the paired within-token design and with the separate
speaker-/talk-cluster bootstrap. Reproduced by
`analysis/japanese/rq3_paired_talk_sensitivity.R`.

---

## RQ2 matched-tokens check: is the accent/nasal interaction a matching artifact?

RQ2 uses matched (displacement or substitution) vowel tokens only, since
duration cannot be measured for an omitted vowel. This raises the question of
whether the accent-nucleus and following-nasal interactions could partly
reflect *who gets matched* rather than genuine propagation. We checked this
directly. Among accented, non-devoiced vowels ($n=668{,}763$), omission rates
are nearly identical for nucleus-bearing and non-bearing vowels (7.14\% vs.\
7.21\%), ruling out selective matching as the source of the accent
interaction. Omission is somewhat higher for nasal-following vowels (8.67\%
vs.\ 7.11\%, a $\sim$22\% relative difference) --- modest next to the
following-nasal interaction's $-98\%$ shift, so a matching artifact cannot
fully explain that result either, though it may contribute a small amount.

---

## Read-versus-spontaneous comparison (auxiliary, exploratory)

The main analysis contrasts APS and SPS, both monologue registers. To probe
generalization to genuinely read speech, we exploit CSJ core's six re-read (READ)
recordings — the same six speakers reading aloud the transcript of a portion of
their own spontaneous speech — which carry the same hand-corrected segmental and
X-JToBI labels. Because these six speakers are exactly the ones who contribute
both an APS and an SPS recording, all three conditions can be compared *within
speaker*, a text-controlled read-versus-spontaneous manipulation. This analysis is
exploratory (n = 6 speakers, one talk per condition) and is reported here rather
than in the main paper.

**Boundary accuracy.** Within these speakers, MFA accuracy for the read condition
was essentially indistinguishable from the two spontaneous conditions:

| Style | median err (ms) | within 10 ms | within 25 ms |
|---|---|---|---|
| APS (spont.)  | 7.5 | 61.1% | 91.7% |
| SPS (spont.)  | 7.9 | 59.9% | 91.9% |
| READ          | 8.0 | 59.2% | 92.0% |

Per-speaker median errors clustered between 7 and 9 ms in all three conditions.

**Vowel duration.** The hand-versus-MFA duration underestimation was stable across
style (median ≈ +5.7 ms in each condition), even though absolute vowel durations
were longest in the read condition (hand-corrected median 76.4 ms READ vs.
69.2/64.8 ms APS/SPS), consistent with the slower, more careful articulation
typical of reading.

In short, the read-versus-spontaneous distinction contributes little to alignment
error relative to the phone-class effects documented in the main paper — a
preliminary indication that the main conclusions are not an artifact of
spontaneity per se, though the six-speaker scale warrants caution. The analysis is
reproduced by `analysis/japanese/aux_read_comparison.R`.

---

## Data and Code Availability

**Reference data (CSJ) — not redistributable.** The gold-standard reference for
this study is the hand-corrected segmental labels of the Corpus of Spontaneous
Japanese (CSJ). CSJ is a licensed corpus and its audio, transcripts, and labels
**cannot be redistributed** by us. We therefore cannot share any CSJ audio,
transcript, or label file, nor any per-token intermediate derived from CSJ. Only
aggregate statistics (such as Table S1 above) are reported. Researchers can obtain
CSJ under its own licence from the corpus provider and reproduce our evaluation
with the released code.

**Reproduction example (JSUT) — public.** Because CSJ is not redistributable, we
include an end-to-end example on JSUT (Sonobe, Takamichi & Saruwatari, 2017,
arXiv:1711.00354), a freely available read-speech corpus, with its jsut-label phone
labels (`examples/jsut/`). The pipeline was checked on JSUT before it was applied to
CSJ. JSUT is used **only** as a public worked example of the
conversion and evaluation pipeline; it is **not** used as an accuracy reference
(its boundary timings are automatic forced-alignment output, not hand-corrected),
and no accuracy claims are made from it.

**Released artifacts.** The following are released publicly, with the repository
archived at Zenodo under a citable DOI:

- the evaluation pipeline (CSJ/JSUT → aligner-input conversion, the MFA alignment
  wrapper, and the boundary-error / four-type error-classification code);
- the phone-correspondence tables (CSJ segmental labels ↔ `japanese_mfa` phone
  set) and the documented mapping-decision rationale;
- aggregate result tables (**aggregate values only**, e.g. Table S1), and the
  analysis scripts that produce the paper's figures and models;
- the JSUT reproduction example.

No CSJ-derived data — raw or intermediate — is included in the release.

**Version pinning.** The MFA version, the `japanese_mfa` acoustic-model and
dictionary hashes, and the Python/R package versions used are recorded in the
repository to support exact reproduction.

Repository: https://github.com/labphonlab/forced-alignment-validity-ja-ko
(this supplement is in `icphs2027/`). Archived on Zenodo; all versions:
https://doi.org/10.5281/zenodo.22806126.
