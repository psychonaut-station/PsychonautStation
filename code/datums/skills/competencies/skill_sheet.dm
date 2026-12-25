/// Builds the UI entry of every competency, sorted by tier, with what `mind` has learned and practiced. Shared by the skill sheet and the admin skill panel.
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

/// Builds the TGUI competency overview payload for `target` without exposing data to other mobs.
/proc/build_competency_ui_data(mob/target)
	return list(
		"disabled" = CONFIG_GET(flag/disable_skill_competencies),
		"is_teacher" = target ? HAS_MIND_TRAIT(target, TRAIT_UNIVERSAL_TEACHER) : FALSE,
		"is_omnicompetent" = target ? (HAS_TRAIT(target, TRAIT_OMNICOMPETENT) || HAS_MIND_TRAIT(target, TRAIT_OMNICOMPETENT) || issilicon(target)) : FALSE,
		"competencies" = build_competency_list(target?.mind),
	)

GLOBAL_DATUM_INIT(competency_sheet_state, /datum/ui_state/competency_sheet, new)

/datum/ui_state/competency_sheet/can_use_topic(src_object, mob/user)
	if(!istype(src_object, /datum/competency_sheet))
		return UI_CLOSE
	var/datum/competency_sheet/sheet = src_object
	if(user && sheet.owner == user)
		return UI_INTERACTIVE
	return UI_CLOSE

/mob
	/// Private competency sheet UI datum owned by this mob.
	var/datum/competency_sheet/competency_sheet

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
