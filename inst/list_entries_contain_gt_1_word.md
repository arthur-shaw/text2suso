---
context: "list of household members"
issue: "entries in a list should contain >= 2 components"
section: "household roster"
question_type: "list"
---

```csharp
// each name in the list consists of two names (e.g., first and last name)
// implementation: the text part of the list question is `Item2` in the tuple)
members_list.All(x=>x.Item2.Trim().Split(' ').Length>1)
```
