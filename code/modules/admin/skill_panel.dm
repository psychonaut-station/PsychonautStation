/datum/skill_panel
	var/datum/mind/targetmind
	var/client/holder //client of whoever is using this datum

/datum/skill_panel/New(user, datum/mind/mind)//H can either be a client or a mob due to byondcode(tm)
	targetmind = mind
	if (istype(user,/client))
		var/client/userClient = user
		holder = userClient //if its a client, assign it to holder
	else
		var/mob/userMob = user
		holder = userMob.client //if its a mob, assign the mob's client to holder

/datum/skill_panel/ui_state(mob/user)
	return ADMIN_STATE(R_ADMIN)

/datum/skill_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SkillPanel")
		ui.open()

/datum/skill_panel/ui_data(mob/user) //Sends info about the skills to UI
	. = list()
	if(!targetmind)
		return
	.["playername"] = targetmind.name || "[targetmind.current]"
	if(user?.mind)
		for(var/type in GLOB.skill_types)
			var/datum/skill/S = GetSkillRef(type)
			if(S.is_competency())
				continue
			var/list/thresholds = S.get_exp_thresholds()
			var/lvl_num = targetmind.get_skill_level(type)
			var/lvl_name = uppertext(targetmind.get_skill_level_name(type))
			var/exp = targetmind.get_skill_exp(type)
			var/xp_prog_to_level = targetmind.exp_needed_to_level_up(type)
			var/xp_req_to_level = 0
			if(xp_prog_to_level)//is it even possible to level up?
				xp_req_to_level = thresholds[lvl_num + 1] - thresholds[lvl_num]
			var/exp_percent = exp / thresholds[length(thresholds)]
			.["skills"] += list(list("playername" = targetmind.current, "path" = type, "name" = S.name, "desc" = S.desc, "lvlnum" = lvl_num, "lvl" = lvl_name, "exp" = exp, "exp_prog" = xp_req_to_level - xp_prog_to_level, "exp_req" = xp_req_to_level, "exp_percent" = exp_percent, "max_exp" = thresholds[length(thresholds)]))

	var/list/competency_datums = list()
	for(var/comp_type in SSskills.competency_skills)
		competency_datums += SSskills.competency_skills[comp_type]
	sortTim(competency_datums, GLOBAL_PROC_REF(cmp_competency_tier_name_asc))
	var/list/competencies_data = list()
	for(var/datum/skill/comp as anything in competency_datums)
		competencies_data += list(list(
			"path" = comp.type,
			"id" = comp.id,
			"name" = comp.name,
			"desc" = comp.desc,
			"tier" = comp.tier,
			"tier_name" = comp.get_tier_name(),
			"color" = comp.department_color,
			"owned" = targetmind.has_competency(comp.type),
			"practice" = targetmind.get_competency_practice(comp.type),
			"practice_needed" = learning_by_doing_enabled() ? comp.get_practice_threshold() : 0,
		))
	.["competencies"] = competencies_data

/datum/skill_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch (action)
		if ("adj_exp")
			var/skill = text2path(params["skill"])
			var/number = input("Please insert the amount of experience you'd like to add/subtract:") as num|null
			if (number)
				targetmind.adjust_experience(skill, number)
		if ("set_exp")
			var/skill = text2path(params["skill"])
			var/number = input("Please insert the number you want to set the player's exp to:") as num|null
			if (number)
				targetmind.set_experience(skill, number)
		if ("set_lvl")
			var/skill = text2path(params["skill"])
			var/datum/skill/S = GetSkillRef(skill)
			if(!S)
				return TRUE
			var/max_skill = S.get_max_level()
			var/number = input("Please insert a whole number between 1 (NONE) and [max_skill] (MAX) corresponding to the level you'd like to set the player to.") as num|null
			if (number > 0 && number <= max_skill )
				targetmind.set_level(skill, number)
		if ("toggle_competency")
			var/comp_type = text2path(params["competency"])
			if(!targetmind || !(comp_type in SSskills.competency_skills) || !GetSkillRef(comp_type))
				return TRUE
			if(targetmind.has_competency(comp_type))
				targetmind.remove_competency(comp_type)
				deactivate_competency_chip(comp_type)
			else
				targetmind.add_competency(comp_type, bypass_prereqs = TRUE)
			return TRUE
		if ("grant_all_competencies")
			targetmind?.grant_all_competencies()
			return TRUE
		if ("reset_practice")
			targetmind?.clear_competency_practice()
			return TRUE
		if ("clear_competencies")
			if(targetmind)
				for(var/comp_type in SSskills.competency_skills)
					if(targetmind.has_competency(comp_type))
						targetmind.remove_competency(comp_type, silent = TRUE)
						deactivate_competency_chip(comp_type)
			return TRUE

/datum/skill_panel/proc/deactivate_competency_chip(comp_type)
	if(!iscarbon(targetmind?.current))
		return
	var/mob/living/carbon/carbon = targetmind.current
	var/obj/item/organ/brain/brain = carbon.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!brain)
		return
	for(var/obj/item/skillchip/competency/chip in brain.skillchips)
		if(chip.active && chip.competency_type == comp_type)
			chip.try_deactivate_skillchip(silent = TRUE, force = TRUE)
