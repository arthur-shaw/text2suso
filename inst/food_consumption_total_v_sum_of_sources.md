---
context: "details of the sources of food consumption"
issue: "sum of sources of consumption <= total quantity consumed"
section: "food consumption"
question_type: "numeric"
---

```csharp

/*
In the roster of foods consumed in the past 7 days, there is a first question that captures the total quantity of the food item consumed and follow-up questions that ask how much of this total comes from various sources.

Logically, the sum of the sources should be less than or equal to the total.
*/

total_quantity_consumed >=
  (purchases_qty ?? 0) +
  (own_consumption_qty ?? 0) +
  (gifts_qty ?? 0)
```
