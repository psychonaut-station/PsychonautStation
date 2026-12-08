/datum/mind/proc/init_known_skills()
	for (var/type in GLOB.skill_types)
		known_skills[type] = list(SKILL_LEVEL_NONE, 0)

///Return the amount of EXP needed to go to the next level. Returns 0 if max level
/datum/mind/proc/exp_needed_to_level_up(skill)
	var/datum/skill/S = GetSkillRef(skill)
	var/list/thresholds = S.get_exp_thresholds()
	var/lvl = update_skill_level(skill)
	if(lvl >= length(thresholds)) //If we're already past the last exp threshold
		return 0
	return thresholds[lvl + 1] - known_skills[skill][SKILL_EXP]

///Adjust experience of a specific skill
/datum/mind/proc/adjust_experience(skill, amt, silent = FALSE, force_old_level = 0)
	var/datum/skill/S = GetSkillRef(skill)
	var/old_level = force_old_level ? force_old_level : known_skills[skill][SKILL_LVL] //Get current level of the S skill
	var/mult = 1
	if(S.affected_by_exp_multiplier)
		experience_multiplier = initial(experience_multiplier)
		for(var/key in experience_multiplier_reasons)
			experience_multiplier += experience_multiplier_reasons[key]
		mult = experience_multiplier
	known_skills[skill][SKILL_EXP] = max(0, known_skills[skill][SKILL_EXP] + amt * mult) //Update exp. Prevent going below 0
	known_skills[skill][SKILL_LVL] = update_skill_level(skill)//Check what the current skill level is based on that skill's exp
	if(known_skills[skill][SKILL_LVL] > old_level)
		S.level_gained(src, known_skills[skill][SKILL_LVL], old_level, silent)
	else if(known_skills[skill][SKILL_LVL] < old_level)
		S.level_lost(src, known_skills[skill][SKILL_LVL], old_level, silent)

///Set experience of a specific skill to a number
/datum/mind/proc/set_experience(skill, amt, silent = FALSE)
	var/datum/skill/S = GetSkillRef(skill)
	var/old_level = known_skills[skill][SKILL_LVL]
	amt = max(0, amt)
	known_skills[skill][SKILL_EXP] = amt
	var/new_level = update_skill_level(skill)
	known_skills[skill][SKILL_LVL] = new_level
	if(new_level > old_level)
		S.level_gained(src, new_level, old_level, silent)
	else if(new_level < old_level)
		S.level_lost(src, new_level, old_level, silent)

///Set level of a specific skill
/datum/mind/proc/set_level(skill, newlevel, silent = FALSE)
	var/datum/skill/S = GetSkillRef(skill)
	var/list/thresholds = S.get_exp_thresholds()
	newlevel = clamp(newlevel, 1, length(thresholds))
	set_experience(skill, thresholds[newlevel], silent)

///Check what the current skill level is based on that skill's exp
/datum/mind/proc/update_skill_level(skill)
	var/datum/skill/S = GetSkillRef(skill)
	var/list/thresholds = S.get_exp_thresholds()
	var/exp = known_skills[skill][SKILL_EXP]
	var/i = 0
	for(var/req in thresholds)
		i++
		if(exp >= req)
			continue
		return i - 1 //Return level based on the last exp requirement that we were greater than
	return i //If we had greater EXP than even the last exp threshold, we return the last level

/// Wipes every skill matching `category_mask`. Returns the names of skills that had a learned level.
/datum/mind/proc/forget_skills(category_mask = SKILL_CATEGORY_COMPETENCY)
	var/list/forgotten = list()
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/S = SSskills.all_skills[skill_type]
		if(!(S.skill_category & category_mask))
			continue
		var/lvl = get_skill_level(skill_type)
		if(lvl > SKILL_LEVEL_NONE)
			forgotten += S.name
		if(lvl > SKILL_LEVEL_NONE || get_skill_exp(skill_type) > 0)
			set_level(skill_type, SKILL_LEVEL_NONE, silent = TRUE)
	return forgotten

/// Copies skills matching `category_mask` from this mind onto `target_mind`.
/datum/mind/proc/copy_skills_to(datum/mind/target_mind, category_mask = SKILL_CATEGORY_COMPETENCY, copy_exp = FALSE)
	if(!target_mind)
		return
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/S = SSskills.all_skills[skill_type]
		if(!(S.skill_category & category_mask))
			continue
		if(copy_exp)
			target_mind.set_experience(skill_type, get_skill_exp(skill_type), silent = TRUE)
		else if(get_skill_level(skill_type) > SKILL_LEVEL_NONE)
			target_mind.set_level(skill_type, get_skill_level(skill_type), silent = TRUE)

/// Grants all skills matching `category_mask` up to their max level idempotently.
/datum/mind/proc/grant_all_skills(category_mask = SKILL_CATEGORY_COMPETENCY, silent = TRUE)
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/S = SSskills.all_skills[skill_type]
		if(!(S.skill_category & category_mask))
			continue
		var/max_level = S.get_max_level()
		if(get_skill_level(skill_type) >= max_level)
			continue
		set_level(skill_type, max_level, silent)

/// Clears partial XP/practice on unlearned skills matching `category_mask`.
/datum/mind/proc/clear_skill_practice(category_mask = SKILL_CATEGORY_COMPETENCY)
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/S = SSskills.all_skills[skill_type]
		if(!(S.skill_category & category_mask))
			continue
		if(get_skill_level(skill_type) == SKILL_LEVEL_NONE && get_skill_exp(skill_type) > 0)
			set_experience(skill_type, 0, silent = TRUE)

///Gets the skill's singleton and returns the result of its get_skill_modifier
/datum/mind/proc/get_skill_modifier(skill, modifier)
	var/datum/skill/S = GetSkillRef(skill)
	return S.get_skill_modifier(modifier, known_skills[skill][SKILL_LVL])

///Gets the player's current level number from the relevant skill
/datum/mind/proc/get_skill_level(skill)
	return known_skills[skill][SKILL_LVL]

///Gets the player's current exp from the relevant skill
/datum/mind/proc/get_skill_exp(skill)
	return known_skills[skill][SKILL_EXP]

/datum/mind/proc/get_skill_level_name(skill)
	var/level = get_skill_level(skill)
	return SSskills.level_names[level]

/datum/mind/proc/print_levels(user)
	var/list/shown_skills = list()
	for(var/i in known_skills)
		if(known_skills[i][SKILL_LVL] > SKILL_LEVEL_NONE) //Do we actually have a level in this?
			shown_skills += i
	if(!length(shown_skills))
		to_chat(user, span_notice("You don't seem to have any particularly outstanding skills."))
		return
	var/msg = "[span_info("<EM>Your skills</EM>")]\n<span class='notice'>"
	for(var/i in shown_skills)
		var/datum/skill/the_skill = i
		msg += "[initial(the_skill.name)] - [get_skill_level_name(the_skill)]\n"
	msg += "</span>"
	to_chat(user, boxed_message(msg))
