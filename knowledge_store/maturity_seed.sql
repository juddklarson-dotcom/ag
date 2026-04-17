BEGIN;

-- ──────────────────────────────────────────────
-- Additional sources for hardening + build readiness
-- ──────────────────────────────────────────────

INSERT INTO sources (id, title, url, publisher, source_type, accessed_date, notes) VALUES
('R39', 'RealSense completes spinout from Intel', 'https://realsenseai.com/news-insights/news/realsense-completes-spin-out-from-intel-raises-50-million-to-accelerate-ai-powered-vision-for-robotics-and-biometrics/', 'RealSense', 'news', '2026-04-15', 'Confirms RealSense became an independent company on 2025-07-11.'),
('R40', 'ISO 18497-1:2024 Machine design principles and vocabulary', 'https://www.iso.org/standard/82684.html', 'ISO', 'standard', '2026-04-15', 'Part 1 of the 2024 ISO 18497 series.'),
('R41', 'ISO 18497-2:2024 Design principles for obstacle protection systems', 'https://www.iso.org/standard/82686.html', 'ISO', 'standard', '2026-04-15', 'Part 2 of the 2024 ISO 18497 series.'),
('R42', 'ISO 18497-3:2024 Autonomous operating zones', 'https://www.iso.org/standard/82687.html', 'ISO', 'standard', '2026-04-15', 'Part 3 of the 2024 ISO 18497 series.'),
('R43', 'ISO 18497-4:2024 Verification methods and validation principles', 'https://www.iso.org/standard/82688.html', 'ISO', 'standard', '2026-04-15', 'Part 4 of the 2024 ISO 18497 series.'),
('R44', 'Clearpath blog: How to Choose the Best Clearpath Platform For Your Project', 'https://clearpathrobotics.com/blog/2026/01/how-to-choose-the-best-clearpath-platform-for-your-project/', 'Clearpath Robotics', 'blog', '2026-04-15', 'Shows a broader 4-12 hour runtime range for Husky platform family.'),
('R45', 'RealSense and NVIDIA collaborate; D555 announced', 'https://www.realsenseai.com/news-insights/news/realsense-and-nvidia-collaborate-to-usher-in-the-age-of-physical-ai/', 'RealSense', 'news', '2026-04-15', 'Introduces D555 as an emerging successor camera option.'),
('R46', 'Luxonis OAK-D Pro PoE product page', 'https://shop.luxonis.com/products/oak-d-pro-poe', 'Luxonis', 'product', '2026-04-15', 'Public pricing for PoE ruggedized OAK-D Pro variant.')
;

UPDATE sources
SET notes = COALESCE(notes || ' ', '') || 'Current supplier is the independent RealSense company after the 2025 spinout.'
WHERE id = 'R19';

-- ──────────────────────────────────────────────
-- Canonical hardening updates from review
-- ──────────────────────────────────────────────

UPDATE parameters
SET rationale_detail = 'Current Naio OZ materials emphasize up to 8 hours of operation and task suitability more than a stable public top-speed figure. Transit speed here is therefore derived primarily from practical garden safety, Husky-style outdoor UGV upper bounds, and path geometry rather than a brittle single-product speed anchor.'
WHERE id = 'param_transit_speed';

UPDATE parameters
SET rationale_detail = 'Comparing farm-ng Amiga installed energy, Husky-class outdoor UGV battery options, and manipulator power anchors such as UR5e suggests that a mobile manipulator in this class will often average hundreds of watts. The recommendation intentionally relies more on explicit subsystem power budgeting than on any single published runtime triplet from a reference UGV.'
WHERE id = 'param_battery_energy';

UPDATE parameters
SET rationale_detail = 'Kinova Gen3 documentation should be read carefully: both 6 DoF and 7 DoF variants list 2.0 kg full-range continuous and 4.0 kg mid-range continuous payload in the 2024 one-pager. The requirement here is written to preserve that distinction explicitly and avoid over-generalizing the 4 kg figure to full reach.'
WHERE id = 'param_full_reach_payload';

UPDATE parameters
SET rationale_detail = 'Kinova Gen3 documentation should be read carefully: both 6 DoF and 7 DoF variants list 2.0 kg full-range continuous and 4.0 kg mid-range continuous payload in the 2024 one-pager. The mid-range payload target uses that 4 kg anchor while keeping full-reach continuous payload lower.'
WHERE id = 'param_mid_range_payload';

UPDATE parameters
SET rationale_summary = 'Safety references should now use the 2024 four-part ISO 18497 series rather than only the 2018 single-document edition.',
    rationale_detail = 'For autonomous agricultural machinery, obstacle protection, operating zones, and validation methods are now split across ISO 18497-1 through ISO 18497-4:2024. Safety architecture and verification planning should trace to those parts explicitly.'
WHERE id = 'param_ip_rating';

INSERT INTO citations (entity_type, entity_id, source_id, note) VALUES
('subsystem', 'safety', 'R40', 'Updated safety reference: machine design principles and vocabulary.'),
('subsystem', 'safety', 'R41', 'Updated safety reference: obstacle protection systems.'),
('subsystem', 'safety', 'R42', 'Updated safety reference: autonomous operating zones.'),
('subsystem', 'safety', 'R43', 'Updated safety reference: verification and validation principles.');

INSERT INTO component_citations (component_id, source_id, note) VALUES
('comp_wrist_depth', 'R39', 'Supplier continuity note: RealSense is now an independent company.'),
('comp_wrist_depth', 'R45', 'D555 represents an emerging successor path for close-range depth sensing.'),
('comp_safety_lidar', 'R41', 'Obstacle protection systems standard is directly relevant to safety lidar design and validation.');

UPDATE review_findings
SET status = 'resolved',
    resolution = 'Removed the exact 1.8 km/h anchor from the canonical parameter rationale. Current canonical transit-speed guidance no longer depends on a disputed single-product top-speed figure.'
WHERE id = 'rf_naio_speed';

UPDATE review_findings
SET status = 'resolved',
    resolution = 'Canonical battery-energy rationale now relies on explicit subsystem power budgeting rather than a disputed Husky runtime triplet. Current Clearpath materials show multiple public runtime figures depending on page and package context.'
WHERE id = 'rf_husky_runtime';

UPDATE review_findings
SET status = 'resolved',
    resolution = 'Payload rationale now explicitly distinguishes Kinova full-range continuous and mid-range continuous figures and avoids ambiguous interpretation.'
WHERE id = 'rf_kinova_payload';

UPDATE review_findings
SET status = 'resolved',
    resolution = 'Added the 2024 four-part ISO 18497 series as explicit sources and linked them into the safety subsystem.'
WHERE id = 'rf_iso_18497';

UPDATE review_findings
SET status = 'resolved',
    resolution = 'Added RealSense spinout and D555 sources. The camera remains a reference option, but supplier continuity is now represented accurately.'
WHERE id = 'rf_realsense_supplier';

-- ──────────────────────────────────────────────
-- Requirements + traceability
-- ──────────────────────────────────────────────

INSERT INTO requirements (id, title, category, statement, priority, status, rationale) VALUES
('req_path_fit', 'Path-fit transport envelope', 'geometry', 'The robot shall traverse permanent garden paths as narrow as 0.61 m while maintaining practical operational clearance.', 'critical', 'active', 'Path fit is the central geometric constraint of the concept.'),
('req_low_soil_impact', 'Low soil impact on paths and beds', 'mobility', 'The robot shall keep normal operating path ground pressure at or below the defined low-impact target band and shall avoid routine bed travel.', 'critical', 'active', 'Permanent-bed systems are designed around compaction avoidance.'),
('req_bed_coverage', 'Bed access from path edges', 'manipulation', 'The robot shall reach the effective working zone of common 0.76-1.22 m beds from adjacent paths without driving onto the beds.', 'critical', 'active', 'Path-first operation only works if the manipulator can service the target growing area.'),
('req_delicate_harvest', 'Delicate produce handling', 'end_effector', 'The harvest tool shall handle delicate produce with force control suitable for low-damage harvest.', 'critical', 'active', 'Produce damage is a primary failure mode for a harvest robot.'),
('req_half_day_runtime', 'Useful half-day runtime', 'power', 'The robot shall provide a useful half-day of mixed work before recharge or battery swap under nominal mission conditions.', 'critical', 'active', 'A robot that requires constant charging cannot reduce labor effectively.'),
('req_shared_space_safety', 'Shared-space human safety', 'safety', 'The robot shall support safe shared-space operation with humans through reduced-speed behavior, protective sensing, and hard-stop capability.', 'critical', 'active', 'This robot is intended to work around gardeners, not in fenced industrial cells.'),
('req_navigation_repeatability', 'Repeatable navigation and pose estimation', 'navigation', 'The navigation stack shall support repeatable route execution and reliable close-range manipulation setup in open-sky and partially occluded conditions.', 'high', 'active', 'Precision care and harvest depend on repeatable pathing and local approach quality.'),
('req_weather_resilience', 'Outdoor weather resilience', 'safety', 'The system shall maintain operation or protected stow behavior under dust, splash, mud, and normal outdoor garden exposure.', 'high', 'active', 'Field robots fail quickly if environmental protection is weak.'),
('req_supervised_deployment', 'Supervised-first deployment posture', 'autonomy', 'Harvest and care autonomy shall default to supervised deployment until site-specific validation demonstrates safe reliable unsupervised operation.', 'high', 'active', 'Current state of the art is not robust enough for broad unattended use in mixed gardens.'),
('req_modular_tooling', 'Modular multi-task tooling', 'end_effector', 'The architecture shall support rapid swapping between harvest, weeding, and treatment tooling without redesigning the base robot.', 'high', 'active', 'A general-purpose garden robot must support multiple seasonal tasks.');

INSERT INTO requirement_allocations (requirement_id, relation_type, target_type, target_id, note) VALUES
('req_path_fit', 'derived_from', 'parameter', 'param_path_width', 'Path width assumption creates the geometry envelope.'),
('req_path_fit', 'satisfied_by', 'parameter', 'param_transport_width', 'Transport width parameter implements the path-fit requirement.'),
('req_path_fit', 'implemented_by', 'component', 'comp_mobile_base', 'The mobile base must physically fit the paths.'),
('req_path_fit', 'verified_by', 'verification_requirement', 'vr_path_fit_measurement', 'Path-fit is verified through physical envelope measurement.'),

('req_low_soil_impact', 'derived_from', 'parameter', 'param_ground_pressure', 'Ground pressure defines the measurable target.'),
('req_low_soil_impact', 'implemented_by', 'component', 'comp_wheel_modules', 'Contact patch and tire selection drive soil impact.'),
('req_low_soil_impact', 'implemented_by', 'component', 'comp_stability_stance', 'Stance and load distribution affect path pressure.'),
('req_low_soil_impact', 'verified_by', 'verification_requirement', 'vr_ground_pressure_test', 'Ground pressure is verified on representative surfaces.'),

('req_bed_coverage', 'derived_from', 'parameter', 'param_reach_lateral', 'Effective lateral reach defines coverage.'),
('req_bed_coverage', 'implemented_by', 'component', 'comp_arm', 'The arm provides most of the coverage envelope.'),
('req_bed_coverage', 'implemented_by', 'component', 'comp_vertical_lift', 'The lift extends vertical and lateral service area.'),
('req_bed_coverage', 'verified_by', 'verification_requirement', 'vr_bed_coverage_grid', 'Coverage is verified by a reach-grid field test.'),

('req_delicate_harvest', 'derived_from', 'parameter', 'param_grasp_force', 'Delicate force range defines safe grasping.'),
('req_delicate_harvest', 'implemented_by', 'component', 'comp_harvest_gripper', 'The gripper must deliver gentle stable handling.'),
('req_delicate_harvest', 'implemented_by', 'component', 'comp_force_sensing', 'Force feedback is required for low-damage harvest.'),
('req_delicate_harvest', 'verified_by', 'verification_requirement', 'vr_harvest_damage_test', 'Damage rate and grasp success must be measured on real produce.'),

('req_half_day_runtime', 'derived_from', 'parameter', 'param_battery_energy', 'Battery energy is the main runtime driver.'),
('req_half_day_runtime', 'implemented_by', 'component', 'comp_battery_pack', 'The battery pack stores the required energy.'),
('req_half_day_runtime', 'implemented_by', 'component', 'comp_power_bus', 'Power distribution efficiency affects delivered runtime.'),
('req_half_day_runtime', 'verified_by', 'verification_requirement', 'vr_runtime_field_test', 'Runtime must be validated in mission-representative work.'),

('req_shared_space_safety', 'derived_from', 'parameter', 'param_human_safe_speed', 'Reduced-speed expectations set a measurable behavioral limit.'),
('req_shared_space_safety', 'implemented_by', 'component', 'comp_safety_lidar', 'Protective field sensing is a core safety mechanism.'),
('req_shared_space_safety', 'implemented_by', 'component', 'comp_estop', 'Hard-stop safety is mandatory.'),
('req_shared_space_safety', 'supported_by', 'source', 'R41', 'Obstacle protection system principles support this requirement.'),
('req_shared_space_safety', 'supported_by', 'source', 'R42', 'Autonomous operating zone principles support this requirement.'),
('req_shared_space_safety', 'verified_by', 'verification_requirement', 'vr_protective_stop_test', 'Safety functions require explicit system testing.'),

('req_navigation_repeatability', 'derived_from', 'parameter', 'param_gnss_accuracy', 'Centimeter-class repeatability sets the navigation baseline.'),
('req_navigation_repeatability', 'implemented_by', 'component', 'comp_rtk_receiver', 'RTK provides the absolute positioning layer.'),
('req_navigation_repeatability', 'implemented_by', 'component', 'comp_nav_lidar', 'Lidar supports local geometry robustness.'),
('req_navigation_repeatability', 'implemented_by', 'component', 'comp_compute', 'State-estimation fusion runs in onboard compute.'),
('req_navigation_repeatability', 'verified_by', 'verification_requirement', 'vr_navigation_repeatability', 'Repeated route execution must be measured in the field.'),

('req_weather_resilience', 'derived_from', 'parameter', 'param_ip_rating', 'Ingress-protection target is the explicit acceptance anchor.'),
('req_weather_resilience', 'implemented_by', 'component', 'comp_chassis', 'The chassis and enclosures provide environmental protection.'),
('req_weather_resilience', 'implemented_by', 'component', 'comp_wrist_depth', 'Exposed perception hardware is a weather weak point.'),
('req_weather_resilience', 'verified_by', 'verification_requirement', 'vr_environmental_inspection', 'Ingress and sealing must be reviewed and tested.'),

('req_supervised_deployment', 'derived_from', 'parameter', 'param_runtime_mode', 'Deployment posture is captured in the autonomy parameter.'),
('req_supervised_deployment', 'implemented_by', 'operating_mode', 'mode_harvest_supervised', 'Supervised harvest is the default deployment mode.'),
('req_supervised_deployment', 'implemented_by', 'component', 'comp_hmi', 'Human supervision requires usable operator interaction.'),
('req_supervised_deployment', 'verified_by', 'verification_requirement', 'vr_mode_gate_review', 'Mode gating should be checked in software and ops procedures.'),

('req_modular_tooling', 'derived_from', 'component', 'comp_tool_changer', 'The tool changer is the architecture element that enables modular tooling.'),
('req_modular_tooling', 'implemented_by', 'component', 'comp_tool_changer', 'Rapid tool exchange depends on a stable interface.'),
('req_modular_tooling', 'implemented_by', 'component', 'comp_arm', 'The arm must carry and address multiple tool classes.'),
('req_modular_tooling', 'verified_by', 'verification_requirement', 'vr_tool_swap_bench', 'Tool swap time and function should be bench-tested.');

-- ──────────────────────────────────────────────
-- Operating modes
-- ──────────────────────────────────────────────

INSERT INTO operating_modes (id, name, category, supervision_level, description, enabled_by_default, notes) VALUES
('mode_scout', 'Scout', 'mission', 'autonomous', 'Autonomous scouting, mapping, and crop-status observation with no crop-contact actions.', 1, 'Default low-risk autonomy mode.'),
('mode_harvest_supervised', 'Harvest Supervised', 'mission', 'supervised_autonomy', 'Semi-autonomous harvest with a human supervising confidence gates and exceptions.', 1, 'Default harvest deployment mode.'),
('mode_edge_weeding', 'Edge Weeding', 'mission', 'supervised_autonomy', 'Mechanical weeding on paths and bed edges.', 0, 'Requires strong tool placement and obstacle awareness.'),
('mode_spot_treatment', 'Spot Treatment', 'mission', 'supervised_autonomy', 'Precision application of water, fertigation, or treatment fluid.', 0, 'Optional if treatment tooling is installed.'),
('mode_transit', 'Transit', 'mobility', 'autonomous', 'Move between task zones without crop-contact action.', 1, 'Higher speed than close manipulation, but still garden-safe.'),
('mode_teleop_recovery', 'Teleop Recovery', 'recovery', 'teleop', 'Human teleoperation for recovery, setup, or exception handling.', 1, 'Needed for faults and edge cases.'),
('mode_safe_stop', 'Safe Stop', 'safety', 'safe_state', 'Stop or near-stop safe state triggered by safety logic or operator action.', 1, 'Protective fallback state.');

INSERT INTO operating_mode_components (operating_mode_id, component_id, role, required_state, notes) VALUES
('mode_scout', 'comp_mobile_base', 'platform motion', 'required', 'Base executes scouting routes.'),
('mode_scout', 'comp_compute', 'planning and inference', 'required', 'Compute handles route following and mapping.'),
('mode_scout', 'comp_rtk_receiver', 'absolute positioning', 'required', 'RTK supports repeatable pathing.'),
('mode_scout', 'comp_nav_lidar', 'local obstacle sensing', 'required', 'Obstacle sensing is needed during route following.'),
('mode_scout', 'comp_forward_rgb', 'scene observation', 'required', 'RGB supports crop and obstacle semantics.'),
('mode_harvest_supervised', 'comp_arm', 'manipulation', 'required', 'The arm performs the harvest motion.'),
('mode_harvest_supervised', 'comp_harvest_gripper', 'produce handling', 'required', 'Harvest requires the dedicated end effector.'),
('mode_harvest_supervised', 'comp_wrist_depth', 'close-range localization', 'required', 'Final approach depends on close-range perception.'),
('mode_harvest_supervised', 'comp_force_sensing', 'contact control', 'required', 'Delicate handling requires force feedback.'),
('mode_harvest_supervised', 'comp_hmi', 'supervision', 'required', 'The supervisor needs visibility and override controls.'),
('mode_edge_weeding', 'comp_weeding_tool', 'mechanical weed control', 'required', 'Weeding mode requires the dedicated tool.'),
('mode_edge_weeding', 'comp_forward_rgb', 'target placement context', 'required', 'Placement and obstacle awareness are required.'),
('mode_spot_treatment', 'comp_fluid_tank', 'treatment storage', 'required', 'Fluid treatment requires onboard stored fluid.'),
('mode_spot_treatment', 'comp_pump_nozzle', 'dosing and dispense', 'required', 'Treatment mode requires dispense hardware.'),
('mode_transit', 'comp_mobile_base', 'movement', 'required', 'Transit uses the motion base only.'),
('mode_transit', 'comp_safety_lidar', 'protective field sensing', 'required', 'Shared-space travel needs protective sensing.'),
('mode_teleop_recovery', 'comp_hmi', 'operator control', 'required', 'Recovery requires direct human control.'),
('mode_teleop_recovery', 'comp_compute', 'teleop path', 'required', 'Teleop commands pass through compute.'),
('mode_safe_stop', 'comp_estop', 'hard stop path', 'required', 'Safe stop requires stop authority.'),
('mode_safe_stop', 'comp_safety_lidar', 'protective trigger', 'required', 'Safety lidar can trigger or sustain safe stop.');

-- ──────────────────────────────────────────────
-- Interfaces
-- ──────────────────────────────────────────────

INSERT INTO component_interfaces (id, component_id, interface_name, interface_kind, direction, transport_or_medium, protocol, connector, nominal_value, max_value, unit, notes) VALUES
('if_battery_power_out', 'comp_battery_pack', 'traction battery output', 'power', 'output', 'DC bus', NULL, 'service disconnect / high-current connector', 51.2, NULL, 'V', 'Primary robot energy output.'),
('if_battery_charge_in', 'comp_battery_pack', 'battery charging input', 'power', 'input', 'AC charger to DC battery path', NULL, 'charger connector', NULL, NULL, NULL, 'Charge path into the pack via the charger/BMS path.'),
('if_power_bus_trac', 'comp_power_bus', 'traction bus', 'power', 'output', 'DC distribution', NULL, 'internal high-current distribution', 48.0, 51.2, 'V', 'High-power bus for traction and high-demand loads.'),
('if_power_bus_aux', 'comp_power_bus', 'auxiliary bus', 'power', 'output', 'DC distribution', NULL, 'internal auxiliary distribution', 24.0, 24.0, 'V', 'Auxiliary bus for sensors, arm, and logic loads.'),
('if_arm_power', 'comp_arm', 'arm power input', 'power', 'input', 'DC', NULL, 'industrial circular connector', 24.0, 48.0, 'V', 'Manipulator power input; exact range depends on selected arm.'),
('if_arm_control', 'comp_arm', 'arm control link', 'data', 'input', 'Ethernet', 'vendor API / real-time control', 'RJ45 or internal Ethernet', 100.0, 1000.0, 'Mbps', 'High-rate control and state link.'),
('if_lift_power', 'comp_vertical_lift', 'lift actuator power', 'power', 'input', 'DC', NULL, 'motor power connector', 24.0, 48.0, 'V', 'Power for lift axis actuation.'),
('if_tool_mech', 'comp_tool_changer', 'tool flange', 'mechanical', 'structural', 'robot flange', 'tool changer mechanical standard', 'flange / locking interface', NULL, NULL, NULL, 'Mechanical tool attachment point.'),
('if_tool_power', 'comp_tool_changer', 'tool auxiliary power', 'power', 'bidirectional', 'DC', NULL, 'tool power contacts', 24.0, 24.0, 'V', 'Power feed to end effectors.'),
('if_tool_data', 'comp_tool_changer', 'tool data link', 'data', 'bidirectional', 'serial / ethernet', 'UART / Ethernet / GPIO', 'tool data contacts', NULL, NULL, NULL, 'Data path to smart tools.'),
('if_rtk_data', 'comp_rtk_receiver', 'RTK position output', 'data', 'output', 'serial / ethernet', 'NMEA / UBX / RTCM', 'UART or Ethernet', 10.0, 20.0, 'Hz', 'Centimeter-class position output to compute.'),
('if_nav_lidar_data', 'comp_nav_lidar', 'navigation lidar stream', 'data', 'output', 'Ethernet', 'UDP / vendor stream', 'Ethernet', 15.0, 25.0, 'Hz', 'Local obstacle geometry stream.'),
('if_safety_lidar_signal', 'comp_safety_lidar', 'protective field status', 'safety', 'output', 'safety I/O / Ethernet', 'protective field state', 'safety I/O or network', NULL, NULL, NULL, 'Used to reduce speed or stop the robot.'),
('if_forward_rgb_video', 'comp_forward_rgb', 'forward scene video', 'data', 'output', 'USB3 / Ethernet', 'video stream', 'USB3 or PoE', 30.0, 60.0, 'fps', 'Scene camera stream to compute.'),
('if_wrist_depth_video', 'comp_wrist_depth', 'wrist depth stream', 'data', 'output', 'USB3 / Ethernet', 'depth + RGB stream', 'USB3 or PoE', 30.0, 60.0, 'fps', 'Close-range perception stream for manipulation.'),
('if_force_signal', 'comp_force_sensing', 'force/tactile signal', 'data', 'output', 'serial / analog / CAN', 'sensor stream', 'sensor connector', 100.0, 1000.0, 'Hz', 'High-rate contact feedback to compute.'),
('if_compute_net', 'comp_compute', 'sensor network backbone', 'network', 'bidirectional', 'Ethernet / USB3', 'IP / USB', 'RJ45 / USB-C / internal headers', NULL, NULL, NULL, 'Central compute connectivity.'),
('if_estop_loop', 'comp_estop', 'emergency stop loop', 'safety', 'bidirectional', 'hardwired loop', 'safety stop circuit', 'E-stop chain', NULL, NULL, NULL, 'Independent stop path with hardwired authority.'),
('if_hmi_link', 'comp_hmi', 'operator UI link', 'data', 'bidirectional', 'Ethernet / local bus', 'UI state and command channel', 'display / pendant link', 1.0, 10.0, 'Hz', 'Operator status and command interface.');

-- ──────────────────────────────────────────────
-- Power and mass budgets
-- ──────────────────────────────────────────────

INSERT INTO power_budget_items (id, component_id, operating_mode_id, average_w, peak_w, duty_cycle, bus_voltage_v, notes) VALUES
('pwr_wheels_scout', 'comp_wheel_modules', 'mode_scout', 180, 600, 0.70, 48, 'Slow scouting over paths and mild terrain.'),
('pwr_wheels_harvest', 'comp_wheel_modules', 'mode_harvest_supervised', 90, 500, 0.35, 48, 'Low-speed repositioning between picks.'),
('pwr_wheels_transit', 'comp_wheel_modules', 'mode_transit', 260, 900, 0.85, 48, 'Higher-speed movement between task zones.'),
('pwr_steering_transit', 'comp_steering_system', 'mode_transit', 40, 120, 0.40, 24, 'Steering actuation overhead during maneuvering.'),
('pwr_lift_harvest', 'comp_vertical_lift', 'mode_harvest_supervised', 30, 180, 0.20, 24, 'Intermittent vertical repositioning.'),
('pwr_arm_harvest', 'comp_arm', 'mode_harvest_supervised', 180, 500, 0.45, 24, 'Manipulator motion under supervised harvest.'),
('pwr_compute_scout', 'comp_compute', 'mode_scout', 60, 90, 1.00, 24, 'Perception, route following, and logging.'),
('pwr_compute_harvest', 'comp_compute', 'mode_harvest_supervised', 90, 120, 1.00, 24, 'Extra close-range perception and planning load.'),
('pwr_nav_lidar', 'comp_nav_lidar', 'mode_scout', 12, 15, 1.00, 24, 'Outdoor geometry sensing.'),
('pwr_safety_lidar', 'comp_safety_lidar', 'mode_transit', 18, 25, 1.00, 24, 'Protective field sensing.'),
('pwr_forward_rgb', 'comp_forward_rgb', 'mode_scout', 5, 8, 1.00, 24, 'Forward RGB scene stream.'),
('pwr_wrist_depth', 'comp_wrist_depth', 'mode_harvest_supervised', 8, 12, 1.00, 24, 'Close-range wrist camera.'),
('pwr_force_sensing', 'comp_force_sensing', 'mode_harvest_supervised', 3, 5, 1.00, 24, 'Force/tactile sensing.'),
('pwr_gripper', 'comp_harvest_gripper', 'mode_harvest_supervised', 15, 60, 0.25, 24, 'Finger actuation and grasp holding.'),
('pwr_cutter', 'comp_cutter', 'mode_harvest_supervised', 5, 100, 0.05, 24, 'Intermittent stem cutting.'),
('pwr_pump', 'comp_pump_nozzle', 'mode_spot_treatment', 80, 150, 0.40, 24, 'Intermittent treatment pumping.');

INSERT INTO mass_budget_items (id, component_id, mass_kg, location_zone, notes) VALUES
('mass_chassis', 'comp_chassis', 24.0, 'base', 'Primary frame and enclosure structure.'),
('mass_wheels', 'comp_wheel_modules', 18.0, 'base', 'Four wheel modules with low-pressure tires.'),
('mass_steering', 'comp_steering_system', 10.0, 'base', 'Steering actuators, linkages, and control hardware.'),
('mass_stability', 'comp_stability_stance', 6.0, 'base', 'Widened stance hardware or deployable stability assist.'),
('mass_battery', 'comp_battery_pack', 46.0, 'base_low', '5.1 kWh class LFP pack.'),
('mass_bms', 'comp_bms', 1.0, 'base_low', 'Battery management electronics.'),
('mass_power_bus', 'comp_power_bus', 4.0, 'base', 'DC distribution, fusing, and conversion.'),
('mass_charger', 'comp_charger', 4.0, 'base', 'Onboard charger or charging interface hardware.'),
('mass_lift', 'comp_vertical_lift', 9.0, 'mast', 'Lift mast and actuator hardware.'),
('mass_arm', 'comp_arm', 8.2, 'mast', '7-DOF lightweight manipulator reference class.'),
('mass_tool_changer', 'comp_tool_changer', 1.5, 'arm_end', 'Tool changer hardware.'),
('mass_gripper', 'comp_harvest_gripper', 1.2, 'arm_end', 'Soft harvest gripper.'),
('mass_cutter', 'comp_cutter', 0.6, 'arm_end', 'Integrated cutter.'),
('mass_weeding_tool', 'comp_weeding_tool', 1.5, 'arm_end', 'Mechanical edge-weeding head.'),
('mass_fluid_tank', 'comp_fluid_tank', 2.0, 'base', 'Dry tank and mounting hardware, excluding fluid.'),
('mass_pump', 'comp_pump_nozzle', 1.0, 'arm_end', 'Pump, valve, and nozzle hardware.'),
('mass_rtk', 'comp_rtk_receiver', 0.2, 'sensor_mast', 'RTK receiver hardware.'),
('mass_imu', 'comp_imu', 0.1, 'base_center', 'IMU hardware.'),
('mass_odometry', 'comp_wheel_odometry', 0.2, 'base', 'Odometry sensors and interfaces.'),
('mass_nav_lidar', 'comp_nav_lidar', 0.8, 'sensor_mast', 'Outdoor navigation lidar.'),
('mass_safety_lidar', 'comp_safety_lidar', 1.2, 'front_low', 'Protective safety scanner.'),
('mass_forward_rgb', 'comp_forward_rgb', 0.2, 'sensor_mast', 'Forward RGB camera.'),
('mass_wrist_depth', 'comp_wrist_depth', 0.4, 'arm_end', 'Wrist depth/RGB camera.'),
('mass_force', 'comp_force_sensing', 0.4, 'arm_end', 'Force/tactile sensing hardware.'),
('mass_compute', 'comp_compute', 1.0, 'electronics_bay', 'Embedded compute module and carrier board.'),
('mass_estop', 'comp_estop', 0.4, 'body_exterior', 'E-stop hardware.'),
('mass_hmi', 'comp_hmi', 0.8, 'body_exterior', 'Display, pendant, and control surface.'),
('mass_tote', 'comp_tote', 2.5, 'body_rear', 'Onboard tote and mount.');

-- ──────────────────────────────────────────────
-- Data flows
-- ──────────────────────────────────────────────

INSERT INTO data_flows (id, source_component_id, target_component_id, flow_name, data_type, transport, nominal_rate_hz, max_latency_ms, criticality, notes) VALUES
('df_rtk_compute', 'comp_rtk_receiver', 'comp_compute', 'RTK fixes', 'position/time solution', 'serial or Ethernet', 10, 100, 'critical', 'Absolute positioning for repeatable routing.'),
('df_imu_compute', 'comp_imu', 'comp_compute', 'IMU state', 'inertial state', 'internal bus', 100, 10, 'critical', 'High-rate inertial fusion.'),
('df_odom_compute', 'comp_wheel_odometry', 'comp_compute', 'wheel odometry', 'odometry', 'internal bus', 50, 20, 'critical', 'Dead reckoning and slip estimation.'),
('df_navlidar_compute', 'comp_nav_lidar', 'comp_compute', 'navigation lidar stream', 'range scan / point geometry', 'Ethernet', 15, 100, 'critical', 'Obstacle and local map geometry.'),
('df_safetylidar_compute', 'comp_safety_lidar', 'comp_compute', 'protective field state', 'safety state', 'safety I/O or Ethernet', 25, 50, 'critical', 'Safety state and slowdown/stop triggers.'),
('df_rgb_compute', 'comp_forward_rgb', 'comp_compute', 'forward RGB stream', 'video', 'USB3 / Ethernet', 30, 100, 'important', 'Scene semantics and logging.'),
('df_wrist_compute', 'comp_wrist_depth', 'comp_compute', 'wrist depth stream', 'RGB-D video', 'USB3 / Ethernet', 30, 80, 'critical', 'Close-range manipulation perception.'),
('df_force_compute', 'comp_force_sensing', 'comp_compute', 'tool contact stream', 'force / tactile data', 'sensor bus', 200, 10, 'critical', 'Slip and contact awareness.'),
('df_compute_arm', 'comp_compute', 'comp_arm', 'arm trajectory commands', 'motion command', 'Ethernet', 100, 20, 'critical', 'Manipulator control loop.'),
('df_compute_lift', 'comp_compute', 'comp_vertical_lift', 'lift commands', 'motion command', 'fieldbus', 50, 20, 'critical', 'Lift positioning commands.'),
('df_compute_wheels', 'comp_compute', 'comp_wheel_modules', 'wheel velocity commands', 'motion command', 'fieldbus', 50, 20, 'critical', 'Traction commands for base motion.'),
('df_compute_steering', 'comp_compute', 'comp_steering_system', 'steering commands', 'motion command', 'fieldbus', 50, 20, 'critical', 'Steering angle commands.'),
('df_compute_pump', 'comp_compute', 'comp_pump_nozzle', 'dosing commands', 'control command', 'GPIO / serial', 10, 100, 'important', 'Treatment control.'),
('df_compute_hmi', 'comp_compute', 'comp_hmi', 'status and prompts', 'UI state', 'Ethernet / local bus', 5, 500, 'important', 'Operator awareness and overrides.');

-- ──────────────────────────────────────────────
-- Failure modes
-- ──────────────────────────────────────────────

INSERT INTO failure_modes (id, component_id, mode_name, failure_description, system_effect, detection_method, mitigation, severity, occurrence, status) VALUES
('fm_battery_undervoltage', 'comp_battery_pack', 'battery undervoltage', 'Pack voltage falls below usable threshold during mission.', 'Mission interruption, possible abrupt stop, reduced safety margin for return-to-dock.', 'BMS telemetry and low-voltage alarms.', 'Reserve state-of-charge margin, early return-to-dock policy, degraded-speed fallback.', 'major', 'medium', 'open'),
('fm_lidar_obscured', 'comp_nav_lidar', 'navigation lidar obscured', 'Mud, dust, or condensation reduces lidar visibility.', 'Path following and obstacle detection degrade.', 'Health checks on return intensity, self-diagnostics, perception confidence drop.', 'Protective slowdown, require cleaning prompt, switch to teleop recovery if persistent.', 'major', 'medium', 'open'),
('fm_safety_blind', 'comp_safety_lidar', 'safety scanner blind spot or blockage', 'Safety lidar is blocked, fouled, or malfunctioning.', 'Protective field performance is compromised.', 'Self-test, fault state, watchdog, compare with compute health monitor.', 'Immediate safe stop and lockout until cleared.', 'critical', 'low', 'open'),
('fm_rtk_loss', 'comp_rtk_receiver', 'loss of RTK fix', 'RTK correction or satellite geometry degrades.', 'Absolute repeatability drops and route drift risk rises.', 'GNSS fix quality and RTK status monitoring.', 'Fall back to local fusion, reduce autonomy scope, request supervision.', 'major', 'medium', 'open'),
('fm_wrist_camera_occlusion', 'comp_wrist_depth', 'wrist vision occluded', 'Leaves, water droplets, mud, or tool position block the wrist camera.', 'Final target localization becomes unreliable.', 'Image quality and target-confidence monitoring.', 'Abort pick, reposition, or request human confirmation.', 'major', 'high', 'open'),
('fm_arm_actuator_fault', 'comp_arm', 'arm actuator fault', 'Manipulator joint fault or overload.', 'Harvest/care task becomes unavailable and arm may need safe park.', 'Arm fault telemetry and current monitoring.', 'Safe park, disable harvest mode, continue scout/transit if safe.', 'critical', 'low', 'open'),
('fm_lift_jam', 'comp_vertical_lift', 'lift jam or stall', 'Lift axis jams due to contamination or mechanical obstruction.', 'Height envelope collapses and tool reach is reduced.', 'Motor current rise and position error monitoring.', 'Stop lift motion, retract arm if possible, switch to service mode.', 'major', 'medium', 'open'),
('fm_gripper_slip', 'comp_harvest_gripper', 'fruit slip during grasp', 'Gripper cannot maintain stable hold on target produce.', 'Dropped produce, bruising, and failed pick cycle.', 'Force/tactile signal and grasp-state monitoring.', 'Retry with adjusted force or abort to supervised confirmation.', 'major', 'high', 'open'),
('fm_compute_throttle', 'comp_compute', 'compute thermal throttle', 'Compute module overheats and reduces performance.', 'Perception latency rises and autonomy quality drops.', 'Thermal telemetry and timing watchdogs.', 'Reduce mission intensity, fan/thermal management, or shift to lower-demand mode.', 'major', 'medium', 'open'),
('fm_wheel_puncture', 'comp_wheel_modules', 'wheel puncture or severe traction loss', 'Low-pressure tire loses inflation or traction drops severely.', 'Ground pressure, steering, and route-following degrade.', 'Wheel-speed mismatch, pressure monitoring if fitted, operator inspection.', 'Stop or limp-home mode, repair before full mission resumption.', 'major', 'medium', 'open');

-- ──────────────────────────────────────────────
-- Verification requirements
-- ──────────────────────────────────────────────

INSERT INTO verification_requirements (id, entity_type, entity_id, verification_method, acceptance_criteria, test_level, priority, status, notes) VALUES
('vr_path_fit_measurement', 'requirement', 'req_path_fit', 'inspection', 'Measured stowed transport width fits target path envelope with documented clearance margin.', 'system', 'critical', 'ready', 'Perform with final stowed configuration and tool-safe posture.'),
('vr_ground_pressure_test', 'requirement', 'req_low_soil_impact', 'field_test', 'Measured path contact pressure remains within the defined low-impact band on representative path surfaces.', 'field', 'critical', 'planned', 'Use loaded and unloaded states on representative soil moisture conditions.'),
('vr_bed_coverage_grid', 'requirement', 'req_bed_coverage', 'field_test', 'Robot reaches defined target points in the intended service zone of representative beds from path positions on both sides.', 'field', 'critical', 'planned', 'Use a physical reach grid and record failure points.'),
('vr_harvest_damage_test', 'requirement', 'req_delicate_harvest', 'field_test', 'Damage rate and failed-pick rate stay within accepted threshold on representative produce sample sets.', 'field', 'critical', 'planned', 'Repeat across multiple cultivars and ripeness bands.'),
('vr_runtime_field_test', 'requirement', 'req_half_day_runtime', 'field_test', 'The robot completes a representative mixed-use mission for the required duration without violating reserve margin policy.', 'field', 'critical', 'planned', 'Mission should include transit, perception, and manipulation.'),
('vr_protective_stop_test', 'requirement', 'req_shared_space_safety', 'field_test', 'Protective sensing forces the robot into reduced-speed or stop state within the validated protective envelope.', 'system', 'critical', 'planned', 'Run with people surrogates and dynamic approach cases.'),
('vr_navigation_repeatability', 'requirement', 'req_navigation_repeatability', 'field_test', 'Repeatable route execution and manipulation setup positions remain inside the allowed repeatability band over multiple runs.', 'field', 'high', 'planned', 'Test under open sky and partial canopy.'),
('vr_environmental_inspection', 'requirement', 'req_weather_resilience', 'inspection', 'Exposed components and enclosures meet specified ingress-protection and sealing requirements or documented mitigation plan.', 'documentation', 'high', 'ready', 'Trace enclosure ratings and weak-point mitigations.'),
('vr_mode_gate_review', 'requirement', 'req_supervised_deployment', 'review', 'Autonomy mode gating and operator confirmation requirements match the supervised-first deployment policy.', 'documentation', 'high', 'ready', 'Review software mode table and operator workflow.'),
('vr_tool_swap_bench', 'requirement', 'req_modular_tooling', 'bench_test', 'Tool exchange completes within target time and all attached tools enumerate and function correctly after swap.', 'component', 'high', 'planned', 'Verify electrical and software re-enumeration as well as mechanical retention.'),
('vr_compute_thermal', 'failure_mode', 'fm_compute_throttle', 'bench_test', 'Compute stack remains within thermal operating envelope under sustained harvest and scout loads.', 'component', 'medium', 'planned', 'Run synthetic and representative perception workloads.'),
('vr_estop_loop', 'component', 'comp_estop', 'bench_test', 'E-stop path removes motion authority to base and arm under all enabled operating modes.', 'subsystem', 'critical', 'ready', 'Test with every motion-capable mode.');

-- ──────────────────────────────────────────────
-- Vendor options and procurement risks
-- ──────────────────────────────────────────────

INSERT INTO vendor_options (id, component_id, vendor, model, sku, option_status, estimated_cost_usd, price_basis, lead_time_weeks, source_id, notes) VALUES
('vend_arm_kinova_gen3', 'comp_arm', 'Kinova Robotics', 'Gen3 7 DoF', NULL, 'preferred', NULL, 'quote_required', 8, 'R13', 'Strong lightweight 7-DOF reference arm; IP33 means external protection is needed outdoors.'),
('vend_arm_ur5e', 'comp_arm', 'Universal Robots', 'UR5e', NULL, 'reference', NULL, 'quote_required', 8, 'R12', 'Useful heavier industrial benchmark with IP54 and higher payload.'),
('vend_wrist_oakdpro', 'comp_wrist_depth', 'Luxonis', 'OAK-D Pro', 'A00546/A00565', 'preferred', 399.00, 'official_public_price', 2, 'R20', 'Public USB variant pricing; strong value for early prototypes.'),
('vend_wrist_oakdpro_poe', 'comp_wrist_depth', 'Luxonis', 'OAK-D Pro PoE', 'A00569/A00570', 'alternate', 549.00, 'official_public_price', 2, 'R46', 'Ruggedized PoE option is more integration-friendly for field deployment.'),
('vend_wrist_realsense_d455', 'comp_wrist_depth', 'RealSense', 'D455 / D455f', NULL, 'reference', NULL, 'quote_required', 4, 'R19', 'Reference depth camera family with mature robotics usage; vendor is now independent.'),
('vend_wrist_realsense_d555', 'comp_wrist_depth', 'RealSense', 'D555', NULL, 'alternate', NULL, 'quote_required', 12, 'R45', 'Emerging successor option; treat as a forward-looking alternate rather than a baseline.'),
('vend_rtk_zedf9p', 'comp_rtk_receiver', 'u-blox', 'ZED-F9P module', NULL, 'preferred', NULL, 'quote_required', 4, 'R15', 'Centimeter-class RTK module appropriate for precision ground robotics.'),
('vend_nav_tim781', 'comp_nav_lidar', 'SICK', 'TiM781', NULL, 'preferred', NULL, 'quote_required', 8, 'R17', 'Outdoor IP67 navigation lidar anchor.'),
('vend_safe_nanoscan3', 'comp_safety_lidar', 'SICK', 'nanoScan3', NULL, 'preferred', NULL, 'quote_required', 8, 'R18', 'Compact safety scanner for protective field sensing.'),
('vend_battery_victron', 'comp_battery_pack', 'Victron Energy', 'Lithium NG 51.2V class pack', NULL, 'reference', NULL, 'quote_required', 6, 'R16', 'Reference LFP battery family with strong cycle-life data.'),
('vend_gripper_robotiq_2f85', 'comp_harvest_gripper', 'Robotiq', '2F-85', NULL, 'reference', NULL, 'quote_required', 6, 'R22', 'Industrial reference gripper; useful comparison point, not the ideal baseline for delicate produce.');

INSERT INTO procurement_risks (id, vendor_option_id, risk_level, summary, mitigation, status) VALUES
('risk_arm_weather', 'vend_arm_kinova_gen3', 'high', 'Preferred lightweight arm is only IP33 and needs outdoor protection.', 'Add protective shrouding/enclosure plan or evaluate higher-IP alternate arm options.', 'open'),
('risk_depth_supplier_transition', 'vend_wrist_realsense_d455', 'medium', 'RealSense supplier identity changed after the 2025 spinout.', 'Track supply continuity through the independent RealSense company and maintain Luxonis alternate path.', 'mitigated'),
('risk_depth_ruggedization', 'vend_wrist_oakdpro', 'medium', 'USB development camera variant is less deployment-friendly than field-ruggedized PoE hardware.', 'Use OAK-D Pro PoE or equivalent ruggedized housing for field deployment stage.', 'open'),
('risk_safety_scanner_cost', 'vend_safe_nanoscan3', 'high', 'Safety-rated scanners can dominate prototype sensor cost.', 'Keep safety scanner in the core budget and avoid pretending a non-safety lidar is an equivalent substitute.', 'open'),
('risk_battery_mass', 'vend_battery_victron', 'medium', 'LFP pack mass strongly affects total robot mass and soil pressure.', 'Maintain mass budget discipline and reevaluate stance/tire sizing together with battery selection.', 'open');

-- ──────────────────────────────────────────────
-- Additional component dependency and traceability links
-- ──────────────────────────────────────────────

INSERT INTO component_dependencies (component_id, dependency_type, depends_on_type, depends_on_id, criticality, rationale) VALUES
('comp_hmi', 'uses_data_from', 'component', 'comp_compute', 'important', 'HMI displays autonomy state, prompts, and faults generated by compute.'),
('comp_harvest_gripper', 'depends_on', 'component', 'comp_tool_changer', 'critical', 'The gripper is only usable through the tool changer interface.'),
('comp_compute', 'constrained_by', 'parameter', 'param_runtime_mode', 'important', 'Software mode gating and supervision policy are implemented through compute.'),
('comp_compute', 'constrained_by', 'parameter', 'param_human_safe_speed', 'important', 'Speed reductions and safe behavior near humans are enforced through compute.'),
('comp_wrist_depth', 'constrained_by', 'parameter', 'param_ip_rating', 'important', 'Exposed camera hardware is limited by environmental protection requirements.');

INSERT INTO requirement_allocations (requirement_id, relation_type, target_type, target_id, note) VALUES
('req_half_day_runtime', 'implemented_by', 'vendor_option', 'vend_battery_victron', 'Reference battery family for runtime and cycle-life sizing.'),
('req_delicate_harvest', 'implemented_by', 'vendor_option', 'vend_gripper_robotiq_2f85', 'Industrial gripper used only as a comparison baseline, not a direct final choice.'),
('req_navigation_repeatability', 'implemented_by', 'vendor_option', 'vend_rtk_zedf9p', 'Reference RTK receiver family.'),
('req_navigation_repeatability', 'implemented_by', 'vendor_option', 'vend_nav_tim781', 'Reference outdoor lidar family.'),
('req_shared_space_safety', 'implemented_by', 'vendor_option', 'vend_safe_nanoscan3', 'Reference safety scanner family.'),
('req_weather_resilience', 'risk_to', 'review_finding', 'rf_realsense_supplier', 'Supplier continuity and packaging choices affect field readiness.');

COMMIT;
