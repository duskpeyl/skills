# Cronometer custom food

Tell your agent what you ate. It looks up the nutrition, estimates anything that isn't published, and saves a reusable custom food in your **free** Cronometer account, with the sources in the food's notes.

![A one-line prompt in Claude Code on the left; the saved custom food in Cronometer on the right](../docs/img/cronometer-custom-food/hero.png)

## Why

Cronometer's quick "describe it and it's logged" features (Photo Log, Voice Log) need **Gold**, which costs $10.99/month or $59.99/year. Creating custom foods is free. This skill uses free custom foods to cover the same need: you describe a meal or drink and get a properly named, reusable food.

| | Cronometer Gold | Free Cronometer + this skill |
|---|---|---|
| Price | $10.99/mo or $59.99/yr | $0 extra if you already use Claude Code or Codex |
| Turn a description into a food | Photo / Voice Log | Plain-language prompt |
| Off-menu combos (sugar %, toppings, milk swaps) | Matched against Cronometer's database | Estimated from the official base item plus add-ons |
| Where the numbers came from | Cronometer's database | Sources and uncertainty saved in the food's notes |

## What it looks like

### 1. You ask

```text
Save a large Gong Cha Brown Sugar Fresh Milk & Brown Sugar Pearls, less ice, with milk foam on top, to my Cronometer custom foods.
```

### 2. It reports back, and marks which figures are estimates

![Agent's final report: calories, protein, carbs, fat, which values are estimated, and links to sources](../docs/img/cronometer-custom-food/report.png)

### 3. The sources stay with the food in Cronometer

![Cronometer custom food editor with the Notes field showing the estimate method and source links](../docs/img/cronometer-custom-food/notes.png)

### See it run

![Sped-up recording of the agent filling in nutrient fields in Cronometer and saving](../docs/img/cronometer-custom-food/demo.gif)

## What it does

1. Works out the item, brand, size, and options, and asks only when a missing detail would change the numbers.
2. Looks up current official nutrition. If the exact combination isn't published, it estimates from the closest official base item plus separate toppings, and never presents an estimate as a published fact.
3. Checks your existing custom foods so it doesn't create duplicates.
4. Saves the food with a clear name (brand, item, size, options), confirms every value actually persisted, and fixes only the fields that didn't.
5. Reports calories, macros, which figures are estimates, and links to its sources.

It **doesn't** log to your diary unless you ask.

## Requirements

- A free [Cronometer](https://cronometer.com) account
- Claude Code or Codex with browser control (or a Cronometer connector, if you have one)
- You sign in yourself; the agent waits for you and never handles your password

## Install

Copy this folder into your skills directory:

- **Claude Code:** `~/.claude/skills/cronometer-custom-food/`
- **Codex:** `~/.codex/skills/cronometer-custom-food/`

## Caveats

- Estimates are estimates. Restaurant and café items vary by location and by who makes them.
- Cronometer's web editor changes from time to time; if saving breaks, the editing tips in `SKILL.md` step 4 are the place to look.
- Not affiliated with Cronometer.
