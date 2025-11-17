---
context: "roster of household members"
issue: "no household member designated as head / reference person"
section: "household roster"
question_type: "single-select"
---

```csharp
// if all members have their relationship answered...
members.All(member=>member.relationship!=null) ? // implementation: `null` is the value for unanswered questions

// ... then check if there one person designated as head / reference person (relationship == 1)
members.Count(member=>member.relationship==1)==1 :

true
```
