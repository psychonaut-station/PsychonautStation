/datum/skill/competency/medical
	abstract_type = /datum/skill/competency/medical
	department_color = COMPETENCY_COLOR_MEDICAL

/datum/skill/competency/medical/basic
	id = "basic_medicine"
	name = "Basic Medicine"
	desc = "Efficient use of sutures, regenerative mesh, bandages, and first-aid supplies."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/skill/competency/medical/surgery
	id = "surgery"
	name = "Surgery"
	desc = "Performing surgical operations safely and accurately on organic and robotic patients."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/competency/medical/basic)
	can_practice = TRUE
