/// Base datum for discrete, binary skill competencies stored on a [/datum/mind].
/datum/competency
	/// Unique string identifier for lookup and persistence.
	var/id
	/// Display name shown to players and admins.
	var/name = "Competency"
	/// Short description of what this competency covers.
	var/desc = ""
	/// Difficulty tier constant (COMPETENCY_TIER_*).
	var/tier = COMPETENCY_TIER_BASIC
	/// Hex color used in UI badges for the owning department.
	var/department_color = COMPETENCY_COLOR_ENGINEERING
	/// List of prerequisite [/datum/competency] typepaths required before learning.
	var/list/prerequisites = list()
	/// Base duration required to study or teach this competency.
	var/study_time = 20 SECONDS
	abstract_type = /datum/competency

/// Returns the human-readable tier label for this competency.
/datum/competency/proc/get_tier_name()
	return SSskills.competency_tier_names[tier]

/// Comparator sorting competencies by ascending tier, then alphabetically by name.
/proc/cmp_competency_tier_name_asc(datum/competency/first, datum/competency/second)
	return cmp_numeric_asc(first.tier, second.tier) || cmp_text_asc(first.name, second.name)
