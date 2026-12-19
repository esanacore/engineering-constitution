---
name: "project-visuals"
description: "Draws accurate pictures of a project (layers, services, requirements by status, data flow, hardware, or an optional patent-style plate) from the project's own files, with a source for everything shown. Use when asked for a diagram, a visual, or a picture of how a project works."
---
# Project Visuals

Use this skill when someone wants a picture of the project. Visuals are optional: draw one because it answers a question, never because a file seems to be missing. The standard is `constitution/DOCUMENTATION.md`, "Project Visuals". In the constitution's own repository, drop `constitution/` from the paths below.

1. **Settle the question.** Say in one sentence what the reader should learn. If the request does not say, pick from the table and state your choice.

   | Question | Visual | Data |
   | --- | --- | --- |
   | How is the code arranged? | Layers | Layer Boundaries table |
   | What runs, and what waits for what? | Services | Compose files |
   | How far along is it? | Requirements by status | Traceability matrix |
   | What happens when a user does X? | Sequence or flowchart | The code path itself |
   | What is the device made of? | Block or wiring diagram | Pin definitions, bill of materials, CAD |
   | What is this, in one look? | The plate (optional, decorative) | `constitution/DOCUMENTATION.md`, "Drawings" |

2. **Generate what can be generated.** From the repository root:

   ```bash
   bash constitution/scripts/project_facts.sh .
   bash constitution/scripts/project_facts.sh --output docs/visuals/project.md .
   ```

   The first lists facts, each with its file and line. The second writes the first three visuals in the table. Do not edit that page: change the data and run it again. A dashed layer is declared in the documents but has no folder; tell the user.

3. **Draw the rest by hand, from files you have read.** One page per question, `docs/visuals/<name>.md`, with a Mermaid diagram:
   - Open the file behind every box and every arrow. If no file shows it, leave it out or ask.
   - Use the project's own names. Keep to about fifteen boxes; split a larger picture.
   - Draw planned parts dashed, with the source `planned`.
   - Show no secrets, internal hosts, addresses, or personal data.

4. **Name the sources.** Under the diagram, one row for each box. The source is a file, then text that file contains:

   ```markdown
   **Sources**

   | Shown | Source |
   | --- | --- |
   | API | `src/api/server.py` `def create_app` |
   | Export | planned |
   ```

5. **Check it.** Fix every finding:

   ```bash
   bash constitution/scripts/check_visual_sources.sh --strict .
   ```

   The check follows the sources. It cannot tell whether an arrow is right, so read each arrow against the code once more.

6. **Link and report.** Link the page from `README.md` or `docs/ARCHITECTURE.md`. Tell the user what it shows, what you left out for lack of data, and anything the data got wrong.

**Constitution Alignment**: Visuals follow `constitution/DOCUMENTATION.md`, "Project Visuals" (ADR-0010). When a change alters what a visual shows, update it in the same change.
