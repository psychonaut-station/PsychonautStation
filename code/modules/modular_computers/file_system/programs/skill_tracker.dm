/datum/computer_file/program/skill_tracker
	filename = "skilltracker"
	filedesc = "ExperTrak Skill Tracker"
	downloader_category = PROGRAM_CATEGORY_DEVICE
	program_open_overlay = "generic"
	extended_desc = "Scan and view your current marketable job skills."
	size = 2
	tgui_id = "NtosSkillTracker"
	program_icon = "medal"
	can_run_on_flags = PROGRAM_PDA // Must be a handheld device to read read your chakras or whatever

/datum/computer_file/program/skill_tracker/ui_data(mob/user)
	var/list/data = list()

	var/list/skills = list()
	data["skills"] = skills

	var/datum/mind/targetmind = user.mind
	if(targetmind)
		for(var/type in GLOB.skill_types)
			var/datum/skill/skill = GetSkillRef(type)
			if(skill.skill_category != SKILL_CATEGORY_EXPERIENCE)
				continue
			var/list/thresholds = skill.get_exp_thresholds()
			var/lvl_num = targetmind.get_skill_level(type)
			var/lvl_name = uppertext(targetmind.get_skill_level_name(type))
			var/exp = targetmind.get_skill_exp(type)
			var/xp_prog_to_level = targetmind.exp_needed_to_level_up(type)
			var/xp_req_to_level = 0
			if(xp_prog_to_level && lvl_num < length(thresholds)) // is it even possible to level up?
				xp_req_to_level = thresholds[lvl_num + 1] - thresholds[lvl_num]

			var/list/skilldata = list(
				"name" = skill.name,
				"desc" = skill.desc,
				"title" = skill.title,
				"lvl_name" = lvl_name
			)
			if(exp && xp_req_to_level)
				skilldata["progress_percent"] = (xp_req_to_level - xp_prog_to_level) / xp_req_to_level
				skilldata["overall_percent"] = exp / thresholds[length(thresholds)]
			if(lvl_num >= length(thresholds) && !(type in targetmind.skills_rewarded))
				skilldata["reward"] = TRUE
			skills[++skills.len] = skilldata

	var/list/comp_data = build_competency_ui_data(user)
	data["competencies"] = comp_data["competencies"]
	data["competencies_disabled"] = comp_data["disabled"]
	data["is_teacher"] = comp_data["is_teacher"]
	data["is_omnicompetent"] = comp_data["is_omnicompetent"]

	return data

/datum/computer_file/program/skill_tracker/proc/find_skilltype(name)
	for(var/type in GLOB.skill_types)
		var/datum/skill/skill = GetSkillRef(type)
		if(skill.skill_category == SKILL_CATEGORY_EXPERIENCE && skill.name == name)
			return type

	return null

/datum/computer_file/program/skill_tracker/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	switch(action)
		if("PRG_reward")
			var/skill_type = find_skilltype(params["skill"])
			if(skill_type)
				var/datum/skill/skill = GetSkillRef(skill_type)
				var/datum/mind/mind = ui.user.mind
				var/new_level = mind.get_skill_level(skill_type)
				skill.try_skill_reward(mind, new_level)
				return TRUE
