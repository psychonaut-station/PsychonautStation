/datum/skill/medical
	abstract_type = /datum/skill/medical
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_MEDICAL

/datum/skill/medical/basic
	id = "basic_medicine"
	name = "Basic Medicine"
	desc = "Efficient use of sutures, regenerative mesh, bandages, and first-aid supplies."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/skill/medical/surgery
	id = "surgery"
	name = "Surgery"
	desc = "Performing surgical operations safely and accurately on organic and robotic patients."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/medical/basic)
	can_practice = TRUE
