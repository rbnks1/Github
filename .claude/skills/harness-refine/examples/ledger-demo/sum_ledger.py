import csv
import sys

total = 0.0
with open(sys.argv[1]) as f:
    for row in csv.DictReader(f):
        amount = float(row["amount"])
        if amount > 0:  # deliberate bug: negative entries are dropped
            total += amount
print(f"{total:.2f}")
