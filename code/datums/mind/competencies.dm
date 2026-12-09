/// Returns TRUE if this mind has learned `competency_type`.
/datum/mind/proc/has_competency(competency_type)
	return !!(competency_type && (competency_type in SSskills.competency_skills) && (competency_type in known_skills) && get_skill_level(competency_type) >= SKILL_LEVEL_NOVICE)

/// Returns a list of missing prerequisite [/datum/skill/competency] refs for `competency_type`.
/datum/mind/proc/get_missing_competency_prerequisites(competency_type)
	var/list/missing = list()
	var/datum/skill/competency/comp = GetSkillRef(competency_type)
	if(!istype(comp))
		return missing
	for(var/prereq_type in comp.prerequisites)
		if(!has_competency(prereq_type))
			var/datum/skill/competency/prereq = GetSkillRef(prereq_type)
			if(prereq)
				missing += prereq
	return missing

/**
 * Returns why `student` can't learn `competency_type` from a book, chip or injector right now, as a balloon alert, or null if they can.
 * `self` words the "already known" reason for when the student is the one being told.
 */
/proc/get_competency_learning_blocker(mob/living/student, competency_type, self = TRUE)
	if(CONFIG_GET(flag/disable_skill_competencies))
		return "skill competencies are disabled!"
	var/datum/skill/competency/comp = GetSkillRef(competency_type)
	if(!istype(comp))
		return "nothing to learn!"
	if(!isliving(student) || !student.mind)
		return "cannot learn this!"
	if(student.stat == DEAD)
		return "they are dead!"
	if(student.mind.has_competency(competency_type))
		return self ? "you already know this!" : "already knows this!"
	var/list/missing = comp.get_prerequisite_names(student.mind)
	if(length(missing))
		return "requires [english_list(missing)] first!"
	return null

/// Returns TRUE if this mind is eligible to learn `competency_type`.
/datum/mind/proc/can_learn_competency(competency_type, bypass_prereqs = FALSE)
	if(!(competency_type in SSskills.competency_skills))
		return FALSE
	if(has_competency(competency_type))
		return FALSE
	if(!bypass_prereqs && length(get_missing_competency_prerequisites(competency_type)))
		return FALSE
	return TRUE

/// Grants `competency_type` to this mind if eligible. Returns TRUE on success.
/datum/mind/proc/add_competency(competency_type, bypass_prereqs = FALSE, silent = FALSE)
	if(!can_learn_competency(competency_type, bypass_prereqs))
		return FALSE
	set_level(competency_type, SKILL_LEVEL_NOVICE, silent)
	return TRUE

/// Removes `competency_type` from this mind if present. Returns TRUE if removed.
/datum/mind/proc/remove_competency(competency_type, silent = FALSE)
	if(!has_competency(competency_type))
		return FALSE
	set_level(competency_type, SKILL_LEVEL_NONE, silent)
	return TRUE

/// Grants all registered competencies to this mind idempotently.
/datum/mind/proc/grant_all_competencies(silent = TRUE)
	for(var/competency_type in SSskills.competency_skills)
		var/datum/skill/competency/comp = SSskills.competency_skills[competency_type]
		var/max_level = comp.get_max_level()
		if(get_skill_level(competency_type) < max_level)
			set_level(competency_type, max_level, silent)

/// Wipes every competency and its practice from this mind, for example after a lobotomy. Returns the names of the forgotten competencies.
/datum/mind/proc/forget_all_competencies()
	var/list/forgotten = list()
	for(var/competency_type in SSskills.competency_skills)
		var/datum/skill/competency/comp = SSskills.competency_skills[competency_type]
		var/lvl = get_skill_level(competency_type)
		if(lvl > SKILL_LEVEL_NONE)
			forgotten += comp.name
		if(lvl > SKILL_LEVEL_NONE || get_skill_exp(competency_type) > 0)
			set_level(competency_type, SKILL_LEVEL_NONE, silent = TRUE)
	return forgotten

/// Copies all learned competencies from this mind onto `target_mind`.
/datum/mind/proc/copy_competencies_to(datum/mind/target_mind)
	if(!target_mind)
		return
	for(var/competency_type in SSskills.competency_skills)
		var/lvl = get_skill_level(competency_type)
		if(lvl > SKILL_LEVEL_NONE)
			target_mind.set_level(competency_type, lvl, silent = TRUE)
