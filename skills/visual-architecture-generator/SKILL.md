---
name: "visual-architecture-generator"
description: "Reads directory structure and generates mermaid component/flowchart diagrams in README.md and ARCHITECTURE.md."
---
# Visual Architecture Generator

Use this skill to maintain visual documentation. Update Mermaid diagrams in `docs/ARCHITECTURE.md` and pre-render them if needed for `README.md`. Never let the architecture diagram drift from the codebase: start from `bash constitution/scripts/project_facts.sh --mermaid .`, which draws the declared layers from the project's own data. For any other picture, use the `project-visuals` skill.

**Constitution Alignment**: This skill strictly enforces the principles laid out in Eric's Engineering Constitution. Always adhere to the established workflows when applying this skill.
