// Learning by doing: people without a competency slowly pick it up by successfully doing the work it covers.

/// Returns how many practice points `competency_type` needs to be learned by doing, or 0 if it can only be learned from books and chips.
/proc/get_competency_practice_threshold(competency_type)
	var/datum/competency/comp = GetCompetencyRef(competency_type)
	if(!comp)
		return 0
	switch(comp.tier)
		if(COMPETENCY_TIER_BASIC)
			return CONFIG_GET(number/practice_threshold_basic)
		if(COMPETENCY_TIER_INTERMEDIATE)
			return CONFIG_GET(number/practice_threshold_intermediate)
	return 0

/// Returns TRUE if learning by doing is switched on.
/proc/learning_by_doing_enabled()
	return !CONFIG_GET(flag/disable_skill_competencies) && !CONFIG_GET(flag/disable_learn_by_doing)

/// Returns this mind's practice points towards `competency_type`.
/datum/mind/proc/get_competency_practice(competency_type)
	return competency_practice[competency_type] || 0

/**
 * Adds practice points towards `competency_type`, teaching it once the threshold is reached.
 *
 * Only one point per COMPETENCY_PRACTICE_COOLDOWN is counted for each competency, so repeating a trivial action over and over does not help.
 * Returns TRUE if the practice counted.
 */
/datum/mind/proc/add_competency_practice(competency_type, points = 1)
	if(!learning_by_doing_enabled() || has_competency(competency_type))
		return FALSE
	var/threshold = get_competency_practice_threshold(competency_type)
	if(threshold <= 0)
		return FALSE
	if(length(get_missing_competency_prerequisites(competency_type)))
		return FALSE
	var/last_practice = competency_practice_times[competency_type]
	if(last_practice && world.time < last_practice + COMPETENCY_PRACTICE_COOLDOWN)
		return FALSE
	competency_practice_times[competency_type] = world.time

	var/datum/competency/comp = GetCompetencyRef(competency_type)
	var/old_points = get_competency_practice(competency_type)
	var/new_points = min(old_points + points, threshold)
	if(new_points >= threshold)
		competency_practice -= competency_type
		competency_practice_times -= competency_type
		if(!add_competency(competency_type, silent = TRUE))
			return FALSE
		if(current)
			to_chat(current, span_boldnotice("You've learned [comp.name] through practice!"))
		return TRUE
	competency_practice[competency_type] = new_points
	if(current && old_points < threshold / 2 && new_points >= threshold / 2)
		to_chat(current, span_notice("You're getting the hang of [comp.name]."))
	return TRUE

/// Clears all practice progress, for example after a lobotomy or by admins.
/datum/mind/proc/clear_competency_practice()
	competency_practice.Cut()
	competency_practice_times.Cut()

/// Credits this mob with having successfully done work covered by `competency_type`. Returns TRUE if it counted as practice.
/mob/proc/practice_competency(competency_type, points = 1)
	if(!isliving(src) || issilicon(src) || !mind)
		return FALSE
	if(has_competency(competency_type)) // Also covers admins, omnicompetent mobs and disabled competencies
		return FALSE
	return mind.add_competency_practice(competency_type, points)

/// Credits the cook behind `mind_ref`, a REF() as stored by TRAIT_HANDMADE, with practicing Cooking.
/proc/practice_cooking_by_ref(mind_ref)
	var/datum/mind/cook = locate(mind_ref)
	if(istype(cook))
		cook.current?.practice_competency(/datum/competency/service/cooking)
