#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/.pages-dist"

rm -rf "$OUT_DIR"
mkdir -p \
  "$OUT_DIR/decision_cockpit" \
  "$OUT_DIR/knowledge_store" \
  "$OUT_DIR/docs"

cp \
  "$ROOT_DIR/decision_cockpit/index.html" \
  "$ROOT_DIR/decision_cockpit/styles.css" \
  "$ROOT_DIR/decision_cockpit/app.js" \
  "$ROOT_DIR/decision_cockpit/favicon.svg" \
  "$OUT_DIR/decision_cockpit/"

cp \
  "$ROOT_DIR/knowledge_store/README.md" \
  "$ROOT_DIR/knowledge_store/knowledge_export.schema.json" \
  "$ROOT_DIR/knowledge_store/sqlite_schema.sql" \
  "$ROOT_DIR/knowledge_store/sqlite_seed.sql" \
  "$ROOT_DIR/knowledge_store/component_seed.sql" \
  "$ROOT_DIR/knowledge_store/maturity_seed.sql" \
  "$ROOT_DIR/knowledge_store/usage_assumptions_seed.sql" \
  "$ROOT_DIR/knowledge_store/variant_seed.sql" \
  "$ROOT_DIR/knowledge_store/maturity_matrix_seed.sql" \
  "$ROOT_DIR/knowledge_store/export_json.sql" \
  "$ROOT_DIR/knowledge_store/garden_robot_knowledge_export.json" \
  "$ROOT_DIR/knowledge_store/garden_robot_knowledge.sqlite" \
  "$OUT_DIR/knowledge_store/"

cp \
  "$ROOT_DIR/README.md" \
  "$ROOT_DIR/polyculture_permaculture_garden_robot_design_spec.md" \
  "$ROOT_DIR/REVIEW_polyculture_garden_robot_spec.md" \
  "$ROOT_DIR/ai_knowledge_storage_recommendation.md" \
  "$OUT_DIR/docs/"

cp \
  "$ROOT_DIR/site/index.html" \
  "$ROOT_DIR/site/styles.css" \
  "$OUT_DIR/"

touch "$OUT_DIR/.nojekyll"

echo "Prepared GitHub Pages bundle at $OUT_DIR"
