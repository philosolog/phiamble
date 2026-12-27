# φamble

My personal preamble, currently written for Typst. This is used as a submodule in a few of my public/private repos wherever I run a Typst binary.

- [Cheat sheet](https://github.com/philosolog/phiamble/releases/latest/download/cheatsheet.pdf): one page, starting with where this differs from standard Typst. Its source is `docs/cheatsheet.typ`.
- [Changelog](CHANGELOG.md): what changed in every version, and what can break.
- `vscode-snippets.json`: snippets for VS Code.

## Start a document

```typ
#import "/preamble/lib.typ": *
#show: setup_page.with(title: "Homework 1", course: "MATH 1", author: "Me", theme: "academic")
```

## Update

```sh
git submodule update --remote preamble
```

If an old document then says `unknown variable`, add `#import "/preamble/compat.typ": *` under its main import.

## Release a version

Raise `version` in `typst.toml`, add a section to `CHANGELOG.md`, and merge to `main`. The tests run, then the tag and the release are created.

Documentation for $`\neg`$me will be up when necessary.
