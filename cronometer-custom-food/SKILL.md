---
name: cronometer-custom-food
description: Create or update a custom food in Cronometer from a named meal or drink, including a sourced nutrition estimate when exact values are unavailable.
---

# Cronometer custom food

Use this skill when the user asks to save or revise a food in their Cronometer custom foods. Creating a reusable food does not imply logging it to the diary; do that when the user asks.

1. Identify the food, brand or shop, serving size, and customizations. Ask for a missing detail only when it would materially change the entry and cannot be inferred. If Cronometer requires sign-in, leave the page ready for the user and continue after they sign in.
2. Check current nutrition information for the exact item and serving, preferring the brand's local-market information. If the exact combination is unavailable, make a defensible estimate from the closest official base drink or food and separate toppings or ingredients. Treat sugar percentage, ice level, milk choice, and serving size as product options, not automatic linear multipliers for every nutrient. Never present an estimate as a published nutrition fact.
3. Search the existing custom foods for a matching entry before creating another. Save a clear name containing the brand, item, size, and options; use one complete ordered item as the serving. Enter supported nutrients and leave unknown nutrients unfilled rather than inventing precision. Put the estimate and its source or uncertainty in the food notes when practical.
4. In Cronometer's web editor, confirm that edited values actually commit before saving. Nutrient cells may require **Enter**; moving focus after merely filling a cell can discard the value. Text fields may also need a real key event and focus change. Save once, then verify the persisted food name, serving, nutrition, and notes. Correct only fields that failed to persist.
5. Report what was saved, the per-serving calories and main macros, and which figures are estimates. Link the sources used for any externally researched nutrition data. Mention diary logging only if it matters to the user's request.

Use an available Cronometer connector or API if it supports the operation. Otherwise use the browser control available in the environment and follow its interaction instructions. Preserve the user's authorization boundaries for sign-in and account changes.
