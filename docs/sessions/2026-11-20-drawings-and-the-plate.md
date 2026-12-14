# Session: Drawings standard: a plate for every repository, a drawing set for hardware

- **Date:** 2026-11-20
- **Agent:** Claude (Fable 5.2), remote session
- **Branch / PR:** feat/drawings-and-plate (#118, merged); feat/drawing-set-floor
- **Topics:** drawings, plate, patent-style drawing, exploded view, docs/drawings, check_drawings.sh, mechanical drawings, CAD, drawing set, ADR-0008, recommended tier, deprecation window
- **Related:** ADR-0008, ADR-0002, ADR-0003; `DOCUMENTATION.md` "Drawings"

## Request

The maintainer asked that drawings become an expectation of every adopter:
"let's actually go ahead and make this a requirement of all adopters of the
engineering-constitution (where it applies) even if it is only another
simplified patent-application style visual for software/ideas when there is
no physical component." He later clarified the weight: "Warn first, I mean it
needs to be something that is part of documentation workflows not
necessarily CI or something."

## Context

"Where it applies" was read as: the plate applies to every adopter; the
dimensioned drawing set applies only where there is a physical component.

The maintainer also restated a standing rule while reviewing this work:
adopters never provide information back to the framework or publicly. Nothing
in this change comes from an adopter.

## Decisions

- **A plate for every adopter, a drawing set for physical ones** (the
  maintainer's decision; ADR-0008).
- **A documentation-workflow expectation, not a gate** (the maintainer's
  decision): `docs/drawings` sits in the recommended compliance tier, where
  its absence is a warning, with no plan to make it required. The first
  draft announced a later move to the required tier; the maintainer removed
  that.
- **The framework ships no drawing-set generator** (the maintainer's
  decision): a generator is tied to one CAD tool, and adopters do not
  contribute their work back. Each hardware adopter writes its own.
- **The plate must say it is not a patent** (the agent's call): a page styled
  as a patent plate with a person's name across the top can be mistaken for
  a filing. The checker enforces the line.
- **The plate is a hand-maintained SVG, with no generator shipped** (the
  agent's call): the framework's scripts are Bash, and a plate for a software
  project is drawn, not derived.
- **The drawing set has a floor and is kept as a record** (the maintainer's
  decision: "always at least this detailed and ideally legally strong"). The
  standard lists the floor, the checker looks for its markers, and each
  repository holds the finer floor in its own tests. Sheets are attributed,
  dated, hashed to their model, and listed in a manifest; formal figures to
  37 CFR 1.84 form are optional. The agent added the plain statement of what
  that record is worth and the public-disclosure warning, with the
  regulation checked against its published text; it is not legal advice.
- **The inventor line carries the maintainer's full name** (the maintainer's
  decision): "ERIC SANACORE." on the framework's plate, and on the plates of
  all his projects. The scaffold says "YOUR NAME." for everyone else.
- **Key numerals are read only from the table under a `Key` heading**, so a
  numbered sheet list in the same file is not mistaken for reference
  numerals.
- **Formal figure sheets are told apart by the word `formal`, not by a
  substring** (the agent's call, from review of the follow-up pull request,
  2026-12-13): the checker skipped any sheet whose name contained `plate`,
  `formal`, or `fig`, which also skipped ordinary sheets such as
  `mounting-plate.svg` and `fixture.svg`. It now skips only
  `docs/drawings/plate.svg` and sheets with `formal` standing alone in the
  name or in a `formal/` directory. The convention is written in
  `DOCUMENTATION.md`, "Formal Figures for a Filing". A parts list headed
  `QUANTITY` now counts, and the scaffold asks for an SVG per sheet and one
  PDF, as the floor does.

## Discoveries

- The hand-drawn look needs no drawing tool: an SVG `feTurbulence` plus
  `feDisplacementMap` filter over ordinary line work gives the unsteady ink
  line, and a second turbulence filter gives paper grain. Both render in
  browsers, on GitHub, and in `rsvg-convert`.
- Bash `${var/## Key/}` did not remove the heading in a test, for the reason
  already in `docs/MEMORY.md` (`#` after the first `/` anchors the match).
  The test uses `grep -v` instead.
- A level-3 "Drawing set" heading under a level-2 "Key" heading is inside the
  Key section. The checker's section scan ends only at a heading of the same
  or a higher level, which is the right behaviour, and the test was wrong.

## Outcome

On `feat/drawings-and-plate`: the "Drawings" section of `DOCUMENTATION.md`,
ADR-0008, `scripts/check_drawings.sh` with 15 test cases, the plate scaffold
in `templates/docs/drawings/` installed by `bootstrap.sh`, `docs/drawings` in
the recommended compliance tier, the rule in every agent instruction file,
the Solon reviewer and both pull request templates, the framework's own plate
(shown in `README.md` and `demo.html`), a plate for the sample project, and
CI wiring. `bash scripts/run_all_tests.sh` passes (37 suites) and the
self-governance checks pass locally. Not done: the release, the fleet bump,
and the adopters' plates.

## Open Questions

- The maintainer offered to try the hardware drawing set on one of his
  public repositories and use it as the framework's worked example. Not
  started; which repository, and whether its generator may be public, are
  his to say.
