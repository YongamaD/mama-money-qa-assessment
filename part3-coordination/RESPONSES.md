# Part 3 — Sprint Testing & Coordination

## 1. Standup: inconsistent compliance-hold threshold

“The Rate Lock happy path is tested, but I found the compliance-hold threshold behaving inconsistently: a $999 transfer was held in one run, while a $1,050 transfer was not in another. I haven’t isolated the cause, so I’m not treating this as a pass. I’ll compare the request data and decision logs across runs today, then share a reproducible case and the risk with the team.”

## 2. Developer asks for a retest before a live demo

“I’ll retest the lock-fee fix now and send you the result before the demo. I’ll timebox that to the affected fee scenarios and a focused smoke check, then continue the regression for tomorrow’s release. If the fix needs more investigation or the focused check fails, I’ll flag that immediately so we can decide whether to change the demo or get another tester to help with regression.”

## 3. Product asks for sign-off with the inconsistency documented

“I can’t sign off while a compliance-hold threshold is producing inconsistent decisions; documenting it doesn’t show that the behavior is safe. I’d need a reproducible explanation and evidence that the issue cannot cause an incorrect hold decision, or a reviewed mitigation with explicit Product/Compliance risk acceptance and clear release conditions. Until then, I’d report the affected scope and keep sign-off blocked.”
