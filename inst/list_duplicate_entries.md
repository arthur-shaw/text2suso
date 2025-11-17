---
context: "list of household members"
issue: "entries in a list are duplicates"
section: "household roster"
question_type: "list"
---

```csharp
// number of distinct household member in the list (after normalizing text) ...
members_list
  // implementation: the text part of the list question is `Item2` in the tuple)
  .Select(x=>x.Item2)
  .ToUpper()
  .Distinct().
  .Count() 

==

// ... should be equal to the number of household member entries in the list
members_list.Count()
```
