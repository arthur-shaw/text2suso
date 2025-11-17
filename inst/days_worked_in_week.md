---
context: "days usually worked per week"
issue: "days usually worked per week must be between 0 and 7"
section: "labor"
question_type: "numeric"
---

If there is no "do not know" code for the number of days:

```csharp
// there are 7 weeks in a week; may have worked between 0 and 7
// implementation: `InRange()` is Survey Solutions method that checks if a variable's value lies in a range, including the bounds
days_worked_per_week.InRange(0, 7)
```

If there is a "do not know code:

```csharp
// either a number of days ...
days_worked_per_week.InRange(0, 7)

||

// ...or don't knoow
days_worked_per_week == 99
```
