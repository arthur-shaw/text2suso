---
context: ""
issue: "cannot select 'none of the above' and also non-none answers"
section: ""
question_type: "multi-select"
---

## Overview

Some multi-select questions allow one select all appropriate answers, including "none of the above". Logically, one cannot select "none of the above" and another answer. Either one selects one or more non-"none" answers or "none of the above".

## Examples


```csharp
// if selected more than one answer ...
// implementation: `self` refers to the current question
self.Yes.Length >= 2 ?

// ... then "none of the above" (7) cannot be selected
// since answer should be either "none of the above" or not "none of the above"
!self.Yes.Contains(7):

true
```
