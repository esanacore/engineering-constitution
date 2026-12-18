# ADR-0009: Guided Manual Trials for What Only a Person Can Judge

Status: Accepted

Date: 2026-12-18 (requested and accepted)

## Relationships

- Extends: ADR-0005 (a `HUMAN` step that tests something names a trial, and
  its "Done when" is a saved record)
- Supersedes: none
- Related: ADR-0003 (nothing here can turn an adopter's CI red), `TESTING.md`
  ("Guided Manual Trials"), `AI_WORKFLOW.md` ("Next Steps Procedure"),
  `templates/docs/MANUAL_TRIAL.md`

## Promotion Criteria (met at acceptance)

Requested by the framework maintainer (Eric) on 2026-12-18, through a handoff
note from a session in the `ch9329-cli` repository. The maintainer chose the
strength of the rule, what ships with it, and how it is released (see
"Decision").

## Context

`TESTING.md` covered automated tests only. The Next Steps procedure
(ADR-0005) says which steps need a person, and nothing said how a person
should test.

On 2026-12-17 and 18, in `ch9329-cli`, a keyboard and mouse pass-through
window was tried on a new operating system before any board was connected.
Three things went wrong:

1. The agent ran the test program itself and kept the output. The owner used
   the window, saw nothing happen, and could not tell whether anything
   worked.
2. A flat checklist in `TODO.md` gave results the owner could not recall
   afterwards. The agent could not tell which output line belonged to which
   item, or whether an item was tried at all.
3. A plain "all looks good" hid real findings. One false alarm, a laptop
   that sends an unknown key code with the Windows key, was only explained
   by a probe that showed raw events.

A guide written during that session fixed all three. It ran 22 steps, and
its saved record showed several steps marked Pass where the action was never
done.

## Decision

1. **`TESTING.md` gains a "Guided Manual Trials" section.** It names the
   parts that made the trial work: a simulated device first and then the
   real one with the same steps; a guide beside the thing under test, one
   step at a time; the thing under test run as its own program; live
   feedback, raw events included; Pass, Fail, or Skip with a note for every
   step, with a way back and a way to start from a named step; a timestamped
   record kept with each step in a git-ignored folder; a check of the record
   against each Pass; and results written as confirmed or still open.
2. **It is a "should" for device work.** It applies to repositories that
   drive hardware or firmware, and to any feature only a person at the
   device or the screen can judge. Elsewhere it is a suggestion. (The
   maintainer's choice.)
3. **Nothing enforces it.** No checker, no compliance tier entry, no rule in
   the agent instruction files. `AI_WORKFLOW.md` points to it from "During
   Work" and from the Next Steps rules.
4. **The framework ships a template, not a guide program.**
   `templates/docs/MANUAL_TRIAL.md` holds the step list and the report.
   Bootstrap does not install it; a repository that needs it copies it. (The
   maintainer's choice.)
5. **It ties into existing records.** A confirmed step may be cited as
   evidence in the traceability matrix, with the device named as simulated
   or real. Behavior only a trial covers stays in the test plan's gap log.
   The raw record is never committed.
6. **It ships as MINOR**, in a release cut after this change merges. (The
   maintainer's choice.)

## Consequences

Positive:

- A person asked to test is told what to do and what to expect, and sees the
  effect of each action.
- A result can be traced to a step and to evidence, so "Pass" can be
  checked.
- The same steps run on the simulated and the real device, so the two runs
  can be compared.

Negative / costs:

- Each repository writes its own guide. That is real work, and a poor guide
  can mislead. The standard keeps the list of parts short so a small guide
  can meet it.
- The record can hold machine and device details, and typed keys. It is kept
  out of Git by a rule and a `.gitignore` line, not by a checker.
- With no checker, the rule is kept by review only.
- A trial on a simulated device can be mistaken for proof on the real one.
  The standard says it is not, and the template has a Device column.

## Alternatives Considered

- **A suggestion only.** Rejected by the maintainer: the failure is costly
  on device work, where a wasted bench session is hard to repeat.
- **A "should" for every `HUMAN` step that tests, in any repository.**
  Rejected: too wide for a pattern proven once, on one tool.
- **Ship a reusable guide program now.** Rejected for now: the only example
  is a Tk script tied to one tool, and this repository is bash only. It is
  in `TODO.md`, to revisit once a second repository has used the pattern.
- **A checker for the committed report.** Rejected for now: it could check
  only that a file has rows, not that the trial was real.
- **A rule in every agent instruction file.** Rejected: most adopters have
  no device, and each instruction-file rule costs a fleet-wide edit.
