# Decision Cockpit

This is a standalone static interface for exploring the permaculture robot
knowledge store as a recommendation system rather than a document library.

## What it does

- builds a scenario from assumption dimensions
- scores the closest usage profiles
- recommends robot variants using profile fit and maturity
- surfaces design consequences, tensions, and counterfactuals
- exposes representative evidence linked from the structured export

## Run locally

Serve the repository root over HTTP so the app can fetch the JSON export:

```bash
cd /Volumes/Crucial\ X9/Permaculture
python3 -m http.server 8000
```

Then open:

```text
http://localhost:8000/decision_cockpit/
```

If the JSON export cannot be auto-loaded, use the `Load JSON export` button and
select `knowledge_store/garden_robot_knowledge_export.json`.
