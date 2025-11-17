---
context: "hours usually worked per day"
issue: "days usually worked in the past week must be between 0 and 7"
section: "labor"
question_type: "numeric"
---

```csharp
// there are 7 weeks in a week; may have worked between 0 and 7
// implementation: `InRange()` is Survey Solutions method that checks if a variable's value lies in a range, including the bounds
days_worked_per_week.InRange(0, 7)
```
