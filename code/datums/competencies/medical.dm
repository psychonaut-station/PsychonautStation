/datum/competency/medical
	abstract_type = /datum/competency/medical
	department_color = COMPETENCY_COLOR_MEDICAL

/datum/competency/medical/basic
	id = "basic_medicine"
	name = "Basic Medicine"
	desc = "Efficient use of sutures, regenerative mesh, bandages, and first-aid supplies."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()

/datum/competency/medical/surgery
	id = "surgery"
	name = "Surgery"
	desc = "Performing surgical operations safely and accurately on organic and robotic patients."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/competency/medical/basic)
