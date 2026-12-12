/proc/build_concrete_skill_types()
	var/list/concrete = list()
	for(var/datum/skill/skill_type as anything in subtypesof(/datum/skill))
		if(skill_type == initial(skill_type.abstract_type))
			continue
		concrete += skill_type
	return concrete

GLOBAL_LIST_INIT(skill_types, build_concrete_skill_types())

/// Returns the levelled skill types, leaving out competencies. For things that hand out raw experience, like wisdom cows.
/proc/get_levelled_skill_types()
	return GLOB.skill_types - SSskills.competency_skills

/datum/skill
	abstract_type = /datum/skill
	/// Optional string identifier for lookup by ID.
	var/id
	/// Whether mind.experience_multiplier affects adjust_experience for this skill.
	var/affected_by_exp_multiplier = TRUE
	var/name = "Skilling"
	var/title = "Skiller"
	var/desc = "the art of doing things"
	///Dictionary of modifier type - list of modifiers (indexed by level). 7 entries in each list for all 7 skill levels.
	var/modifiers = list(SKILL_SPEED_MODIFIER = list(1, 1, 1, 1, 1, 1, 1)) //Dictionary of modifier type - list of modifiers (indexed by level). 7 entries in each list for all 7 skill levels.
	///List Path pointing to the skill item reward that will appear when a user finishes leveling up a skill
	var/skill_item_path
	///List associating different messages that appear on level up with different levels
	var/list/levelUpMessages = list()
	///List associating different messages that appear on level up with different levels
	var/list/levelDownMessages = list()
	/// Competency tier (COMPETENCY_TIER_*). Skills with a tier are competencies: binary skills learned from books, teachers and skillchips instead of levelled up for a reward. Null for levelled skills.
	var/tier
	/// Hex color used in competency UI badges for the owning department.
	var/department_color = "#ffffff"
	/// Competency typepaths that must be learned before this one.
	var/list/prerequisites = list()
	/// Base duration required to study or teach this competency.
	var/study_time = 20 SECONDS
	/// Whether this competency can be learned through practice (learning by doing).
	var/can_practice = FALSE

/// Returns TRUE if this skill is a competency, see [/datum/skill/var/tier].
/datum/skill/proc/is_competency()
	return !isnull(tier)

/// Returns the ordered list of experience thresholds for each level of this skill.
/datum/skill/proc/get_exp_thresholds()
	if(!is_competency())
		return SKILL_EXP_LIST
	// Competencies have two levels, untrained and trained. Practice points are their experience.
	var/threshold = get_practice_threshold()
	return list(0, threshold > 0 ? threshold : 1)

/// Returns the name of `level` for this skill.
/datum/skill/proc/get_level_name(level)
	if(is_competency())
		return level > SKILL_LEVEL_NONE ? "Trained" : "Untrained"
	return SSskills.level_names[level]

/// Returns the practice point threshold for learning this competency by doing, or 0 if it can't be learned by practice.
/datum/skill/proc/get_practice_threshold()
	if(!can_practice)
		return 0
	switch(tier)
		if(COMPETENCY_TIER_BASIC)
			return CONFIG_GET(number/practice_threshold_basic)
		if(COMPETENCY_TIER_INTERMEDIATE)
			return CONFIG_GET(number/practice_threshold_intermediate)
	return 0

/// Returns the human-readable tier label for this competency.
/datum/skill/proc/get_tier_name()
	return tier ? SSskills.competency_tier_names[tier] : null

/// Returns the names of this competency's prerequisites. Given a mind, only lists the ones it has not learned yet.
/datum/skill/proc/get_prerequisite_names(datum/mind/missing_for)
	var/list/names = list()
	for(var/prereq_type in prerequisites)
		var/datum/skill/prereq = GetSkillRef(prereq_type)
		if(prereq && !missing_for?.has_competency(prereq_type))
			names += prereq.name
	return names

/// Comparator sorting competencies by ascending tier, then alphabetically by name.
/proc/cmp_competency_tier_name_asc(datum/skill/a, datum/skill/b)
	return cmp_numeric_asc(a.tier, b.tier) || cmp_text_asc(a.name, b.name)

/// Returns the highest level index supported by this skill.
/datum/skill/proc/get_max_level()
	return length(get_exp_thresholds())

/datum/skill/proc/get_skill_modifier(modifier, level)
	var/list/mod_list = modifiers?[modifier]
	if(!length(mod_list))
		return null
	return mod_list[clamp(level, 1, length(mod_list))] //Levels range from 1 (None) to 7 (Legendary)
/**
 * new: sets up some lists.
 *
 *Can't happen in the datum's definition because these lists are not constant expressions
 */
/datum/skill/New()
	. = ..()
	levelUpMessages = list(span_nicegreen("What the hell is [name]? Tell an admin if you see this message."), //This first index shouldn't ever really be used
	span_nicegreen("I'm starting to figure out what [name] really is!"),
	span_nicegreen("I'm getting a little better at [name]!"),
	span_nicegreen("I'm getting much better at [name]!"),
	span_nicegreen("I feel like I've become quite proficient at [name]!"),
	span_nicegreen("After lots of practice, I've begun to truly understand the intricacies and surprising depth behind [name]. I now consider myself a master [title]."),
	span_nicegreen("Through incredible determination and effort, I've reached the peak of my [name] abiltities. I'm finally able to consider myself a legendary [title]!") )
	levelDownMessages = list(span_nicegreen("I have somehow completely lost all understanding of [name]. Please tell an admin if you see this."),
	span_nicegreen("I'm starting to forget what [name] really even is. I need more practice..."),
	span_nicegreen("I'm getting a little worse at [name]. I'll need to keep practicing to get better at it..."),
	span_nicegreen("I'm getting a little worse at [name]..."),
	span_nicegreen("I'm losing my [name] expertise ...."),
	span_nicegreen("I feel like I'm losing my mastery of [name]."),
	span_nicegreen("I feel as though my legendary [name] skills have deteriorated. I'll need more intense training to recover my lost skills.") )
	if(is_competency())
		levelUpMessages[SKILL_LEVEL_NOVICE] = span_notice("You have learned [name].")
		levelDownMessages[SKILL_LEVEL_NOVICE] = span_notice("You have forgotten [name].")

/**
 * level_gained: Gives skill levelup messages to the user
 *
 * Only fires if the xp gain isn't silent, so only really useful for messages.
 * Arguments:
 * * mind - The mind that you'll want to send messages
 * * new_level - The newly gained level. Can check the actual level to give different messages at different levels, see defines in skills.dm
 * * old_level - Similar to the above, but the level you had before levelling up.
 * * silent - Silences the announcement if TRUE
 */
/datum/skill/proc/level_gained(datum/mind/mind, new_level, old_level, silent)
	if(silent || !mind?.current)
		return
	to_chat(mind.current, levelUpMessages[new_level]) //new_level will be a value from 1 to 6, so we get appropriate message from the 6-element levelUpMessages list
/**
 * level_lost: See level_gained, same idea but fires on skill level-down
 */
/datum/skill/proc/level_lost(datum/mind/mind, new_level, old_level, silent)
	if(silent || !mind?.current)
		return
	to_chat(mind.current, levelDownMessages[old_level]) //old_level will be a value from 1 to 6, so we get appropriate message from the 6-element levelUpMessages list

/**
 * try_skill_reward: Checks to see if a user is eligable for a tangible reward for reaching a certain skill level
 *
 * Currently gives the user a special cloak when they reach a legendary level at any given skill
 * Arguments:
 * * mind - The mind that you'll want to send messages and rewards to
 * * new_level - The current level of the user. Used to check if it meets the requirements for a reward
 */
/datum/skill/proc/try_skill_reward(datum/mind/mind, new_level)
	if (new_level != SKILL_LEVEL_LEGENDARY)
		return
	if (!ispath(skill_item_path))
		to_chat(mind.current, span_nicegreen("My legendary [name] skill is quite impressive, though it seems the Professional [title] Association doesn't have any status symbols to commemorate my abilities with. I should let Centcom know of this travesty, maybe they can do something about it."))
		return
	if (LAZYFIND(mind.skills_rewarded, src.type))
		to_chat(mind.current, span_nicegreen("It seems the Professional [title] Association won't send me another status symbol."))
		return
	podspawn(list(
		"target" = get_turf(mind.current),
		"style" = /datum/pod_style/advanced,
		"spawn" = skill_item_path,
		"delays" = list(POD_TRANSIT = 150, POD_FALLING = 4, POD_OPENING = 30, POD_LEAVING = 30)
	))
	to_chat(mind.current, span_nicegreen("My legendary skill has attracted the attention of the Professional [title] Association. It seems they are sending me a status symbol to commemorate my abilities."))
	LAZYADD(mind.skills_rewarded, src.type)
