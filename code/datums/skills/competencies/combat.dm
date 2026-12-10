/datum/skill/combat
	abstract_type = /datum/skill/combat
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_COMBAT
	/// Extra max spread (degrees) for people who fire a gun needing this competency without it.
	var/unskilled_spread = 0
	/// Recoil multiplier for people who fire a gun needing this competency without it.
	var/unskilled_recoil_mult = 1

/datum/skill/combat/laser
	id = "laser_weapons"
	name = "Laser Weapons"
	desc = "Basic handling and aiming of laser and energy weapons."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE
	unskilled_spread = 18
	unskilled_recoil_mult = 1.75

/datum/skill/combat/firearms
	id = "firearms"
	name = "Firearms"
	desc = "Intermediate handling, recoil control, and reloading of ballistic firearms."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/combat/laser)
	can_practice = TRUE
	unskilled_spread = 25
	unskilled_recoil_mult = 2

/datum/skill/combat/heavy
	id = "heavy_ordnance"
	name = "Heavy Ordnance"
	desc = "Advanced control of heavy weapons and high-recoil ordnance."
	tier = COMPETENCY_TIER_ADVANCED
	prerequisites = list(/datum/skill/combat/firearms)
	unskilled_spread = 35
	unskilled_recoil_mult = 3
