-- Garden Robot Knowledge Store — Schema
-- Source of truth: this file + sqlite_seed.sql + component_seed.sql
-- The .sqlite database is a build artifact. Rebuild with: make rebuild
--
-- Convention: all mutable tables carry created_at / updated_at timestamps.
-- updated_at is maintained by per-table AFTER UPDATE triggers.

PRAGMA foreign_keys = ON;

-- ──────────────────────────────────────────────
-- Core entity tables
-- ──────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS subsystems (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS sources (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  url TEXT NOT NULL UNIQUE,
  publisher TEXT,
  source_type TEXT,
  accessed_date TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS parameters (
  id TEXT PRIMARY KEY,
  subsystem_id TEXT NOT NULL REFERENCES subsystems(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  unit TEXT,
  minimum_text TEXT,
  recommended_text TEXT,
  maximum_text TEXT,
  minimum_numeric REAL,
  recommended_low_numeric REAL,
  recommended_high_numeric REAL,
  maximum_numeric REAL,
  rationale_summary TEXT NOT NULL,
  rationale_detail TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'draft', 'deprecated')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_parameters_subsystem ON parameters(subsystem_id);
CREATE INDEX IF NOT EXISTS idx_parameters_name ON parameters(name);

CREATE TABLE IF NOT EXISTS options (
  id TEXT PRIMARY KEY,
  subsystem_id TEXT NOT NULL REFERENCES subsystems(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('chosen', 'alternate', 'rejected', 'minimum_acceptable')),
  attractiveness TEXT NOT NULL,
  rejection_reason TEXT,
  details TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_options_subsystem ON options(subsystem_id);
CREATE INDEX IF NOT EXISTS idx_options_status ON options(status);
CREATE INDEX IF NOT EXISTS idx_options_category ON options(category);

CREATE TABLE IF NOT EXISTS claims (
  id TEXT PRIMARY KEY,
  entity_type TEXT NOT NULL CHECK (entity_type IN ('parameter', 'option', 'subsystem', 'decision', 'component')),
  entity_id TEXT NOT NULL,
  text TEXT NOT NULL,
  claim_type TEXT NOT NULL,
  confidence REAL CHECK (confidence >= 0.0 AND confidence <= 1.0),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_claims_entity ON claims(entity_type, entity_id);

CREATE TABLE IF NOT EXISTS citations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entity_type TEXT NOT NULL CHECK (entity_type IN ('parameter', 'option', 'claim', 'subsystem', 'review_finding')),
  entity_id TEXT NOT NULL,
  source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  note TEXT,
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_citations_entity ON citations(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_citations_source ON citations(source_id);

CREATE TABLE IF NOT EXISTS tags (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS entity_tags (
  entity_type TEXT NOT NULL CHECK (entity_type IN ('parameter', 'option', 'claim', 'subsystem', 'component')),
  entity_id TEXT NOT NULL,
  tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (entity_type, entity_id, tag_id)
);

CREATE INDEX IF NOT EXISTS idx_entity_tags_tag ON entity_tags(tag_id);

-- ──────────────────────────────────────────────
-- Relations table — lightweight cross-entity edges
--
-- PURPOSE: captures relationships between any two entities in the store
-- (parameter↔parameter, option↔option, subsystem↔parameter, etc.)
-- that are NOT component-level hardware dependencies.
--
-- Use this for:  preferred_over, constrained_by, balanced_against,
--                contradicts, supersedes, supports_claim, etc.
--
-- For component-level hardware/architecture dependency edges,
-- use component_dependencies instead (below).
-- ──────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS relations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  from_type TEXT NOT NULL,
  from_id TEXT NOT NULL,
  relation TEXT NOT NULL,
  to_type TEXT NOT NULL,
  to_id TEXT NOT NULL,
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_rel_from ON relations(from_type, from_id, relation);
CREATE INDEX IF NOT EXISTS idx_rel_to ON relations(to_type, to_id, relation);

-- ──────────────────────────────────────────────
-- Component tables — explicit hardware architecture graph
--
-- component_dependencies is the typed, directed edge table for
-- physical/electrical/data dependency relationships between named
-- hardware components, parameters, and subsystems.
--
-- It differs from `relations` in that every edge here represents a
-- concrete dependency in the robot architecture (power, mounting,
-- communication, constraint, etc.), not a general knowledge link.
-- ──────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS components (
  id TEXT PRIMARY KEY,
  subsystem_id TEXT NOT NULL REFERENCES subsystems(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  component_type TEXT NOT NULL,
  selection_status TEXT NOT NULL CHECK (selection_status IN ('required', 'chosen', 'optional', 'alternate')),
  role_summary TEXT NOT NULL,
  description TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_components_subsystem ON components(subsystem_id);
CREATE INDEX IF NOT EXISTS idx_components_type ON components(component_type);

CREATE TABLE IF NOT EXISTS component_dependencies (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  dependency_type TEXT NOT NULL CHECK (
    dependency_type IN (
      'requires',
      'depends_on',
      'powered_by',
      'mounted_on',
      'communicates_with',
      'uses_data_from',
      'protected_by',
      'monitored_by',
      'feeds',
      'supports',
      'constrained_by',
      'conflicts_with'
    )
  ),
  depends_on_type TEXT NOT NULL CHECK (depends_on_type IN ('component', 'parameter', 'subsystem')),
  depends_on_id TEXT NOT NULL,
  criticality TEXT NOT NULL CHECK (criticality IN ('critical', 'important', 'optional')),
  rationale TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_component_dependencies_component
  ON component_dependencies(component_id, dependency_type);
CREATE INDEX IF NOT EXISTS idx_component_dependencies_depends
  ON component_dependencies(depends_on_type, depends_on_id, dependency_type);

CREATE TABLE IF NOT EXISTS component_citations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_component_citations_component ON component_citations(component_id);
CREATE INDEX IF NOT EXISTS idx_component_citations_source ON component_citations(source_id);

-- ──────────────────────────────────────────────
-- Review findings — corrections and review notes
-- ──────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS review_findings (
  id TEXT PRIMARY KEY,
  entity_type TEXT NOT NULL,
  entity_id TEXT,
  finding_type TEXT NOT NULL CHECK (
    finding_type IN (
      'factual_error',
      'numerical_inconsistency',
      'missing_section',
      'improvement',
      'counterargument',
      'additional_finding',
      'strength'
    )
  ),
  severity TEXT NOT NULL CHECK (severity IN ('critical', 'major', 'minor', 'info')),
  summary TEXT NOT NULL,
  detail TEXT NOT NULL,
  resolution TEXT,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'resolved', 'wont_fix', 'deferred')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_review_findings_entity ON review_findings(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_review_findings_status ON review_findings(status);
CREATE INDEX IF NOT EXISTS idx_review_findings_type ON review_findings(finding_type);

-- ──────────────────────────────────────────────
-- Systems engineering maturity tables
-- ──────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS requirements (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  statement TEXT NOT NULL,
  priority TEXT NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
  status TEXT NOT NULL CHECK (status IN ('draft', 'active', 'deprecated')),
  rationale TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_requirements_category ON requirements(category);
CREATE INDEX IF NOT EXISTS idx_requirements_status ON requirements(status);

CREATE TABLE IF NOT EXISTS requirement_allocations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  requirement_id TEXT NOT NULL REFERENCES requirements(id) ON DELETE CASCADE,
  relation_type TEXT NOT NULL CHECK (
    relation_type IN (
      'derived_from',
      'constrained_by',
      'satisfied_by',
      'implemented_by',
      'verified_by',
      'supported_by',
      'risk_to'
    )
  ),
  target_type TEXT NOT NULL CHECK (
    target_type IN (
      'parameter',
      'option',
      'component',
      'source',
      'review_finding',
      'operating_mode',
      'verification_requirement',
      'vendor_option',
      'failure_mode',
      'subsystem',
      'claim'
    )
  ),
  target_id TEXT NOT NULL,
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_requirement_allocations_req ON requirement_allocations(requirement_id, relation_type);
CREATE INDEX IF NOT EXISTS idx_requirement_allocations_target ON requirement_allocations(target_type, target_id);

CREATE TABLE IF NOT EXISTS component_interfaces (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  interface_name TEXT NOT NULL,
  interface_kind TEXT NOT NULL CHECK (
    interface_kind IN ('power', 'data', 'mechanical', 'fluid', 'safety', 'network', 'mounting')
  ),
  direction TEXT NOT NULL CHECK (direction IN ('input', 'output', 'bidirectional', 'structural')),
  transport_or_medium TEXT,
  protocol TEXT,
  connector TEXT,
  nominal_value REAL,
  max_value REAL,
  unit TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_component_interfaces_component ON component_interfaces(component_id, interface_kind);

CREATE TABLE IF NOT EXISTS operating_modes (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  category TEXT NOT NULL,
  supervision_level TEXT NOT NULL CHECK (
    supervision_level IN ('manual', 'teleop', 'supervised_autonomy', 'autonomous', 'safe_state')
  ),
  description TEXT NOT NULL,
  enabled_by_default INTEGER NOT NULL DEFAULT 0 CHECK (enabled_by_default IN (0,1)),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS operating_mode_components (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  operating_mode_id TEXT NOT NULL REFERENCES operating_modes(id) ON DELETE CASCADE,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  role TEXT NOT NULL,
  required_state TEXT NOT NULL CHECK (required_state IN ('required', 'optional', 'disabled')),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata)),
  UNIQUE (operating_mode_id, component_id)
);

CREATE INDEX IF NOT EXISTS idx_mode_components_mode ON operating_mode_components(operating_mode_id, required_state);

CREATE TABLE IF NOT EXISTS power_budget_items (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  operating_mode_id TEXT REFERENCES operating_modes(id) ON DELETE SET NULL,
  average_w REAL NOT NULL,
  peak_w REAL,
  duty_cycle REAL CHECK (duty_cycle >= 0.0 AND duty_cycle <= 1.0),
  bus_voltage_v REAL,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_power_budget_component ON power_budget_items(component_id);
CREATE INDEX IF NOT EXISTS idx_power_budget_mode ON power_budget_items(operating_mode_id);

CREATE TABLE IF NOT EXISTS mass_budget_items (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  mass_kg REAL NOT NULL,
  location_zone TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_mass_budget_component ON mass_budget_items(component_id);

CREATE TABLE IF NOT EXISTS data_flows (
  id TEXT PRIMARY KEY,
  source_component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  target_component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  flow_name TEXT NOT NULL,
  data_type TEXT NOT NULL,
  transport TEXT,
  nominal_rate_hz REAL,
  max_latency_ms REAL,
  criticality TEXT NOT NULL CHECK (criticality IN ('critical', 'important', 'optional')),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_data_flows_source ON data_flows(source_component_id);
CREATE INDEX IF NOT EXISTS idx_data_flows_target ON data_flows(target_component_id);

CREATE TABLE IF NOT EXISTS failure_modes (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  mode_name TEXT NOT NULL,
  failure_description TEXT NOT NULL,
  system_effect TEXT NOT NULL,
  detection_method TEXT NOT NULL,
  mitigation TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('critical', 'major', 'minor')),
  occurrence TEXT NOT NULL CHECK (occurrence IN ('high', 'medium', 'low')),
  status TEXT NOT NULL CHECK (status IN ('open', 'mitigated', 'accepted')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_failure_modes_component ON failure_modes(component_id, severity);
CREATE INDEX IF NOT EXISTS idx_failure_modes_status ON failure_modes(status);

CREATE TABLE IF NOT EXISTS verification_requirements (
  id TEXT PRIMARY KEY,
  entity_type TEXT NOT NULL CHECK (
    entity_type IN ('requirement', 'parameter', 'component', 'operating_mode', 'failure_mode', 'option')
  ),
  entity_id TEXT NOT NULL,
  verification_method TEXT NOT NULL CHECK (
    verification_method IN ('inspection', 'analysis', 'bench_test', 'field_test', 'simulation', 'review')
  ),
  acceptance_criteria TEXT NOT NULL,
  test_level TEXT NOT NULL CHECK (
    test_level IN ('component', 'subsystem', 'system', 'field', 'documentation')
  ),
  priority TEXT NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
  status TEXT NOT NULL CHECK (status IN ('planned', 'ready', 'blocked', 'complete')),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_verification_entity ON verification_requirements(entity_type, entity_id);

CREATE TABLE IF NOT EXISTS vendor_options (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL REFERENCES components(id) ON DELETE CASCADE,
  vendor TEXT NOT NULL,
  model TEXT NOT NULL,
  sku TEXT,
  option_status TEXT NOT NULL CHECK (option_status IN ('preferred', 'alternate', 'reference')),
  estimated_cost_usd REAL,
  price_basis TEXT NOT NULL CHECK (
    price_basis IN ('official_public_price', 'quote_required', 'engineering_estimate')
  ),
  lead_time_weeks REAL,
  source_id TEXT REFERENCES sources(id) ON DELETE SET NULL,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_vendor_options_component ON vendor_options(component_id, option_status);

CREATE TABLE IF NOT EXISTS procurement_risks (
  id TEXT PRIMARY KEY,
  vendor_option_id TEXT NOT NULL REFERENCES vendor_options(id) ON DELETE CASCADE,
  risk_level TEXT NOT NULL CHECK (risk_level IN ('critical', 'high', 'medium', 'low')),
  summary TEXT NOT NULL,
  mitigation TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('open', 'mitigated', 'accepted')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_procurement_risks_vendor ON procurement_risks(vendor_option_id, risk_level);

CREATE TABLE IF NOT EXISTS assumption_dimensions (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL,
  why_it_matters TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS assumption_values (
  id TEXT PRIMARY KEY,
  dimension_id TEXT NOT NULL REFERENCES assumption_dimensions(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  implications_summary TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata)),
  UNIQUE (dimension_id, name)
);

CREATE INDEX IF NOT EXISTS idx_assumption_values_dimension ON assumption_values(dimension_id);

CREATE TABLE IF NOT EXISTS usage_profiles (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  scale_band TEXT NOT NULL,
  fit_class TEXT NOT NULL CHECK (
    fit_class IN ('excellent', 'good', 'conditional', 'poor', 'architectural_misfit')
  ),
  description TEXT NOT NULL,
  primary_value_case TEXT NOT NULL,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_usage_profiles_fit ON usage_profiles(fit_class);

CREATE TABLE IF NOT EXISTS usage_profile_assumptions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  usage_profile_id TEXT NOT NULL REFERENCES usage_profiles(id) ON DELETE CASCADE,
  assumption_value_id TEXT NOT NULL REFERENCES assumption_values(id) ON DELETE CASCADE,
  emphasis TEXT NOT NULL CHECK (emphasis IN ('core', 'secondary', 'contextual')),
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata)),
  UNIQUE (usage_profile_id, assumption_value_id)
);

CREATE INDEX IF NOT EXISTS idx_usage_profile_assumptions_profile ON usage_profile_assumptions(usage_profile_id, emphasis);

CREATE TABLE IF NOT EXISTS usage_profile_impacts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  usage_profile_id TEXT NOT NULL REFERENCES usage_profiles(id) ON DELETE CASCADE,
  target_type TEXT NOT NULL CHECK (
    target_type IN ('parameter', 'option', 'component', 'operating_mode', 'requirement', 'vendor_option', 'subsystem')
  ),
  target_id TEXT NOT NULL,
  impact_type TEXT NOT NULL CHECK (
    impact_type IN ('increase', 'decrease', 'tighten', 'relax', 'add', 'remove', 'prefer', 'avoid', 'replace', 'gate', 'no_change')
  ),
  priority TEXT NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
  summary TEXT NOT NULL,
  rationale TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_usage_profile_impacts_profile ON usage_profile_impacts(usage_profile_id, priority);
CREATE INDEX IF NOT EXISTS idx_usage_profile_impacts_target ON usage_profile_impacts(target_type, target_id);

CREATE TABLE IF NOT EXISTS robot_variants (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  variant_class TEXT NOT NULL,
  baseline_relation TEXT NOT NULL CHECK (
    baseline_relation IN ('baseline', 'cost_reduced', 'environment_specialized', 'ruggedized', 'architectural_fork')
  ),
  description TEXT NOT NULL,
  architecture_summary TEXT NOT NULL,
  primary_use_case TEXT NOT NULL,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS variant_assumptions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  variant_id TEXT NOT NULL REFERENCES robot_variants(id) ON DELETE CASCADE,
  assumption_value_id TEXT NOT NULL REFERENCES assumption_values(id) ON DELETE CASCADE,
  relation_type TEXT NOT NULL CHECK (
    relation_type IN ('optimized_for', 'compatible_with', 'requires_site_support', 'poor_fit_for')
  ),
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata)),
  UNIQUE (variant_id, assumption_value_id, relation_type)
);

CREATE INDEX IF NOT EXISTS idx_variant_assumptions_variant ON variant_assumptions(variant_id, relation_type);

CREATE TABLE IF NOT EXISTS variant_profile_fit (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  variant_id TEXT NOT NULL REFERENCES robot_variants(id) ON DELETE CASCADE,
  usage_profile_id TEXT NOT NULL REFERENCES usage_profiles(id) ON DELETE CASCADE,
  fit_rating TEXT NOT NULL CHECK (
    fit_rating IN ('primary', 'good', 'conditional', 'poor', 'not_recommended')
  ),
  rationale TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata)),
  UNIQUE (variant_id, usage_profile_id)
);

CREATE INDEX IF NOT EXISTS idx_variant_profile_fit_variant ON variant_profile_fit(variant_id, fit_rating);
CREATE INDEX IF NOT EXISTS idx_variant_profile_fit_profile ON variant_profile_fit(usage_profile_id, fit_rating);

CREATE TABLE IF NOT EXISTS variant_design_changes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  variant_id TEXT NOT NULL REFERENCES robot_variants(id) ON DELETE CASCADE,
  target_type TEXT NOT NULL CHECK (
    target_type IN ('parameter', 'option', 'component', 'operating_mode', 'requirement', 'vendor_option', 'subsystem')
  ),
  target_id TEXT NOT NULL,
  change_type TEXT NOT NULL CHECK (
    change_type IN ('increase', 'decrease', 'tighten', 'relax', 'add', 'remove', 'prefer', 'avoid', 'replace', 'retain', 'gate')
  ),
  priority TEXT NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
  summary TEXT NOT NULL,
  rationale TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_variant_design_changes_variant ON variant_design_changes(variant_id, priority);
CREATE INDEX IF NOT EXISTS idx_variant_design_changes_target ON variant_design_changes(target_type, target_id);

CREATE TABLE IF NOT EXISTS variant_selection_rules (
  id TEXT PRIMARY KEY,
  recommended_variant_id TEXT NOT NULL REFERENCES robot_variants(id) ON DELETE CASCADE,
  baseline_variant_id TEXT REFERENCES robot_variants(id) ON DELETE SET NULL,
  rule_kind TEXT NOT NULL CHECK (
    rule_kind IN ('select', 'fork_from_baseline', 'reject_baseline')
  ),
  priority TEXT NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
  summary TEXT NOT NULL,
  rationale TEXT NOT NULL,
  consequence TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS variant_selection_rule_conditions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  rule_id TEXT NOT NULL REFERENCES variant_selection_rules(id) ON DELETE CASCADE,
  target_type TEXT NOT NULL CHECK (
    target_type IN ('assumption_value', 'usage_profile', 'variant')
  ),
  target_id TEXT NOT NULL,
  polarity TEXT NOT NULL CHECK (
    polarity IN ('must_have', 'must_not_have', 'prefer')
  ),
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE INDEX IF NOT EXISTS idx_variant_selection_rules_variant ON variant_selection_rules(recommended_variant_id, rule_kind);
CREATE INDEX IF NOT EXISTS idx_variant_selection_rule_conditions_rule ON variant_selection_rule_conditions(rule_id, polarity);

CREATE TABLE IF NOT EXISTS maturity_dimensions (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  focus_question TEXT NOT NULL,
  description TEXT NOT NULL,
  score_guidance TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata))
);

CREATE TABLE IF NOT EXISTS maturity_assessments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entity_type TEXT NOT NULL CHECK (entity_type IN ('usage_profile', 'variant')),
  entity_id TEXT NOT NULL,
  maturity_dimension_id TEXT NOT NULL REFERENCES maturity_dimensions(id) ON DELETE CASCADE,
  score INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
  confidence TEXT NOT NULL CHECK (confidence IN ('low', 'medium', 'high')),
  rationale TEXT NOT NULL,
  gating_items TEXT,
  next_step TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(metadata)),
  UNIQUE (entity_type, entity_id, maturity_dimension_id)
);

CREATE INDEX IF NOT EXISTS idx_maturity_assessments_entity ON maturity_assessments(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_maturity_assessments_dimension ON maturity_assessments(maturity_dimension_id, score);

-- ──────────────────────────────────────────────
-- updated_at triggers  (one per mutable table)
-- ──────────────────────────────────────────────

CREATE TRIGGER IF NOT EXISTS subsystems_updated AFTER UPDATE ON subsystems BEGIN
  UPDATE subsystems SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS sources_updated AFTER UPDATE ON sources BEGIN
  UPDATE sources SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS parameters_updated AFTER UPDATE ON parameters BEGIN
  UPDATE parameters SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS options_updated AFTER UPDATE ON options BEGIN
  UPDATE options SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS claims_updated AFTER UPDATE ON claims BEGIN
  UPDATE claims SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS tags_updated AFTER UPDATE ON tags BEGIN
  UPDATE tags SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS relations_updated AFTER UPDATE ON relations BEGIN
  UPDATE relations SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS components_updated AFTER UPDATE ON components BEGIN
  UPDATE components SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS component_dependencies_updated AFTER UPDATE ON component_dependencies BEGIN
  UPDATE component_dependencies SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS component_citations_updated AFTER UPDATE ON component_citations BEGIN
  UPDATE component_citations SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS review_findings_updated AFTER UPDATE ON review_findings BEGIN
  UPDATE review_findings SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS requirements_updated AFTER UPDATE ON requirements BEGIN
  UPDATE requirements SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS requirement_allocations_updated AFTER UPDATE ON requirement_allocations BEGIN
  UPDATE requirement_allocations SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS component_interfaces_updated AFTER UPDATE ON component_interfaces BEGIN
  UPDATE component_interfaces SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS operating_modes_updated AFTER UPDATE ON operating_modes BEGIN
  UPDATE operating_modes SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS operating_mode_components_updated AFTER UPDATE ON operating_mode_components BEGIN
  UPDATE operating_mode_components SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS power_budget_items_updated AFTER UPDATE ON power_budget_items BEGIN
  UPDATE power_budget_items SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS mass_budget_items_updated AFTER UPDATE ON mass_budget_items BEGIN
  UPDATE mass_budget_items SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS data_flows_updated AFTER UPDATE ON data_flows BEGIN
  UPDATE data_flows SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS failure_modes_updated AFTER UPDATE ON failure_modes BEGIN
  UPDATE failure_modes SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS verification_requirements_updated AFTER UPDATE ON verification_requirements BEGIN
  UPDATE verification_requirements SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS vendor_options_updated AFTER UPDATE ON vendor_options BEGIN
  UPDATE vendor_options SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS procurement_risks_updated AFTER UPDATE ON procurement_risks BEGIN
  UPDATE procurement_risks SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS assumption_dimensions_updated AFTER UPDATE ON assumption_dimensions BEGIN
  UPDATE assumption_dimensions SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS assumption_values_updated AFTER UPDATE ON assumption_values BEGIN
  UPDATE assumption_values SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS usage_profiles_updated AFTER UPDATE ON usage_profiles BEGIN
  UPDATE usage_profiles SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS usage_profile_assumptions_updated AFTER UPDATE ON usage_profile_assumptions BEGIN
  UPDATE usage_profile_assumptions SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS usage_profile_impacts_updated AFTER UPDATE ON usage_profile_impacts BEGIN
  UPDATE usage_profile_impacts SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS robot_variants_updated AFTER UPDATE ON robot_variants BEGIN
  UPDATE robot_variants SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS variant_assumptions_updated AFTER UPDATE ON variant_assumptions BEGIN
  UPDATE variant_assumptions SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS variant_profile_fit_updated AFTER UPDATE ON variant_profile_fit BEGIN
  UPDATE variant_profile_fit SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS variant_design_changes_updated AFTER UPDATE ON variant_design_changes BEGIN
  UPDATE variant_design_changes SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS variant_selection_rules_updated AFTER UPDATE ON variant_selection_rules BEGIN
  UPDATE variant_selection_rules SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS variant_selection_rule_conditions_updated AFTER UPDATE ON variant_selection_rule_conditions BEGIN
  UPDATE variant_selection_rule_conditions SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS maturity_dimensions_updated AFTER UPDATE ON maturity_dimensions BEGIN
  UPDATE maturity_dimensions SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

CREATE TRIGGER IF NOT EXISTS maturity_assessments_updated AFTER UPDATE ON maturity_assessments BEGIN
  UPDATE maturity_assessments SET updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = new.id;
END;

-- ──────────────────────────────────────────────
-- Full-text search (FTS5) virtual tables + sync triggers
-- ──────────────────────────────────────────────

CREATE VIRTUAL TABLE IF NOT EXISTS component_fts USING fts5(
  name,
  component_type,
  role_summary,
  description,
  content='components',
  content_rowid='rowid'
);

CREATE TRIGGER IF NOT EXISTS components_ai AFTER INSERT ON components BEGIN
  INSERT INTO component_fts(rowid, name, component_type, role_summary, description)
  VALUES (new.rowid, new.name, new.component_type, new.role_summary, new.description);
END;

CREATE TRIGGER IF NOT EXISTS components_ad AFTER DELETE ON components BEGIN
  INSERT INTO component_fts(component_fts, rowid, name, component_type, role_summary, description)
  VALUES ('delete', old.rowid, old.name, old.component_type, old.role_summary, old.description);
END;

CREATE TRIGGER IF NOT EXISTS components_au AFTER UPDATE ON components BEGIN
  INSERT INTO component_fts(component_fts, rowid, name, component_type, role_summary, description)
  VALUES ('delete', old.rowid, old.name, old.component_type, old.role_summary, old.description);
  INSERT INTO component_fts(rowid, name, component_type, role_summary, description)
  VALUES (new.rowid, new.name, new.component_type, new.role_summary, new.description);
END;

CREATE VIRTUAL TABLE IF NOT EXISTS parameter_fts USING fts5(
  name,
  rationale_summary,
  rationale_detail,
  content='parameters',
  content_rowid='rowid'
);

CREATE TRIGGER IF NOT EXISTS parameters_ai AFTER INSERT ON parameters BEGIN
  INSERT INTO parameter_fts(rowid, name, rationale_summary, rationale_detail)
  VALUES (new.rowid, new.name, new.rationale_summary, new.rationale_detail);
END;

CREATE TRIGGER IF NOT EXISTS parameters_ad AFTER DELETE ON parameters BEGIN
  INSERT INTO parameter_fts(parameter_fts, rowid, name, rationale_summary, rationale_detail)
  VALUES ('delete', old.rowid, old.name, old.rationale_summary, old.rationale_detail);
END;

CREATE TRIGGER IF NOT EXISTS parameters_au AFTER UPDATE ON parameters BEGIN
  INSERT INTO parameter_fts(parameter_fts, rowid, name, rationale_summary, rationale_detail)
  VALUES ('delete', old.rowid, old.name, old.rationale_summary, old.rationale_detail);
  INSERT INTO parameter_fts(rowid, name, rationale_summary, rationale_detail)
  VALUES (new.rowid, new.name, new.rationale_summary, new.rationale_detail);
END;

CREATE VIRTUAL TABLE IF NOT EXISTS option_fts USING fts5(
  name,
  category,
  attractiveness,
  rejection_reason,
  details,
  content='options',
  content_rowid='rowid'
);

CREATE TRIGGER IF NOT EXISTS options_ai AFTER INSERT ON options BEGIN
  INSERT INTO option_fts(rowid, name, category, attractiveness, rejection_reason, details)
  VALUES (new.rowid, new.name, new.category, new.attractiveness, new.rejection_reason, new.details);
END;

CREATE TRIGGER IF NOT EXISTS options_ad AFTER DELETE ON options BEGIN
  INSERT INTO option_fts(option_fts, rowid, name, category, attractiveness, rejection_reason, details)
  VALUES ('delete', old.rowid, old.name, old.category, old.attractiveness, old.rejection_reason, old.details);
END;

CREATE TRIGGER IF NOT EXISTS options_au AFTER UPDATE ON options BEGIN
  INSERT INTO option_fts(option_fts, rowid, name, category, attractiveness, rejection_reason, details)
  VALUES ('delete', old.rowid, old.name, old.category, old.attractiveness, old.rejection_reason, old.details);
  INSERT INTO option_fts(rowid, name, category, attractiveness, rejection_reason, details)
  VALUES (new.rowid, new.name, new.category, new.attractiveness, new.rejection_reason, new.details);
END;

CREATE VIRTUAL TABLE IF NOT EXISTS claim_fts USING fts5(
  text,
  claim_type,
  content='claims',
  content_rowid='rowid'
);

CREATE TRIGGER IF NOT EXISTS claims_ai AFTER INSERT ON claims BEGIN
  INSERT INTO claim_fts(rowid, text, claim_type)
  VALUES (new.rowid, new.text, new.claim_type);
END;

CREATE TRIGGER IF NOT EXISTS claims_ad AFTER DELETE ON claims BEGIN
  INSERT INTO claim_fts(claim_fts, rowid, text, claim_type)
  VALUES ('delete', old.rowid, old.text, old.claim_type);
END;

CREATE TRIGGER IF NOT EXISTS claims_au AFTER UPDATE ON claims BEGIN
  INSERT INTO claim_fts(claim_fts, rowid, text, claim_type)
  VALUES ('delete', old.rowid, old.text, old.claim_type);
  INSERT INTO claim_fts(rowid, text, claim_type)
  VALUES (new.rowid, new.text, new.claim_type);
END;

CREATE VIRTUAL TABLE IF NOT EXISTS review_finding_fts USING fts5(
  summary,
  detail,
  resolution,
  content='review_findings',
  content_rowid='rowid'
);

CREATE TRIGGER IF NOT EXISTS review_findings_ai AFTER INSERT ON review_findings BEGIN
  INSERT INTO review_finding_fts(rowid, summary, detail, resolution)
  VALUES (new.rowid, new.summary, new.detail, new.resolution);
END;

CREATE TRIGGER IF NOT EXISTS review_findings_ad AFTER DELETE ON review_findings BEGIN
  INSERT INTO review_finding_fts(review_finding_fts, rowid, summary, detail, resolution)
  VALUES ('delete', old.rowid, old.summary, old.detail, old.resolution);
END;

CREATE TRIGGER IF NOT EXISTS review_findings_au AFTER UPDATE ON review_findings BEGIN
  INSERT INTO review_finding_fts(review_finding_fts, rowid, summary, detail, resolution)
  VALUES ('delete', old.rowid, old.summary, old.detail, old.resolution);
  INSERT INTO review_finding_fts(rowid, summary, detail, resolution)
  VALUES (new.rowid, new.summary, new.detail, new.resolution);
END;

-- ──────────────────────────────────────────────
-- Views
-- ──────────────────────────────────────────────

CREATE VIEW IF NOT EXISTS parameter_with_subsystem AS
SELECT
  p.id,
  p.name,
  s.name AS subsystem_name,
  p.unit,
  p.minimum_text,
  p.recommended_text,
  p.maximum_text,
  p.minimum_numeric,
  p.recommended_low_numeric,
  p.recommended_high_numeric,
  p.maximum_numeric,
  p.rationale_summary,
  p.rationale_detail,
  p.status
FROM parameters p
JOIN subsystems s ON s.id = p.subsystem_id;

CREATE VIEW IF NOT EXISTS option_with_subsystem AS
SELECT
  o.id,
  o.name,
  s.name AS subsystem_name,
  o.category,
  o.status,
  o.attractiveness,
  o.rejection_reason,
  o.details
FROM options o
JOIN subsystems s ON s.id = o.subsystem_id;

CREATE VIEW IF NOT EXISTS component_dependency_view AS
SELECT
  c.id AS component_id,
  c.name AS component_name,
  c.subsystem_id,
  d.dependency_type,
  d.depends_on_type,
  d.depends_on_id,
  d.criticality,
  d.rationale
FROM components c
JOIN component_dependencies d ON d.component_id = c.id;

CREATE VIEW IF NOT EXISTS component_dependency_resolved AS
SELECT
  c.id AS component_id,
  c.name AS component_name,
  c.subsystem_id AS component_subsystem_id,
  d.dependency_type,
  d.depends_on_type,
  d.depends_on_id,
  CASE
    WHEN d.depends_on_type = 'component' THEN (SELECT name FROM components dc WHERE dc.id = d.depends_on_id)
    WHEN d.depends_on_type = 'parameter' THEN (SELECT name FROM parameters dp WHERE dp.id = d.depends_on_id)
    WHEN d.depends_on_type = 'subsystem' THEN (SELECT name FROM subsystems ds WHERE ds.id = d.depends_on_id)
  END AS depends_on_name,
  d.criticality,
  d.rationale
FROM components c
JOIN component_dependencies d ON d.component_id = c.id;

CREATE VIEW IF NOT EXISTS unresolved_component_dependencies AS
SELECT
  d.id,
  d.component_id,
  d.dependency_type,
  d.depends_on_type,
  d.depends_on_id,
  d.criticality,
  d.rationale
FROM component_dependencies d
WHERE
  (d.depends_on_type = 'component' AND NOT EXISTS (
    SELECT 1 FROM components c WHERE c.id = d.depends_on_id
  ))
  OR
  (d.depends_on_type = 'parameter' AND NOT EXISTS (
    SELECT 1 FROM parameters p WHERE p.id = d.depends_on_id
  ))
  OR
  (d.depends_on_type = 'subsystem' AND NOT EXISTS (
    SELECT 1 FROM subsystems s WHERE s.id = d.depends_on_id
  ));

CREATE VIEW IF NOT EXISTS critical_component_dependencies AS
SELECT *
FROM component_dependency_resolved
WHERE criticality = 'critical';

CREATE VIEW IF NOT EXISTS open_review_findings AS
SELECT
  rf.id,
  rf.entity_type,
  rf.entity_id,
  rf.finding_type,
  rf.severity,
  rf.summary,
  rf.detail,
  rf.status
FROM review_findings rf
WHERE rf.status = 'open'
ORDER BY
  CASE rf.severity
    WHEN 'critical' THEN 1
    WHEN 'major' THEN 2
    WHEN 'minor' THEN 3
    WHEN 'info' THEN 4
  END;

CREATE VIEW IF NOT EXISTS requirement_traceability AS
SELECT
  r.id AS requirement_id,
  r.title AS requirement_title,
  r.priority,
  r.status AS requirement_status,
  ra.relation_type,
  ra.target_type,
  ra.target_id,
  CASE
    WHEN ra.target_type = 'parameter' THEN (SELECT name FROM parameters p WHERE p.id = ra.target_id)
    WHEN ra.target_type = 'option' THEN (SELECT name FROM options o WHERE o.id = ra.target_id)
    WHEN ra.target_type = 'component' THEN (SELECT name FROM components c WHERE c.id = ra.target_id)
    WHEN ra.target_type = 'source' THEN (SELECT title FROM sources s WHERE s.id = ra.target_id)
    WHEN ra.target_type = 'review_finding' THEN (SELECT summary FROM review_findings rf WHERE rf.id = ra.target_id)
    WHEN ra.target_type = 'operating_mode' THEN (SELECT name FROM operating_modes om WHERE om.id = ra.target_id)
    WHEN ra.target_type = 'verification_requirement' THEN (SELECT acceptance_criteria FROM verification_requirements vr WHERE vr.id = ra.target_id)
    WHEN ra.target_type = 'vendor_option' THEN (SELECT vendor || ' ' || model FROM vendor_options vo WHERE vo.id = ra.target_id)
    WHEN ra.target_type = 'failure_mode' THEN (SELECT mode_name FROM failure_modes fm WHERE fm.id = ra.target_id)
    WHEN ra.target_type = 'subsystem' THEN (SELECT name FROM subsystems ss WHERE ss.id = ra.target_id)
    WHEN ra.target_type = 'claim' THEN (SELECT text FROM claims cl WHERE cl.id = ra.target_id)
  END AS target_name,
  ra.note
FROM requirements r
JOIN requirement_allocations ra ON ra.requirement_id = r.id;

CREATE VIEW IF NOT EXISTS component_power_rollup AS
SELECT
  c.id AS component_id,
  c.name AS component_name,
  ROUND(COALESCE(SUM(p.average_w), 0), 2) AS total_average_w,
  ROUND(COALESCE(MAX(p.peak_w), 0), 2) AS max_peak_w
FROM components c
LEFT JOIN power_budget_items p ON p.component_id = c.id
GROUP BY c.id, c.name;

CREATE VIEW IF NOT EXISTS component_mass_rollup AS
SELECT
  c.id AS component_id,
  c.name AS component_name,
  ROUND(COALESCE(SUM(m.mass_kg), 0), 3) AS total_mass_kg
FROM components c
LEFT JOIN mass_budget_items m ON m.component_id = c.id
GROUP BY c.id, c.name;

CREATE VIEW IF NOT EXISTS unresolved_requirement_allocations AS
SELECT
  ra.id,
  ra.requirement_id,
  ra.relation_type,
  ra.target_type,
  ra.target_id,
  ra.note
FROM requirement_allocations ra
WHERE
  (ra.target_type = 'parameter' AND NOT EXISTS (SELECT 1 FROM parameters p WHERE p.id = ra.target_id))
  OR
  (ra.target_type = 'option' AND NOT EXISTS (SELECT 1 FROM options o WHERE o.id = ra.target_id))
  OR
  (ra.target_type = 'component' AND NOT EXISTS (SELECT 1 FROM components c WHERE c.id = ra.target_id))
  OR
  (ra.target_type = 'source' AND NOT EXISTS (SELECT 1 FROM sources s WHERE s.id = ra.target_id))
  OR
  (ra.target_type = 'review_finding' AND NOT EXISTS (SELECT 1 FROM review_findings rf WHERE rf.id = ra.target_id))
  OR
  (ra.target_type = 'operating_mode' AND NOT EXISTS (SELECT 1 FROM operating_modes om WHERE om.id = ra.target_id))
  OR
  (ra.target_type = 'verification_requirement' AND NOT EXISTS (SELECT 1 FROM verification_requirements vr WHERE vr.id = ra.target_id))
  OR
  (ra.target_type = 'vendor_option' AND NOT EXISTS (SELECT 1 FROM vendor_options vo WHERE vo.id = ra.target_id))
  OR
  (ra.target_type = 'failure_mode' AND NOT EXISTS (SELECT 1 FROM failure_modes fm WHERE fm.id = ra.target_id))
  OR
  (ra.target_type = 'subsystem' AND NOT EXISTS (SELECT 1 FROM subsystems ss WHERE ss.id = ra.target_id))
  OR
  (ra.target_type = 'claim' AND NOT EXISTS (SELECT 1 FROM claims cl WHERE cl.id = ra.target_id));

CREATE VIEW IF NOT EXISTS open_procurement_risks AS
SELECT
  pr.id,
  pr.risk_level,
  vo.vendor,
  vo.model,
  pr.summary,
  pr.mitigation
FROM procurement_risks pr
JOIN vendor_options vo ON vo.id = pr.vendor_option_id
WHERE pr.status = 'open'
ORDER BY
  CASE pr.risk_level
    WHEN 'critical' THEN 1
    WHEN 'high' THEN 2
    WHEN 'medium' THEN 3
    WHEN 'low' THEN 4
  END,
  pr.id;

CREATE VIEW IF NOT EXISTS usage_profile_assumption_summary AS
SELECT
  up.id AS usage_profile_id,
  up.name AS usage_profile_name,
  up.fit_class,
  ad.id AS dimension_id,
  ad.name AS dimension_name,
  av.id AS assumption_value_id,
  av.name AS assumption_value_name,
  upa.emphasis,
  upa.note
FROM usage_profiles up
JOIN usage_profile_assumptions upa ON upa.usage_profile_id = up.id
JOIN assumption_values av ON av.id = upa.assumption_value_id
JOIN assumption_dimensions ad ON ad.id = av.dimension_id;

CREATE VIEW IF NOT EXISTS usage_profile_impact_resolved AS
SELECT
  up.id AS usage_profile_id,
  up.name AS usage_profile_name,
  up.fit_class,
  ui.id AS impact_id,
  ui.target_type,
  ui.target_id,
  ui.impact_type,
  ui.priority,
  CASE
    WHEN ui.target_type = 'parameter' THEN (SELECT name FROM parameters p WHERE p.id = ui.target_id)
    WHEN ui.target_type = 'option' THEN (SELECT name FROM options o WHERE o.id = ui.target_id)
    WHEN ui.target_type = 'component' THEN (SELECT name FROM components c WHERE c.id = ui.target_id)
    WHEN ui.target_type = 'operating_mode' THEN (SELECT name FROM operating_modes om WHERE om.id = ui.target_id)
    WHEN ui.target_type = 'requirement' THEN (SELECT title FROM requirements r WHERE r.id = ui.target_id)
    WHEN ui.target_type = 'vendor_option' THEN (SELECT vendor || ' ' || model FROM vendor_options vo WHERE vo.id = ui.target_id)
    WHEN ui.target_type = 'subsystem' THEN (SELECT name FROM subsystems s WHERE s.id = ui.target_id)
  END AS target_name,
  ui.summary,
  ui.rationale
FROM usage_profiles up
JOIN usage_profile_impacts ui ON ui.usage_profile_id = up.id;

CREATE VIEW IF NOT EXISTS unresolved_usage_profile_impacts AS
SELECT
  ui.id,
  ui.usage_profile_id,
  ui.target_type,
  ui.target_id,
  ui.impact_type,
  ui.priority,
  ui.summary
FROM usage_profile_impacts ui
WHERE
  (ui.target_type = 'parameter' AND NOT EXISTS (SELECT 1 FROM parameters p WHERE p.id = ui.target_id))
  OR
  (ui.target_type = 'option' AND NOT EXISTS (SELECT 1 FROM options o WHERE o.id = ui.target_id))
  OR
  (ui.target_type = 'component' AND NOT EXISTS (SELECT 1 FROM components c WHERE c.id = ui.target_id))
  OR
  (ui.target_type = 'operating_mode' AND NOT EXISTS (SELECT 1 FROM operating_modes om WHERE om.id = ui.target_id))
  OR
  (ui.target_type = 'requirement' AND NOT EXISTS (SELECT 1 FROM requirements r WHERE r.id = ui.target_id))
  OR
  (ui.target_type = 'vendor_option' AND NOT EXISTS (SELECT 1 FROM vendor_options vo WHERE vo.id = ui.target_id))
  OR
  (ui.target_type = 'subsystem' AND NOT EXISTS (SELECT 1 FROM subsystems s WHERE s.id = ui.target_id));

CREATE VIEW IF NOT EXISTS variant_assumption_summary AS
SELECT
  rv.id AS variant_id,
  rv.name AS variant_name,
  rv.variant_class,
  va.relation_type,
  ad.id AS dimension_id,
  ad.name AS dimension_name,
  av.id AS assumption_value_id,
  av.name AS assumption_value_name,
  va.note
FROM robot_variants rv
JOIN variant_assumptions va ON va.variant_id = rv.id
JOIN assumption_values av ON av.id = va.assumption_value_id
JOIN assumption_dimensions ad ON ad.id = av.dimension_id;

CREATE VIEW IF NOT EXISTS variant_profile_fit_resolved AS
SELECT
  rv.id AS variant_id,
  rv.name AS variant_name,
  rv.variant_class,
  up.id AS usage_profile_id,
  up.name AS usage_profile_name,
  up.fit_class AS profile_fit_class,
  vpf.fit_rating,
  vpf.rationale
FROM robot_variants rv
JOIN variant_profile_fit vpf ON vpf.variant_id = rv.id
JOIN usage_profiles up ON up.id = vpf.usage_profile_id;

CREATE VIEW IF NOT EXISTS variant_design_change_resolved AS
SELECT
  rv.id AS variant_id,
  rv.name AS variant_name,
  rv.variant_class,
  vdc.id AS change_id,
  vdc.target_type,
  vdc.target_id,
  vdc.change_type,
  vdc.priority,
  CASE
    WHEN vdc.target_type = 'parameter' THEN (SELECT name FROM parameters p WHERE p.id = vdc.target_id)
    WHEN vdc.target_type = 'option' THEN (SELECT name FROM options o WHERE o.id = vdc.target_id)
    WHEN vdc.target_type = 'component' THEN (SELECT name FROM components c WHERE c.id = vdc.target_id)
    WHEN vdc.target_type = 'operating_mode' THEN (SELECT name FROM operating_modes om WHERE om.id = vdc.target_id)
    WHEN vdc.target_type = 'requirement' THEN (SELECT title FROM requirements r WHERE r.id = vdc.target_id)
    WHEN vdc.target_type = 'vendor_option' THEN (SELECT vendor || ' ' || model FROM vendor_options vo WHERE vo.id = vdc.target_id)
    WHEN vdc.target_type = 'subsystem' THEN (SELECT name FROM subsystems s WHERE s.id = vdc.target_id)
  END AS target_name,
  vdc.summary,
  vdc.rationale
FROM robot_variants rv
JOIN variant_design_changes vdc ON vdc.variant_id = rv.id;

CREATE VIEW IF NOT EXISTS unresolved_variant_design_changes AS
SELECT
  vdc.id,
  vdc.variant_id,
  vdc.target_type,
  vdc.target_id,
  vdc.change_type,
  vdc.priority,
  vdc.summary
FROM variant_design_changes vdc
WHERE
  (vdc.target_type = 'parameter' AND NOT EXISTS (SELECT 1 FROM parameters p WHERE p.id = vdc.target_id))
  OR
  (vdc.target_type = 'option' AND NOT EXISTS (SELECT 1 FROM options o WHERE o.id = vdc.target_id))
  OR
  (vdc.target_type = 'component' AND NOT EXISTS (SELECT 1 FROM components c WHERE c.id = vdc.target_id))
  OR
  (vdc.target_type = 'operating_mode' AND NOT EXISTS (SELECT 1 FROM operating_modes om WHERE om.id = vdc.target_id))
  OR
  (vdc.target_type = 'requirement' AND NOT EXISTS (SELECT 1 FROM requirements r WHERE r.id = vdc.target_id))
  OR
  (vdc.target_type = 'vendor_option' AND NOT EXISTS (SELECT 1 FROM vendor_options vo WHERE vo.id = vdc.target_id))
  OR
  (vdc.target_type = 'subsystem' AND NOT EXISTS (SELECT 1 FROM subsystems s WHERE s.id = vdc.target_id));

CREATE VIEW IF NOT EXISTS variant_selection_rule_summary AS
SELECT
  vsr.id AS rule_id,
  vsr.rule_kind,
  vsr.priority,
  rv.id AS recommended_variant_id,
  rv.name AS recommended_variant_name,
  base.id AS baseline_variant_id,
  base.name AS baseline_variant_name,
  vsrc.target_type,
  vsrc.target_id,
  vsrc.polarity,
  CASE
    WHEN vsrc.target_type = 'assumption_value' THEN (SELECT name FROM assumption_values av WHERE av.id = vsrc.target_id)
    WHEN vsrc.target_type = 'usage_profile' THEN (SELECT name FROM usage_profiles up WHERE up.id = vsrc.target_id)
    WHEN vsrc.target_type = 'variant' THEN (SELECT name FROM robot_variants rv2 WHERE rv2.id = vsrc.target_id)
  END AS target_name,
  vsrc.note,
  vsr.summary,
  vsr.consequence
FROM variant_selection_rules vsr
JOIN robot_variants rv ON rv.id = vsr.recommended_variant_id
LEFT JOIN robot_variants base ON base.id = vsr.baseline_variant_id
JOIN variant_selection_rule_conditions vsrc ON vsrc.rule_id = vsr.id;

CREATE VIEW IF NOT EXISTS unresolved_variant_selection_rule_conditions AS
SELECT
  vsrc.id,
  vsrc.rule_id,
  vsrc.target_type,
  vsrc.target_id,
  vsrc.polarity,
  vsrc.note
FROM variant_selection_rule_conditions vsrc
WHERE
  (vsrc.target_type = 'assumption_value' AND NOT EXISTS (SELECT 1 FROM assumption_values av WHERE av.id = vsrc.target_id))
  OR
  (vsrc.target_type = 'usage_profile' AND NOT EXISTS (SELECT 1 FROM usage_profiles up WHERE up.id = vsrc.target_id))
  OR
  (vsrc.target_type = 'variant' AND NOT EXISTS (SELECT 1 FROM robot_variants rv WHERE rv.id = vsrc.target_id));

CREATE VIEW IF NOT EXISTS maturity_assessment_resolved AS
SELECT
  ma.id,
  ma.entity_type,
  ma.entity_id,
  CASE
    WHEN ma.entity_type = 'usage_profile' THEN (SELECT name FROM usage_profiles up WHERE up.id = ma.entity_id)
    WHEN ma.entity_type = 'variant' THEN (SELECT name FROM robot_variants rv WHERE rv.id = ma.entity_id)
  END AS entity_name,
  md.id AS maturity_dimension_id,
  md.name AS maturity_dimension_name,
  md.focus_question,
  ma.score,
  CASE ma.score
    WHEN 5 THEN 'validated'
    WHEN 4 THEN 'build_ready'
    WHEN 3 THEN 'architected'
    WHEN 2 THEN 'framed'
    ELSE 'exploratory'
  END AS score_band,
  ma.confidence,
  ma.rationale,
  ma.gating_items,
  ma.next_step
FROM maturity_assessments ma
JOIN maturity_dimensions md ON md.id = ma.maturity_dimension_id;

CREATE VIEW IF NOT EXISTS entity_maturity_summary AS
SELECT
  ma.entity_type,
  ma.entity_id,
  CASE
    WHEN ma.entity_type = 'usage_profile' THEN (SELECT name FROM usage_profiles up WHERE up.id = ma.entity_id)
    WHEN ma.entity_type = 'variant' THEN (SELECT name FROM robot_variants rv WHERE rv.id = ma.entity_id)
  END AS entity_name,
  ROUND(AVG(ma.score), 2) AS average_score,
  MIN(ma.score) AS minimum_score,
  MAX(CASE WHEN ma.maturity_dimension_id = 'md_concept' THEN ma.score END) AS concept_score,
  MAX(CASE WHEN ma.maturity_dimension_id = 'md_architecture' THEN ma.score END) AS architecture_score,
  MAX(CASE WHEN ma.maturity_dimension_id = 'md_verification' THEN ma.score END) AS verification_score,
  MAX(CASE WHEN ma.maturity_dimension_id = 'md_procurement' THEN ma.score END) AS procurement_score,
  MAX(CASE WHEN ma.maturity_dimension_id = 'md_deployment' THEN ma.score END) AS deployment_score,
  CASE
    WHEN AVG(ma.score) >= 4.5 THEN 'validated'
    WHEN AVG(ma.score) >= 3.5 THEN 'build_ready'
    WHEN AVG(ma.score) >= 2.5 THEN 'architected'
    WHEN AVG(ma.score) >= 1.5 THEN 'framed'
    ELSE 'exploratory'
  END AS overall_band,
  (
    SELECT group_concat(md2.name, ', ')
    FROM maturity_assessments ma2
    JOIN maturity_dimensions md2 ON md2.id = ma2.maturity_dimension_id
    WHERE ma2.entity_type = ma.entity_type
      AND ma2.entity_id = ma.entity_id
      AND ma2.score = (
        SELECT MIN(ma3.score)
        FROM maturity_assessments ma3
        WHERE ma3.entity_type = ma.entity_type
          AND ma3.entity_id = ma.entity_id
      )
  ) AS limiting_dimensions
FROM maturity_assessments ma
GROUP BY ma.entity_type, ma.entity_id;

CREATE VIEW IF NOT EXISTS unresolved_maturity_assessments AS
SELECT
  ma.id,
  ma.entity_type,
  ma.entity_id,
  ma.maturity_dimension_id,
  ma.score,
  ma.confidence
FROM maturity_assessments ma
WHERE
  NOT EXISTS (SELECT 1 FROM maturity_dimensions md WHERE md.id = ma.maturity_dimension_id)
  OR
  (ma.entity_type = 'usage_profile' AND NOT EXISTS (SELECT 1 FROM usage_profiles up WHERE up.id = ma.entity_id))
  OR
  (ma.entity_type = 'variant' AND NOT EXISTS (SELECT 1 FROM robot_variants rv WHERE rv.id = ma.entity_id));
