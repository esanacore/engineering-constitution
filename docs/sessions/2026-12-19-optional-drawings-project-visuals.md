# Session: Make the plate optional and add the project-visuals skill

- **Date:** 2026-12-19
- **Agent:** Claude Code (Claude Opus 5.5)
- **Branch / PR:** `feat/optional-drawings-project-visuals` (#129), then `fix/visuals-review-findings`
- **Topics:** drawings, plate, optional, ADR-0010, project-visuals, project_facts.sh, check_visual_sources.sh, docs/visuals, Mermaid, diagrams, check_drawings.sh, bootstrap --drawings
- **Related:** ADR-0010, ADR-0008, [Drawings standard](2026-11-20-drawings-and-the-plate.md), [Fix the two bump-tooling gaps](2026-12-19-bump-tooling-gaps.md)

## Request

"Let's actually make the old school drawing thing optional, that should have
never been flagged as mandatory...maybe we just need to add that as an option
and build out a skill that helps engineering constitution adopters quickly get
accurate visuals by using project data."

## Context

- ADR-0008 recorded the plate as a requirement for every adopter. The
  request corrects that.
- Three pull requests adding the drawings rule to adopters were open. They
  were closed unmerged.

## Decisions

- **Maintainer:** the patent-style drawing is optional.
- **Maintainer:** the dimensioned drawing set stays required for hardware
  projects, "at least once these are determined, with a version control
  attached to it like links to docs". The agent had first made it optional
  too, and asked.
- **Agent:** "determined" is the project's own statement: a `Status:` line
  until then. "Version control" is read as committed sheets with a stated
  revision, linked from the documents.
- **Agent:** existing plates are left alone, here and in adopters.
- **Agent:** the skill is backed by two scripts, one that reads facts and one
  that follows sources. Instructions alone would not catch a diagram drawn
  from memory.
- **Agent:** Mermaid, not images: no dependency, and it shows up in a diff.

## Discoveries

- Run on copies of 30 adopters, `project_facts.sh` wrote a page for 28; two
  have none of the data it draws. All 40 diagrams parse with Mermaid 11.
- The trial found two defects before review: the script stopped in a project
  with no compose file, and it dropped table rows that followed a note.
- Review that finished after the merge found that commented-out examples were
  read as facts. An earlier version of this summary said `gentle-table`,
  `pretty-fast-ethernet`, and `whisker-and-wrench` declare layers whose
  folders do not exist. That was wrong: the rows are the template's
  commented example. Nothing in those repositories needs correcting.

## Outcome

- The plate is optional, and the drawing set is required for hardware with
  settled dimensions, in the standard, the checker, bootstrap, and every
  instruction file.
- `skills/project-visuals/`, `scripts/project_facts.sh`,
  `scripts/check_visual_sources.sh`, and a test suite for each script.
- Fixed after review, each with a test: examples in comments and code,
  Windows line endings, flow syntax and quoted names in compose files, four
  faults in how flowchart boxes are read, and code inside a renumbered list
  item.

## Open Questions

None.
