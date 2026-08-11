# Cookbook

A personal recipe collection in [Cooklang](https://cooklang.org). Each recipe is a
plain-text `.cook` file with machine-readable markup for ingredients, cookware, timers,
and metadata.

Recipes were imported from an Umami export (the original JSON lives in `umami/` for
provenance) and converted to Cooklang with normalized metadata and full ingredient markup.

Browse the generated recipe site at <https://ianseddon.github.io/cookbook/>. GitHub Actions
validates the collection and publishes a fresh static site after every push to `main`.

## Structure

Recipes are organized by **dish type** — each recipe has one obvious home. Cross-cutting
attributes (meal-prep, instant-pot, source cookbook, key ingredients) are captured as
**tags**, not folders, so nothing needs to be duplicated.

```
.
├── breakfast/          oats, pancakes, scrambles, frittatas, burritos
├── mains/              tofu dishes, curries, pizza, tarts, bowls, wraps
├── soups-and-stews/    soups and stews
├── salads/             salads and slaws
├── sides/              fritters, kimchi, rice, potatoes, croquettes
├── pasta/              pasta dishes, sauces, lasagne, mac & cheese
├── desserts/           bars, brownies, teacakes, banana bread
├── components/             sauces, dressings, condiments, broths, staples
├── plans/              .menu meal-plan files (weekly plans referencing recipes)
├── config/
│   └── aisle.conf      shopping-list aisle grouping (with synonyms)
├── site/               Midnight Ledger assets and post-build script
└── umami/              raw JSON export (source of truth / provenance)
```

## Website

The [GitHub Pages workflow](.github/workflows/pages.yml) validates the recipes, builds
the static site with CookCLI 0.33.0, applies the Midnight Ledger theme, and deploys it
after each push to `main`. To reproduce the build locally:

```sh
cook build web _site \
  --base-url /cookbook/ \
  --lang en-US \
  --sitemap https://ianseddon.github.io/cookbook/ \
  --repo-url https://github.com/ianseddon/cookbook
bash site/build.sh _site /cookbook
```

[`site/build.sh`](site/build.sh) accepts the generated output directory and an optional
base URL (default: `/cookbook`). It copies [`site/theme.css`](site/theme.css) and
[`site/theme.js`](site/theme.js) into the generated assets and injects the theme script
using that base URL. Midnight Ledger is always active; it hides CookCLI's light/dark
controls and removes only its known decorative emoji. On CookCLI server pages, it also
themes actions in recipe listings, shopping lists, pantry, preferences, new-recipe,
editor, and recipe views. Primary, secondary, outlined, and destructive actions retain
distinct hover, pressed, keyboard-focus, and disabled states; static recipe and menu
links keep their existing styling, and desktop and mobile layouts remain unchanged.
Print styles switch back to a light, ink-saving layout.

## Metadata convention

Every recipe uses YAML front matter with [canonical Cooklang keys](https://cooklang.org/docs/conventions/#canonical-metadata):

```yaml
---
title: Black Pepper Tofu
servings: 4
course: main
source:
  name: Plenty
  author: Yotam Ottolenghi
  url: https://www.umami.recipes/recipe/GgaFVXhR0D14RUiE1DnD
image: https://www.umami.recipes/api/image/...
tags: [main, tofu, spicy]
---
```

- **`title`** — recipe name.
- **`servings`** — integer, used for scaling. (`cooklang` requires a plain number;
  where a recipe yields a count/volume like "24 bars" or "6 cups", that detail is kept
  as a `> Makes ...` note in the body.)
- **`course`** — `breakfast` / `main` / `side` / `salad` / `soup` / `dessert`. Omitted
  for condiments and staples.
- **`source`** — where the recipe came from. The **nested form** captures the cookbook
  (`source.name`), its author (`source.author`), and the original URL (`source.url`).
  Author is filled for recognizable cookbooks (e.g. Ottolenghi titles → Yotam Ottolenghi,
  The Korean Vegan → Joanne Lee Molinaro, Big Vegan Flavor / Rainbow Plant Life →
  Nisha Vora) and omitted when unknown.
- **`image`** — recipe photo URL, when available.
- **`tags`** — lowercase, hyphenated. The first tag is always the dish type. Common
  facet tags: `meal-prep`, `instant-pot`, `vegan`, plus key ingredients/styles
  (`tofu`, `mushroom`, `spicy`, …).

### Canonical front matter keys

Reference: <https://cooklang.org/docs/conventions/#canonical-metadata>. Keys supported
across the Cooklang ecosystem (synonyms are comma-separated):

| Key | Purpose | Example |
| --- | --- | --- |
| `source`, `source.name` | Where the recipe came from (URL or text, e.g. a book title) | `The Palomar Cookbook <urn:isbn:9781784720995>` |
| `author`, `source.author` | Recipe author | `John Doe` |
| `source.url` | Recipe URL (nested form) | `https://example.org/recipe` |
| `servings`, `serves`, `yield` | How much the recipe makes; the leading number drives scaling, trailing text is shown as units | `2`, `15 cups worth` |
| `course`, `category` | Meal category or course | `dinner` |
| `locale` | ISO 639 language + optional ISO 3166 country dialect | `es_VE`, `en_GB`, `fr` |
| `time required`, `time`, `duration` | Total prep + cook time (`HhMm` safest) | `45 minutes`, `1h30m` |
| `prep time`, `time.prep` | Preparation time only | `2 hour 30 min` |
| `cook time`, `time.cook` | Actual cooking time only | `10 minutes` |
| `difficulty` | Difficulty level | `easy` |
| `cuisine` | Cuisine of the recipe | `French` |
| `diet` | Dietary suitability; single value or array | `gluten-free` |
| `tags` | Descriptive tags (list) | `[2022, baking, summer]` |
| `image`, `images`, `picture`, `pictures` | Recipe image URL or array of URLs | `https://example.org/image.jpg` |
| `title` | Recipe title | `Uzbek Manti` |
| `introduction`, `description` | Free-text notes about the recipe | |

This repo is stricter than the ecosystem in one place: `servings` must be a plain
integer so `cook doctor validate --strict` stays clean (see the convention above).

### Cooklang syntax used

- Ingredients: `@salt`, `@ground black pepper{}`, `@bacon{1%kg}`, with prep notes in
  parentheses: `@onion{1}(finely chopped)`.
- Cookware: `#pot`, `#frying pan{}`.
- Timers: `~{25%minutes}`.
- Sections: `= Section Name =` for separately-prepared components (e.g. crust + filling).
- Notes: lines beginning with `>` for tips, yields, and anecdotes.

## Common tasks

These use [CookCLI](https://cooklang.org/docs/getting-started-commands/) (`cook`).

```sh
# View a recipe (ingredients, cookware, steps)
cook recipe "mains/Black Pepper Tofu.cook"

# Scale a recipe to 8 servings while viewing
cook recipe "mains/Black Pepper Tofu.cook" --scale 8

# Shopping list for one or more recipes, grouped by store aisle
cook shopping-list "mains/Black Pepper Tofu.cook" "soups-and-stews/Harira Soup.cook"

# Shopping list for a whole folder, with scaling (e.g. triple)
cook shopping-list mains/*.cook "desserts/Lemon Bars With Olive Oil and Sea Salt.cook:3"
```

The shopping-list aisle grouping is driven by `config/aisle.conf`. Edit that file to
match your store's layout; use `|` to add synonyms so ingredient-name variants collapse
onto one line.

## Meal plans (`.menu` files)

`plans/` holds [Cooklang menu files](https://cooklang.org/docs/conventions/#menu-files):
sections per day (optionally dated `= Friday (2026-07-17) =`) whose steps are recipe
references with serving counts, e.g. `@./mains/Sprouts & Tofu{4%servings}`. Files for a
scheduled week are named `<week-start-date> <Plan Name>.menu` with dated day sections;
backfilled plans are named `<Plan Name>.menu` with `= Day N =` sections. Generate a
shopping list for a whole week
with `cook shopping-list "plans/<file>.menu"`. Weekly Rainbow Plant Life meal plans are
imported by the scheduled `rpl-weekly-meal-plan` Hermes job.

## Adding a recipe

1. Create `<folder>/<Recipe Name>.cook` in the appropriate dish-type folder.
2. Add front matter following the convention above (at minimum `title`; add `servings`,
   `course`, `source`, `tags` where known).
3. Write steps as paragraphs separated by blank lines, marking ingredients with `@`,
   cookware with `#`, and timers with `~`.
4. Validate it parses: `cook recipe "<folder>/<Recipe Name>.cook"`.
