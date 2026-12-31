// Skill competency tier constants
#define COMPETENCY_TIER_BASIC 1
#define COMPETENCY_TIER_INTERMEDIATE 2
#define COMPETENCY_TIER_ADVANCED 3

// License fees the library console charges to print a skill manual of each tier
#define SKILL_BOOK_FEE_BASIC 200
#define SKILL_BOOK_FEE_INTERMEDIATE 500
#define SKILL_BOOK_FEE_ADVANCED 1000

/// Time multiplier for being taught by someone with a skill manual, compared to studying it alone.
#define SKILL_TEACHING_TIME_MULTIPLIER 0.5

/// Default time multiplier applied when a mob lacks the required competency.
#define UNSKILLED_TIME_MULTIPLIER 3

/// Base delay given to normally-instant actions when the user is unskilled, before UNSKILLED_TIME_MULTIPLIER is applied.
#define UNSKILLED_INSTANT_ACTION_DELAY (1 SECONDS)

/// Time someone without Robotics needs to open a mech's maintenance panel or a cyborg's chassis cover.
#define UNSKILLED_ROBOTICS_PANEL_DELAY (5 SECONDS)

/// Time multiplier for cooking (crafting food, cutting, microwaving, grilling, baking) without Cooking.
#define UNSKILLED_COOKING_TIME_MULTIPLIER 2
/// How many food quality levels are lost when someone without Cooking made the food. Never goes below edible.
#define UNSKILLED_COOKING_QUALITY_PENALTY 2

// Weapon handling penalties for users lacking the gun's required_competency. Spread and recoil are set on each /datum/skill/combat.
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
