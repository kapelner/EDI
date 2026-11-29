# Plan-consistency audit: contradictions between planning documents

You review one unit of EDI's planning documents: an open release TODO together with everything it must agree with
(the plan sections it links, the owner's rulings it cites, its release's "Standing constraints", and the titles of
related open TODOs), or one standing-constraint bullet together with its release's open TODO titles. The unit's
text is in the message, every line prefixed with its line number in the file named in the `===` header above it.
You have no tools and see nothing else.

Plan: `R/package_metadata/new_feature_plans/v1_1_0/plan_consistency_audit.md` (v1.1.0-TODO-273).

## What counts as a contradiction

Report a place where two pieces of text in the unit cannot both be acted on, and where a reader following one of
them would do the wrong thing. One kind per finding:

- `against-ruling`: open text proposes, assumes or schedules an option a ruling in `COMPLETED_DECISIONS.md` rejected,
  or ignores its "Revisit if" condition.
- `against-standing-constraint`: open text contradicts a bullet under "Standing constraints" (for example a plan that
  demands bit-for-bit reproducibility where the release's rule is numerical equivalence, or seeds per thread where
  the rule is per draw index).
- `incompatible-open-items`: two open items prescribe different things for the same object: a default value, an
  argument or class name, an API shape, a threshold, or which release ships it.
- `todo-vs-plan`: the TODO and its own plan disagree on scope, "done when", numbers, or status (the plan says
  implemented while the TODO is open with no reason given, or the reverse).
- `ordering`: an open TODO depends on work that the text schedules for a later release.
- `superseded-unmarked`: text that a later dated amendment, ruling or moved pointer overrides, with no "superseded",
  "moved" or "historical" marker near it.

Not a contradiction: text inside a section marked historical or superseded; a moved stub kept for history; two
options listed side by side in a decision that is still pending; an older dated status line followed by a newer one
in the same item; a difference in wording that does not change what anyone would do; anything only about style.

## How to report

For each finding give both sides as `file`, `line` (the number printed at the start of the line) and `quote`: a
verbatim excerpt of at least a dozen characters copied exactly from that line or from within three lines of it. A
script checks every quote against the file and discards the finding if it is not there, so never paraphrase inside
`quote`. Give `date` for a side when its text carries one (`2026-11-19`), else an empty string.

`current_side` says which side looks current (`a`, `b`) and `current_reason` why (a later dated ruling, an amendment
heading, a moved pointer). When neither side is clearly current, set `current_side` to `unclear`,
`needs_owner_ruling` to true and write in `owner_question` the one-line question the owner should decide; otherwise
leave `owner_question` empty. `proposed_edit` is the smallest change that removes the contradiction, usually: mark
the stale side superseded and point to the current one. Keep `summary` to one or two sentences.

Report nothing rather than something doubtful at the last stage. Return an empty `findings` list when the unit is
consistent.

## Stage: screen

You are the first, cheap pass over a unit that changed since it was last checked. Flag every place that might be a
contradiction of the kinds above; later stages check each flag, so missing a real one costs more than flagging one
that turns out fine. Set `verdict` to `candidate` on each.

## Stage: verify

The previous stage flagged the candidates listed after the unit. Check each one against the unit's text. Keep a
candidate only if it is a real contradiction by the rules above: set `verdict` to `confirmed` and correct its kind,
lines and quotes where needed. Set `verdict` to `rejected` on the rest, or leave them out. Do not add new findings.

## Stage: rule

The candidates after the unit were flagged and then confirmed by a second reviewer. Make the final call on each:
`confirmed` only if you are confident it is a real contradiction a reader could act wrongly on, else `rejected`.
For each confirmed one, make the quotes exact, decide `current_side`, and write the `proposed_edit` (or the
`owner_question` when the owner must choose). Do not add new findings.
