# Part 1 — Critical Thinking & Questioning

## Questions before testing

1. **Which source defines the approved behavior: the draft spec, the engineering message, or a later product/compliance decision?** The sources conflict, so there is no reliable expected result until the rule is approved.
2. **How is the R1,000 threshold calculated?** Confirm the amount and currency used, the FX rate and its timestamp, and how conversion and rounding work; otherwise the same transfer could fall on different sides of the threshold.
3. **What is the rule exactly at R1,000?** “Under R1,000” leaves the boundary unclear, so I would confirm whether R1,000 itself is charged and test values immediately below, at, and above it.
4. **How does the lock fee interact with the platform fee and lock lifecycle?** Confirm whether the $2 is separate from the corridor fee, when it is charged, and whether it remains non-refundable if a lock expires or a transfer fails.
5. **Does the threshold rule apply to all three named corridors and their supported transfer currencies?** The engineering note is broader than the draft spec, and corridor FX rates can change which transfers cross the rand threshold.

## Riskiest untested assumption

The riskiest assumption is that the unreviewed engineering message is an approved requirement and that “under R1,000” can be evaluated consistently without a defined currency-conversion rule. If either assumption is wrong, the team could implement or sign off behavior that charges the wrong customers, with financial and compliance consequences.

## What the staging observation suggests

If the approximate conversions are representative, staging appears to do the reverse of the engineering message: it charged the approximately R900 transfer and waived the fee on the approximately R27,000 transfer. That could indicate an inverted comparison, a currency/amount mismatch, stale configuration, or differences in the test setup. The observation alone does not identify the cause.

I would reproduce both cases in a controlled run, capture request/response IDs and the exact amount, currency, FX rate, and fee breakdown used by the service, and verify the deployed build/configuration. Then I would test values just below, exactly at, and just above the agreed threshold in the same corridor. I would compare the API response with the persisted transfer/fee data and confirm the intended rule with Product/Compliance and Engineering before treating either result as correct.
