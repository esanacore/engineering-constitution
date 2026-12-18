# Manual Trial: <what is being tried>

<!--
Copy this file to docs/trials/<short-name>.md, fill it in, and delete every
comment. It holds the step list and the report of a guided manual trial
(constitution TESTING.md, "Guided Manual Trials").

This file is committed, so keep it free of serial numbers, device paths, host
names, and anything the tester typed. The raw record (event log and results
file) stays in a git-ignored folder such as private/trials/.
-->

- **Thing under test:** <program, firmware, or feature, with its version or commit>
- **Why a person:** <what only a person at the device or screen can judge>
- **Guide:** <command that starts the guide, e.g. `python scripts/guided_trial.py`>
- **Start from a step:** <command, e.g. `python scripts/guided_trial.py --from 7`>
- **Record folder:** <git-ignored path, e.g. `private/trials/`>

## Steps

<!-- One row per step. Keep the numbers the same for the simulated and the
real device, so that results can be compared and a step can be named in
TODO.md. "Requirement" is an ID from docs/PRODUCT_REQUIREMENTS.md, or n/a. -->

| Step | Do this | You should see | Requirement |
| --- | --- | --- | --- |
| 1 | <one action> | <what the guide and the device show> | <FR-xxx or n/a> |

## Runs

<!-- One row per run. Simulated device first, then the real one. -->

| Date | Device | Tester | Steps run | Pass | Fail | Skip |
| --- | --- | --- | --- | --- | --- | --- |
| <YYYY-MM-DD> | <simulated / real> | <name or role> | <e.g. 1-22> | <n> | <n> | <n> |

## Results

<!-- Filled in by whoever checks the record, after the run. "Record shows" is
what the saved event log shows for that step, in a few words. A Pass whose
record does not show the action is Open, not Confirmed. -->

| Step | Mark | Tester's note | Record shows | Result |
| --- | --- | --- | --- | --- |
| 1 | <Pass / Fail / Skip> | <note> | <what the log shows> | <Confirmed / Open> |

## Confirmed

<!-- Plain lines a reader who was not there can use. Copy them to the
repository's findings or test documentation. -->

- <what now is known to work, and on which device>

## Still Open

<!-- Each line also goes to TODO.md under Testing, naming this trial and the
step to run again. -->

- <step number: what is not yet known, and why>
