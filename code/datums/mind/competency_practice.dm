// Learning by doing: people without a competency slowly pick it up by successfully doing the work it covers.

/datum/mind
	/// What this mind already practiced on, as weakrefs, typepaths or practice spots. Redoing the same work teaches nothing new.
	var/list/practiced_on

/// Returns how many practice points `competency_type` needs to be learned by doing, or 0 if it can only be learned from books and chips.
/proc/get_competency_practice_threshold(competency_type)
	var/datum/skill/comp = GetSkillRef(competency_type)
	return comp?.is_competency() ? comp.get_practice_threshold() : 0

/// Returns TRUE if learning by doing is switched on.
/proc/learning_by_doing_enabled()
	return !CONFIG_GET(flag/disable_skill_competencies) && !CONFIG_GET(flag/disable_learn_by_doing)

/// Returns this mind's practice points towards `competency_type`.
/datum/mind/proc/get_competency_practice(competency_type)
	if(!competency_type || !(competency_type in known_skills) || has_competency(competency_type))
		return 0
	return get_skill_exp(competency_type)

/**
 * Adds practice points towards `competency_type`, teaching it once the threshold is reached.
 *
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
	var/datum/skill/comp = GetSkillRef(competency_type)
	var/old_points = get_competency_practice(competency_type)
	var/new_points = min(old_points + points, threshold)
	set_experience(competency_type, new_points, silent = TRUE)
	if(new_points >= threshold)
		if(current)
			to_chat(current, span_boldnotice("You've learned [comp.name] through practice!"))
		return TRUE
	if(current && old_points < threshold / 2 && new_points >= threshold / 2)
		to_chat(current, span_notice("You're getting the hang of [comp.name]."))
	return TRUE

/// Clears all practice progress, for example after a lobotomy or by admins.
/datum/mind/proc/clear_competency_practice()
	practiced_on = null
	for(var/competency_type in chip_granted_competencies)
		chip_granted_competencies[competency_type] = 0
	for(var/competency_type in SSskills.competency_skills)
		if(get_skill_level(competency_type) == SKILL_LEVEL_NONE && get_skill_exp(competency_type) > 0)
			set_experience(competency_type, 0, silent = TRUE)

/// Credits this mob with having successfully done work covered by `competency_type`. Returns TRUE if it counted as practice.
/mob/proc/practice_competency(competency_type, points = 1)
	if(!isliving(src) || issilicon(src) || !mind)
		return FALSE
	if(has_competency(competency_type)) // Also covers admins, omnicompetent mobs and disabled competencies
		return FALSE
	return mind.add_competency_practice(competency_type, points)

/**
 * Like practice_competency(), but work on the same thing only ever counts once per person, so taking something apart and putting it back teaches nothing.
 *
 * `practiced_thing` identifies the work: a weakref for objects that survive being taken apart, a typepath for things made by hand,
 * or get_practice_spot() for things built in place.
 */
/mob/proc/practice_competency_once(competency_type, practiced_thing)
	if(!mind || (practiced_thing in mind.practiced_on))
		return FALSE
	if(!practice_competency(competency_type))
		return FALSE
	LAZYADD(mind.practiced_on, practiced_thing)
	return TRUE

/// Identifies `kind` of work done on the turf of `location` for practice_competency_once(). Used where the built object is replaced whenever it is taken apart.
/proc/get_practice_spot(kind, atom/location)
	var/turf/spot = get_turf(location)
	return "[kind] [spot?.x],[spot?.y],[spot?.z]"

/// Credits the cook behind `mind_ref`, a REF() as stored by TRAIT_HANDMADE, with practicing Cooking.
/proc/practice_cooking_by_ref(mind_ref)
	var/datum/mind/cook = locate(mind_ref)
	if(istype(cook))
		cook.current?.practice_competency(/datum/skill/service/cooking)
