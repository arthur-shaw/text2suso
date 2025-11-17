---
context: "roster of household members"
issue: "head/reference and spouse(s)should have the same marital status"
section: "household roster"
question_type: "single-select"
---

```csharp
// if current member is head/reference person ...
relationship == 1 ?

// ... then all spouse(s) must have the same marital status
members
  .Where(x => x.relationship == 2)
  .All(x => x.marital_status == marital_status)

:

// if current member is spouse ...
relationship == 2 ?

// ... then head/reference person must have the same marital status
members
  .Where(x => x.relationship == 1)
  .All(x => x.marital_status == marital_status)

:

true
```
