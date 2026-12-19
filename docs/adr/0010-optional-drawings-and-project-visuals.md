# ADR-0010: Optional Drawings, and Visuals Drawn from Project Data

Status: Accepted

Date: 2026-12-19 (requested and accepted)

## Relationships

- Supersedes: ADR-0008 in part (decisions 1 and 2, that every repository
  carries a plate and every physical one a drawing set, and the
  recommended-tier entry in decision 5)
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

1. **Drawings are optional**, both the plate and the drawing set. Their
   absence is never a finding. What a repository does carry is kept true and
   current, and `check_drawings.sh` still checks it. The maintainer named the
   "old school" drawing; the agent extended this to the drawing set so that no
   picture is required.
2. `docs/drawings` leaves the recommended tier of `check_compliance.sh`, and
   bootstrap installs the scaffold only with `--drawings`.
3. **The `project-visuals` skill** draws what a reader asks about, from
   project files. `scripts/project_facts.sh` reads the facts and writes the
   visuals that can be generated. `scripts/check_visual_sources.sh` follows
   the source named for everything shown.
4. Visuals are optional too, and live in `docs/visuals/`.

## Consequences

- Nothing here can fail an adopter's CI that passed before. `--strict`
  compliance needs one entry less.
- Plates adopters already have are theirs to keep or delete.
- A source proves that a thing exists, not that an arrow is right. Review
  still owns that.
- Instruction files already in adopters keep the old wording until a fleet
  bump updates them.

## Alternatives Considered

- **Remove the plate.** Rejected: the maintainer asked for an option.
- **Keep the drawing set required for hardware.** Not chosen: it would leave
  a mandatory picture. A project that needs one can require it itself.
- **A skill with no scripts.** Rejected: an agent drawing from memory is how
  a diagram goes wrong, and nothing would catch it.
- **Render images.** Rejected: Mermaid renders on the hosted Git view, needs
  no dependency, and shows up in a diff.
