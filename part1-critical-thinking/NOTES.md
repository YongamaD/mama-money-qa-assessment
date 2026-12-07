# Part 1 — Critical Thinking & Questioning

## Questions before testing

1. **Which source is approved as the source of truth?** The draft spec says each Rate Lock costs a flat $2 regardless of transfer amount, while Engineering and the staging observations conflict with that rule and with each other; tests need an approved expected result.

2. **What amount and currency are compared with R1,000, using which FX rate, timestamp, and rounding rule?** Without a defined conversion, the same transfer near the threshold could be classified differently.

3. **What happens at exactly R1,000?** Engineering says “under” and “above,” leaving the equality case undefined; I would test just below, at, and just above once the rule is confirmed.

4. **How does the threshold affect charges and refunds across the lock lifecycle?** The draft already says the $2 is added to the platform fee, charged at lock time, and non-refundable on expiry; cancellation or failure before expiry remains unclear.

5. **Does the threshold apply to Kenya, Nigeria, and Zimbabwe, and to all supported transfer currencies?** The draft names those corridors, but Engineering does not state the threshold rule's scope; that affects which transfers qualify.

## Riskiest untested assumption

The riskiest assumption is that the engineering message is an approved requirement and that the threshold can be applied consistently without a defined conversion rule. If either assumption is wrong, the system could charge customers incorrectly, with financial and compliance consequences.

## What the staging observation supports

If the approximate conversions are representative, staging charged the approximately R900 transfer and waived the fee on the approximately R27,000 transfer. That is opposite to the engineering message's stated threshold behavior. It is evidence of a discrepancy, not proof of the intended policy or its cause. Possible causes include an inverted comparison, a currency/amount mismatch, stale configuration, or differences in the test setup.

I would reproduce both cases in a controlled run, capture request/response IDs and the exact amount, currency, FX rate, and fee breakdown used by the service, and verify the deployed build/configuration. After confirming the approved rule, I would test values just below, at, and just above the threshold in the relevant corridors, then compare the API response with persisted transfer/fee data.
