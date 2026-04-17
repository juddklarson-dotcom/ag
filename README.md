# Permaculture Robot Project

This repository contains the working design materials and structured knowledge
store for a polyculture/permaculture garden robot focused on care and harvest
work.

## Repository Layout

- `polyculture_permaculture_garden_robot_design_spec.md`
  Human-readable design specification.
- `REVIEW_polyculture_garden_robot_spec.md`
  Review notes and critique of the design specification.
- `ai_knowledge_storage_recommendation.md`
  Research and rationale behind the structured storage approach.
- `knowledge_store/`
  Structured SQLite-based knowledge system, seed data, export logic, and
  machine-readable schema.
- `decision_cockpit/`
  Static recommendation interface that turns the knowledge store into an
  interactive scenario and variant-selection tool.

## Working Model

The project treats the SQL files in `knowledge_store/` as the source of truth.
Generated artifacts such as the SQLite database and JSON export are rebuildable
and are ignored for future Git tracking.

## Rebuild

```bash
cd knowledge_store
make rebuild
make export
make check
```

## Decision Cockpit

Serve the repository root over HTTP, then open the cockpit:

```bash
cd /Volumes/Crucial\ X9/Permaculture
python3 -m http.server 8000
```

Open `http://localhost:8000/decision_cockpit/`.

## GitHub Pages Readiness

This repository includes:

- `.github/workflows/deploy-pages.yml`
  GitHub Actions workflow that rebuilds the knowledge store and deploys a Pages site.
- `scripts/prepare_pages.sh`
  Bundles the cockpit, docs, and generated knowledge artifacts into `.pages-dist/`.
- `site/`
  Public landing page for the published Pages site.

To preview the publish bundle locally:

```bash
make -C knowledge_store rebuild export
./scripts/prepare_pages.sh
python3 -m http.server 8000 --directory .pages-dist
```

## GitHub Readiness Notes

- A repository-level `.gitignore` is included to keep local/build artifacts out
  of version control.
- A repository-level `.gitattributes` is included to normalize text files.
- No license file has been added yet. Choose one deliberately before publishing
  the project publicly.
