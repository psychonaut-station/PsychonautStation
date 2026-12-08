/// Returns TRUE if this mind has learned `competency_type`.
/datum/mind/proc/has_competency(competency_type)
	if(!competency_type)
		return FALSE
	return !isnull(competencies[competency_type])

/// Returns a list of missing prerequisite [/datum/competency] refs for `competency_type`.
/datum/mind/proc/get_missing_competency_prerequisites(competency_type)
	var/list/missing = list()
	var/datum/competency/comp = GetCompetencyRef(competency_type)
	if(!comp)
		return missing
	for(var/prereq_type in comp.prerequisites)
		if(!has_competency(prereq_type))
			var/datum/competency/prereq = GetCompetencyRef(prereq_type)
			if(prereq)
				missing += prereq
	return missing

/**
 * Returns why `student` can't learn `competency_type` from a book, chip or injector right now, as a balloon alert, or null if they can.
 * `self` words the "already known" reason for when the student is the one being told.
 */
/proc/get_competency_learning_blocker(mob/living/student, competency_type, bypass_prereqs = FALSE, self = TRUE)
	if(CONFIG_GET(flag/disable_skill_competencies))
		return "skill competencies are disabled!"
	var/datum/competency/comp = GetCompetencyRef(competency_type)
	if(!comp)
		return "nothing to learn!"
	if(!isliving(student) || !student.mind)
		return "cannot learn this!"
	if(student.stat == DEAD)
		return "they are dead!"
	if(student.mind.has_competency(competency_type))
		return self ? "you already know this!" : "already knows this!"
	if(!bypass_prereqs)
		var/list/missing = comp.get_prerequisite_names(student.mind)
		if(length(missing))
			return "requires [english_list(missing)] first!"
	return null

/// Returns TRUE if this mind is eligible to learn `competency_type`.
/datum/mind/proc/can_learn_competency(competency_type, bypass_prereqs = FALSE)
	if(!(competency_type in SSskills.all_competencies))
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
	competencies[competency_type] = TRUE
	if(!silent && current)
		var/datum/competency/comp = GetCompetencyRef(competency_type)
		to_chat(current, span_notice("You have learned [comp.name]."))
	return TRUE

/// Removes `competency_type` from this mind if present. Returns TRUE if removed.
/datum/mind/proc/remove_competency(competency_type, silent = FALSE)
	if(!has_competency(competency_type))
		return FALSE
	competencies -= competency_type
	if(!silent && current)
		var/datum/competency/comp = GetCompetencyRef(competency_type)
		if(comp)
			to_chat(current, span_notice("You have forgotten [comp.name]."))
	return TRUE

/// Grants all registered competencies to this mind idempotently.
/datum/mind/proc/grant_all_competencies(silent = TRUE)
	for(var/comp_type in SSskills.all_competencies)
		if(has_competency(comp_type))
			continue
		competencies[comp_type] = TRUE
		if(!silent && current)
			var/datum/competency/comp = GetCompetencyRef(comp_type)
			to_chat(current, span_notice("You have learned [comp.name]."))

/// Wipes every competency from this mind, for example after a lobotomy. Returns the names of the forgotten competencies.
/datum/mind/proc/forget_all_competencies()
	var/list/forgotten = list()
	for(var/comp_type in competencies)
		var/datum/competency/comp = GetCompetencyRef(comp_type)
		if(comp)
			forgotten += comp.name
	competencies.Cut()
	clear_competency_practice()
	return forgotten

/// Copies all competencies from this mind onto `target_mind`.
/datum/mind/proc/copy_competencies_to(datum/mind/target_mind)
	if(!target_mind)
		return
	for(var/comp_type in competencies)
		target_mind.competencies[comp_type] = TRUE
