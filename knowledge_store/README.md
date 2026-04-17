# Garden Robot Knowledge Store

A structured, token-efficient knowledge base for the polyculture/permaculture
garden care and harvest robot design specification.

## Source of Truth

The **`.sql` files are the source of truth**.  The `.sqlite` database is a
build artifact — regenerate it any time with:

```bash
make rebuild   # drops and recreates garden_robot_knowledge.sqlite
```

| File | Role |
|---|---|
| `sqlite_schema.sql` | Schema, views, FTS5 virtual tables, triggers |
| `sqlite_seed.sql` | All non-component seed data (sources, subsystems, parameters, options, claims, tags, citations, relations, review findings) |
| `component_seed.sql` | Component map + dependency graph for the recommended architecture |
| `maturity_seed.sql` | Requirements, interfaces, operating modes, budgets, failure modes, verification, vendor options, procurement risks, and review-resolution hardening |
| `usage_assumptions_seed.sql` | Reusable usage assumptions, deployment profiles, and profile-to-architecture impact mappings |
| `variant_seed.sql` | Concrete robot families derived from the assumption space, with fit matrices and design deltas |
| `maturity_matrix_seed.sql` | Scored maturity matrix for usage profiles and robot variants across concept, architecture, verification, procurement, and deployment |
| `knowledge_export.schema.json` | JSON Schema (draft 2020-12) for export/import payloads |
| `export_json.sql` | SQL query that emits the full store as a single JSON object |
| `garden_robot_knowledge.sqlite` | **Build artifact** — do not hand-edit |
| `garden_robot_knowledge_export.json` | **Build artifact** — JSON snapshot |

## Why This Exists

The Markdown design spec (`../polyculture_permaculture_garden_robot_design_spec.md`)
is still useful for humans, but AI tools work more efficiently from a structured
store with:

- **Stable IDs** — every entity has a short, predictable text key
  (e.g. `param_bed_width`, `comp_arm`, `R12`)
- **Narrow retrieval** — query only what you need instead of scanning 1,200+ lines
- **FTS5 full-text search** — fast keyword search across rationale text
- **Explicit citations** — every claim and parameter links back to numbered sources
- **Typed dependency graph** — hardware architecture modeled as directed edges
- **Requirement traceability** — requirements mapped to parameters, components, modes, verification, and vendor choices
- **Interfaces and flows** — explicit power, data, mechanical, and safety interfaces plus runtime data flows
- **Budgets and risks** — mass, power, failure, verification, and procurement risk layers for build planning
- **Assumption-driven variants** — deployment profiles from household yards through broadacre misfit, each mapped to concrete robot changes
- **Robot families** — explicit variant classes derived from the assumption space, so future tools can move from “profile” to “buildable family”
- **Fork logic** — explicit rules describing when to stay on the baseline, when to fork, and when to reject the baseline entirely
- **Maturity scoring** — explicit 1–5 assessments for how ready each profile and variant is across concept, architecture, verification, procurement, and deployment
- **Review findings** — factual errors, gaps, and improvements tracked in-database

## Schema Overview

```
subsystems ← parameters ← options
     ↑            ↑           ↑
     └── citations (polymorphic: entity_type + entity_id)
                   ↑
components ← component_dependencies (typed edges)
     ↑
component_citations

claims ← citations
tags ← entity_tags (polymorphic)
relations (cross-entity knowledge links)
review_findings (tracked corrections & improvements)

requirements ← requirement_allocations → parameters/components/modes/vendor_options/verification_requirements
components ← component_interfaces
operating_modes ← operating_mode_components → components
components ← power_budget_items
components ← mass_budget_items
components ↔ data_flows ↔ components
components ← failure_modes
vendor_options ← procurement_risks

assumption_dimensions ← assumption_values
usage_profiles ← usage_profile_assumptions → assumption_values
usage_profiles ← usage_profile_impacts → parameters/options/components/modes/requirements

robot_variants ← variant_assumptions → assumption_values
robot_variants ← variant_profile_fit → usage_profiles
robot_variants ← variant_design_changes → parameters/options/components/modes/requirements
variant_selection_rules ← variant_selection_rule_conditions → assumption_values/usage_profiles/variants
maturity_dimensions ← maturity_assessments → usage_profiles/robot_variants
```

### Key Tables

| Table | Rows | Purpose |
|---|---|---|
| `sources` | 46 | Numbered references (R1–R46) with URLs |
| `subsystems` | 11 | Top-level functional groupings |
| `parameters` | 42 | Quantified design parameters with ranges and rationale |
| `options` | 81 | Design alternatives evaluated per subsystem |
| `claims` | 25 | Key assertions extracted from the spec |
| `tags` | 35 | Vocabulary for categorising entities |
| `citations` | 80 | Source links for parameters, options, claims, and review-backed subsystem updates |
| `relations` | 15 | Cross-entity knowledge links (preferred_over, constrained_by, …) |
| `components` | 29 | Named parts of the recommended architecture |
| `component_dependencies` | 99 | Typed directed edges in the hardware dependency graph |
| `review_findings` | 5 | Factual errors and improvements from spec review |
| `requirements` | 10 | System-level requirements for geometry, safety, runtime, deployment, and tooling |
| `requirement_allocations` | 49 | Traceability links from requirements to implementation, evidence, and risk |
| `component_interfaces` | 19 | Explicit mechanical, electrical, network, and safety interface contracts |
| `operating_modes` | 7 | Mission, recovery, mobility, and safe-state modes |
| `power_budget_items` | 16 | Per-component power assumptions by mode |
| `mass_budget_items` | 28 | Component mass rollups and placement zones |
| `data_flows` | 14 | Critical perception/control data paths |
| `failure_modes` | 10 | FMEA-style failure cases |
| `verification_requirements` | 12 | Acceptance-oriented inspection/test/review records |
| `vendor_options` | 11 | Preferred/alternate/reference vendor choices |
| `procurement_risks` | 5 | Supply, cost, ruggedization, and integration risks |
| `assumption_dimensions` | 11 | Reusable axes for how the robot may be used |
| `assumption_values` | 47 | Enumerated values for those assumption axes |
| `usage_profiles` | 8 | Concrete deployment archetypes from backyard to broadacre |
| `usage_profile_assumptions` | 88 | Which assumptions define each profile |
| `usage_profile_impacts` | 92 | Mapped changes from profile assumptions into the robot design |
| `robot_variants` | 6 | Concrete robot families implied by the assumption space |
| `variant_assumptions` | 61 | Variant-to-assumption links describing what each family is optimized for |
| `variant_profile_fit` | 48 | Fit matrix from robot families to deployment profiles |
| `variant_design_changes` | 72 | Concrete architecture deltas that distinguish each family |
| `variant_selection_rules` | 7 | Explicit rules for when to select or fork robot families |
| `variant_selection_rule_conditions` | 32 | Conditions behind those selection and fork rules |
| `maturity_dimensions` | 5 | Scoring axes for concept, architecture, verification, procurement, and deployment |
| `maturity_assessments` | 70 | Scored maturity records for each usage profile and robot variant |

### Relations vs Component Dependencies

These two tables serve different purposes:

- **`relations`** — lightweight, cross-entity knowledge links.
  Use for conceptual relationships like "option A is preferred over option B"
  or "parameter X constrains parameter Y". Types: `preferred_over`,
  `constrained_by`, `balanced_against`, `contradicts`, `supersedes`,
  `supports_claim`.

- **`component_dependencies`** — concrete hardware architecture edges.
  Use for physical/electrical/software connections between specific components.
  Types: `requires`, `depends_on`, `powered_by`, `mounted_on`,
  `communicates_with`, `uses_data_from`, `protected_by`, `monitored_by`,
  `feeds`, `supports`, `constrained_by`, `conflicts_with`.

### Validation Views

| View | Purpose |
|---|---|
| `component_dependency_resolved` | Joins dependency edges to entity names |
| `critical_component_dependencies` | Filters to `criticality = 'critical'` |
| `unresolved_component_dependencies` | Shows broken/dangling references |
| `open_review_findings` | Shows unresolved review findings |
| `requirement_traceability` | Resolves requirements to their linked design artifacts |
| `component_power_rollup` | Rolls up average and peak component power assumptions |
| `component_mass_rollup` | Rolls up component mass allocations |
| `unresolved_requirement_allocations` | Shows broken traceability references |
| `open_procurement_risks` | Lists open supply/cost/integration risks |
| `usage_profile_assumption_summary` | Resolves each profile into its defining assumptions |
| `usage_profile_impact_resolved` | Resolves each profile into the affected robot entities |
| `unresolved_usage_profile_impacts` | Shows broken profile-to-architecture links |
| `variant_assumption_summary` | Resolves each robot family into the assumptions it is optimized for or poorly matched to |
| `variant_profile_fit_resolved` | Resolves how each robot family fits each deployment profile |
| `variant_design_change_resolved` | Resolves each robot family into the changed robot entities |
| `unresolved_variant_design_changes` | Shows broken variant-to-architecture links |
| `variant_selection_rule_summary` | Resolves the “why this variant?” rules into readable conditions |
| `unresolved_variant_selection_rule_conditions` | Shows broken fork-rule references |
| `maturity_assessment_resolved` | Resolves maturity scores into named profiles/variants and dimensions |
| `entity_maturity_summary` | Rolls each profile/variant into a scored maturity matrix summary |
| `unresolved_maturity_assessments` | Shows broken maturity references |

## AI Agent Usage Guide

### Getting Started

```bash
# Open the database (read-only recommended for queries)
sqlite3 -readonly garden_robot_knowledge.sqlite

# Or from any SQLite library
import sqlite3
conn = sqlite3.connect("file:garden_robot_knowledge.sqlite?mode=ro", uri=True)
```

### Common Agent Workflows

**1. Retrieve all parameters for a subsystem:**

```sql
SELECT id, name, unit, recommended_text, status, rationale_summary
FROM parameters
WHERE subsystem_id = 'geometry'
ORDER BY name;
```

**2. Get the full option trade-off table for a decision:**

```sql
SELECT o.id, o.name, o.status, o.attractiveness, o.rejection_reason, o.details
FROM options o
WHERE o.subsystem_id = 'power'
ORDER BY o.status, o.name;
```

**3. Full-text search across parameter rationale:**

```sql
SELECT p.id, p.name, snippet(parameter_fts, 0, '»', '«', '…', 32) AS match
FROM parameter_fts f
JOIN parameters p ON p.rowid = f.rowid
WHERE parameter_fts MATCH 'compaction OR soil';
```

**4. Find all sources cited for a specific entity:**

```sql
SELECT s.id, s.title, s.url, c.note
FROM citations c
JOIN sources s ON s.id = c.source_id
WHERE c.entity_type = 'parameter'
  AND c.entity_id = 'param_bed_width';
```

**5. Trace the dependency graph for a component:**

```sql
-- What does comp_arm depend on?
SELECT dependency_type, depends_on_type, depends_on_id, criticality, rationale
FROM component_dependencies
WHERE component_id = 'comp_arm'
ORDER BY criticality DESC;

-- What depends on comp_arm?
SELECT component_id, dependency_type, criticality, rationale
FROM component_dependencies
WHERE depends_on_type = 'component'
  AND depends_on_id = 'comp_arm';
```

**6. Get all tags for an entity:**

```sql
SELECT t.id, t.name, t.category
FROM entity_tags et
JOIN tags t ON t.id = et.tag_id
WHERE et.entity_type = 'option'
  AND et.entity_id = 'opt_lfp_battery';
```

**7. Trace a requirement into design choices and tests:**

```sql
SELECT requirement_id, requirement_title, relation_type, target_type, target_id, target_name
FROM requirement_traceability
WHERE requirement_id = 'req_shared_space_safety';
```

**8. Inspect component interfaces and data dependencies:**

```sql
SELECT ci.component_id, c.name, ci.interface_kind, ci.interface_name, ci.direction,
       ci.transport_or_medium, ci.protocol, ci.connector
FROM component_interfaces ci
JOIN components c ON c.id = ci.component_id
WHERE ci.component_id = 'comp_tool_changer';

SELECT flow_name, source_component_id, target_component_id, nominal_rate_hz, criticality
FROM data_flows
WHERE source_component_id = 'comp_compute' OR target_component_id = 'comp_compute';
```

**9. Check mode-specific power and total mass assumptions:**

```sql
SELECT * FROM component_power_rollup ORDER BY total_average_w DESC LIMIT 10;
SELECT * FROM component_mass_rollup ORDER BY total_mass_kg DESC LIMIT 10;
```

**10. Review verification, failure, and procurement readiness:**

```sql
SELECT id, entity_type, entity_id, verification_method, status
FROM verification_requirements
ORDER BY priority, id;

SELECT id, component_id, mode_name, severity, status
FROM failure_modes
ORDER BY severity, id;

SELECT * FROM open_procurement_risks;
```

**11. Compare deployment profiles and see what changes across them:**

```sql
SELECT dimension_name, assumption_value_name, emphasis
FROM usage_profile_assumption_summary
WHERE usage_profile_id = 'profile_home_yard'
ORDER BY dimension_name;

SELECT target_type, target_id, target_name, impact_type, priority, summary
FROM usage_profile_impact_resolved
WHERE usage_profile_id = 'profile_broadacre_large_farm'
ORDER BY
  CASE priority
    WHEN 'critical' THEN 1
    WHEN 'high' THEN 2
    WHEN 'medium' THEN 3
    WHEN 'low' THEN 4
  END,
  target_type,
  target_id;
```

**12. Compare robot families implied by those profiles:**

```sql
SELECT usage_profile_name, fit_rating, rationale
FROM variant_profile_fit_resolved
WHERE variant_id = 'variant_market_core'
ORDER BY
  CASE fit_rating
    WHEN 'primary' THEN 1
    WHEN 'good' THEN 2
    WHEN 'conditional' THEN 3
    WHEN 'poor' THEN 4
    WHEN 'not_recommended' THEN 5
  END,
  usage_profile_name;

SELECT target_type, target_name, change_type, priority, summary
FROM variant_design_change_resolved
WHERE variant_id = 'variant_perennial_canopy'
ORDER BY
  CASE priority
    WHEN 'critical' THEN 1
    WHEN 'high' THEN 2
    WHEN 'medium' THEN 3
    WHEN 'low' THEN 4
  END,
  target_type,
  target_name;
```

**13. Inspect the actual fork logic between variants:**

```sql
SELECT rule_id, recommended_variant_name, baseline_variant_name, rule_kind,
       target_type, target_name, polarity, summary
FROM variant_selection_rule_summary
WHERE recommended_variant_id IN ('variant_market_core', 'variant_greenhouse_aisle', 'variant_broadacre_field')
ORDER BY rule_id, polarity, target_type, target_name;
```

**14. Rank the most mature and least mature profiles or variants:**

```sql
SELECT entity_type, entity_name, average_score, overall_band,
       concept_score, architecture_score, verification_score,
       procurement_score, deployment_score, limiting_dimensions
FROM entity_maturity_summary
ORDER BY average_score DESC, entity_type, entity_name;
```

**15. Inspect the detailed rationale behind one maturity score:**

```sql
SELECT entity_type, entity_name, maturity_dimension_name, score, score_band,
       confidence, rationale, gating_items, next_step
FROM maturity_assessment_resolved
WHERE entity_id = 'variant_market_core'
ORDER BY score DESC, maturity_dimension_name;
```

**16. List open review findings (known errors/gaps):**

```sql
SELECT id, finding_type, severity, summary, detail
FROM open_review_findings
ORDER BY severity, finding_type;
```

**17. Export the full knowledge base as JSON:**

```bash
sqlite3 garden_robot_knowledge.sqlite < export_json.sql > knowledge_export.json
```

**18. Validate the export against the JSON Schema:**

```bash
# Using ajv-cli or any JSON Schema validator
npx ajv validate -s knowledge_export.schema.json -d knowledge_export.json
```

**19. Check database health:**

```sql
-- Broken dependency links
SELECT * FROM unresolved_component_dependencies;

-- Broken requirement traceability links
SELECT * FROM unresolved_requirement_allocations;

-- Broken usage-profile impact links
SELECT * FROM unresolved_usage_profile_impacts;

-- Broken variant-design links
SELECT * FROM unresolved_variant_design_changes;

-- Broken variant-selection-rule links
SELECT * FROM unresolved_variant_selection_rule_conditions;

-- Broken maturity references
SELECT * FROM unresolved_maturity_assessments;

-- Foreign key violations
PRAGMA foreign_key_check;

-- Database integrity
PRAGMA integrity_check;
```

### Entity ID Conventions

All IDs are short, predictable text keys:

| Entity | Pattern | Example |
|---|---|---|
| Source | `R{n}` | `R12` |
| Subsystem | lowercase slug | `mobility`, `power` |
| Parameter | `param_{name}` | `param_bed_width` |
| Option | `opt_{name}` | `opt_lfp_battery` |
| Component | `comp_{name}` | `comp_arm` |
| Claim | `claim_{topic}` | `claim_path_width` |
| Tag | lowercase slug | `soil_disturbance` |
| Review finding | `rf_{topic}` | `rf_naio_speed` |

### Tips for AI Agents

1. **Start narrow.** Query only the tables you need. The full export JSON is
   ~93 KB — avoid loading it all if you only need a few parameters.

2. **Use FTS5 for discovery.** When you don't know the exact ID, search:
   ```sql
   SELECT * FROM parameter_fts WHERE parameter_fts MATCH 'harvest OR pick';
   ```

3. **Follow citations.** Every quantitative claim should trace back to a source.
   If it doesn't, that's a gap worth flagging.

4. **Check review findings first.** Before relying on a parameter value, check
   if there's an open review finding that corrects it:
   ```sql
   SELECT * FROM review_findings
   WHERE entity_id = 'param_battery_energy' AND status = 'open';
   ```

5. **Use the dependency graph for impact analysis.** Before changing a parameter,
   check what components depend on it:
   ```sql
   SELECT component_id, criticality FROM component_dependencies
   WHERE depends_on_type = 'parameter' AND depends_on_id = 'param_bed_width';
   ```

7. **Prefer narrow retrieval for token efficiency.** Query by requirement, mode,
   component, or view instead of loading the full JSON export unless you truly
   need the whole system snapshot.

6. **Prefer read-only connections.** Open the database with `?mode=ro` to avoid
   accidental writes. If you need to add data, modify the `.sql` source files
   and run `make rebuild`.

## Building

### Prerequisites

- SQLite 3.35+ (for `INSERT OR REPLACE`, `json_group_array`, FTS5)
- GNU Make (or compatible)

### Commands

```bash
make          # Build the database if .sql files are newer
make rebuild  # Drop and rebuild from scratch
make export   # Rebuild + export JSON snapshot
make check    # Rebuild + run integrity checks
make clean    # Remove build artifacts
```

## Timestamps

All mutable tables include `created_at` and `updated_at` columns
(ISO 8601 UTC with millisecond precision). The `updated_at` column is
automatically maintained by AFTER UPDATE triggers — no application code needed.
