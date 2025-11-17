---
context: "roster of household members"
issue: "more than one household member designated as head / reference person"
section: "household roster"
question_type: "single-select"
---

```csharp
/*

- Objective: check household contains only one household head / reference person
- How: throw an error for every person marked as head / reference person if there is more than one; do not throw an error otherwise

*/

// if the current member is a head / reference person of household (relationship == 1) then ...

self == 1 ? // implementation: `self` denotes the current variable

/* ... check whether they are the only one to have been declared as head / reference person of
household */

members.Count(member=>member.relationship==1)==1 :

true
```
