---
context: "roster of household members"
issue: "head and spouse(s) have the same sex/gender"
section: "household roster"
question_type: "single-select"
---


```csharp
/*

Objective: check that the head / reference person and his/her spouse(s) are not of the same sex/gender.

Two cases:

1. If the current member is head / reference person, then no spouse(s) should have the same sex/gender as him/her

2. If the current member a spouse of the head / reference person, the head should not have the same sex/gender as him/her

*/


// if the member is head / reference person ...

relationship == 1 ?

// ... then there is (are) no spouse(s) (relationship == 2) with the same sex/gender as him/her

members.Count(spouse=>spouse.relationship ==2 && x.sex ==sex) == 0 :

// if the member is a spouse of the head / reference person ...

relationship == 2 ?

// ... then there is no head / reference person with the same sex/gender as him/her

members.Count(head=>head.relationship==1 && x.sex==sex) == 0 :

true
```
