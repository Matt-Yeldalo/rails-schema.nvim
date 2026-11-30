# rails-schema.nvim

A small Neovim plugin for inspecting the current database schema of a Rails
model.

> [!WARNING]
> This plugin is early and experimental. Expect bugs, missing features and
> breaking changes (including config options) before 1.0.

![The :RailsSchema floating window](assets/schema-screenshot.png)

## Requirements

- Neovim 0.9+
- A Rails application
- `db/schema.rb`, or `bin/rails` and a working database connection

## Installation (lazy.nvim)

```lua
{
  "matt-yeldalo/rails-schema.nvim",
  ft = "ruby",
  config = function()
    require("rails-schema").setup({
      border = "rounded",
      width = 0.6,
      height = 0.6,
      environment = "development",
    })

    vim.keymap.set("n", "<leader>rs", "<cmd>RailsSchema<cr>", {
      desc = "Toggle Rails schema",
    })
  end,
}
```

## Usage

From a Ruby model under `app/models`, run `:RailsSchema` or use your configured
mapping. Press `q` or `<Esc>` to close the floating window.

## Configuration

| Option              | Default        | Description                                          |
| ------------------- | -------------- | ---------------------------------------------------- |
| `border`            | `rounded`      | Floating window border                               |
| `width`             | `0.55`         | Window width as a fraction of the editor             |
| `height`            | `0.65`         | Window height as a fraction of the editor            |
| `title`             | `Rails Schema` | Floating window title                                |
| `title_pos`         | `center`       | Title position                                       |
| `show_indexes`      | `true`         | Display indexes                                      |
| `show_foreign_keys` | `true`         | Display foreign keys                                 |
| `colors`            | theme groups   | Per-element highlight: a group name to link to, or a table like `{ fg = "#ff0000", bold = true }`. Keys: `title`, `subtitle`, `heading`, `separator`, `header`, `name`, `type`, `constraint` |
| `source`            | `auto`         | `auto` (schema.rb, then database), `schema`, or `db` |
| `rails_command`     | `bin/rails`    | Rails executable, relative to project root           |
| `environment`       | `development`  | Rails environment used for database lookups          |

## Schema sources

- `schema`: parses `db/schema.rb`. The table name is guessed from the model path
  (or a literal `self.table_name = "..."` in the model) and checked against the
  schema. Rails is never booted.
- `db`: runs `bin/rails runner` once and reads columns, indexes and foreign keys
  from the live connection. Handles custom table names and `structure.sql`.
- `auto` (default): tries `schema`, and falls back to `db` if no table matches.

The floating window title shows which source was used.

## Current limitations

- The schema source trusts `db/schema.rb`; dynamic table names (prefixes, STI)
  are not detected unless you use `source = "db"`.
- The parser targets common Rails schema dump syntax; unusual formatting may
  need additional handling.
- The `db` source starts a Rails runner process each time (no caching yet).

## License

[MIT](LICENSE)
