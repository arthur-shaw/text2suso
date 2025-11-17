---
context: "height and weight of child"
issue: "height and/or weight of child are unlikely, because of extreme z-score"
section: "child anthropometry"
question_type: "numeric"
---

## Overview

The weight and length/height of children is judged against the norms of a reference population through the World Health Organization (WHO) growth standards.

Survey Solutions provides functions for getting the z-score:

- `ZScore.Wfa()`. Weight for age.
- `ZScore.Lhfa()`. Length/height for age.

For each function, the expected arguments, in order of position are:

- Age in months
- Expression saying whether the child is a boy
- Measure of interest: weight or length/height

Each function returns a z-score.

## Examples

### Weight for age

```csharp
// input for function: age in months, is a boy, measurement
// returns z score according to WHO growth chart
// implementation: `self` refers to the current variable: weight
((long?)ZScore.Wfa(age_in_months, sex==1,self))
.InRange(-4,4)
```

### Length / height for age

```csharp
// input for function: age in months, is a boy, measurement
// returns z score according to WHO growth chart
// implementation: `self` refers to the current variable: length/height
((long?)ZScore.Lhfa(age_in_months, sext==1,self))
.InRange(-4,4)
```
