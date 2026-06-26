# Cookbook

Cooklang recipe collection. Recipes are `.cook` files; source imports live in `umami/` as JSON.

## Cooklang syntax essentials

Authoritative spec: https://cooklang.org/docs/spec/

- **Ingredients**: `@salt`, multi-word `@ground black pepper{}`, with qty/unit `@bacon{1%kg}`.
- **Cookware**: `#pot`, multi-word `#potato masher{}`.
- **Timers**: `~{25%minutes}`, named `~eggs{3%minutes}`.
- **Metadata**: YAML front matter between `---` fences. Never use the deprecated `>>` syntax.
- **Comments**: `-- line comment` or block `[- comment -]`.
- **Steps**: one paragraph per step, separated by a blank line. Force a line break within a step with a trailing `\`.

### Recipe references

Reference another recipe with the `@` ingredient syntax. The path is **relative to the recipes root and omits the `.cook` extension**:

```
Pour over with @./sauces/Hollandaise{150%g}.
```

### Short-hand preparations

Add prep notes in `()` directly after an ingredient; these surface in the ingredient list:

```
Mix @onion{1}(peeled and finely chopped) and @garlic{2%cloves}(peeled and minced).
```

### Sections

Split recipes with separately-prepared components using section headers. The name and trailing `=` are optional; the count of `=` does not matter:

```
= Dough

Mix @flour{200%g} and @water{100%ml} until smooth.

== Filling ==

Combine @cheese{100%g} and @spinach{50%g}.
```

### Notes

Background, tips, or anecdotes (not cooking steps) start a line with `>`:

```
> Don't burn the roux!
```
