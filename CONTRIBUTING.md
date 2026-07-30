# Contributing

GreenShield Mobile is developed as a disciplined product laboratory. Every sprint follows the same cycle:

1. State the sprint objective.
2. List the files to be created or changed.
3. Implement complete, working code — no placeholder buttons without an explicit "coming soon" label.
4. Run linting.
5. Run static analysis (SAST/SCA).
6. Run unit tests.
7. Run integration tests where possible.
8. Review security implications.
9. Review Arabic RTL behavior (and English LTR) explicitly.
10. Review App Store and Google Play compliance against the living Compliance Register in `docs/compliance/`.
11. Document unresolved issues honestly — do not conceal technical limitations from the product owner.
12. Update the roadmap in `docs/product/`.
13. Commit only working changes.

## Ground rules

- Do not fake antivirus/scan results and do not use random or placeholder values for security scores — every score must trace to the documented scoring model.
- Do not request permissions before the feature that needs them is actually activated by the user (progressive permissioning only).
- Do not introduce a dependency on an unlicensed or non-commercial-use-restricted threat feed.
- Do not bypass Apple/Google in-app purchase billing rules for any digital subscription feature.
- If a feature turns out to be technically impossible or policy-prohibited on a platform, do not stop silently — replace it with the closest compliant alternative, document the change in the relevant compliance/feasibility doc, and continue.

## Branching and review

Protected branches, mandatory code review, and CI/CD security gates (SAST, DAST where applicable, SBOM generation, signed builds) apply to all services and the mobile client. See `.github/workflows/` for pipeline definitions as they are added.
