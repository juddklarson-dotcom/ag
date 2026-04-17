# Design Spec: Polyculture / Permaculture Garden Care and Harvest Robot

## 1. Purpose

This document specifies a practical field robot for **care**, **inspection**, and **selective harvest** in a **small-scale polyculture/permaculture garden** built around permanent beds, mixed crops, mulch or living pathways, trellises, drip irrigation, and frequent human co-work.

The recommended architecture is:

- A **low-speed electric mobile base** that stays on permanent walkways
- A **lift-assisted 6- or 7-DOF manipulator**
- A **modular end-effector suite** for scouting, pruning, spot treatment, and harvest
- A **sensor stack** that fuses RTK GNSS, lidar, RGB/RGB-D, IMU, and force sensing

This is intentionally **not** a monocrop row robot. In polyculture/permaculture systems, the robot has to work around:

- irregular crop spacing
- mixed canopy heights
- occluded fruit
- trellises, stakes, drip lines, mulch, and companion planting
- humans, pets, and tools frequently sharing the space

## 2. Design Basis and Assumptions

### 2.1 Garden geometry assumptions

The spec assumes one or more of these common layouts:

- raised or permanent beds **0.76-1.22 m** (30-48 in) wide
- pathways **0.61-0.91 m** (24-36 in) wide
- some high-tunnel or hoop-house use
- bed systems where compaction is minimized by **keeping feet and wheels out of beds**

This assumption is grounded in extension guidance that commonly recommends beds no wider than about **4 ft**, with access from both sides, and bed systems around **3 ft beds with 2-3 ft rows/walkways** for vegetable production.

### 2.2 Task assumptions

The robot is expected to do some or all of:

- patrol / scouting / mapping
- crop inventory and ripeness estimation
- spot irrigation or fertigation
- precision spray or biocontrol spot application
- bed-edge and pathway weeding
- pruning, clipping, or trellis support interaction
- selective harvest of common garden crops
- produce tote transport

### 2.3 Crop classes supported

Baseline support:

- leafy greens and herbs
- tomatoes
- peppers
- cucumbers
- beans and peas
- kale, chard, brassicas
- zucchini when fruit is small to medium
- cut flowers

Conditional support:

- strawberries
- eggplant
- onions with exposed necks
- garlic scapes
- small squash

Out of scope for the baseline design:

- full root-crop extraction in dense soil
- potatoes dug from below grade
- melons and large pumpkins
- tree fruit above about **2.2 m**
- thorny bramble harvest
- woody pruning above **20 mm** stem diameter

## 3. Recommended System Architecture

### 3.1 Core concept

The robot should **remain in permanent paths** and reach into beds from the edge, rather than driving on the beds. That is the best fit for soil health, mixed planting, and real garden layouts.

### 3.2 Why this architecture fits polyculture

- It respects permanent-bed soil management.
- It tolerates mixed crop spacing better than row-following monocrop machines.
- It reduces compaction risk.
- It can work in gardens, market gardens, food forests with annual zones, and high tunnels.
- It allows task-specific end effectors without redesigning the whole vehicle.

### 3.3 Preferred mobility configuration

Preferred:

- **4WD + 4WS** electric platform, or
- **independent wheel modules** with low-shear turning

Acceptable:

- low-ground-pressure rubber tracks for wet or uneven sites

Avoid when possible:

- pure skid-steer on finished mulch paths, because it increases surface shear, rutting, and disturbance

## 4. Dimensional Envelope

### 4.1 Mobile base width

The base width depends on the narrowest path the robot must traverse.

| Variable | Minimum acceptable | Recommended | Do not exceed without site-specific redesign |
|---|---:|---:|---:|
| Stowed transport width | 0.43 m | 0.50-0.60 m | 0.65 m |
| Working stabilized width | 0.70 m | 0.80-0.95 m | 1.05 m |

Notes:

- A **0.50-0.60 m** body fits comfortably in **0.76-0.91 m** pathways.
- If the site has many **0.61 m / 24 in** paths, keep body width near **0.45-0.52 m** and use deployable outriggers or a wider wheel stance only while stationary.

### 4.2 Length

| Variable | Minimum acceptable | Recommended | Maximum practical |
|---|---:|---:|---:|
| Overall length | 0.90 m | 1.10-1.35 m | 1.50 m |

Rationale:

- Shorter than **0.9 m** makes stability and payload packaging difficult.
- Longer than **1.5 m** becomes awkward in garden headlands and tunnel entrances.

### 4.3 Height

| Variable | Minimum acceptable | Recommended | Maximum practical |
|---|---:|---:|---:|
| Stowed height | 1.10 m | 1.30-1.55 m | 1.65 m |
| Working top-of-mast height | 1.80 m | 2.00-2.20 m | 2.40 m |

Rationale:

- Stowed height below about **1.6 m** is friendlier for high tunnels and transport.
- Working height near **2.0-2.2 m** is enough for most trellised annual crops.

### 4.4 Ground clearance and obstacle crossing

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Ground clearance | 70 mm | 100-160 mm |
| Hose / root / edge obstacle crossing | 25 mm | 40-60 mm |

## 5. Mass, Weight, and Soil Interaction

### 5.1 Vehicle mass

| Variable | Minimum acceptable | Recommended | Upper bound before penalties dominate |
|---|---:|---:|---:|
| Empty mass (robot with battery, no produce) | 90 kg | 120-150 kg | 180 kg |
| Gross vehicle mass (with tools, produce, fluids) | 120 kg | 150-200 kg | 230 kg |

Rationale:

- Below about **90 kg**, a narrow robot carrying an arm becomes tip-prone.
- Above about **180 kg empty**, path wear, transport difficulty, and cost rise quickly.

### 5.2 Ground pressure targets

For a garden robot, the correct answer is not "as light as possible"; it is "light enough and spread out enough."

| Surface | Target static ground pressure | Absolute max for routine use |
|---|---:|---:|
| Permanent mulch path / firm soil path | <= 35 kPa (5.1 psi) | 50 kPa (7.3 psi) |
| Damp soft path | <= 25 kPa (3.6 psi) | 35 kPa (5.1 psi) |
| Crop bed crossing, if ever allowed | <= 20 kPa (2.9 psi) | avoid if possible |

These thresholds are an engineering inference from:

- garden guidance emphasizing **designated walking paths** to avoid compaction in beds
- low-ground-pressure forestry and field-equipment references showing much lower rutting and compaction as pressure drops into the low single-digit psi range

### 5.3 Stability requirement

The robot must remain statically stable while:

- arm extended to maximum rated reach
- tool loaded
- basket carrying produce
- operating on **8 degree** cross-slope and **10 degree** fore-aft slope

Recommended anti-tip provisions:

- low battery placement
- wheel or track stance wider than body shell
- deployable passive outriggers or drop-legs for stationary harvest
- dynamic arm-speed limiting based on extension and slope

## 6. Reach Geometry and Manipulation Envelope

### 6.1 Why the reach requirement is larger than it first appears

If the robot stays in the center of a path, the tool must reach:

`path_half_width + bed_reach_distance + canopy_margin`

For a common case:

- path = **0.76 m**
- bed = **0.91 m**
- reach to bed center from path center = **0.38 + 0.46 = 0.84 m**

After adding wrist/tool length and clearance margin, the robot should support about:

- **0.95-1.10 m effective lateral reach**

### 6.2 Manipulator degrees of freedom

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Arm DOF | 6 | 7 |
| Vertical mast axis | 1 | 1 |
| Horizontal side-shift / tool slide | optional | 1 |
| Total active manipulation DOF, excluding gripper fingers | 7 | 8-9 |

Recommended stack:

- 7-DOF arm
- 0.5-0.8 m motorized vertical lift
- 0.2-0.35 m lateral side-shift or telescoping tool slide

This gives much better access to cluttered plants than a fixed 6-DOF arm alone.

### 6.3 Reach

| Variable | Minimum acceptable | Recommended | Stretch goal |
|---|---:|---:|---:|
| Effective horizontal reach from arm shoulder | 0.75 m | 0.85-0.95 m | 1.05 m |
| Effective lateral reach including side-shift/tool length | 0.90 m | 0.95-1.10 m | 1.20 m |
| Vertical working envelope | 0.00-1.50 m | -0.05 to 1.90 m | -0.05 to 2.20 m |

### 6.4 Wrist orientation

| Motion | Minimum acceptable | Recommended |
|---|---:|---:|
| Wrist roll | +/-180 deg | continuous or +/-270 deg |
| Wrist pitch | +/-90 deg | +/-120 deg |
| Wrist yaw | +/-180 deg | continuous or +/-270 deg |

This is important because harvest targets in polyculture beds are rarely presented cleanly to the robot.

### 6.5 Payload

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Continuous payload at full reach | 1.5 kg | 2-3 kg |
| Intermittent payload closer to base | 3 kg | 4-5 kg |
| Downward tool force at bed surface | 20 N | 40-80 N |

That is enough for:

- light harvest baskets
- cameras and sprayers
- pruning or clip tools
- shallow mechanical weeding

It is not enough for deep digging, stump removal, or broadfork-like soil work, which should remain out of scope.

### 6.6 Tool-tip accuracy

| Condition | Minimum acceptable | Recommended |
|---|---:|---:|
| Blind repeatability at tool tip | +/-10 mm | +/-5 mm |
| Vision-servoed final placement | +/-5 mm | +/-2-3 mm |

## 7. End Effector Suite

### 7.1 Tool-changing strategy

Use an automatic tool changer or quick-manual coupler.

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Max tool mass | 1.5 kg | 2-3 kg |
| Electrical connections | power + data | power + data + pneumatic / fluid optional |
| Tool swap time | <60 s manual | <15 s automatic |

### 7.2 Harvest gripper

The baseline harvest head should combine:

- soft or semi-soft fingers
- a caging or funneling geometry
- force sensing
- optional micro-cutter for stems

This is supported by recent harvesting literature showing that gentle grasp force control and fruit isolation matter heavily under occlusion.

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Finger aperture | 10-100 mm | 10-140 mm |
| Alternate parallel-grip mode | 20-80 mm | 20-120 mm |
| Delicate grasp force control range | 0.2-5 N | 0.2-10 N |
| Force resolution | 0.5 N | 0.1-0.25 N |
| Maximum non-delicate clamp force | 20 N | 40-60 N |
| End-effector compliance at contact | passive soft fingertips | passive + sensed compliance |

Notes:

- Recent tomato harvesting work reports useful grasp forces around **0.20-0.50 N** for delicate fruit handling.
- Commercial adaptive grippers such as Robotiq's 2F series show the opposite end of the range: wide stroke and much higher force for general gripping. A garden robot should support both modes, but default to the delicate regime.

### 7.3 Cutter / pruning head

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Stem cutting diameter | 5 mm | 8-12 mm |
| Cutter actuation | servo | servo with force/current monitoring |
| Failure detection | none | blade closure and cut confirmation |

### 7.4 Precision treatment head

Possible modules:

- spot sprayer
- biological inoculant applicator
- targeted water nozzle
- fertilizer micro-doser

Recommended:

- 5-15 L onboard fluid tank
- flow control better than **+/-5%**
- droplet shielding to reduce drift

### 7.5 Weeding head

Because mixed beds complicate in-row mechanical weeding, the robot should initially focus on:

- path weeds
- bed-edge weeds
- pre-emergent shallow scraping

Recommended mechanical weed tool limits:

- working depth: **5-20 mm**
- lateral precision: **+/-10 mm**
- contact force: **20-60 N**

## 8. Mobility and Drivetrain

### 8.1 Speed

| Mode | Minimum acceptable | Recommended | Maximum |
|---|---:|---:|---:|
| Precision harvest / manipulation creep | 0.03 m/s | 0.05-0.15 m/s | 0.20 m/s |
| Autonomous transit in open path | 0.25 m/s | 0.35-0.60 m/s | 0.80 m/s |
| Manual transport / reposition | 0.60 m/s | 0.80-1.20 m/s | 1.50 m/s |

The robot should be slow on purpose. Human-safe, high-confidence operation matters more than headline speed.

### 8.2 Grade and terrain

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Working slope | 6 deg | 8-10 deg |
| Transit slope | 10 deg | 12-15 deg |
| Side-slope while manipulating | 5 deg | 8 deg with derating |

### 8.3 Turning

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Turning radius | <= 1.0 m | <= 0.75 m |
| Pivot turn path disturbance | low | very low |

### 8.4 Drive power

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Continuous traction power | 300 W | 500-900 W |
| Peak traction power | 1.0 kW | 2.0-3.5 kW |

## 9. Battery, Electrical System, and Runtime

### 9.1 Battery chemistry

Preferred:

- **LiFePO4 / LFP**

Why:

- better cycle life than many lithium-ion alternatives
- better thermal stability
- suitable for daily charge/discharge field use

Commercial LFP references currently show about **2500 cycles at 80% DoD** for modern packs, which is a strong fit for a daily-use farm robot.

### 9.2 Voltage architecture

Recommended electrical architecture:

- **48-51.2 V traction bus**
- **24 V auxiliary bus**
- **12 V logic/sensors only if needed**

This keeps traction currents manageable while preserving compatibility with robotics peripherals.

### 9.3 Power budget

A realistic mixed-use average load for this class of robot is:

| Subsystem | Typical average |
|---|---:|
| Drive base | 150-350 W |
| Arm / mast | 120-250 W |
| Sensors and compute | 50-150 W |
| Tooling / pumps / gripper / cutters | 30-200 W |
| Total mixed-use average | 350-950 W |

This estimate is consistent with:

- outdoor UGV runtimes such as Husky A300
- manipulator consumption such as UR5e average power around **250 W** on a typical program

### 9.4 Minimum battery capacity

For useful garden operation, the robot should not be designed around a tiny battery.

#### Absolute minimum

- **4.1 kWh installed**
- example: **51.2 V, 80 Ah LFP**

This supports roughly:

- 6 hours at ~550 W average with modest reserve, or
- 4-5 hours in more manipulation-heavy work

#### Recommended

- **5.1-7.2 kWh installed**
- example: **51.2 V, 100-140 Ah LFP**

This supports:

- 6-10 hours of mixed scouting/care/harvest
- reserve for cloudy, muddy, or high-stop-start days

#### Battery specification targets

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Installed energy | 4.1 kWh | 5.1-7.2 kWh |
| Usable DoD | 80% | 80-90% |
| Continuous discharge | 60 A | 80-150 A |
| 10 s pulse discharge | 120 A | 160-250 A |
| Pack ingress rating | IP54 | IP65 |
| Battery swap time, if swappable | <10 min | <3 min |

### 9.5 Charging

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Onboard AC charging power | 600 W | 1.0-1.8 kW |
| 0-80% recharge time | <8 h | 2-4 h |
| Docking | manual plug-in | autonomous dock optional |

## 10. Sensors and Perception

### 10.1 Navigation sensor stack

Minimum viable stack:

- RTK GNSS
- wheel odometry
- IMU
- front lidar
- forward RGB camera

Recommended stack:

- dual-band RTK GNSS
- wheel odometry
- 6-axis or 9-axis IMU
- 2D safety lidar front
- 2D lidar rear or side coverage
- forward stereo or RGB-D
- wrist RGB-D or short-range depth camera
- force/torque or distributed tactile sensing at the tool

### 10.2 GNSS performance

Recommended GNSS class:

- multi-band RTK module comparable to **u-blox ZED-F9P or newer**

Performance targets:

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Open-sky absolute position accuracy | <= 30 mm | <= 20 mm |
| Repeatability to mapped garden waypoints | <= 20 mm | <= 10 mm |
| Update rate | 10 Hz | 20 Hz |

Important:

- GNSS alone is not enough under canopy, near buildings, or in tunnels.
- The robot should fuse local perception and odometry for short-range precision work.

### 10.3 Lidar

Recommended lidar classes:

- compact weatherproof navigation lidar
- safety-rated lidar for human protection where applicable

Minimum lidar requirements:

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Field of view | 180 deg | 270 deg |
| Outdoor range on garden obstacles | 8 m | 15-25 m |
| Housing rating | IP65 | IP67 |
| Update rate / response | suitable for 0.8 m/s max travel | safety-rated for human stop functions |

SICK's TiM and nanoScan/outdoorScan families are representative of the durability and safety class that this application needs.

### 10.4 Vision

Recommended camera stack:

- front global-shutter RGB camera
- wrist camera looking into the crop
- depth camera for target localization
- optional multispectral or NIR add-on for crop stress scouting

Performance targets:

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Global shutter on motion-critical cameras | yes | yes |
| Frame rate | 30 fps | 45-60 fps |
| Target localization distance | 0.15-1.2 m | 0.10-1.5 m |
| Low-light assist | LED ring | adaptive structured or diffuse lighting |

### 10.5 Manipulation sensing

Recommended:

- tactile or force-sensing fingertips
- cutter current sensing
- wrist force/torque sensor if budget permits

Performance targets:

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Contact detection threshold | 1 N | 0.2-0.5 N |
| Slip detection | optional | required for delicate harvest mode |

## 11. Compute and Software

### 11.1 Compute

Recommended onboard compute envelope:

- ARM or x86 host computer
- GPU or NPU accelerator with **>= 40 TOPS**
- **16-32 GB RAM**
- **512 GB to 1 TB SSD**

This is sufficient for:

- local mapping
- object detection / segmentation
- ripeness classification
- visual servoing
- teleoperation video

### 11.2 Software capabilities

Required:

- teach-and-repeat garden routes
- semantic crop and weed detection
- fruit / stem / pedicel localization where relevant
- task scheduling by bed and crop zone
- teleop override
- fail-safe stop and degraded mode

Recommended:

- digital twin of the garden map
- per-bed crop calendar
- ripeness queueing
- human-in-the-loop confirmation for low-confidence harvests
- learning from corrections

### 11.3 Autonomy modes

The robot should support:

1. Manual joystick / pendant
2. Supervised autonomy
3. Fully autonomous scouting
4. Semi-autonomous harvest with confidence gating

Full unattended harvest should only be enabled after strong site-specific validation.

## 12. Safety and Human Factors

### 12.1 Safety posture

This robot will operate around people. That means conservative motion planning, low speed, multiple stop layers, and high visibility are mandatory.

### 12.2 Required safety hardware

- mushroom E-stops on both sides
- wireless E-stop or pendant E-stop
- safety lidar or equivalent protective field sensing
- bumper strip or low-speed collision detection
- audible alert and visible beacon
- arm torque / speed limiting

### 12.3 Safety performance targets

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Safe reduced speed near humans | 0.15 m/s | 0.05-0.10 m/s |
| Human detection radius in path travel | 1.5 m | 2.5-4 m |
| Stop category | controlled + hard stop fallback | same |

Relevant standards to review during implementation:

- **ISO 18497** for safety of highly automated agricultural machines
- **ISO 3691-4** for driverless industrial trucks / mobile robots
- safety component performance levels such as **PL d / SIL2** where applicable

### 12.4 Human interface

Recommended:

- daylight-readable screen
- simple task buttons: `Scout`, `Harvest`, `Weed Edge`, `Dock`, `Pause`
- physical mode selector
- QR or NFC service access for maintenance logs

### 12.5 Noise

Recommended:

- continuous operating noise **< 60 dBA at 1 m**

This matters in gardens, schools, community spaces, and mixed-use homesteads.

## 13. Environmental Requirements

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Overall robot ingress rating | IP54 | IP65 |
| External sensors exposed to spray/dust | IP65 | IP67 |
| Operating temperature | 0 to 40 C | -5 to 45 C |
| Charging temperature for LFP | 5 to 35 C | thermal-managed 0 to 40 C |
| Relative humidity | 10-90% non-condensing | 10-95% non-condensing |

Required environmental resistance:

- rain splash / hose-down
- mud splash
- dust
- pollen
- UV exposure
- fertilizer and dilute spray chemical exposure

## 14. Harvest and Care Performance Targets

### 14.1 Harvest

| Metric | Minimum acceptable | Recommended |
|---|---:|---:|
| Fruit detection recall in low/moderate clutter | 85% | 92%+ |
| Successful pick rate, exposed fruit | 80% | 90%+ |
| Successful pick rate, moderate occlusion | 60% | 75%+ |
| Produce damage / bruise rate | <5% | <2% |
| Harvest cycle time per item | <35 s | 12-25 s |

These targets reflect the current state of the art: research systems now show strong but still imperfect performance under occlusion, with cycle times often still measured in tens of seconds per item.

### 14.2 Care tasks

| Task | Minimum acceptable | Recommended |
|---|---:|---:|
| Spot spray placement accuracy | +/-30 mm | +/-10-15 mm |
| Weed head lateral precision | +/-15 mm | +/-10 mm |
| Plant health scouting image geotagging | bed-level | plant-level where feasible |
| Trellis / pruning intervention success | 70% | 85% |

## 15. Storage, Payload, and Consumables

### 15.1 Produce handling

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Onboard harvest tote payload | 5 kg | 10-20 kg |
| Tote swap | manual | assisted dock or side rack |

### 15.2 Fluids and consumables

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Water / treatment tank | 3 L | 5-15 L |
| Spare tool storage | 1 tool | 2-4 tools on dock |

## 16. Reliability, Maintenance, and Serviceability

Recommended design-for-maintenance targets:

- battery replaceable in under **10 min**
- wheels or tracks replaceable with common tools
- daily washdown without enclosure breach
- tool cleaning in under **5 min**
- sensor lens cleaning without removing covers
- all field-serviceable modules accessible without removing the arm

Reliability targets:

| Variable | Minimum acceptable | Recommended |
|---|---:|---:|
| Operating availability in season | 90% | 95%+ |
| Mean time between field-stopping failures | 100 h | 250 h+ |

## 17. Suggested Baseline Configuration

If a single baseline has to be chosen, this is the one I would build first:

- body width: **0.56 m**
- working stabilized width: **0.88 m**
- overall length: **1.22 m**
- stowed height: **1.45 m**
- empty mass: **135 kg**
- GVW: **185 kg**
- ground clearance: **120 mm**
- 4WD / 4WS wheels with low-pressure tires
- 7-DOF arm
- 0.65 m vertical mast
- 0.25 m lateral side-shift
- effective lateral reach: **~1.05 m**
- vertical work zone: **-0.05 m to 1.95 m**
- continuous payload at full reach: **2.5 kg**
- intermittent payload: **4 kg**
- battery: **51.2 V, 100 Ah LFP** (**5.12 kWh**)
- expected runtime: **6-8 h mixed use**
- front safety lidar + rear lidar
- forward RGB + wrist RGB-D + force-sensing harvest head
- tool changer with:
  - soft harvest gripper + cutter
  - scouting camera head
  - spot treatment nozzle
  - bed-edge weeding tool

## 18. Key Risks and Design Trades

### 18.1 Biggest real-world risks

- occlusion remains the hardest harvest problem
- delicate fruit handling varies by cultivar, ripeness, and temperature
- narrow paths conflict with anti-tip stability
- wet mulch paths can defeat light wheeled bases
- full autonomy is less reliable than people expect in mixed gardens

### 18.2 Main engineering tradeoffs

| Tradeoff | If pushed one way | If pushed the other way |
|---|---|---|
| Narrow width vs stability | fits more paths | tips more easily |
| Light weight vs traction | protects soil | loses grip in mud/slopes |
| Soft gripper vs general gripper | gentler harvest | worse at tools and crates |
| More reach vs arm stiffness | better coverage | lower precision / higher tip moment |
| Bigger battery vs mass | longer runtime | more compaction and cost |
| Full autonomy vs supervised autonomy | less labor | lower reliability in edge cases |

## 19. Recommended Development Order

To de-risk the program, build in this order:

1. Path navigation and docking
2. Scouting and mapping
3. Soft harvest of 1-2 crop types
4. Spot treatment and pruning
5. Bed-edge weeding
6. Broader crop library and seasonal autonomy

## 20. Bottom-Line Specification

If the robot is intended to be genuinely useful in a polyculture/permaculture garden, the **minimum serious design point** is roughly:

- **0.50-0.60 m** transport width
- **120-150 kg** empty mass
- **<= 35 kPa** target path ground pressure
- **7 DOF arm + lift axis**
- **0.95-1.10 m effective lateral reach**
- **2-3 kg continuous full-reach payload**
- **0.2-5 N delicate grasp-force control**
- **>= 4.1 kWh LFP battery**, with **5.1 kWh+ recommended**
- **IP65-class outdoor durability**
- **RTK + lidar + wrist vision + force sensing**
- **low-speed, supervised-first autonomy**

Anything much smaller will struggle with stability, runtime, or useful reach. Anything much heavier or wider stops fitting the kinds of bed systems that make permaculture and intensive gardens work well in the first place.

## 21. Expanded Parameter Ranges and Cited Derivations

This section makes the acceptance ranges more explicit and explains how the limits were chosen.

### 21.1 How to read these ranges

- `Minimum acceptable` means "below this, the robot is likely to become unstable, too weak, too short-ranged, or too operationally limited to be worth building for this use case."
- `Recommended` means "the center of the viable design space when balancing garden geometry, runtime, stability, and current robotics component availability."
- `Upper bound before redesign` means "beyond this, the robot may still be buildable, but it stops fitting the assumed permanent-bed garden model without changing the site or architecture."

Unless otherwise stated, the ranges below are **engineering syntheses** from garden-layout guidance, current mobile robot products, current robot arms, battery data, and recent agricultural manipulation research [R1]-[R27].

### 21.2 Geometry, mobility, and soil-contact parameter matrix

| Parameter | Acceptable range | Detailed cited explanation for how the range was determined |
|---|---|---|
| Bed width assumption | 0.76-1.22 m | UMN advises beds no wider than 4 ft so the center can be reached without stepping into the bed, specifically to avoid compaction [R1][R2]. Penn State also recommends a maximum width of 4 ft for adult gardeners [R3]. Commercial and hobby permanent-bed systems frequently sit around 30-48 in, so this is the right geometric basis for a path-running robot [R1][R3]. |
| Path / walkway width assumption | 0.46-0.91 m | Penn State community-garden guidance allows 18-24 in between beds, while another Penn State master-gardener reference recommends at least 3 ft walkways between multiple raised beds [R4][R5]. That creates a realistic field of `0.46-0.91 m`, with `0.61-0.91 m` the more comfortable target for autonomous operation. |
| Transport body width | 0.43-0.65 m | The upper end comes directly from path geometry: once the body exceeds about 0.65 m, it consumes most of a 0.76 m path and leaves little margin for drift, mulch buildup, hose crossings, or human passing [R3]-[R5]. The lower end is based on packaging reality plus current exemplars: Naio's Oz is published at 47 cm wide and 150 kg, showing that a serious field robot can fit under 0.50 m, but not by a huge margin [R8]. Below about 0.43 m, packaging four wheels or tracks, a traction battery, and an arm base becomes much harder without pushing height or length up. |
| Working stabilized width | 0.70-1.05 m | This range is derived from the need to separate "path-fit width" from "anti-tip width." Farm-ng sells Amiga variants with track widths from 40 to 84 in, and its mechanical guidance explicitly ties width to the base geometry because aggressive narrowness hurts performance [R6][R7]. A narrow transport body with a wider wheel stance or deployable outriggers is therefore a better fit than making the whole machine wide all the time. |
| Overall length | 0.90-1.50 m | Naio Oz is published at 1.30 m long [R8]; Husky A300 is 0.99 m long [R9][R10]. Those two machines bracket a practical size class for outdoor robots that still turn in tight spaces. Shorter than about 0.90 m leaves too little wheelbase for a manipulator-carrying garden robot; longer than about 1.50 m begins to work against tunnel entrances, end-of-bed turns, and trailer transport. |
| Wheelbase length | 0.45-0.75 m | Husky A300 publishes a wheelbase of 512 mm [R9], which is near the lower end of what still behaves as a stable outdoor platform. A longer wheelbase improves pitch stability and curb approach behavior, but once wheelbase grows much beyond ~0.75 m on this class of robot, turn radius and packaging become harder in small garden headlands. |
| Track width at wheels | 0.50-0.90 m | Husky A300 publishes 566 mm track width [R9]. Farm-ng's developer guidance recommends sizing Amiga's width in proportion to length, warning that poor geometry hurts performance and overheating margin [R7]. A path-first garden robot should therefore aim for about `0.50-0.65 m` narrow mode and `0.70-0.90 m` stabilized mode. |
| Turning radius | 0-1.0 m effective | Naio Oz is designed for small plots and travels slowly in narrow cultivated spaces [R8]. Husky A300 can maneuver faster but is substantially wider than what many permanent-bed gardens tolerate [R9][R10]. For beds and tunnels, zero-turn behavior is only acceptable if it is low-shear; otherwise, a very small effective turning radius with 4WS or differential steering is preferable to aggressive skid-steer on mulch paths. |
| Ground clearance | 70-160 mm | Husky A300 publishes 130 mm ground clearance [R9]; farm-ng Amiga publishes much more clearance because it is a micro-tractor with a different mission profile [R6]. For gardens, the design driver is not plow depth but clearing drip hose, roots, edge boards, shallow ruts, and mulch ridges. That makes `100-160 mm` the practical sweet spot; less than ~70 mm increases snag risk, while much more than ~160 mm raises CG unnecessarily. |
| Maximum routine obstacle crossing | 25-60 mm | This is derived from the same garden-obstacle set: hoses, edging, roots, and mulch berms. Husky requires speed reductions as curb size grows relative to clearance [R9], which argues for setting a modest routine obstacle target instead of assuming the robot can just "climb anything." |
| Empty mass | 90-180 kg | Naio Oz is published at 150 kg [R8], farm-ng Amiga at 150 kg [R6], and Husky A300 at roughly 78.5-105 kg depending on battery [R9][R10]. Those commercial platforms suggest that a serious outdoor robot with weatherproof structure, useful battery, and traction usually lands well above 50 kg. For a garden mobile manipulator, below ~90 kg becomes difficult once a mast, arm, and produce load are added. Above ~180 kg empty, path wear, loading into vehicles, and soil pressure start to work against the permanent-bed model. |
| Gross vehicle mass | 120-230 kg | Husky A300 allows total robot-plus-payload combinations into the ~180 kg range depending on battery and terrain [R9]. Amiga and Oz show that outdoor platforms can carry substantial loads, but the garden use case benefits from staying lighter than general farm micro-tractors [R6][R8]. That yields a practical gross bound of roughly `150-200 kg` recommended and `~230 kg` before penalties dominate. |
| Static path ground pressure | 20-50 kPa target band | UMN and NRCS both emphasize controlled traffic and designated walking paths because wheel traffic is a major cause of compaction [R2][R26][R27]. UMN notes tracked tractors can exert about 4-8 psi and that properly inflated radial tires around 10 psi help keep compaction shallower [R26]. NRCS controlled-traffic guidance references sub-18 psi flotation tires on trafficked rows [R27]. Because a permaculture garden is generally more soil-sensitive than a commodity field, I pushed the robot target lower: `<= 35 kPa` (5.1 psi) on firm paths, `<= 25 kPa` (3.6 psi) on soft paths, and avoiding bed travel whenever possible. This is intentionally conservative relative to farm machinery numbers [R26][R27]. |
| Operating slope during manipulation | 5-10 deg | Husky A300 publishes up to 15 deg allowable side slope and 30 deg climb grade for a pure mobile base [R9], but those values do not include a long off-center manipulator. A manipulator-equipped garden robot should be derated well below the base-only number. Hence `8 deg` side slope and `10 deg` fore-aft are defensible working limits before arm-speed or reach derating becomes necessary. |
| Precision working speed | 0.03-0.20 m/s | Farm-ng Amiga publishes a minimum speed of 10 ft/min, which is about 0.051 m/s [R6]. That is an excellent anchor for manipulation creep. Allowing down to ~0.03 m/s gives smoother visual servoing, while anything much above ~0.20 m/s during close manipulation becomes hard to reconcile with delicate picking and human co-work. |
| Open-path autonomous transit speed | 0.25-0.80 m/s | Naio Oz publishes up to 1.8 km/h, about 0.5 m/s [R8]. Husky A300 publishes up to 2.0 m/s [R9][R10], but that is for a broader UGV role and larger clearances. For gardens, `0.35-0.60 m/s` is a realistic productivity zone and `0.80 m/s` is already aggressive if people, hoses, and trellis wires are nearby. |
| Manual reposition speed | 0.60-1.50 m/s | This is intentionally lower than Husky's `2.0 m/s` because the site geometry is tighter and the robot carries crop-contact tooling [R9]. It is still high enough to move between beds efficiently. |

### 21.3 Manipulator, reach, and end-effector parameter matrix

| Parameter | Acceptable range | Detailed cited explanation for how the range was determined |
|---|---|---|
| Arm DOF | 6-7 DOF, plus lift axis preferred | Six rotational joints are the current industrial baseline, as shown by UR3e and UR5e [R11][R12]. Kinova Gen3 demonstrates the practical value of a 7-DOF arm in a lightweight package [R13]. In mixed canopies with stakes, leaves, and occlusions, the extra null-space freedom is worth a lot, so `6 DOF` is minimum acceptable and `7 DOF` is recommended. |
| Vertical lift travel | 0.50-0.80 m | This is geometry-driven. The same arm has to reach low greens, mid-height peppers, and trellised tomatoes without the whole robot changing height or overextending. A motorized lift effectively turns a medium arm into a larger working envelope with less tip moment than choosing a much longer arm. |
| Lateral side-shift / telescoping slide | 0.20-0.35 m | The need comes from bed geometry, not from arm marketing specs. On a 0.76 m path beside a 0.91 m bed, reaching bed center from path center already costs about 0.84 m before tool offset. A modest side-shift lets the robot keep the arm shorter, lighter, and stiffer while still servicing the bed center and some far-side targets. |
| Effective horizontal arm reach | 0.75-1.05 m | UR3e reaches 500 mm [R11], which is too short for a path-running permanent-bed robot except for bed-edge work. UR5e reaches 850 mm [R12], and Kinova Gen3 reaches about 902 mm [R13]; those are the first arm classes that start to fit the geometry. After adding a lift, side-shift, and tool length, the system-level target becomes `0.95-1.10 m` effective lateral reach. Below about 0.75 m shoulder reach, the robot will miss too much of the bed interior. |
| Effective lateral reach including slide and tool | 0.90-1.20 m | This band comes directly from bed and path arithmetic plus real arm examples [R1]-[R5][R12][R13]. Around `1.0 m` effective reach is the point where the robot can usually service a 3-4 ft bed from the path without driving onto the bed. |
| Full-range continuous payload | 1.5-3.0 kg | UR3e carries 3 kg at 500 mm [R11]; UR5e carries 5 kg at 850 mm [R12]; Kinova Gen3 publishes 2 kg full-range continuous and 4 kg mid-range continuous at ~902 mm [R13]. For a narrow outdoor mobile manipulator, `2-3 kg` continuous at full reach is ambitious but realistic; below about 1.5 kg the tool budget becomes too tight once you include wrist camera, gripper, cutter, and a bit of produce. |
| Mid-range intermittent payload | 3-5 kg | Kinova Gen3's 4 kg mid-range continuous figure is a useful reference [R13], while UR-class arms show that 5 kg is common in the next heavier class [R12]. This supports a design target of `4-5 kg` closer to the base while keeping full-extension loads lower. |
| Tool-tip repeatability | +/-2 mm to +/-10 mm depending mode | UR3e publishes +/-0.03 mm repeatability [R11], but that is a stationary industrial number, not a muddy outdoor mobile-manipulation number. The realistic field target is far looser. A path robot that localizes targets visually can still do useful work if blind repeatability is around `+/-5-10 mm` and visual-servoed final placement is `+/-2-5 mm`. |
| Wrist orientation | roll/yaw near continuous, pitch +/-90 deg or better | UR arms provide very large joint ranges and effectively unconstrained wrist orientations for most tasks [R11][R12]. In cluttered plant canopies, wrist orientation matters almost as much as reach. A garden manipulator should therefore preserve generous wrist rotation instead of sacrificing it for a simplified 4-5 DOF arm. |
| Harvest gripper opening | 10-140 mm | Robotiq's 2F product family gives a practical commercial anchor: 85 mm stroke for 2F-85 and 140 mm for 2F-140 [R22]. A garden robot needs smaller, softer, more compliant contacts than these industrial grippers, but the size envelope is still useful. That is why `10-140 mm` is a good design range for fingers or caging petals. |
| Delicate grasp-force control | 0.2-10 N sensed, 20-60 N non-delicate clamp available | Recent tomato harvesting work reports successful picking while maintaining very low grasp forces around `0.20-0.50 N` [R24]. Blackberry gripper work shows active force control down to `0.5 N`, while still holding payloads producing forces up to `18 N` [R25]. By contrast, Robotiq industrial grippers operate in the `20-235 N` range [R22], which is useful for crates and tools but too high for default produce handling. So the correct requirement is dual-mode: precise low-force sensing and control in the sub-10 N band for produce, plus a higher-force mode for general-purpose gripping [R22][R24][R25]. |
| Gripper aperture speed | 20-150 mm/s typical | Robotiq 2F-85 publishes 20-150 mm/s finger speed [R22]. That is already faster than most delicate harvest motions need. Using it as an upper reference helps avoid designing a slow, unusable gripper while still keeping produce handling gentle. |
| Cutter capacity | 5-12 mm stems | The baseline tasks are tomatoes, peppers, cucumbers, herbs, and small pruning operations, not orchard pruning. Recent tomato work integrates a micro-servo cutter for pedicel cutting rather than a heavy shear [R24]. That supports an `8-12 mm` recommended range, with larger woody cuts left out of scope. |
| Downward tool force at soil surface | 20-80 N | This range is chosen to allow bed-edge scraping, light pressing, and shallow weeding while staying far below digging or hoeing loads. It is also consistent with what a `2-3 kg` full-reach arm can exert without causing destabilizing base moments. |

### 21.4 Power, sensing, environment, and safety parameter matrix

| Parameter | Acceptable range | Detailed cited explanation for how the range was determined |
|---|---|---|
| Traction bus voltage | 24-51.2 V, with 48-51.2 V preferred | Husky A300 runs on a 25.6 V LFP system [R9], farm-ng Amiga uses two 44 V nominal packs [R6], and Kinova Gen3 uses 24 V nominal [R13]. Those numbers show the current ecosystem naturally clusters around 24 V auxiliaries and 25-50 V traction. Because this robot may need 1-3 kW peak traction plus manipulator loads, a 48-51.2 V traction bus reduces current and cable mass relative to 24 V. |
| Installed battery energy | 4.1-7.2 kWh | Amiga uses two 44 V, 15 Ah packs, about 1.32 kWh installed, and reports 3-8 h depending on task [R6]. Husky A300 offers 1.024, 2.048, and 3.072 kWh options, with average runtime of 8, 16, and 24 h for a non-manipulator platform [R9]. UR5e reports about 250 W on a typical program [R12]. Combining these anchors gives a realistic mixed-use mobile-manipulator average of roughly `350-950 W`, which in turn makes `4.1 kWh` the smallest battery that still yields a useful half-day and `5.1-7.2 kWh` the stronger all-day band. |
| Battery chemistry | LFP preferred | Victron publishes 2500 cycles at 80% DoD and 5000 cycles at 50% DoD for modern LFP batteries, with strong continuous-current capability [R16]. Husky A300 also uses LiFePO4 [R9], reinforcing that LFP is a mainstream choice for field robots where cycle life and thermal robustness matter more than maximum gravimetric energy density. |
| Continuous discharge current | 60-200 A depending pack size | Victron publishes 1C continuous discharge and 2C pulse discharge across multiple pack sizes, including 200 A continuous for a 51.2 V 100 Ah class pack [R16]. Given drive peaks, arm motion peaks, and startup surges, the robot should not be built around a low-current battery or BMS. |
| Charging temperature | 0-45 C | Farm-ng's battery spec allows 0-45 C charging [R6], while Husky A300 publishes 0-40 C charging [R9]. That makes `0-40 C` the safer general design target and `0-45 C` the practical absolute ceiling unless the pack has active thermal conditioning. |
| Recharge power | 0.6-1.8 kW | Farm-ng's included charging is intentionally slow, with 4-5 h from empty for a much smaller battery system [R6]. Husky A300 supports upgraded 650 W and 1200 W chargers on larger LFP packs [R9]. Scaling to a 4-7 kWh garden robot suggests that `1.0-1.8 kW` is the right operational target if the goal is same-day turnaround. |
| GNSS accuracy class | centimeter-level RTK | u-blox positions ZED-F9P as a centimeter-level multi-band RTK receiver for machine control and ground robots [R14][R15]. The product-family comparison around F9P and newer modules shows that centimeter-level positioning is now normal for this application class [R14][R15]. That justifies an open-sky requirement of roughly `10-20 mm repeatability` to mapped waypoints. |
| GNSS update rate | 10-20 Hz | Precision ground robotics does not require racing-drone update rates, but it does benefit from smoother state estimation during low-speed maneuvers. ZED-F9P-class hardware is capable of rates in this band depending on mode [R14]. |
| Navigation lidar FOV and range | 180-270 deg and 8-25 m | SICK TiM781 publishes 270 deg aperture, 25 m maximum range, 8 m typical range on 10% remission targets, and IP67 [R17]. That is a good outdoor-navigation anchor: garden robots do not need long automotive range, but they do need durable weatherproof perception with enough reach to stop smoothly and map row ends. |
| Safety lidar protective field | about 3 m and 275 deg class | SICK nanoScan3 publishes a 3 m protective field and 275 deg scanning angle, and is explicitly positioned for mobile platforms, AMRs, and cobots [R18]. That makes it a reasonable benchmark for the protective-sensing class, even if the final system chooses a different model. |
| Wrist depth camera range | 0.10-1.50 m task range, with special attention below 0.5 m | RealSense D455 publishes an ideal range of `0.6-6 m`, minimum depth distance around `52 cm`, global shutter, and `<2%` depth error at 4 m [R19]. Luxonis OAK-D Pro publishes ideal depth range around `70 cm-12 m`, while the wide version brings ideal range down to `40 cm-6 m`; it also offers global-shutter stereo, active IR, and IP-rated PoE enclosures in some variants [R20][R21]. The implication is important: a wrist camera for harvesting often needs a closer range than a general navigation depth camera provides by default, so either autofocus RGB, a short-range depth sensor, or a multi-camera stack is justified. |
| Camera framerate | 30-120 fps depending role | D455 supports up to 90 fps depth and 30 fps RGB at the listed modes [R19]; OAK-D Pro publishes up to 60 fps color and 120 fps stereo [R20]. That makes `30 fps` the floor and `45-60 fps` a strong practical target for crop approach and visual servoing. |
| Sensor ingress protection | IP65-IP67 exposed, IP54 minimum internal | TiM781 is IP67 [R17]. Luxonis notes that PoE OAK enclosures are IP65 or IP67 depending family, while many USB cameras are not natively IP-rated unless used with special cables or enclosures [R21]. Farm-ng Amiga publishes IP65 and Husky A300 IP54 [R6][R9]. The cited pattern is clear: exposed outdoor garden sensors should be IP65 or better, while robot-level protection below IP54 starts to look underbuilt for hose-down and field splash. |
| Manipulator ingress protection | IP54 minimum at arm, with external shielding if using indoor cobots | UR3e and UR5e are IP54 [R11][R12]. Kinova Gen3 publishes IP33 [R13], which is attractive on weight and power but weak for direct outdoor spray and dust exposure. This is why the spec recommends an outdoor-protected arm envelope or additional covers if a lightweight indoor cobot is reused. |
| Onboard compute | >= 40 TOPS, 16-32 GB RAM | This is partly a market inference rather than a vendor requirement. The sensing stack above implies concurrent vision inference, mapping, teleop video, and planning. Recent OAK devices only contribute about 4 TOPS on-device [R20], which is useful but not enough to replace the main computer once multi-camera crop perception is added. That is why the robot should carry stronger central compute than the sensors themselves. |
| Human-safe reduced speed | 0.05-0.15 m/s | This range is set by combining low-speed field practice with mobile-robot stopping distances and the presence of humans. Husky A300 stopping-distance tables show that even moderate-speed outdoor robots need meaningful distance to stop, especially with payload and slope [R9]. In a shared garden, the answer is not better braking alone; it is slower proximate behavior. |
| Operating noise | <60 dBA at 1 m | UR3e publishes less than 60 dB(A) for the arm [R11]. That is a good benchmark for a robot intended to share space with gardeners, visitors, or community spaces. |

### 21.5 Detailed derivation notes by subsystem

#### 21.5.1 Why the width range is narrow

The width requirement is the single most important geometry constraint, and it comes more from horticulture than robotics.

- UMN recommends sizing beds so a gardener can reach the center without stepping into them and explicitly warns that stepping in beds causes compaction [R1][R2].
- Penn State recommends a maximum raised-bed width of 4 ft for adults [R3].
- Penn State community-garden guidance includes walkways as narrow as 18-24 in, while another Penn State gardening reference recommends 3 ft between multiple raised beds [R4][R5].

Those sources imply that a robot built for permanent-bed gardens must not assume field-lane widths. That is why the spec narrows the transport body to `0.43-0.65 m`. The lower bound is not from path geometry; it is from component packaging. The upper bound is from the site itself.

#### 21.5.2 Why the robot should stay on the paths

The soil references are unusually clear on this point:

- UMN says to use designated walking paths through planting beds and to use beds no wider than 4 ft so you can reach across them [R2].
- UMN's compaction guidance identifies wheel traffic as the major cause of compaction and notes that lower contact pressure reduces compaction intensity [R26].
- NRCS controlled-traffic guidance recommends using the same tracks, limiting traffic to 25% of the surface, and keeping flotation-tire inflation below 18 psi on trafficked rows [R27].

That is why the robot architecture is based on path travel plus lateral reach. A robot that routinely drives on beds can be built, but it conflicts with the design logic of intensive permanent-bed systems.

#### 21.5.3 Why the reach target lands near 1 meter

The reach requirement is not arbitrary. It falls directly out of garden geometry:

- A 0.76 m path plus a 0.91 m bed means bed center sits about 0.84 m from path center.
- UR3e's 500 mm reach is therefore too short for most of the bed from a path-running robot [R11].
- UR5e at 850 mm and Kinova Gen3 at about 900 mm are the first common arm classes that fit the geometry without forcing the base onto the bed [R12][R13].

That is why the spec settles on `0.85-0.95 m` shoulder reach and about `1.0 m` effective lateral reach after side-shift and tool offset. That number is derived from the bed, not from arm catalogs.

#### 21.5.4 Why the payload target is intentionally modest

This robot is not a palletizer. It is a narrow outdoor mobile manipulator.

- Kinova Gen3's published `2.0 kg` full-range continuous and `4.0 kg` mid-range continuous values show what is achievable in a lightweight 7-DOF arm class [R13].
- UR3e and UR5e show the neighboring classes at 3 kg / 500 mm and 5 kg / 850 mm [R11][R12].

For garden work, the required tools are relatively light: a soft gripper, camera, cutter, nozzle, or a few kilograms of produce. The bigger system problem is tip moment, not raw arm payload. That is why `2-3 kg` full-reach payload is the right requirement band.

#### 21.5.5 Why the gripper must support both sub-1 N and tens-of-newtons regimes

The gripper has to do two contradictory things:

- hold delicate fruit without bruising it
- still pick up tools, crates, and stems when needed

The research and product references split cleanly into these two regimes:

- tomato harvesting work reports successful cycles while maintaining `0.20-0.50 N` grasp forces [R24]
- blackberry work demonstrates `0.5 N` low-force control and successful handling with retention-force awareness in the low-single-digit newton range [R25]
- Robotiq industrial grippers operate at `20-235 N` and show what the non-delicate utility end looks like [R22]

That is why the spec requires a delicate closed-loop range beginning around `0.2 N`, while still retaining a much higher-force mode for general utility tasks.

#### 21.5.6 Why 4.1 kWh is the minimum serious battery

The battery target comes from triangulating three current product classes:

- farm-ng Amiga: about `1.32 kWh` installed, with runtime from `3-8 h` depending on use [R6]
- Husky A300: `1.024-3.072 kWh` with `8-24 h` average runtime for a non-manipulator UGV [R9]
- UR5e: about `250 W` on a typical program [R12]

The Husky numbers are low because the platform is not carrying an arm and is not constantly performing crop-contact work. The Amiga numbers are higher because towing and soil engagement drive energy up [R6]. A garden mobile manipulator lives between those worlds, which is why its expected average is closer to `350-950 W` and why anything much below `4.1 kWh` starts looking too short-ranged for useful daily work.

#### 21.5.7 Why the environmental spec is harsher than many arms can natively meet

There is a mismatch between common indoor cobots and outdoor garden duty:

- UR3e and UR5e are IP54 [R11][R12]
- Kinova Gen3 is IP33 [R13]
- farm-ng Amiga is IP65 [R6]
- Husky A300 is IP54 [R9]
- SICK TiM781 is IP67 [R17]
- IP-rated Luxonis enclosures can reach IP65 or IP67 depending on model [R21]

That means the mobile base and exposed sensors can readily be made field-capable, but the arm often becomes the weak link. The recommendation for IP65-class robot durability is therefore a system requirement, not a claim that every off-the-shelf cobot already meets it unmodified.

#### 21.5.8 Why the autonomy recommendation remains supervised-first

The harvesting papers show progress, but they also show why caution is warranted:

- tomato harvesting under occlusion still reports about `80%` overall success and cycle times around `24 s` [R24]
- recent fruit-harvesting gripper work explicitly frames clutter and occlusion as core manipulation challenges [R23]

That is good enough to justify semi-autonomous harvest and strong scouting autonomy. It is not good enough to assume "set it loose for the day" in a mixed garden without site-specific validation.

## 22. Research Notes and Sources

[R1] UMN Extension, Raised bed gardens. <https://extension.umn.edu/planting-and-growing-guides/raised-bed-gardens>

[R2] UMN Extension, Living soil, healthy garden. <https://extension.umn.edu/managing-soil-and-nutrients/living-soil-healthy-garden>

[R3] Penn State Extension, How to Construct a Raised Bed in the Garden. <https://extension.psu.edu/how-to-construct-a-raised-bed-in-the-garden>

[R4] Penn State Extension, Creating a Community Garden. <https://extension.psu.edu/programs/master-gardener/counties/chester/how-to-gardening-brochures/creating-a-community-garden-1>

[R5] Penn State Extension, Raised Bed Gardening - York County Master Gardener. <https://extension.psu.edu/programs/master-gardener/counties/york/york-master-gardener-articles/garden-design-techniques/raised-bed-gardening>

[R6] farm-ng, The Amiga product page. <https://store.farm-ng.com/products/la-maquina-amiga>

[R7] farm-ng Developers, Amiga mechanical assembly guidance. <https://amiga.farm-ng.com/docs/hardware/mechanics/>

[R8] Naio Technologies, OZ brochure / product literature. <https://naio-technologies.com/wp-content/uploads/2021/04/2021_brochure-oz_en.pdf>

[R9] Clearpath Robotics, Husky A300 user manual. <https://docs.clearpathrobotics.com/docs_robots/outdoor_robots/husky/a300/user_manual_husky>

[R10] Clearpath Robotics, Husky A300 product page. <https://clearpathrobotics.com/husky-unmanned-ground-vehicle-robot/>

[R11] Universal Robots, UR3e technical specifications. <https://www.universal-robots.com/manuals/EN/HTML/SW10_12/Content/prod-usr-man/complianceUR3e/H_g5_sections/appendix_g5/tech_spec_data.htm>

[R12] Universal Robots, UR5e technical specifications. <https://www.universal-robots.com/manuals/EN/HTML/SW10_6/Content/prod-usr-man/hardware/arm_e-Series/UR5e/H_g5_sections/appendix_g5/tech_spec_sheet.htm>

[R13] Kinova Robotics, KINOVA Gen3 one-pager / technical specifications. <https://www.kinovarobotics.com/uploads/Kinova_Onepager_Gen3_2024_EN.pdf>

[R14] u-blox, ZED-F9P product summary. <https://content.u-blox.com/sites/default/files/ZED-F9P_ProductSummary_UBX-17005151.pdf>

[R15] u-blox, ZED-F9P product page. <https://www.u-blox.com/en/product/zed-f9p-module>

[R16] Victron Energy, Lithium NG technical data. <https://www.victronenergy.com/media/pg/Lithium_NG_battery_12%2C8_V/en/technical-data.html>

[R17] SICK, TiM781 operating instructions / product information. <https://www.sick.com/media/docs/5/05/905/operating_instructions_tim781_en_im0082905.pdf>

[R18] SICK, nanoScan3 mobile-platform safety scanner overview. <https://www.sick.com/us/en/sick-launches-new-ultra-compact-safety-laser-scanner-nanoscan3/w/press-nanoscan3>

[R19] RealSense, Depth Camera D455 product page. <https://www.realsenseai.com/products/real-sense-depth-camera-d455f/>

[R20] Luxonis, OAK-D Pro product page. <https://shop.luxonis.com/products/oak-d-pro>

[R21] Luxonis, environmental and IP-rating guidance. <https://docs.luxonis.com/hardware/platform/environmental-specifications/ip-rating>

[R22] Robotiq, 2F-85 / 2F-140 specifications and instruction manual. <https://assets.robotiq.com/website-assets/support_documents/document/2F-85_2F-140_TM_InstructionManual_20200211.pdf>

[R23] Velasquez et al., "Compact robotic gripper with tandem actuation for selective fruit harvesting." <https://arxiv.org/abs/2408.06674>

[R24] Ansari et al., "A Novel Approach to Tomato Harvesting Using a Hybrid Gripper with Semantic Segmentation and Keypoint Detection." <https://arxiv.org/abs/2512.03684>

[R25] Gunderman et al., "Tendon-Driven Soft Robotic Gripper for Berry Harvesting." <https://arxiv.org/abs/2103.04270>

[R26] UMN Extension, Soil compaction. <https://extension.umn.edu/soil-management-and-health/soil-compaction>

[R27] NRCS, Controlled traffic farming to reduce compaction (E334A). <https://www.nrcs.usda.gov/sites/default/files/2023-01/CSP%20FY2023%20Conservation%20Enhancement%20Activity%20Job%20Sheets%20-%20Nebraska_1.pdf>

Important note:

- Several numeric recommendations in this document remain **engineering inferences** rather than direct manufacturer requirements. The difference is now made explicit: wherever possible, the range is tied to specific published dimensions or performance data, and where the final number is a synthesis, the text states that openly and explains the interpolation.

## 23. Alternative Options Considered, Including Negative Options

This section is deliberately broader than a "best option" analysis. It lists the main architecture options that were available for each subsystem, including options that are technically feasible but were **not** chosen because they fit the permaculture/polyculture use case poorly.

### 23.1 Mobility architecture options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Narrow wheeled path-running base with arm | Chosen baseline | Fits permanent-bed paths, preserves beds, can reach multiple crop types, lowest infrastructure burden among general-purpose options. | Still vulnerable to tipping, mud, and clutter; requires careful reach/stability design. |
| Low-ground-pressure tracked base | Acceptable alternate | Better traction on soft ground and slopes; can reduce sinkage if contact patch is large. | Higher drag, more path disturbance in turning, more debris ingestion, more undercarriage maintenance, and often less friendly to fine maneuvering around mulch, drip lines, and tunnel floors. |
| Wheeled skid-steer | Rejected for baseline | Simple mechanically, compact, easy to control at low cost. | High lateral shear on mulch and finished paths; more rutting and surface disturbance than steering wheels or articulated modules. This conflicts with protected permanent paths. |
| 4WD with Ackermann steering only | Not chosen as primary steering mode | Common automotive-style geometry, efficient rolling, lower scrub than skid-steer. | Turning radius is usually too large for short headlands and narrow market-garden geometry unless wheelbase is made very short, which hurts stability. |
| 4WD + 4WS | Preferred baseline mobility | Reduces turning radius without skid-scrub, works well in narrow paths, keeps rolling efficiency high. | More mechanically and electronically complex than simple front-steer or skid-steer. |
| Independent swerve / steer-drive wheel modules | Strong alternate | Excellent maneuverability, low-shear turning, can decouple transport width from stability stance. | More expensive, more exposed actuators, harder to ruggedize against mud, plant debris, and washdown. |
| Omni / mecanum wheels | Rejected | Superb lateral maneuverability on hard smooth floors. | Very poor fit for dirt, mulch, gravel, wet tunnels, roots, and hose crossings; high sensitivity to debris and low drawbar traction. |
| Over-row straddler robot | Rejected for this garden type | Proven in specialty-crop rows and vineyards. Naio markets TED as an autonomous straddler for under-vine work [R28]. | Assumes repeatable row spacing and an over-row geometry. Mixed permanent beds with companion planting, offsets, and varied trellis widths do not match the straddler model well. It also tends to make the machine wider and less backyard- or tunnel-friendly. |
| Large row-crop weeding carrier | Rejected | Very productive in uniform row vegetables. Naio's DINO/Orio class exists because large beds and uniform crop rows reward wide autonomous cultivation [R29]. | Too large and specialized for small polyculture beds; optimized for row spacing regularity, not mixed planting. |
| Legged quadruped | Rejected | Excellent obstacle negotiation and terrain adaptation. Spot shows that a quadruped can carry payload, self-right, and traverse steps and slopes [R30][R31]. | For garden work, legs solve the wrong problem. They are costlier, less energy-efficient, lower-runtime per kWh, and less stable during crop-contact manipulation. Foot placement also introduces repeated point loads and plant-strike risk in dense planting. |
| Biped / humanoid | Rejected | Human-form access to human environments and tools. | Worst combination of cost, complexity, runtime, and reliability for this task. It fits paths, but not the economics or robustness needs of a garden robot. |
| Flying UAV / multicopter | Rejected as primary garden robot | Excellent for scouting, mapping, and spraying. DJI positions Agras T50 for spraying/spreading with 40 kg / 50 kg payloads and dual radar/binocular sensing [R32]-[R34]. | A drone is not a good primary care-and-harvest robot. Limited contact capability, rotor wash, safety concerns near people and trellises, short battery endurance, and poor suitability for pruning, harvesting, tote transport, or precise under-canopy work all work against it. A UAV is a complementary subsystem, not the core robot. |
| Fixed gantry / Cartesian bed robot | Rejected for general gardens | Extremely precise, mechanically simple, and strong for one fixed rectangle. FarmBot explicitly offers fixed installations over 1.5 m x 3 m and 3 m x 6 m work envelopes [R35]. | Requires installed rails or gantry structure over each controlled area. Great for a dedicated research or backyard bed, poor for a heterogeneous multi-bed garden, pathways, orchards, tunnels, and seasonal reconfiguration. |
| Overhead rail / pipe-rail greenhouse robot | Rejected for open permaculture gardens | Very good in controlled greenhouse layouts. GRoW is specifically built around greenhouse harvesting logistics and infrastructure [R36][R37]. | Depends on greenhouse structure or rail environment. It does not generalize to outdoor beds, living paths, orchard edges, or changing layouts without major fixed infrastructure. |
| Cable-suspended / wire-suspended robot | Rejected | Keeps weight off soil and beds, potentially large reach. | Needs poles, anchors, or overhead support; positioning under wind and variable sag is harder outdoors; installation burden is high for home or market-garden scale. |
| Tractor-towed or tractor-mounted implement | Rejected | Very productive for spraying or weeding over larger acreages; laser weeders and many sprayers fit this model [R38]. | Violates the intended scale, increases compaction and access burden, and assumes tractor availability. For a permaculture garden, this is usually too large and too infrastructure-dependent. |

### 23.2 Why legs and flying were not chosen, explicitly

Because you called these out directly, the reasoning is worth making explicit:

- **Legs** are best when the terrain itself is the dominant difficulty. In a garden, the dominant difficulty is usually not rock-hopping or stair climbing; it is delicate crop interaction in narrow soft paths. A quadruped such as Spot is impressive, but its published battery is only `605 Wh` with `90 minutes` average runtime and a `14 kg` payload limit on the robot deck [R31]. That is a weak starting point for an all-day harvest/care platform compared with a wheeled LFP base carrying several kilowatt-hours.
- **Flying** is best when the robot should not touch the crop. DJI's Agras T50 is strong evidence for the usefulness of drones in spraying and mapping, with 40 kg spraying payload, 50 kg spreading payload, and high-area-rate field operations [R32]-[R34]. But the same properties that make it good at aerial application make it poor at picking tomatoes, carrying totes, clipping stems, manipulating irrigation, or moving through a tunnel full of hanging vines.

### 23.3 Steering and undercarriage options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Pneumatic low-pressure tires | Chosen baseline | Good shock isolation, lower ground pressure, forgiving on gravel and roots, easy to source. | Puncture risk and pressure maintenance. |
| Solid tires | Rejected for baseline | Puncture-proof and simple. | Harsher ride, higher vibration to sensors and arm, poorer flotation on soft paths. |
| Narrow high-pressure tires | Rejected | Simple and compact. | Higher contact pressure and more rutting, which works against soil and path protection. |
| Wide turf tires | Alternate | Gentle on soft ground, common on light utility equipment. | Can reduce steering precision and packaging efficiency in very narrow paths. |
| Rubber tracks | Alternate | Strong traction and flotation. | More maintenance, higher scrub, more drag, harder cleaning. |
| Passive suspension only | Alternate | Simpler and robust. | Less control of arm base attitude during precision manipulation. |
| Active suspension / leveling | Rejected for baseline | Better stability on slopes and uneven ground. | Significant cost and complexity for limited benefit at this scale if wheel stance and arm planning are already conservative. |

### 23.4 Manipulator architecture options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Single 6- or 7-DOF arm on vertical lift | Chosen baseline | Best balance of dexterity, cost, weight, and general-purpose capability. | Still requires careful cable management, weather protection, and arm-base stabilization. |
| Single fixed-base arm with no lift | Rejected for baseline | Simpler, cheaper, fewer moving parts. | Forces a longer arm or taller base to cover low and high crops, which hurts stiffness, payload, and anti-tip performance. |
| Dual-arm robot | Rejected | Higher potential throughput; one arm can hold foliage while the other harvests. | Doubles cost, wiring, failure points, and mass; increases envelope complexity near people; too much complexity for first serious garden robot. |
| SCARA arm | Rejected | Fast and stiff for planar tasks. | Poor 3D canopy access and limited out-of-plane dexterity in dense mixed crops. |
| Delta robot | Rejected | Very fast, low moving mass. | Best for overhead pick-and-place in structured workspaces, not for reaching into trellised foliage from a mobile path robot. |
| Cartesian arm mounted on mobile base | Rejected | Precise linear motion and simple kinematics. | Bulky structure, poor reach around occlusions, and difficult packaging on a narrow mobile platform. |
| Telescoping boom with 2-4 DOF wrist | Alternate for limited-task robot | Stiff, compact, and simpler than a full arm. | Not dexterous enough for mixed crop harvest and pruning, especially with occluded fruit or odd approach angles. |
| Continuum / snake arm | Rejected | Can weave through clutter and avoid obstacles. | Outdoor precision, repeatability, washdown durability, and payload are still less mature than conventional arms for this use case. |
| No arm, only task-specific downward tools | Rejected as general platform | Strong for path weeding or spraying. | Cannot generalize to selective harvest, pruning, clip placement, or tote handling. |

### 23.5 Arm degree-of-freedom options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| 4-5 DOF simplified arm | Rejected | Lower cost and easier control. | Too many unreachable wrist orientations in cluttered plant canopies. |
| 6 DOF arm | Minimum acceptable | Standard industrial baseline; enough for many tasks [R11][R12]. | Still more kinematically constrained than 7 DOF in dense foliage. |
| 7 DOF arm | Chosen recommendation | Better null-space control and obstacle avoidance, with commercial examples like Kinova Gen3 [R13]. | Slightly more cost and control complexity. |
| 8+ DOF arm without clear purpose | Rejected for baseline | Maximum dexterity. | Complexity rises faster than real-world value unless a specific constrained task needs it. |

### 23.6 End-effector options for harvest and handling

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Soft finger gripper with force sensing and optional cutter | Chosen baseline | Works across many fruits and vegetables, allows gentle grasping, supports stem cutting [R24][R25]. | More mechanically complex than a single suction cup and still not universal across every crop morphology. |
| Vacuum / suction cup | Rejected as baseline | Simple for smooth exposed fruit. | Struggles with dirty, wet, porous, hairy, or occluded produce; can fail when fruit is partly hidden by leaves or oddly oriented. |
| Industrial parallel-jaw gripper | Rejected as baseline | Highly versatile, commercially available, large stroke and force range [R22]. | Too rigid and too force-heavy as a default produce gripper; better for tools and fixtures than fruit. |
| Underactuated adaptive finger gripper | Alternate | Better than hard parallel jaws for irregular shapes. | Still often less gentle and less crop-specific than a produce-oriented soft gripper. |
| Multi-finger anthropomorphic hand | Rejected | Maximum dexterity in principle. | Expensive, fragile, harder to clean, and not yet a good value proposition for muddy outdoor agriculture. |
| Needle / impaling gripper | Rejected | Strong hold on some produce. | Food-safety, damage, and contamination concerns make it a poor fit for fresh-market garden crops. |
| Whole-cluster cut-and-catch tool | Alternate for specific crops only | Excellent for vine tomatoes or cluster harvest in controlled systems. | Too crop-specific for a polyculture robot; mixed beds require single-item and mixed-tool capability. |
| Shaker / comb / stripping tool | Rejected for baseline | Useful for berries, olives, or highly specific harvest modes. | Too damaging and too low-selectivity for a mixed garden with frequent ripe/unripe adjacency. |
| Electroadhesive / gecko / adhesive gripper | Rejected | Interesting low-force contact concept. | Dust, moisture, waxy leaves, and soil contamination reduce practical reliability outdoors. |

### 23.7 Cutting and pruning options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Small servo or motorized cutter | Chosen baseline | Compact, easy to integrate with fruit harvest head, enough for garden stems [R24]. | Not suitable for woody pruning and still needs blade-cleaning and jam detection. |
| Pneumatic shears | Rejected | Fast and powerful. | Requires compressor or air infrastructure, adds hoses, noise, and maintenance. |
| Large electric lopper / saw | Rejected | Handles woody stems. | Overkill, higher safety burden, and outside the scope of annual vegetable and herb care. |
| Heated wire / thermal cutter | Rejected | Can cut some thin plant tissues. | Burn risk, residue buildup, inconsistent cutting across crops, and extra power draw. |

### 23.8 Weeding and treatment options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Shallow mechanical path and bed-edge weeding | Chosen baseline | Low chemical use, low energy, relatively simple tool physics, works with path-running robot. | Limited in dense in-row mixed beds and can still disturb mulch or drip lines if perception is weak. |
| Precision laser weeding | Rejected for baseline | Carbon Robotics shows lasers can achieve sub-millimeter weed targeting with no soil disturbance [R38]. | Today this approach is still large, expensive, power-hungry, and field-row oriented. Carbon's product family starts at `1,633 kg` and runs from `2 m` to `12 m` widths [R38], which is fundamentally outside the scale of a permanent-bed garden robot. |
| Flame weeding | Rejected | Effective for some stale-seedbed and path tasks. | Fire risk around mulch, drip tape, dry biomass, tunnels, and human-shared gardens is too high. |
| Steam / hot water / hot foam | Rejected | Can be chemical-free. | Heavy water demand, large thermal energy demand, slower cycle times, and bulky plumbing for a small mobile platform. |
| Electrocution weeding | Rejected | Potential non-chemical option. | Safety burden, plant-discrimination difficulty, and uncertain energy efficiency at this scale. |
| Micro-dose herbicide spot spray | Alternate, but not preferred | Very effective in some commercial precision-ag systems. | Often conflicts with permaculture/organic goals and still creates drift, residue, and beneficial-organism concerns. |
| Blanket spray treatment | Rejected | Simple operationally. | Contradicts the precision, low-input design goal and risks non-target impact. |
| Mulch-only weed suppression with no robot tool | Not a robot baseline | Ecologically strong management practice. | Valuable horticulturally, but not a robotic capability by itself. |

### 23.9 Powertrain and energy options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| LFP battery-electric | Chosen baseline | Good cycle life, thermal stability, low noise, simple energy architecture [R16]. | Heavier than higher-energy chemistries for the same stored energy. |
| NMC / high-energy lithium-ion | Rejected for baseline | Higher gravimetric energy density. | Lower thermal margin and often worse cycle-life economics for a daily outdoor work robot. |
| Lead-acid battery | Rejected | Cheap and familiar. | Too heavy for the delivered energy, poor cycle performance, and bad match for a narrow manipulator platform. |
| Small gasoline or diesel engine | Rejected | Long runtime and easy refueling. | Noise, vibration, fumes, maintenance, and fire risk all work against garden, tunnel, and human-shared operation. |
| Hybrid engine-electric | Rejected | Runtime extension with smaller battery. | Adds both engine complexity and battery complexity; usually unjustified at this small scale. |
| Hydraulic powertrain | Rejected | High force density. | Leak risk, maintenance burden, noise, and cleanliness problems are poor fits for produce handling and community-scale gardens. |
| Tethered electric robot | Rejected | Unlimited runtime, very light onboard battery requirement. | Cable snagging on beds, trellises, tools, feet, and pathways is a major operational problem in mixed gardens. |
| Onboard solar-only | Rejected | Attractive sustainability story. | Panel area on a small robot is nowhere near enough to sustain manipulation and traction loads in real time. |
| Swappable battery packs | Alternate / recommended option | Reduces downtime and allows smaller fixed charger infrastructure. | Adds human handling and mechanical latch complexity; still a good option if ergonomics are solved. |
| Hydrogen fuel cell | Rejected | Fast refueling and long endurance in theory. | High cost, fuel logistics, safety integration, and lack of practical benefit at this size. |

### 23.10 Localization and navigation options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| RTK GNSS + odometry + IMU + lidar + vision | Chosen baseline | Best robustness across open sky, partial canopy, tunnels, and manipulation work [R14][R17][R19]-[R21]. | Highest sensing and integration complexity of the navigation options. |
| GNSS only | Rejected | Simple and cost-effective in open fields. | Fails or degrades badly under canopy, near buildings, and in tunnels; not enough for close crop interaction. |
| Vision-only SLAM | Rejected as sole navigation source | Rich semantic information and no need for RTK subscription. | Sensitive to lighting, seasonality, dust on lenses, repetitive foliage, and nighttime or low-contrast conditions. |
| Lidar-only navigation | Rejected as sole navigation source | Strong geometry sensing in many outdoor conditions. | Cannot by itself classify ripeness, crop type, or treatment target well enough; foliage geometry is also ambiguous. |
| Buried perimeter wire / guidewire | Rejected | Very mature in robotic mowers and simple navigation. | Too inflexible for changing bed layouts, new crop maps, and bed-specific tasking. |
| AprilTags / QR landmarks | Alternate for development only | Cheap, precise, easy to prototype. | Maintenance burden, visual clutter, weathering, and poor aesthetics in a garden intended for routine human use. |
| UWB beacons | Alternate | Useful when GNSS is poor. | Requires infrastructure deployment, calibration, and upkeep; usually better as a site-specific supplement than the core navigation stack. |
| Rail-guided movement | Rejected for open garden | Highly deterministic navigation. | Requires fixed infrastructure and greatly reduces flexibility. |

### 23.11 Perception options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| RGB + RGB-D + lidar + force sensing | Chosen baseline | Balanced sensing for geometry, semantics, and contact. | More sensor fusion, calibration, and cleaning burden than a simpler stack. |
| RGB only | Rejected as sole stack | Cheapest and easiest to train from. | Weak depth estimation under occlusion and variable lighting without extra calibration or motion assumptions. |
| Depth only | Rejected as sole stack | Strong geometry. | Weak semantic understanding of ripeness, disease, and species. |
| Multispectral as primary camera | Rejected as primary stack | Strong for stress detection and research phenotyping. | Adds cost and complexity without replacing ordinary close-range manipulation vision. Better as an optional add-on. |
| Radar-heavy perception | Rejected | Good in fog, rain, and dust. | Resolution is too coarse for fruit picking and tool placement in small gardens. |
| Ultrasonic-heavy perception | Rejected | Cheap and simple. | Too low resolution for navigation around crop clutter and unusable for precise manipulation. |

### 23.12 Harvest logistics options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Small onboard tote or crate | Chosen baseline | Simple, low infrastructure, supports selective harvest. | Payload is limited and tote exchange still interrupts work. |
| No onboard storage, item-by-item handoff | Rejected | Avoids carry weight. | Requires constant human presence or a second robot. |
| Trailer or follower cart | Rejected for baseline | Higher bulk payload. | Harder to maneuver in narrow garden headlands and paths. |
| Dock-and-transfer bin system | Alternate future option | Good for scaling productivity. | Requires site-specific docking infrastructure and more complex workflow orchestration. |

### 23.13 Autonomy and operations options

| Option | Status in this spec | Why it is attractive | Why it was not chosen as the baseline |
|---|---|---|---|
| Supervised autonomy | Chosen baseline | Strong productivity gain while preserving a human safety and quality check. | Requires a human nearby for exception handling and reduces the headline "lights-out" autonomy story. |
| Full teleoperation only | Rejected as primary mode | Lowest autonomy risk, easier to deploy early. | Gives up the main labor-saving benefit and is tedious for repetitive scouting and path following. |
| Unattended full autonomy | Rejected for baseline | Highest labor reduction in theory. | Current harvest and mixed-garden edge cases remain too brittle; occlusion, ripeness ambiguity, and safety around people still justify human supervision [R23][R24]. |
| Teach-and-repeat only | Rejected as sole mode | Simple and robust for repetitive routes. | Not enough adaptation when plants grow, flop, shift, or when objects appear in paths. |
| Swarm of many tiny robots | Rejected | Elegant redundancy and low individual risk. | Fleet management, charging, traffic coordination, weatherproofing, and per-robot sensing overhead become significant quickly. |

### 23.14 Summary of why the rejected options lose

The options that were not chosen mostly fail for one of six reasons:

1. They require **too much fixed infrastructure** for a garden that may evolve seasonally.
2. They are optimized for **uniform rows or greenhouse layouts**, not mixed beds.
3. They impose **too much soil or path disturbance**.
4. They have **poor energy efficiency or runtime** relative to useful work.
5. They are **too specialized** for only one task such as spraying or weeding.
6. They create **too much safety, cost, or maintenance burden** for a human-shared garden.

## 24. Additional Sources for Alternative-Option Analysis

[R28] Naio Technologies, TED Robot. <https://www.naio-technologies.com/en/ted-robot/>

[R29] Naio Technologies, DINO / ORIO product page. <https://www.naio-technologies.com/en/dino/>

[R30] Boston Dynamics, Spot product page. <https://bostondynamics.com/products/spot/>

[R31] Boston Dynamics, Spot robot specifications. <https://www.bostondynamics.com/sites/default/files/inline-files/spot-specifications.pdf>

[R32] DJI Agriculture, Agras T50 product page. <https://ag.dji.com/t50>

[R33] DJI Agriculture, Agras T50 specifications. <https://ag.dji.com/t50/specs>

[R34] DJI Agriculture newsroom, Agras T50 and T25 global launch. <https://ag.dji.com/newsroom/agras-t50-and-t25-global-launch>

[R35] FarmBot, Genesis and Genesis XL product page. <https://farm.bot/pages/genesis>

[R36] Ridder / MetoMotion, GRoW Tomato Harvesting Robot. <https://grow.ridder.com/>

[R37] MetoMotion, Autonomous Greenhouse Robot. <https://metomotion.com/>

[R38] Carbon Robotics, LaserWeeder G2 product family. <https://carbonrobotics.com/>
