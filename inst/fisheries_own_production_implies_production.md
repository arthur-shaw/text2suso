---
context: "fisheries filter"
issue: "if any fish consumed from own production, then engaged in fisheries"
section: "fisheries"
question_type:
  - "single-select"
  - "numeric"
---

```csharp

// if any fresh locally produced fish or seafood are consumed in the last 7 days from own production (e.g., trout, catfish, sardinelle, shrimp)
food_consumption_7d
  .Where(
    // implementation: `@rowcode` is a system variable for the row in the roster; for multi-select yes/no or fixed rosters, this variable identifies the content of rows (e.g., food items, assets, etc.)
    fisheries_product => fisheries_product.@rowcode.InList(
      32, // trout
      33, // catfish
      36, // sardinelle
      37 // shrimp
    )
  .Any(
    consumption => consumption.from_own_production > 0
  )

?

// ... then the household engaged in fishery activites
// implementation: `self` refers to the variable where the validation occurs: whether the household raises livestock
self == 1 :

true
```
