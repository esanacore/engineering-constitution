# ADR-0010: An Optional Plate, and Visuals Drawn from Project Data

Status: Accepted

Date: 2026-12-19 (requested and accepted)

## Relationships

- Supersedes: ADR-0008 in part (decision 1, that every repository carries a
  plate, and the recommended-tier entry in decision 5); decision 2, the
  drawing set, is kept and given a starting point
- Related: ADR-0003 (compatibility), `DOCUMENTATION.md` ("Drawings" and
  "Project Visuals")

## Context

The maintainer, on 2026-12-19: "Let's actually make the old school drawing
thing optional, that should have never been flagged as mandatory...maybe we
just need to add that as an option and build out a skill that helps
engineering constitution adopters quickly get accurate visuals by using
project data."

The plate is decorative. It cost every adopter work, and the checker could
not tell a true plate from a pretty one. Meanwhile adopters already record
their layers, services, and requirements in files a script can read.

## Decision

1. **The plate is optional.** Its absence is never a finding. One that exists
   is kept true and current, and `check_drawings.sh` still checks it.
   **The drawing set stays required** for a project that designs a physical
   part, once the dimensions are determined. It is committed, states its
   revision, and is linked from the project's documents. A first version of
   this decision made the set optional too; the maintainer corrected that the
   same day, before any release: "dimensioned drawings for hardware projects
   should still be required (at least once these are determined, with a
   version control attached to it like links to docs)."
2. `docs/drawings` leaves the recommended tier of `check_compliance.sh`, and
   bootstrap installs the scaffold only with `--drawings`.
3. **The `project-visuals` skill** draws what a reader asks about, from
   project files. `scripts/project_facts.sh` reads the facts and writes the
   visuals that can be generated. `scripts/check_visual_sources.sh` follows
   the source named for everything shown.
4. Visuals are optional too, and live in `docs/visuals/`.

## Consequences

- Nothing here can fail an adopter's CI that passed before: the drawings
  checker warns by default, and the shipped workflow runs it that way. `--strict`
  compliance needs one entry less.
- Plates adopters already have are theirs to keep or delete.
- A source proves that a thing exists, not that an arrow is right. Review
  still owns that.
- Instruction files already in adopters keep the old wording until a fleet
  bump updates them.

## Alternatives Considered

- **Remove the plate.** Rejected: the maintainer asked for an option.
- **Require the drawing set as soon as there is CAD.** Rejected: early CAD
  changes daily, and drawings of it would be wrong the next morning.
- **A skill with no scripts.** Rejected: an agent drawing from memory is how
  a diagram goes wrong, and nothing would catch it.
- **Render images.** Rejected: Mermaid renders on the hosted Git view, needs
  no dependency, and shows up in a diff.
