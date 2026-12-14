/datum/mind
	/// Competencies this mind only has because an active skillchip grants them. They are not really learned, so they are never copied, forgotten or restored.
	var/list/chip_granted_competencies

/// Returns TRUE if this mind has learned `competency_type`.
/datum/mind/proc/has_competency(competency_type)
	return !!(competency_type && (competency_type in SSskills.competency_skills) && (competency_type in known_skills) && get_skill_level(competency_type) >= SKILL_LEVEL_NOVICE)

/// Returns a list of missing prerequisite [/datum/skill] refs for `competency_type`.
/datum/mind/proc/get_missing_competency_prerequisites(competency_type)
	var/list/missing = list()
	var/datum/skill/comp = GetSkillRef(competency_type)
	if(!comp?.is_competency())
		return missing
	for(var/prereq_type in comp.prerequisites)
		if(!has_competency(prereq_type))
			var/datum/skill/prereq = GetSkillRef(prereq_type)
			if(prereq)
				missing += prereq
	return missing

/**
 * Returns why `student` can't learn `competency_type` from a book or a teacher right now, as a balloon alert, or null if they can.
 * `self` words the "already known" reason for when the student is the one being told.
 */
/proc/get_competency_learning_blocker(mob/living/student, competency_type, self = TRUE)
	if(CONFIG_GET(flag/disable_skill_competencies))
		return "skill competencies are disabled!"
	var/datum/skill/comp = GetSkillRef(competency_type)
	if(!comp?.is_competency())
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

/// Returns TRUE if this mind knows `competency_type` for real, not just from an active skillchip.
/datum/mind/proc/has_learned_competency(competency_type)
	return has_competency(competency_type) && !LAZYFIND(chip_granted_competencies, competency_type)

/// Grants `competency_type` to this mind if eligible. Returns TRUE on success.
/datum/mind/proc/add_competency(competency_type, bypass_prereqs = FALSE, silent = FALSE)
	if(LAZYFIND(chip_granted_competencies, competency_type))
		// Known only from a skillchip so far; learning it for real keeps it once the chip comes out
		LAZYREMOVE(chip_granted_competencies, competency_type)
		return TRUE
	if(!can_learn_competency(competency_type, bypass_prereqs))
		return FALSE
	set_level(competency_type, SKILL_LEVEL_NOVICE, silent)
	return TRUE

/// Removes `competency_type` from this mind if present. Returns TRUE if removed.
/datum/mind/proc/remove_competency(competency_type, silent = FALSE)
	if(!has_competency(competency_type))
		return FALSE
	LAZYREMOVE(chip_granted_competencies, competency_type)
	set_level(competency_type, SKILL_LEVEL_NONE, silent)
	return TRUE

/// Grants `competency_type` while a skillchip stays active. Returns TRUE if the chip taught something the mind did not know.
/datum/mind/proc/add_chip_competency(competency_type)
	if(has_competency(competency_type) || !add_competency(competency_type, bypass_prereqs = TRUE, silent = TRUE))
		return FALSE
	LAZYADD(chip_granted_competencies, competency_type)
	return TRUE

/// Takes back a competency a skillchip granted, unless it has since been learned for real.
/datum/mind/proc/remove_chip_competency(competency_type)
	if(!LAZYFIND(chip_granted_competencies, competency_type))
		return FALSE
	return remove_competency(competency_type, silent = TRUE)

/// Grants all registered competencies to this mind idempotently.
/datum/mind/proc/grant_all_competencies(silent = TRUE)
	for(var/competency_type in SSskills.competency_skills)
		var/datum/skill/comp = SSskills.competency_skills[competency_type]
		var/max_level = comp.get_max_level()
		LAZYREMOVE(chip_granted_competencies, competency_type)
		if(get_skill_level(competency_type) < max_level)
			set_level(competency_type, max_level, silent)

/// Wipes every learned competency and its practice from this mind, for example after a lobotomy. Active skillchips keep granting theirs. Returns the names of the forgotten competencies.
/datum/mind/proc/forget_all_competencies()
	var/list/forgotten = list()
	for(var/competency_type in SSskills.competency_skills)
		if(LAZYFIND(chip_granted_competencies, competency_type))
			continue
		var/datum/skill/comp = SSskills.competency_skills[competency_type]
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
		if(!has_learned_competency(competency_type))
			continue
		var/lvl = get_skill_level(competency_type)
		if(lvl > SKILL_LEVEL_NONE)
			target_mind.set_level(competency_type, lvl, silent = TRUE)
