---
context: "roster of household members"
issue: "age difference between head/reference and other membes"
section: "household roster"
question_type:
  - "numeric"
  - "single-select"
---

## Overview

The age difference between the head/reference person and other members of the household should obey certain logical rules:

- For the head/resource person's parents, the difference should be at least 13 years
- For their children, at least 13 years
- For for grandparents, at least 26 years
- For grandchildren, at least 26 years

When checking the age difference, whether answered or computed by CAPI, that provides the age in completed years. Do not try to compute age as the sum of years and months old.

## Examples

### Between head and children

```csharp

// if head, no children where age difference is less than 13
relationship==1 ? !members.Any(x=>x.relationship==3 && (age_in_years-x.age_in_years)<=13) :
// if child, no head where age difference is less than 13 years different
relationship==3 ? !members.Any(x=>x.relationship==1 && (x.age_in_years-age_in_years)<=13) :

true
```

### Between head/reference person and parents

```csharp

/*

Harder case: different thresholds for mother and father:

- for father: 16+ years
- for mother: 13+ years

*/

/* father */
// if head / reference person (relationship = 1)
relationship==1 ? !members.Any(x=>x.relationship==4 && x.sex==1 && (x.age_in_years-age_in_years)<16) :
// if father (relationship =  4, sex = 1)
relationship==4 && sex==1 ? !members.Any(x=>x.relationship==1 && (age_in_years-x.age_in_years)<16) :

/* mother */
// if head / reference person (relationship = 1)
relationship==1 ? !members.Any(x=>x.relationship==4 && x.sex==2 && (x.age_in_years-age_in_years)<13) :
// if mother (relationship =  4, sex = 2)
relationship==4 && sex==2 ? !members.Any(x=>x.relationship==1 && (age_in_years-x.age)<13) :

true
```

```csharp
/*
Simpler case: same threshold for both; no need to differentiate between father and mother
*/

// if head / reference person (relationship = 1)
relationship==1 ? !members.Any(x=>x.relationship==4 && (x.age_in_years-age_in_years)<=13) :
// if father (relationship =  4, sex = 1)
relationship==4 ? !members.Any(x=>x.relationship==1 && (age_in_years-x.age_in_years)<=13) :

true
```
