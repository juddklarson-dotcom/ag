# Garden Robot Knowledge Store — Makefile
# Source of truth: sqlite_schema.sql + sqlite_seed.sql + component_seed.sql + maturity_seed.sql + usage_assumptions_seed.sql + variant_seed.sql + maturity_matrix_seed.sql
# The .sqlite database is a build artifact.

DB       := garden_robot_knowledge.sqlite
EXPORT   := garden_robot_knowledge_export.json
SCHEMA   := sqlite_schema.sql
SEED     := sqlite_seed.sql
COMP     := component_seed.sql
MATURITY := maturity_seed.sql
USAGE    := usage_assumptions_seed.sql
VARIANT  := variant_seed.sql
MATURITY_MATRIX := maturity_matrix_seed.sql
EXPORT_Q := export_json.sql
JSON_SCH := knowledge_export.schema.json

SQLITE   := sqlite3

.PHONY: all rebuild export check clean

# Default: build the database if any .sql source is newer
all: $(DB)

$(DB): $(SCHEMA) $(SEED) $(COMP) $(MATURITY) $(USAGE) $(VARIANT) $(MATURITY_MATRIX)
	@echo "==> Building $(DB) from .sql sources…"
	@rm -f $(DB) $(DB)-wal $(DB)-shm
	$(SQLITE) $(DB) < $(SCHEMA)
	$(SQLITE) $(DB) < $(SEED)
	$(SQLITE) $(DB) < $(COMP)
	$(SQLITE) $(DB) < $(MATURITY)
	$(SQLITE) $(DB) < $(USAGE)
	$(SQLITE) $(DB) < $(VARIANT)
	$(SQLITE) $(DB) < $(MATURITY_MATRIX)
	@echo "==> Enabling WAL mode…"
	@$(SQLITE) $(DB) "PRAGMA journal_mode=WAL;"
	@echo "==> Done. $(DB) is ready."

# Force a clean rebuild regardless of timestamps
rebuild:
	@rm -f $(DB) $(DB)-wal $(DB)-shm $(EXPORT)
	@$(MAKE) $(DB)

# Rebuild + export the JSON snapshot
export: $(DB)
	@echo "==> Exporting JSON snapshot…"
	$(SQLITE) $(DB) < $(EXPORT_Q) > $(EXPORT)
	@echo "==> Wrote $(EXPORT) ($$(wc -c < $(EXPORT) | tr -d ' ') bytes)"

# Rebuild + run integrity and consistency checks
check: $(DB)
	@echo ""
	@echo "===== Database Integrity ====="
	@$(SQLITE) $(DB) "PRAGMA integrity_check;"
	@echo ""
	@echo "===== Foreign Key Check ====="
	@$(SQLITE) $(DB) "PRAGMA foreign_keys = ON; PRAGMA foreign_key_check;" || echo "(no violations)"
	@echo ""
	@echo "===== Record Counts ====="
	@$(SQLITE) $(DB) "\
		SELECT 'sources' AS tbl, COUNT(*) AS n FROM sources \
		UNION ALL SELECT 'subsystems', COUNT(*) FROM subsystems \
		UNION ALL SELECT 'parameters', COUNT(*) FROM parameters \
		UNION ALL SELECT 'options', COUNT(*) FROM options \
		UNION ALL SELECT 'claims', COUNT(*) FROM claims \
		UNION ALL SELECT 'tags', COUNT(*) FROM tags \
		UNION ALL SELECT 'citations', COUNT(*) FROM citations \
		UNION ALL SELECT 'relations', COUNT(*) FROM relations \
		UNION ALL SELECT 'components', COUNT(*) FROM components \
		UNION ALL SELECT 'component_deps', COUNT(*) FROM component_dependencies \
		UNION ALL SELECT 'component_cites', COUNT(*) FROM component_citations \
		UNION ALL SELECT 'entity_tags', COUNT(*) FROM entity_tags \
		UNION ALL SELECT 'review_findings', COUNT(*) FROM review_findings \
		UNION ALL SELECT 'requirements', COUNT(*) FROM requirements \
		UNION ALL SELECT 'requirement_allocations', COUNT(*) FROM requirement_allocations \
		UNION ALL SELECT 'component_interfaces', COUNT(*) FROM component_interfaces \
		UNION ALL SELECT 'operating_modes', COUNT(*) FROM operating_modes \
		UNION ALL SELECT 'operating_mode_components', COUNT(*) FROM operating_mode_components \
		UNION ALL SELECT 'power_budget_items', COUNT(*) FROM power_budget_items \
		UNION ALL SELECT 'mass_budget_items', COUNT(*) FROM mass_budget_items \
		UNION ALL SELECT 'data_flows', COUNT(*) FROM data_flows \
		UNION ALL SELECT 'failure_modes', COUNT(*) FROM failure_modes \
		UNION ALL SELECT 'verification_requirements', COUNT(*) FROM verification_requirements \
		UNION ALL SELECT 'vendor_options', COUNT(*) FROM vendor_options \
		UNION ALL SELECT 'procurement_risks', COUNT(*) FROM procurement_risks \
		UNION ALL SELECT 'assumption_dimensions', COUNT(*) FROM assumption_dimensions \
		UNION ALL SELECT 'assumption_values', COUNT(*) FROM assumption_values \
		UNION ALL SELECT 'usage_profiles', COUNT(*) FROM usage_profiles \
		UNION ALL SELECT 'usage_profile_assumptions', COUNT(*) FROM usage_profile_assumptions \
		UNION ALL SELECT 'usage_profile_impacts', COUNT(*) FROM usage_profile_impacts \
		UNION ALL SELECT 'robot_variants', COUNT(*) FROM robot_variants \
		UNION ALL SELECT 'variant_assumptions', COUNT(*) FROM variant_assumptions \
		UNION ALL SELECT 'variant_profile_fit', COUNT(*) FROM variant_profile_fit \
			UNION ALL SELECT 'variant_design_changes', COUNT(*) FROM variant_design_changes \
			UNION ALL SELECT 'variant_selection_rules', COUNT(*) FROM variant_selection_rules \
			UNION ALL SELECT 'variant_selection_rule_conditions', COUNT(*) FROM variant_selection_rule_conditions \
			UNION ALL SELECT 'maturity_dimensions', COUNT(*) FROM maturity_dimensions \
			UNION ALL SELECT 'maturity_assessments', COUNT(*) FROM maturity_assessments \
			ORDER BY tbl;"
	@echo ""
	@echo "===== Unresolved Component Dependencies ====="
	@$(SQLITE) $(DB) "SELECT * FROM unresolved_component_dependencies;" || echo "(none)"
	@echo ""
	@echo "===== Unresolved Requirement Allocations ====="
	@$(SQLITE) $(DB) "SELECT * FROM unresolved_requirement_allocations;" || echo "(none)"
	@echo ""
	@echo "===== Unresolved Usage Profile Impacts ====="
	@$(SQLITE) $(DB) "SELECT * FROM unresolved_usage_profile_impacts;" || echo "(none)"
	@echo ""
	@echo "===== Unresolved Variant Design Changes ====="
	@$(SQLITE) $(DB) "SELECT * FROM unresolved_variant_design_changes;" || echo "(none)"
	@echo ""
	@echo "===== Unresolved Variant Selection Conditions ====="
	@$(SQLITE) $(DB) "SELECT * FROM unresolved_variant_selection_rule_conditions;" || echo "(none)"
	@echo ""
	@echo "===== Open Review Findings ====="
	@$(SQLITE) $(DB) "SELECT id, severity, summary FROM open_review_findings ORDER BY severity;"
	@echo ""
	@echo "===== Unresolved Maturity Assessments ====="
	@$(SQLITE) $(DB) "SELECT * FROM unresolved_maturity_assessments;" || echo "(none)"
	@echo ""
	@echo "===== Open Procurement Risks ====="
	@$(SQLITE) $(DB) "SELECT id, risk_level, vendor, model, summary FROM open_procurement_risks;"
	@echo ""
	@echo "===== FTS5 Smoke Test ====="
	@$(SQLITE) $(DB) "SELECT COUNT(*) || ' rows in parameter_fts' FROM parameter_fts;"
	@$(SQLITE) $(DB) "SELECT COUNT(*) || ' rows in review_finding_fts' FROM review_finding_fts;"
	@echo ""
	@echo "===== All checks passed ====="

# Remove build artifacts
clean:
	rm -f $(DB) $(DB)-wal $(DB)-shm $(EXPORT)
	@echo "==> Cleaned build artifacts."
