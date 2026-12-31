/// Disables skill competency requirements so all mobs act as competent.
/datum/config_entry/flag/disable_skill_competencies

/// Disables learning by doing: people can then only learn competencies from books, chips and their job.
/datum/config_entry/flag/disable_learn_by_doing

/// Practice points (one per successful job) needed to learn a Basic competency by doing. 0 disables it for Basic.
/datum/config_entry/number/practice_threshold_basic
	default = 25
	min_val = 0

/// Practice points needed to learn an Intermediate competency by doing. 0 disables it for Intermediate. Advanced competencies are never learned by doing.
/datum/config_entry/number/practice_threshold_intermediate
	default = 50
	min_val = 0

/// At or below this many active crew, anyone can print skill books from the library console. 0 disables the exception.
/datum/config_entry/number/skeleton_crew_threshold
	default = 15
	min_val = 0

/datum/mind
	/// Competencies this mind only has because an active skillchip grants them, each with the practice points it had before the chip, restored when the chip comes out.
	/// They are not really learned, so they are never copied, forgotten or restored.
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
	if(student.mind.has_learned_competency(competency_type)) // Knowing it only from a skillchip does not stop learning it for good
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
		if(!bypass_prereqs && length(get_missing_competency_prerequisites(competency_type)))
			return FALSE
		// Known only from a skillchip so far; learning it for real keeps it once the chip comes out
		LAZYREMOVE(chip_granted_competencies, competency_type)
		if(!silent && current)
			var/datum/skill/comp = GetSkillRef(competency_type)
			to_chat(current, span_notice("You have learned [comp.name]."))
		return TRUE
	if(!can_learn_competency(competency_type, bypass_prereqs))
		return FALSE
	set_level(competency_type, SKILL_LEVEL_NOVICE, silent)
	return TRUE

/// Grants `competency_type` together with every prerequisite it needs, for starting kits like jobs.
/datum/mind/proc/add_competency_with_prerequisites(competency_type)
	var/datum/skill/comp = GetSkillRef(competency_type)
	for(var/prereq_type in comp?.prerequisites)
		add_competency_with_prerequisites(prereq_type)
	add_competency(competency_type, silent = TRUE)

/// Removes `competency_type` from this mind if present. Returns TRUE if removed.
/datum/mind/proc/remove_competency(competency_type, silent = FALSE)
	if(!has_competency(competency_type))
		return FALSE
	LAZYREMOVE(chip_granted_competencies, competency_type)
	set_level(competency_type, SKILL_LEVEL_NONE, silent)
	return TRUE

/// Grants `competency_type` while a skillchip stays active. Returns TRUE if the chip taught something the mind did not know.
/datum/mind/proc/add_chip_competency(competency_type)
	if(has_competency(competency_type))
		return FALSE
	var/practice = get_competency_practice(competency_type)
	if(!add_competency(competency_type, bypass_prereqs = TRUE, silent = TRUE))
		return FALSE
	LAZYSET(chip_granted_competencies, competency_type, practice)
	return TRUE

/// Takes back a competency a skillchip granted, unless it has since been learned for real, and gives back the practice it had before.
/datum/mind/proc/remove_chip_competency(competency_type)
	if(!LAZYFIND(chip_granted_competencies, competency_type))
		return FALSE
	var/practice = chip_granted_competencies[competency_type]
	if(!remove_competency(competency_type, silent = TRUE))
		return FALSE
	if(practice > 0)
		set_experience(competency_type, practice, silent = TRUE)
	return TRUE

/// Grants all registered competencies to this mind idempotently.
/datum/mind/proc/grant_all_competencies(silent = TRUE)
	for(var/competency_type in SSskills.competency_skills)
		var/datum/skill/comp = SSskills.competency_skills[competency_type]
		var/max_level = comp.get_max_level()
		LAZYREMOVE(chip_granted_competencies, competency_type)
		if(get_skill_level(competency_type) < max_level)
			set_level(competency_type, max_level, silent)

/// Wipes every learned competency and its practice from this mind, for example after a lobotomy. Active skillchips keep granting theirs. Returns the names of the forgotten competencies.
/datum/mind/proc/forget_all_competencies(obj/item/organ/brain/brain)
	practiced_on = null
	if(!brain && iscarbon(current))
		var/mob/living/carbon/carbon_body = current
		brain = carbon_body.get_organ_slot(ORGAN_SLOT_BRAIN)
	var/list/active_chips = list()
	if(brain)
		for(var/obj/item/skillchip/competency/chip in brain.skillchips)
			if(chip.active && chip.competency_type)
				active_chips[chip.competency_type] = chip
	var/list/forgotten = list()
	for(var/competency_type in SSskills.competency_skills)
		if(active_chips[competency_type])
			LAZYSET(chip_granted_competencies, competency_type, 0)
			var/obj/item/skillchip/competency/chip = active_chips[competency_type]
			chip.set_granted_mind(src)
			if(get_skill_level(competency_type) < SKILL_LEVEL_NOVICE)
				set_level(competency_type, SKILL_LEVEL_NOVICE, silent = TRUE)
			continue
		if(LAZYFIND(chip_granted_competencies, competency_type))
			chip_granted_competencies[competency_type] = 0 // Practice goes too, even if the chip keeps the competency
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
			target_mind.add_competency(competency_type, bypass_prereqs = TRUE, silent = TRUE)
