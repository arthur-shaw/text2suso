---
context: "phone number for household member or community contact"
issue: "invalid phone number"
section: "contact"
question_type: "text"
---


```csharp
/*
Determine whether the phone number starts with a known carrier prefix

Typically, mobile phone carries have a set of assigned numbers / prefixes.

If a number starts with a known prefix, it is valid.

Additionally, depending on the survey, there may be additional codes for not applicable / no number and for international numbers (e.g., phone numbers for a neighboring country)

*/

// mobile carrier 1

(
// implementation: `self` is the current variable (phone number)
self.StartsWith("07") || self.StartsWith("08") || 
self.StartsWith("09") || self.StartsWith("47") || 
self.StartsWith("89") || self.StartsWith("04")
)

||

// mobile carrier 2

(
self.StartsWith("05") || self.StartsWith("06") ||
self.StartsWith("44") || self.StartsWith("45") ||
self.StartsWith("85") || self.StartsWith("86")
)

||

// landline numbers

(
self.StartsWith("22") || self.StartsWith("35") ||
self.StartsWith("34") || self.StartsWith("30")
)

||

// no-number code
(self.StartsWith("88"))

||

// international number code
(self.StartsWith("99"))
```
