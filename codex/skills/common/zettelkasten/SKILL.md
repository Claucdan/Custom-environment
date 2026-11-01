---
name: zettelkasten
description: Maintain the project's Zettelkasten knowledge base in work-vault after implementation, investigation, debugging, or architectural work.
---

# Zettelkasten maintenance

The project knowledge base is located in:

    ./work-vault/

It is an Obsidian vault organized as:

    work-vault/
    ├── 00_Inbox/
    ├── 10_Projects/
    ├── 20_Areas/
    ├── 20_Permanent/
    ├── 30_Knowledge/
    ├── 40_Resources/
    ├── 50_Journal/
    ├── 90_Archive/
    │   ├── Daily/
    │   ├── Months/
    │   └── Weekly/
    └── 99_Meta/
        ├── Photos/
        └── Templates/
            ├── daily.md
            ├── inbox.md
            ├── knowledge.md
            ├── moc.md
            ├── permanent.md
            ├── project.md
            ├── reference.md
            └── resources.md

## Goal

After completing substantial work, inspect what was learned and update the
knowledge base only when the work produced reusable knowledge.

Do not create notes merely because code was changed.

Good candidates include:

- architectural decisions;
- invariants;
- algorithms and data structures;
- concurrency rules;
- ownership and lifetime rules;
- memory layout decisions;
- performance assumptions;
- non-obvious implementation details;
- important trade-offs;
- rejected alternatives and why they were rejected;
- relationships between subsystems;
- constraints future implementations must preserve.

## Before creating a note

Always search for existing notes first.

Prefer `rg`.

Search using:

- concepts;
- type names;
- function names;
- subsystem names;
- algorithms;
- terminology encountered during the task.

For example:

    rg -i "coroutine|scheduler|resume|suspend" work-vault/

Do not scan the entire vault.

Open only relevant notes and follow their `[[wikilinks]]` when useful.

If an existing note already covers the concept, update it instead of creating
a duplicate.

## Choosing a note type

### Permanent note

Directory:

    work-vault/20_Permanent/

Use for refined and durable ideas, decisions, conclusions, and invariants.

Examples:

- why nodes in a data structure require stable addresses;
- why a particular synchronization strategy is necessary;
- an architectural invariant discovered while implementing a subsystem;
- a design trade-off that should influence future changes.

Permanent notes should be atomic and represent one primary idea.

Use:

    work-vault/99_Meta/Templates/permanent.md

as the template.

### Knowledge note

Directory:

    work-vault/30_Knowledge/

Use for technical concepts and reusable implementation knowledge.

Examples:

- how `std::atomic_ref` works;
- coroutine scheduling techniques;
- memory ordering;
- an eviction algorithm;
- Linux APIs;
- C++ language mechanisms.

Use:

    work-vault/99_Meta/Templates/knowledge.md

as the template.

### Project note

Directory:

    work-vault/10_Projects/

Use for knowledge tied specifically to an ongoing finite project or feature.

Examples:

- implementation plans;
- project-specific architectural decisions;
- milestones;
- unresolved questions;
- experiments.

Use:

    work-vault/99_Meta/Templates/project.md

as the template.

### Resource note

Directory:

    work-vault/40_Resources/

Use when the note primarily records knowledge from an external source such as:

- an article;
- a paper;
- documentation;
- a talk;
- a repository;
- a book.

Use one of:

    work-vault/99_Meta/Templates/resources.md
    work-vault/99_Meta/Templates/reference.md

Preserve the original source reference when available.

## Other directories

`00_Inbox/`
: Temporary unprocessed notes only. Do not place finalized technical notes here.

`20_Areas/`
: Long-lived areas of responsibility.

`50_Journal/`
: Journal material. Do not place implementation documentation here.

`90_Archive/`
: Archived material. Do not create new notes here unless explicitly archiving.

`99_Meta/`
: Vault infrastructure, templates, and attachments. Do not place normal notes
  here.

## Templates

Always inspect the relevant template before creating a note.

Preserve its:

- frontmatter;
- fields;
- tags;
- structure;
- naming conventions.

Do not invent a new format when an appropriate template already exists.

## Writing style

Follow Zettelkasten principles.

Keep notes atomic:

    one primary idea per note

Prefer several linked notes over one large document containing unrelated ideas.

A useful note should explain, when applicable:

- what the idea is;
- why it matters;
- why the project uses it;
- important constraints;
- consequences;
- alternatives;
- relationships to other concepts.

Do not simply copy source code.

Code snippets are appropriate only when they help explain the concept.

Prefer reasoning and invariants over implementation snapshots that may quickly
become outdated.

## Linking

Use Obsidian wikilinks:

    [[Related note]]

Link new notes to relevant existing notes.

When useful, update existing notes to link back to the new note.

Avoid creating isolated notes when meaningful relationships exist.

## Maps of Content

If a topic has grown into several related notes, consider creating or updating
a Map of Content instead of merging the notes.

Use:

    work-vault/99_Meta/Templates/moc.md

A MOC should primarily organize links and provide navigation.

It should not duplicate the contents of the linked notes.

## Updating documentation after code changes

Compare the completed work against existing documentation.

Update existing notes if the implementation changed documented:

- architecture;
- invariants;
- algorithms;
- ownership rules;
- lifetime assumptions;
- concurrency semantics;
- memory layout;
- performance characteristics;
- design decisions.

Do not update documentation for cosmetic refactoring that does not change the
underlying idea.

## Final procedure

At the end of the task:

1. Identify reusable knowledge learned or changed during the task.
2. Search `work-vault/` for related notes.
3. Update relevant existing notes.
4. Create new atomic notes only when necessary.
5. Add relevant `[[wikilinks]]`.
6. Verify that notes agree with the final implementation.

If the task produced no durable or reusable knowledge, do not modify
`work-vault/`.
