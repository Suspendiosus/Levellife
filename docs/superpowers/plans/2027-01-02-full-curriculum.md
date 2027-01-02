# Full secular curriculum implementation
> Native implementation; preserve existing QA branch and public release restrictions.
**Goal:** 262/262 planned topics represented by actual lessons, plus new campfire/grill/alcohol topics.
**Architecture:** Add authored content per branch as separate Dart files (or generated from checked-in structured content); append after existing cards, no schema migrations.
**Spec:** docs/superpowers/specs/2027-01-02-full-curriculum-design.md
- [x] Identify baseline coverage with unique prefixes; test all 262 IDs, exact legacy order, search and non-emergency questions.
- [x] C01–C06: author missing household, tools, plumbing, electrical, housing, kitchen cards and separate campfire/grill/shashlik topics. Safety sources and constraints.
- [x] C07–C17: author finance, tax, labor, documents, consumer, transport, health, digital, interpersonal, legal; official regional sources; no simulated claims of professional review.
- [x] Review older 74, fill critical gaps and add relevant search aliases. Explicitly verify no duplicates, all planned IDs, relevant search results, existing backup compatibility.
- [x] Full engine/UI tests and Dart analysis; build APK after completion; verify artifacts and report remaining release gates.
