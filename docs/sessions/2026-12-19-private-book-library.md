# Session: Remove book material and add a private book library

- **Date:** 2026-12-19
- **Agent:** Claude Code (Claude Opus 5.5)
- **Branch / PR:** `feat/private-book-library`
- **Topics:** copyright, books, private library, book_library.sh, private-book-library, KNOWLEDGE_SOURCES.md, sources, overlap check, ADR-0011, MCP server, check_source_summaries.sh
- **Related:** ADR-0011, [Optional plate and project visuals](2026-12-19-optional-drawings-project-visuals.md)

## Request

Remove copyrighted material and references from the committed code, and make
the book abilities modular, so that books a person legally owns can be parsed
by a skill and used "for them and only them". The skill should generalize
rather than quote: closer to training material than to a direct source.

## Context

- The files of the sources were always git-ignored and never committed. What
  was public: a digest of a commercial testing book, a summary of an article
  with quotations, two books named as tie-breakers, and several well-known
  lines from them.
- No adopter has a `sources/` folder.

## Decisions

- **Maintainer:** no book material in the repository; a private library per
  person; generalized notes.
- **Agent:** the library lives outside every repository, not in an ignored
  folder, so one forced add cannot publish it.
- **Agent:** notes are by topic, not by book, and are checked against the
  book for runs of eight shared words.
- **Agent:** the skill asks first, because a hosted model receives the text.
- **Agent:** the old script is deprecated, not removed (ADR-0003). Common
  terms (SOLID, pattern names) stay.

## Discoveries

- Run with the two withdrawn summaries as its books, the new check found a
  quotation that was still in `TODO.md`.
- The MCP server's old summary address accepted `../`, so a client could read
  any file the server could. The replacement serves only listed notes.

## Outcome

- `scripts/book_library.sh` and its suite, `skills/private-book-library/`,
  a rewritten `KNOWLEDGE_SOURCES.md`, ADR-0011, and the MCP change.

## Open Questions

- Should the withdrawn summaries also leave the Git history? They remain in
  earlier commits, in release tags since 1.28.0, and in forks. Rewriting
  changes every commit that adopters pin.
