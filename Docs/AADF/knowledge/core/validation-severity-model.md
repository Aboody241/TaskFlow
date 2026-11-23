# Validation severity model

Use severity to decide whether a finding blocks implementation, must be resolved soon, or can be recorded for later. Severity is not a measure of visual preference.

| Level | Meaning | Default handling |
| --- | --- | --- |
| Blocker | Prevents safe, usable, accessible, or scope-compliant delivery. | Resolve before approval or implementation. |
| High | Likely to significantly impair task completion, trust, consistency, or inclusive use. | Resolve before release unless the user accepts the documented risk. |
| Medium | Meaningful friction or inconsistency with a bounded impact. | Plan a correction and state the delivery decision. |
| Low | Minor clarity or polish issue with limited effect on the task. | Record and address when proportionate. |

Determine severity from user impact, affected audience, frequency or reach when evidenced, recoverability, product risk, and confidence in the finding. When evidence is weak, lower confidence rather than claiming certainty.
