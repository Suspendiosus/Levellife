# Student life and adult situations Implementation Plan

**Goal:** Extend the offline catalog for 16+ readers and add a dormitory scenario.
**Architecture:** Append authored rows; keep ID/order stable. Regenerate Dart, connect the route with search and lesson links, update documentation, test.
**Tech Stack:** Flutter/Dart, Python generator.
**Spec:** docs/superpowers/specs/2027-01-02-student-life-design.md

- [x] Test the dormitory route, exact queries, stable previous IDs, catalog count, checklists.
- [x] Append authored lessons and update generator stage mapping.
- [x] Ensure search for «первое общежитие», «общага» returns the full route; connect lesson links.
- [x] Preserve age-appropriate safeguarding, remove explicit sex-education proposals; review alcohol lesson wording for minors.
- [x] Regenerate coverage report and update content/quality/journey docs.
- [x] Run generator checks, 12 engine and 14 widget tests, analyze both changed packages.
- [ ] Verify Android build and signing; do not claim device testing.
