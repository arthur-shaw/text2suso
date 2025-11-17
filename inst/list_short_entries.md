---
context: "list of household members"
issue: "entries in a list are too short"
section: "household roster"
question_type: "list"
---

```csharp
// all household member names in the list must be at least N characters
members_list.
  All(
    // implementation: the text part of the list question is `Item2` in the tuple)
    x=>x.Item2
    .Length>=2
  )
```
