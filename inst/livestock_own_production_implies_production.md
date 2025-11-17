---
context: "livestock filter"
issue: "if any meat consumed from own production, then engaged in livestock"
section: "livestock"
question_type:
  - "single-select"
  - "numeric"
---

```csharp

// if any animal products are consumed in the last 7 days from own production (e.g., meat of domesticated animals, eggs, milk) ...
food_consumption_7d
  .Where(
    // implementation: `@rowcode` is a system variable for the row in the roster; for multi-select yes/no or fixed rosters, this variable identifies the content of rows (e.g., food items, assets, etc.)
    animal_product => animal_product.@rowcode.InList(
      2, // beef
      4, // chicken
      27, // milk
      30 // eggs
    )
  .Any(
    consumption => consumption.from_own_production > 0
  )

?

// ... then the household raises livestock
// implementation: `self` refers to the variable where the validation occurs: whether the household raises livestock
self == 1 :

true
```
