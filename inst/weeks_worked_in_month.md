---
context: "weeks worked in the past month"
issue: "weeks worked in the past month must be between 0 and 4"
section: "labor"
question_type: "numeric"
---

```csharp
// there are 4 weeks in a month; may have worked between 0 and 4
// implementation: `InRange()` is Survey Solutions method that checks if a variable's value lies in a range, including the bounds
weeks_worked_per_day.InRange(0, 4)
```
