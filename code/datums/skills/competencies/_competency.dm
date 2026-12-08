/// Base datum for discrete, binary skill competencies stored on a [/datum/mind].
/datum/skill/competency
	abstract_type = /datum/skill/competency
	skill_category = SKILL_CATEGORY_COMPETENCY
	affected_by_exp_multiplier = FALSE
	name = "Competency"
	desc = ""
	/// Difficulty tier constant (COMPETENCY_TIER_*).
	var/tier = COMPETENCY_TIER_BASIC
	/// Hex color used in UI badges for the owning department.
	var/department_color = "#ffffff"
	/// List of prerequisite [/datum/skill/competency] typepaths required before learning.
	var/list/prerequisites = list()
	/// Base duration required to study or teach this competency.
	var/study_time = 20 SECONDS
	/// Whether this competency can be learned through practice (learning by doing).
	var/can_practice = FALSE

/// Returns the practice point threshold for learning by doing, or 0 if not learnable by practice.
/datum/skill/competency/proc/get_practice_threshold()
	if(!can_practice)
		return 0
	switch(tier)
		if(COMPETENCY_TIER_BASIC)
			return CONFIG_GET(number/practice_threshold_basic)
		if(COMPETENCY_TIER_INTERMEDIATE)
			return CONFIG_GET(number/practice_threshold_intermediate)
	return 0

/datum/skill/competency/get_exp_thresholds()
	var/threshold = get_practice_threshold()
	return list(0, threshold > 0 ? threshold : 1)

/datum/skill/competency/level_gained(datum/mind/mind, new_level, old_level, silent)
	if(silent || !mind?.current)
		return
	to_chat(mind.current, span_notice("You have learned [name]."))

/datum/skill/competency/level_lost(datum/mind/mind, new_level, old_level, silent)
	if(silent || !mind?.current)
		return
	to_chat(mind.current, span_notice("You have forgotten [name]."))

/// Returns the human-readable tier label for this competency.
/datum/skill/competency/proc/get_tier_name()
	return SSskills.competency_tier_names[tier]

/// Returns the names of this competency's prerequisites. Given a mind, only lists the ones it has not learned yet.
/datum/skill/competency/proc/get_prerequisite_names(datum/mind/missing_for)
	var/list/names = list()
	for(var/prereq_type in prerequisites)
		var/datum/skill/competency/prereq = GetSkillRef(prereq_type)
		if(prereq && !missing_for?.has_competency(prereq_type))
			names += prereq.name
	return names

/// Comparator sorting competencies by ascending tier, then alphabetically by name.
/proc/cmp_competency_tier_name_asc(datum/skill/competency/a, datum/skill/competency/b)
	return cmp_numeric_asc(a.tier, b.tier) || cmp_text_asc(a.name, b.name)
