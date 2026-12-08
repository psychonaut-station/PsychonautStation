// Skill competency tier constants
#define COMPETENCY_TIER_BASIC 1
#define COMPETENCY_TIER_INTERMEDIATE 2
#define COMPETENCY_TIER_ADVANCED 3

/// Default time multiplier applied when a mob lacks the required competency.
#define UNSKILLED_TIME_MULTIPLIER 3

/// Base delay given to normally-instant actions when the user is unskilled, before UNSKILLED_TIME_MULTIPLIER is applied.
#define UNSKILLED_INSTANT_ACTION_DELAY (1 SECONDS)

/// Percent chance that a machine finished by someone without Machine Construction gets faulty wiring.
#define FAULTY_WIRING_CHANCE 50
/// Percent chance that touching a machine with faulty wiring shocks the user.
#define FAULTY_WIRING_SHOCK_CHANCE 50
/// Time a skilled engineer needs to repair faulty wiring.
#define FAULTY_WIRING_REPAIR_TIME (5 SECONDS)

/// Time someone without Robotics needs to open a mech's maintenance panel or a cyborg's chassis cover.
#define UNSKILLED_ROBOTICS_PANEL_DELAY (5 SECONDS)

/// Learning by doing only counts one practice point per competency in this window, so spamming a trivial action does not teach anything.
#define COMPETENCY_PRACTICE_COOLDOWN (10 SECONDS)

/// Time multiplier for cooking (crafting food, cutting, microwaving, grilling, baking) without Cooking.
#define UNSKILLED_COOKING_TIME_MULTIPLIER 2
/// How many food quality levels are lost when someone without Cooking made the food. Never goes below edible.
#define UNSKILLED_COOKING_QUALITY_PENALTY 2

// Weapon handling penalties for users lacking the gun's required_competency
/// Extra max spread (degrees) for unskilled laser/energy weapon users.
#define UNSKILLED_LASER_SPREAD 18
/// Extra max spread (degrees) for unskilled firearm users.
#define UNSKILLED_FIREARM_SPREAD 25
/// Extra max spread (degrees) for unskilled heavy weapon users.
#define UNSKILLED_HEAVY_SPREAD 35
/// Recoil multiplier for unskilled laser/energy weapon users.
#define UNSKILLED_LASER_RECOIL_MULT 1.75
/// Recoil multiplier for unskilled firearm users.
#define UNSKILLED_FIREARM_RECOIL_MULT 2
/// Recoil multiplier for unskilled heavy weapon users.
#define UNSKILLED_HEAVY_RECOIL_MULT 3
/// Recoil floor for unskilled users, so recoil-less guns still kick.
#define UNSKILLED_MIN_RECOIL 1
/// Extra time unskilled users need to load a magazine, load rounds, rack or clear a jam.
#define UNSKILLED_GUN_HANDLING_DELAY (1.5 SECONDS)
/// Percent chance per shot that an unskilled user jams a ballistic gun.
#define UNSKILLED_JAM_CHANCE 3
/// Percent chance per shot that an unskilled user drops a heavy weapon.
#define UNSKILLED_HEAVY_DROP_CHANCE 10
/// Percent chance per shot that an unskilled user is pushed back a tile by a heavy weapon.
#define UNSKILLED_HEAVY_KNOCKBACK_CHANCE 25

// Department badge hex colors for competencies
#define COMPETENCY_COLOR_COMBAT "#e05252"
#define COMPETENCY_COLOR_MEDICAL "#4ea1f3"
#define COMPETENCY_COLOR_CHEMISTRY "#9b6ef3"
#define COMPETENCY_COLOR_ENGINEERING "#e6b422"
#define COMPETENCY_COLOR_SERVICE "#58b368"
#define COMPETENCY_COLOR_SCIENCE "#d65db1"

/// Returns the singleton [/datum/competency] instance for the given competency typepath.
#define GetCompetencyRef(A) (SSskills.all_competencies[A])
