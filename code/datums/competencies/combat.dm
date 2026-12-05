/datum/competency/combat
	abstract_type = /datum/competency/combat
	department_color = COMPETENCY_COLOR_COMBAT

/datum/competency/combat/laser
	id = "laser_weapons"
	name = "Laser Weapons"
	desc = "Basic handling and aiming of laser and energy weapons."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()

/datum/competency/combat/firearms
	id = "firearms"
	name = "Firearms"
	desc = "Intermediate handling, recoil control, and reloading of ballistic firearms."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/competency/combat/laser)

/datum/competency/combat/heavy
	id = "heavy_ordnance"
	name = "Heavy Ordnance"
	desc = "Advanced control of heavy weapons and high-recoil ordnance."
	tier = COMPETENCY_TIER_ADVANCED
	prerequisites = list(/datum/competency/combat/firearms)
