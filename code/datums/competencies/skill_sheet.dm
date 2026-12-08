/// Builds the TGUI competency overview payload for `target` without exposing data to other mobs.
/proc/build_competency_ui_data(mob/target)
	var/list/competency_datums = list()
	if(SSskills?.initialized)
		for(var/comp_type in SSskills.all_competencies)
			competency_datums += SSskills.all_competencies[comp_type]
		sortTim(competency_datums, GLOBAL_PROC_REF(cmp_competency_tier_name_asc))

	var/list/competencies_data = list()
	for(var/datum/competency/comp as anything in competency_datums)
		var/list/prereq_names = list()
		for(var/prereq_type in comp.prerequisites)
			var/datum/competency/prereq = GetCompetencyRef(prereq_type)
			if(prereq)
				prereq_names += prereq.name

		competencies_data += list(list(
			"id" = comp.id,
			"name" = comp.name,
			"desc" = comp.desc,
			"tier" = comp.tier,
			"tier_name" = comp.get_tier_name(),
			"color" = comp.department_color,
			"owned" = target?.mind?.has_competency(comp.type) || FALSE,
			"prerequisites" = prereq_names,
			"practice" = target?.mind?.get_competency_practice(comp.type) || 0,
			"practice_needed" = learning_by_doing_enabled() ? get_competency_practice_threshold(comp.type) : 0,
		))

	return list(
		"disabled" = CONFIG_GET(flag/disable_skill_competencies),
		"is_teacher" = target ? HAS_MIND_TRAIT(target, TRAIT_UNIVERSAL_TEACHER) : FALSE,
		"is_omnicompetent" = target ? (HAS_MIND_TRAIT(target, TRAIT_OMNICOMPETENT) || issilicon(target)) : FALSE,
		"competencies" = competencies_data,
	)

GLOBAL_DATUM_INIT(competency_sheet_state, /datum/ui_state/competency_sheet, new)

/datum/ui_state/competency_sheet/can_use_topic(src_object, mob/user)
	if(!istype(src_object, /datum/competency_sheet))
		return UI_CLOSE
	var/datum/competency_sheet/sheet = src_object
	if(user && sheet.owner == user)
		return UI_INTERACTIVE
	return UI_CLOSE

/// Private read-only TGUI wrapper displaying a mob's own skill competencies.
/datum/competency_sheet
	var/mob/owner

/datum/competency_sheet/New(mob/owner_mob)
	. = ..()
	owner = owner_mob

/datum/competency_sheet/Destroy()
	owner = null
	return ..()

/datum/competency_sheet/ui_state(mob/user)
	return GLOB.competency_sheet_state

/datum/competency_sheet/ui_interact(mob/user, datum/tgui/ui)
	if(!user || user != owner)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SkillSheet")
		ui.open()

/datum/competency_sheet/ui_data(mob/user)
	if(!user || user != owner)
		return list()
	return build_competency_ui_data(owner)
