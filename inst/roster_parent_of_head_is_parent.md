---
context: "roster of household members"
issue: "person selected as father/mother of the head / reference person must have relationship father/mother"
section: "household roster"
question_type: "single-select"
---

## Overview

If a member is father/mother of the head/reference person, their identity should be provided in two spots, and that information should be consistent.

- Spot 1: relationship of each member to the head / reference person (single-select question)
- Spot 2: who is the mother/father of the the member (linked single-select question)

## Examples

### Father

```csharp

// if member is head ...
relationship == 1 ?

// ... then person selected as father in the household has relationship as father
(
// relationship is parent
// implementation: `person_selected` is a single-select linked question; the first part of that variable is their ID/row number in the roster
members[person_selected.FirstOrDefault()].relationship == 4

&&

// sex male
members[person_selected.FirstOrDefault()].sex == 1
)

:

true
```

### Mother

```csharp

// if member is head ...
relationship == 1 ?

// ... then person selected as mother in the household has relationship as mother
(
// relationship is parent (4)
members[person_selected.FirstOrDefault()].relationship == 4

&&

// sex female (2)
members[person_selected.FirstOrDefault()].sex == 2
)

:

true
```
