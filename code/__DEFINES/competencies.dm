// Skill competency tier constants
#define COMPETENCY_TIER_BASIC 1
#define COMPETENCY_TIER_INTERMEDIATE 2
#define COMPETENCY_TIER_ADVANCED 3

/// Default time multiplier applied when a mob lacks the required competency.
#define UNSKILLED_TIME_MULTIPLIER 3

// Department badge hex colors for competencies
#define COMPETENCY_COLOR_COMBAT "#e05252"
#define COMPETENCY_COLOR_MEDICAL "#4ea1f3"
#define COMPETENCY_COLOR_CHEMISTRY "#9b6ef3"
#define COMPETENCY_COLOR_ENGINEERING "#e6b422"

/// Returns the singleton [/datum/competency] instance for the given competency typepath.
#define GetCompetencyRef(A) (SSskills.all_competencies[A])
