# Lua Environment Extension For Quarto

`lua-env` is an extension for [Quarto](https://quarto.org) to provide access to Lua objects as metadata, and optionally to export them as JSON.

## Installation

```bash
quarto add mcanouil/quarto-lua-env@2.1.0
```

This will install the extension under the `_extensions` subdirectory.

If you're using version control, you will want to check in this directory.

## Turning it off

Set `enabled: false` under `extensions.lua-env` to switch the extension off.
Do this in the front matter of one page, or in `_quarto.yml` for a whole project.

```yaml
extensions:
  lua-env:
    enabled: false
```

A page with the switch off collects no Lua metadata and writes no JSON file.
Each `{{< lua-env >}}` shortcode on that page prints nothing.
The default is `true`.

## Documentation

The full documentation lives at <https://m.canouil.dev/quarto-lua-env/>: every path the extension publishes, the JSON export and its filters, and values printed live from the render.

[`example.qmd`](example.qmd) is a short, standalone starting point you can copy.

## Licence

[MIT](https://github.com/mcanouil/quarto-lua-env?tab=MIT-1-ov-file#readme).
