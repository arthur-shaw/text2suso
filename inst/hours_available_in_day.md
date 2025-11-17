---
context: "hours available / used per day"
issue: "hours available /used per day between 0 and 24"
section:
  - "housing"
  - "electricity"
question_type: "numeric"
---

## Overview

Surveys often measure access though hours of use or hours of availability per day. For example:

- Grid electricity availability
  - Public grid
  - Mini grid
- Water availability
- Generator use

## Examples

### **Without** "do not know code"

```csharp
// there are 24 hours in a day
// hours of availability between 0 and 24
// implementation: `InRange()` is Survey Solutions method that checks if a variable's value lies in a range, including the bounds
hours_available_in_day.InRange(0, 24)
```

### **With** "do not know code"

```csharp
// either a valid number of hours in a day...
hours_available_in_day.InRange(0, 24)

||

// ... or do not know
// implementation: the "do not know" code may vary per survey
hours_available_in_day == 99
```
