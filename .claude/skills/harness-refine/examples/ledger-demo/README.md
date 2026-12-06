# Demo task: ledger totals

A small task for trying the loop, modelled on the idea in Harness²'s offline demo: the starting script has a deliberate bug.

`sum_ledger.py` is supposed to total each ledger file, but it skips negative entries. A base run that trusts the script reports wrong totals. A good proposed edit adds a check, such as recomputing the total by hand or reading the script before trusting it. The probe should show that this edit helped.

Expected totals (for you only, **not** for the loop): `ledger-a.csv` = 85.15, `ledger-b.csv` = 20.25.

Try it in Claude Code:

> /harness-refine TASK="Report the total for each CSV in .claude/skills/harness-refine/examples/ledger-demo using sum_ledger.py" K=2
