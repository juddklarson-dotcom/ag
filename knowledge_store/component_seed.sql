BEGIN;

INSERT INTO components (id, subsystem_id, name, component_type, selection_status, role_summary, description) VALUES
('comp_mobile_base', 'mobility', 'Mobile base assembly', 'assembly', 'required', 'Primary ground platform for transport, stability, and field operation.', 'The mobile base is the top-level assembly that carries all other robot subsystems and moves through permanent paths.'),
('comp_chassis', 'mobility', 'Chassis and frame', 'structure', 'required', 'Load-bearing structure for the robot.', 'Supports the battery, lift, arm, sensors, and tool systems while resisting tip and torsion loads.'),
('comp_wheel_modules', 'mobility', 'Wheel modules', 'drivetrain', 'chosen', 'Low-pressure driven wheel set for path travel.', 'Provides low-disturbance rolling contact and traction in garden paths.'),
('comp_steering_system', 'mobility', 'Steering system', 'drivetrain', 'chosen', '4WD + 4WS steering control hardware.', 'Enables low-scrub turning in narrow headlands and paths.'),
('comp_stability_stance', 'mobility', 'Stability stance hardware', 'stability', 'chosen', 'Wheel stance or deployable stabilization hardware.', 'Separates transport width from working stability width to reduce tip risk during manipulation.'),
('comp_battery_pack', 'power', 'LFP traction battery pack', 'power', 'chosen', 'Primary stored energy source for the robot.', 'Provides multi-hour runtime with low-noise, engine-free operation.'),
('comp_bms', 'power', 'Battery management system', 'power_electronics', 'required', 'Cell protection and battery supervision.', 'Manages charge, discharge, balancing, and pack safety.'),
('comp_power_bus', 'power', 'Power distribution and DC buses', 'power_electronics', 'required', 'Distributes traction and auxiliary power.', 'Splits the energy system into usable buses for drive, manipulation, sensors, and safety loads.'),
('comp_charger', 'power', 'Onboard charger or charging interface', 'power_electronics', 'required', 'Recharge path for the traction battery.', 'Supports plug-in or dock-based recharging.'),
('comp_vertical_lift', 'manipulation', 'Vertical lift mast', 'manipulator_support', 'chosen', 'Adds vertical working range without overextending the arm.', 'Allows the same arm to service low crops and tall trellised crops while keeping shoulder reach moderate.'),
('comp_arm', 'manipulation', '7-DOF manipulator arm', 'manipulator', 'chosen', 'Primary dexterous crop-contact manipulator.', 'Performs reach, orientation, and placement tasks for harvest and care tooling.'),
('comp_tool_changer', 'end_effector', 'Tool changer', 'tooling_interface', 'chosen', 'Mechanical and electrical interface for swappable end effectors.', 'Allows one manipulator to support multiple garden tasks without full reconfiguration.'),
('comp_harvest_gripper', 'end_effector', 'Soft harvest gripper', 'end_effector', 'chosen', 'Delicate multi-crop produce gripper.', 'Combines compliant fingers and force-aware handling for fruit and vegetable harvest.'),
('comp_cutter', 'end_effector', 'Integrated stem cutter', 'end_effector', 'chosen', 'Light stem-cutting mechanism for harvest and pruning.', 'Cuts pedicels and small stems where pulling would damage produce or plant tissue.'),
('comp_weeding_tool', 'weeding_treatment', 'Mechanical weeding head', 'tool', 'chosen', 'Path and bed-edge weeding tool.', 'Handles shallow scraping or disturbance where a path-first robot can work reliably.'),
('comp_fluid_tank', 'weeding_treatment', 'Fluid tank', 'treatment', 'optional', 'Stores water or treatment fluids for spot application.', 'Supports precision irrigation, fertigation, or spot treatment.'),
('comp_pump_nozzle', 'weeding_treatment', 'Pump and nozzle module', 'treatment', 'optional', 'Meters and dispenses treatment fluid.', 'Applies precisely dosed fluid to selected plant or soil targets.'),
('comp_rtk_receiver', 'navigation', 'RTK GNSS receiver', 'navigation_sensor', 'chosen', 'Centimeter-class absolute positioning in open sky.', 'Provides repeatable waypoint positioning for garden routes and map alignment.'),
('comp_imu', 'navigation', 'IMU', 'navigation_sensor', 'required', 'Attitude and inertial state estimation.', 'Supports fusion, dead reckoning, slope awareness, and motion estimation.'),
('comp_wheel_odometry', 'navigation', 'Wheel odometry', 'navigation_sensor', 'required', 'Low-level traveled-distance estimation.', 'Provides local motion estimates between absolute corrections.'),
('comp_nav_lidar', 'perception', 'Navigation lidar', 'perception_sensor', 'chosen', 'Outdoor geometry sensing for local navigation.', 'Detects obstacles, path edges, and near-field structure in outdoor conditions.'),
('comp_safety_lidar', 'safety', 'Safety lidar', 'safety_sensor', 'chosen', 'Protective field sensing around the mobile robot.', 'Creates safety zones for speed reduction and stop behavior around people and obstacles.'),
('comp_forward_rgb', 'perception', 'Forward RGB camera', 'perception_sensor', 'chosen', 'Semantic scene understanding for route and crop context.', 'Supports crop classification, obstacle interpretation, and scene logging.'),
('comp_wrist_depth', 'perception', 'Wrist depth / close-range vision camera', 'perception_sensor', 'chosen', 'Close-range localization for fruit, stems, and tooling.', 'Provides final approach perception in cluttered canopies where global sensors are insufficient.'),
('comp_force_sensing', 'perception', 'Force or tactile sensing', 'perception_sensor', 'chosen', 'Contact and slip awareness at the tool.', 'Improves delicate handling and confirms contact, grasp, and cut states.'),
('comp_compute', 'autonomy', 'Onboard compute', 'compute', 'required', 'Runs perception, planning, fusion, and control software.', 'Fuses sensor inputs and executes autonomy, teleop, and logging workloads.'),
('comp_estop', 'safety', 'Emergency stop system', 'safety_hardware', 'required', 'Hard-stop safety mechanism.', 'Provides immediate human-accessible stop capability with independent authority.'),
('comp_hmi', 'safety', 'Operator interface', 'interface', 'required', 'Human-facing controls and status display.', 'Exposes key actions like scout, harvest, pause, and dock while showing system state.'),
('comp_tote', 'logistics', 'Onboard harvest tote', 'logistics', 'chosen', 'Small onboard produce storage.', 'Temporarily stores harvested produce without requiring a second carrier.');

INSERT INTO component_dependencies (component_id, dependency_type, depends_on_type, depends_on_id, criticality, rationale) VALUES
('comp_mobile_base', 'requires', 'component', 'comp_chassis', 'critical', 'The robot cannot exist as an integrated platform without a structural frame.'),
('comp_mobile_base', 'requires', 'component', 'comp_wheel_modules', 'critical', 'Path-first mobility depends on driven ground-contact modules.'),
('comp_mobile_base', 'requires', 'component', 'comp_steering_system', 'critical', 'Low-scrub turning and path maneuverability depend on the steering architecture.'),
('comp_mobile_base', 'requires', 'component', 'comp_battery_pack', 'critical', 'The platform is battery-electric and has no alternate primary energy source.'),
('comp_mobile_base', 'requires', 'component', 'comp_power_bus', 'critical', 'The base needs power distribution to feed drive, sensors, and manipulators.'),
('comp_mobile_base', 'requires', 'component', 'comp_compute', 'critical', 'Autonomous or supervised motion depends on onboard control and planning.'),
('comp_mobile_base', 'protected_by', 'component', 'comp_safety_lidar', 'critical', 'Shared-space travel requires protective sensing around the base.'),
('comp_mobile_base', 'protected_by', 'component', 'comp_estop', 'critical', 'A hard-stop path is mandatory for safe operation.'),
('comp_mobile_base', 'constrained_by', 'parameter', 'param_transport_width', 'critical', 'The base must fit narrow permanent-bed paths.'),
('comp_mobile_base', 'constrained_by', 'parameter', 'param_empty_mass', 'important', 'Base mass drives soil pressure and transport practicality.'),
('comp_mobile_base', 'constrained_by', 'parameter', 'param_ground_pressure', 'critical', 'The base must preserve paths and avoid excessive compaction.'),

('comp_chassis', 'supports', 'component', 'comp_vertical_lift', 'critical', 'The lift mast transfers manipulator loads into the frame.'),
('comp_chassis', 'supports', 'component', 'comp_battery_pack', 'critical', 'Battery placement is part of chassis packaging and center-of-gravity control.'),
('comp_chassis', 'supports', 'component', 'comp_tote', 'important', 'Harvest storage is physically carried on the frame.'),
('comp_chassis', 'constrained_by', 'parameter', 'param_stabilized_width', 'important', 'The frame and stance must support a wider working stability footprint.'),

('comp_wheel_modules', 'mounted_on', 'component', 'comp_chassis', 'critical', 'Wheel modules are part of the load-bearing base structure.'),
('comp_wheel_modules', 'constrained_by', 'parameter', 'param_ground_clearance', 'important', 'Wheel size and packaging affect clearance over roots, mulch, and hoses.'),
('comp_wheel_modules', 'constrained_by', 'parameter', 'param_ground_pressure', 'critical', 'Contact patch and tire choice drive path pressure.'),

('comp_steering_system', 'mounted_on', 'component', 'comp_chassis', 'critical', 'Steering actuators and geometry are packaged into the base.'),
('comp_steering_system', 'depends_on', 'component', 'comp_wheel_modules', 'critical', '4WS steering exists to control the wheel modules.'),
('comp_steering_system', 'constrained_by', 'parameter', 'param_path_width', 'critical', 'Turning geometry is dictated by narrow paths and headlands.'),

('comp_stability_stance', 'mounted_on', 'component', 'comp_chassis', 'critical', 'Stability hardware is part of the base architecture.'),
('comp_stability_stance', 'constrained_by', 'parameter', 'param_stabilized_width', 'critical', 'The working stability target directly sizes this hardware.'),
('comp_stability_stance', 'supports', 'component', 'comp_arm', 'critical', 'The manipulator can only work at full reach if the base remains stable.'),

('comp_battery_pack', 'depends_on', 'component', 'comp_bms', 'critical', 'The pack must be supervised for safety and cell health.'),
('comp_battery_pack', 'depends_on', 'component', 'comp_charger', 'important', 'Operational reuse depends on a practical recharge path.'),
('comp_battery_pack', 'feeds', 'component', 'comp_power_bus', 'critical', 'The pack supplies the electrical distribution system.'),
('comp_battery_pack', 'constrained_by', 'parameter', 'param_battery_energy', 'critical', 'Runtime targets set the required pack size.'),
('comp_battery_pack', 'constrained_by', 'parameter', 'param_bus_voltage', 'critical', 'The traction voltage architecture defines pack configuration.'),
('comp_battery_pack', 'constrained_by', 'parameter', 'param_empty_mass', 'important', 'Pack sizing strongly affects overall robot mass.'),

('comp_bms', 'monitored_by', 'component', 'comp_compute', 'important', 'The robot should log pack status and respond to battery faults.'),
('comp_charger', 'constrained_by', 'parameter', 'param_recharge_power', 'critical', 'Recharge time depends on charger power.'),

('comp_power_bus', 'powered_by', 'component', 'comp_battery_pack', 'critical', 'The distribution bus is downstream of the pack.'),
('comp_power_bus', 'feeds', 'component', 'comp_arm', 'critical', 'The manipulator depends on electrical power.'),
('comp_power_bus', 'feeds', 'component', 'comp_vertical_lift', 'critical', 'The lift actuator depends on electrical power.'),
('comp_power_bus', 'feeds', 'component', 'comp_compute', 'critical', 'Compute must stay powered for autonomy and control.'),
('comp_power_bus', 'feeds', 'component', 'comp_nav_lidar', 'critical', 'Navigation sensing depends on bus power.'),
('comp_power_bus', 'feeds', 'component', 'comp_safety_lidar', 'critical', 'Safety sensing depends on bus power.'),
('comp_power_bus', 'feeds', 'component', 'comp_pump_nozzle', 'optional', 'Treatment dispensing depends on auxiliary power.'),

('comp_vertical_lift', 'mounted_on', 'component', 'comp_chassis', 'critical', 'The lift mast transfers vertical loads into the base.'),
('comp_vertical_lift', 'supports', 'component', 'comp_arm', 'critical', 'The arm is mounted to and positioned by the lift.'),
('comp_vertical_lift', 'constrained_by', 'parameter', 'param_arm_dof', 'important', 'The architecture assumes lift plus arm rather than a longer fixed arm.'),

('comp_arm', 'mounted_on', 'component', 'comp_vertical_lift', 'critical', 'The arm uses the lift as its positioning support.'),
('comp_arm', 'depends_on', 'component', 'comp_compute', 'critical', 'Arm motion planning and control require onboard computation.'),
('comp_arm', 'depends_on', 'component', 'comp_power_bus', 'critical', 'Arm actuators require electrical power.'),
('comp_arm', 'supports', 'component', 'comp_tool_changer', 'critical', 'The tool changer sits at the arm flange.'),
('comp_arm', 'constrained_by', 'parameter', 'param_reach_shoulder', 'critical', 'Shoulder reach drives arm selection.'),
('comp_arm', 'constrained_by', 'parameter', 'param_full_reach_payload', 'critical', 'Payload at reach is a primary selection criterion.'),
('comp_arm', 'constrained_by', 'parameter', 'param_working_slope', 'important', 'Slope behavior must be derated for safe manipulator use.'),

('comp_tool_changer', 'mounted_on', 'component', 'comp_arm', 'critical', 'The tool changer is the arm-end interface.'),
('comp_tool_changer', 'supports', 'component', 'comp_harvest_gripper', 'critical', 'The harvest tool is attached through the tool changer.'),
('comp_tool_changer', 'supports', 'component', 'comp_cutter', 'important', 'The cutter can be integrated at the end effector or swapped as a tool.'),
('comp_tool_changer', 'supports', 'component', 'comp_weeding_tool', 'important', 'The same manipulator should support care tools as well as harvest tools.'),
('comp_tool_changer', 'supports', 'component', 'comp_pump_nozzle', 'optional', 'Treatment tooling can also be attached through the same interface.'),

('comp_harvest_gripper', 'mounted_on', 'component', 'comp_tool_changer', 'critical', 'The gripper is a swappable arm-end tool.'),
('comp_harvest_gripper', 'uses_data_from', 'component', 'comp_wrist_depth', 'critical', 'Fruit localization and final approach depend on close-range vision.'),
('comp_harvest_gripper', 'uses_data_from', 'component', 'comp_force_sensing', 'critical', 'Delicate grasp control depends on contact or force feedback.'),
('comp_harvest_gripper', 'supports', 'component', 'comp_tote', 'important', 'Successful harvest implies transfer into onboard storage.'),
('comp_harvest_gripper', 'constrained_by', 'parameter', 'param_grasp_force', 'critical', 'Force range defines whether the tool can handle produce safely.'),
('comp_harvest_gripper', 'constrained_by', 'parameter', 'param_gripper_aperture', 'critical', 'Aperture defines which produce sizes can be handled.'),

('comp_cutter', 'mounted_on', 'component', 'comp_tool_changer', 'important', 'The cutter is integrated into the arm-end tooling.'),
('comp_cutter', 'uses_data_from', 'component', 'comp_force_sensing', 'important', 'Cut confirmation benefits from current or force feedback.'),

('comp_weeding_tool', 'mounted_on', 'component', 'comp_tool_changer', 'important', 'Mechanical weeding is delivered via the manipulator tool interface.'),
('comp_weeding_tool', 'uses_data_from', 'component', 'comp_forward_rgb', 'important', 'Tool placement benefits from scene understanding and weed localization.'),

('comp_fluid_tank', 'feeds', 'component', 'comp_pump_nozzle', 'important', 'The pump-nozzle module depends on stored fluid.'),
('comp_pump_nozzle', 'mounted_on', 'component', 'comp_tool_changer', 'optional', 'Treatment delivery can use the same manipulator interface.'),
('comp_pump_nozzle', 'depends_on', 'component', 'comp_fluid_tank', 'important', 'Fluid treatment requires stored liquid.'),
('comp_pump_nozzle', 'depends_on', 'component', 'comp_power_bus', 'important', 'Pump operation requires power.'),

('comp_rtk_receiver', 'communicates_with', 'component', 'comp_compute', 'critical', 'The navigation stack fuses RTK data in the onboard compute stack.'),
('comp_rtk_receiver', 'constrained_by', 'parameter', 'param_gnss_accuracy', 'critical', 'Receiver selection depends on centimeter-class accuracy targets.'),

('comp_imu', 'communicates_with', 'component', 'comp_compute', 'critical', 'State estimation depends on IMU data fusion.'),
('comp_wheel_odometry', 'communicates_with', 'component', 'comp_compute', 'critical', 'Local motion estimates must feed the navigation stack.'),

('comp_nav_lidar', 'communicates_with', 'component', 'comp_compute', 'critical', 'Obstacle and geometry sensing is consumed by navigation software.'),
('comp_nav_lidar', 'constrained_by', 'parameter', 'param_lidar_range', 'critical', 'Outdoor sensing range and FOV determine lidar selection.'),

('comp_safety_lidar', 'communicates_with', 'component', 'comp_compute', 'important', 'The robot should expose safety state to the rest of the system.'),
('comp_safety_lidar', 'protected_by', 'component', 'comp_estop', 'important', 'Emergency stop remains the ultimate fallback if protective sensing is insufficient.'),
('comp_safety_lidar', 'constrained_by', 'parameter', 'param_human_safe_speed', 'critical', 'Protective field behavior is coupled to reduced speed expectations.'),

('comp_forward_rgb', 'communicates_with', 'component', 'comp_compute', 'critical', 'Scene understanding and logging require compute integration.'),
('comp_wrist_depth', 'communicates_with', 'component', 'comp_compute', 'critical', 'Close-range perception is fused into grasp and cut logic.'),
('comp_force_sensing', 'communicates_with', 'component', 'comp_compute', 'critical', 'Force data informs grasp and cut state.'),

('comp_compute', 'depends_on', 'component', 'comp_power_bus', 'critical', 'The compute system needs reliable regulated power.'),
('comp_compute', 'uses_data_from', 'component', 'comp_rtk_receiver', 'critical', 'Navigation uses RTK input.'),
('comp_compute', 'uses_data_from', 'component', 'comp_imu', 'critical', 'State estimation uses IMU input.'),
('comp_compute', 'uses_data_from', 'component', 'comp_wheel_odometry', 'critical', 'State estimation uses wheel odometry.'),
('comp_compute', 'uses_data_from', 'component', 'comp_nav_lidar', 'critical', 'Navigation and mapping use lidar data.'),
('comp_compute', 'uses_data_from', 'component', 'comp_forward_rgb', 'important', 'Semantic perception uses RGB imagery.'),
('comp_compute', 'uses_data_from', 'component', 'comp_wrist_depth', 'critical', 'Manipulation uses close-range vision.'),
('comp_compute', 'uses_data_from', 'component', 'comp_force_sensing', 'critical', 'Manipulation uses force and contact sensing.'),
('comp_compute', 'communicates_with', 'component', 'comp_hmi', 'important', 'Operators need visibility into autonomy and faults.'),

('comp_estop', 'supports', 'component', 'comp_mobile_base', 'critical', 'The e-stop supports safe operation by providing an immediate stop path for robot motion.'),
('comp_estop', 'supports', 'component', 'comp_arm', 'critical', 'The e-stop also supports safe manipulator operation by halting arm motion.'),

('comp_hmi', 'communicates_with', 'component', 'comp_compute', 'important', 'The operator interface exchanges commands and status with compute.'),

('comp_tote', 'mounted_on', 'component', 'comp_chassis', 'important', 'The tote is physically carried by the base.'),
('comp_tote', 'depends_on', 'component', 'comp_harvest_gripper', 'important', 'The tote exists to receive harvested produce from the gripper.');

INSERT INTO component_citations (component_id, source_id, note) VALUES
('comp_mobile_base', 'R8', 'Naio Oz provides a small outdoor path robot reference.'),
('comp_mobile_base', 'R9', 'Husky A300 provides an outdoor UGV architecture anchor.'),
('comp_wheel_modules', 'R9', 'Outdoor UGV wheel geometry and clearance anchor.'),
('comp_steering_system', 'R7', 'Amiga geometry guidance helps justify width and maneuverability tradeoffs.'),
('comp_battery_pack', 'R16', 'Victron LFP data supports cycle-life and chemistry selection.'),
('comp_battery_pack', 'R6', 'farm-ng battery and runtime data support sizing logic.'),
('comp_charger', 'R9', 'Husky charger options support recharge-power targets.'),
('comp_arm', 'R12', 'UR5e reach and payload are useful manipulator anchors.'),
('comp_arm', 'R13', 'Kinova Gen3 is a strong lightweight 7 DOF reference.'),
('comp_harvest_gripper', 'R24', 'Tomato harvesting paper supports force-aware soft gripping.'),
('comp_harvest_gripper', 'R25', 'Berry gripper paper supports low-force produce handling.'),
('comp_cutter', 'R24', 'Tomato harvesting paper includes integrated cutting concept.'),
('comp_rtk_receiver', 'R14', 'u-blox ZED-F9P supports centimeter RTK positioning.'),
('comp_nav_lidar', 'R17', 'SICK TiM781 provides an outdoor lidar anchor.'),
('comp_safety_lidar', 'R18', 'SICK nanoScan3 provides a mobile safety scanner anchor.'),
('comp_wrist_depth', 'R19', 'RealSense D455 shows close-range depth tradeoffs.'),
('comp_wrist_depth', 'R20', 'Luxonis OAK-D Pro offers alternative close-range vision stack.'),
('comp_estop', 'R9', 'Outdoor mobile robots treat emergency stop as standard safety hardware.'),
('comp_tote', 'R8', 'Small field robots commonly include onboard carrying capacity.'),
('comp_weeding_tool', 'R38', 'Laser weeding comparison helps define why lightweight mechanical weeding is a better fit here.');

COMMIT;
