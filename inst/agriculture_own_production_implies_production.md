---
context: "agriculture filter"
issue: "if any crops consumed from own production, then engaged in agriculture"
section: "agriculture"
question_type:
  - "single-select"
  - "numeric"
---

```csharp

// if any locally produced crops are consumed in the last 7 days from oen production (e.g., grains, vegetables, fruits, etc.)
food_consumption_7d
  .Where(
    // implementation: `@rowcode` is a system variable for the row in the roster; for multi-select yes/no or fixed rosters, this variable identifies the content of rows (e.g., food items, assets, etc.)
    crop_product => crop_product.@rowcode.InList(
      1, // rice
      2, // maize
      3, // millet
      14, // tomatoes
      22, // peppers
      23 // okra
    )
  .Any(
    consumption => consumption.from_own_production > 0
  )

?

// ... then the household practices agriculture
// implementation: `self` refers to the variable where the validation occurs: whether the household raises livestock
self == 1 :

true
```
