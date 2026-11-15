---
name: debug
description: Use for a bug, a failing test or unexpected behaviour: reproduce, isolate, one hypothesis, fix with a failing test first, verify, report.
---

# Debug

Rule: never change code before the failing case is reproduced.

1. Reproduce with a command or a test. Record the exact output.
2. Isolate: narrow the input, bisect commits with `git bisect`, or stub one layer at a time, until the smallest failing case is found.
3. State one hypothesis in one sentence, with the evidence for it.
4. Write the failing test that captures the smallest case. Run it and see it fail.
5. Fix.
6. Run the test, then the tests of every file you touched. The full suite waits for the merge.
7. If the hypothesis was wrong: say so, return to step 2 with what was learned.
8. Report in four lines:
   - What was wrong.
   - Why.
   - Where (file:line).
   - How it was verified.
