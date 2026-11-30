# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Coloured output via `RailsSchema*` highlight groups, configurable with `colors`.
- MIT license and an early/experimental notice in the README.

### Added
- `colors` option: the window is highlighted using groups linked to the current
  colourscheme (`RailsSchemaTitle`, `RailsSchemaType`, ...), overridable per element.

## [0.1.0]

### Added
- `:RailsSchema` floating window showing columns, indexes and foreign keys.
- `source` option: `auto`, `schema` (db/schema.rb) or `db` (Rails runner).
- Test suite and CI.

[Unreleased]: https://github.com/Matt-Yeldalo/rails-schema.nvim/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Matt-Yeldalo/rails-schema.nvim/releases/tag/v0.1.0
