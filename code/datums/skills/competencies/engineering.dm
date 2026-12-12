/datum/skill/engineering
	abstract_type = /datum/skill/engineering
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_ENGINEERING

/datum/skill/engineering/basic
	id = "basic_construction"
	name = "Basic Construction"
	desc = "Building walls and girders, laying cables, replacing lightbulbs, and basic crafting."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/skill/engineering/atmospherics
	id = "atmospherics"
	name = "Atmospherics"
	desc = "Reading gas analyzers precisely and understanding gas mixtures."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/skill/engineering/machinery
	id = "machine_construction"
	name = "Machine Construction"
	desc = "Reading circuit boards and machine frames to know which components a machine needs, and swapping parts quickly."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/engineering/basic)
	can_practice = TRUE
