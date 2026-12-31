/// Builds the UI entry of every competency, sorted by tier, with what `mind` has learned and practiced. Shared by the skill tracker app and the admin skill panel.
/proc/build_competency_list(datum/mind/mind)
	var/list/competency_datums = list()
	for(var/comp_type in SSskills.competency_skills)
		competency_datums += SSskills.competency_skills[comp_type]
	sortTim(competency_datums, GLOBAL_PROC_REF(cmp_competency_tier_name_asc))

	var/list/competencies_data = list()
	for(var/datum/skill/comp as anything in competency_datums)
		competencies_data += list(list(
			"id" = "[comp.type]",
			"name" = comp.name,
			"desc" = comp.desc,
			"tier" = comp.tier,
			"tier_name" = comp.get_tier_name(),
			"color" = comp.department_color,
			"owned" = mind?.has_competency(comp.type) || FALSE,
			"prerequisites" = comp.get_prerequisite_names(),
			"practice" = mind?.get_competency_practice(comp.type) || 0,
			"practice_needed" = learning_by_doing_enabled() ? comp.get_practice_threshold() : 0,
		))
	return competencies_data

/// Builds the data of the skill tracker app's competency tab for `target`.
/proc/build_competency_ui_data(mob/target)
	return list(
		"disabled" = CONFIG_GET(flag/disable_skill_competencies),
		"is_teacher" = target ? HAS_MIND_TRAIT(target, TRAIT_UNIVERSAL_TEACHER) : FALSE,
		"is_omnicompetent" = target ? (HAS_TRAIT(target, TRAIT_OMNICOMPETENT) || HAS_MIND_TRAIT(target, TRAIT_OMNICOMPETENT) || issilicon(target)) : FALSE,
		"competencies" = build_competency_list(target?.mind),
	)
