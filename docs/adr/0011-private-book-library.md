# ADR-0011: No Book Material in the Repository, and a Private Library Instead

Status: Accepted

Date: 2026-12-19 (requested and accepted)

## Relationships

- Supersedes: none (the `sources/` intake it replaces had no ADR)
- Related: ADR-0003 (deprecation), `KNOWLEDGE_SOURCES.md`, `SECURITY.md`

## Context

The framework is public and Apache-licensed. It carried a digest of a
commercial book, a summary of an article with direct quotations, and standards
that named two books as tie-breakers and repeated some of their best-known
lines. The book files themselves were never committed.

The maintainer, on 2026-12-19, asked to remove copyrighted material and
references from the committed code, and to let others use books "that they
legally own" through a skill, "for them and only them", with the skill
generalizing "rather than direct quotes".

## Decision

1. The repository carries no book or article material and cites no book as an
   authority. The design rules in `ARCHITECTURE.md` are restated in the
   framework's own words. Common names (SOLID, Adapter) stay.
2. Each person has a **private library** outside every repository.
   `scripts/book_library.sh` refuses a location Git would track.
3. The `private-book-library` skill writes **general notes by topic**, not
   summaries by book.
4. **An overlap check** reports any run of eight shared words, in the notes
   and in a project.
5. The MCP server offers the private notes to the agents of the person who
   runs it, and no longer offers source summaries.
6. `scripts/check_source_summaries.sh` still works and is deprecated. It goes
   no sooner than the next MINOR release after the one that announces this.

## Consequences

- What was published remains in the Git history, in earlier release tags, and
  in any fork. Rewriting history would change every commit that adopters pin,
  so it is a separate decision for the maintainer.
- A rule that changes has to be argued without leaning on a famous name.
- Reading a book with a hosted model sends its text to that provider. The
  skill asks first.
- The check finds copied wording, not a close paraphrase.

## Alternatives Considered

- **Keep summaries but remove the quotes.** Rejected: a digest that follows
  one book is still that book's material.
- **A git-ignored folder in the repository.** Rejected: one forced add
  publishes it, and each project would need its own copy.
- **Search the book's text when a question comes up.** Rejected: that makes
  the book a direct source, which the request ruled out.
