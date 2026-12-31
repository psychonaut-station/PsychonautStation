/datum/skill/combat
	abstract_type = /datum/skill/combat
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_COMBAT
	/// Extra max spread (degrees) for people who fire a gun needing this competency without it.
	var/unskilled_spread = 0
	/// Recoil multiplier for people who fire a gun needing this competency without it.
	var/unskilled_recoil_mult = 1

/datum/skill/combat/laser
	name = "Laser Weapons"
	desc = "Basic handling and aiming of laser and energy weapons."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE
	unskilled_spread = 18
	unskilled_recoil_mult = 1.75

/datum/skill/combat/firearms
	name = "Firearms"
	desc = "Intermediate handling, recoil control, and reloading of ballistic firearms."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/combat/laser)
	can_practice = TRUE
	unskilled_spread = 25
	unskilled_recoil_mult = 2

/datum/skill/combat/heavy
	name = "Heavy Ordnance"
	desc = "Advanced control of heavy weapons and high-recoil ordnance."
	tier = COMPETENCY_TIER_ADVANCED
	prerequisites = list(/datum/skill/combat/firearms)
	unskilled_spread = 35
	unskilled_recoil_mult = 3

/datum/skill/security
	abstract_type = /datum/skill/security
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_COMBAT

/datum/skill/security/forensics
	name = "Forensics"
	desc = "Scanning crime scenes quickly and matching fingerprints and blood DNA to people."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list()
	can_practice = TRUE

// Which competency each gun needs. Subtypes follow their parent, so only the exceptions are listed.

/obj/item/gun/energy
	required_competency = /datum/skill/combat/laser

/obj/item/gun/ballistic
	required_competency = /datum/skill/combat/firearms

// Heavy weapons
/obj/item/gun/ballistic/automatic/battle_rifle
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/ballistic/automatic/l6_saw
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/ballistic/rifle/sniper_rifle
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/ballistic/rocketlauncher
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/energy/event_horizon
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/energy/minigun
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/energy/photon
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/energy/tesla_cannon
	required_competency = /datum/skill/combat/heavy

/obj/item/gun/grenadelauncher
	required_competency = /datum/skill/combat/heavy

// Bows are not firearms
/obj/item/gun/ballistic/bow
	required_competency = null

// Toys
/obj/item/gun/ballistic/automatic/c20r/toy
	required_competency = null

/obj/item/gun/ballistic/automatic/l6_saw/toy
	required_competency = null

/obj/item/gun/ballistic/automatic/pistol/toy
	required_competency = null

/obj/item/gun/ballistic/automatic/toy
	required_competency = null

/obj/item/gun/ballistic/shotgun/toy
	required_competency = null

// Tools and other things that are not really weapons
/obj/item/gun/energy/floragun
	required_competency = null

/obj/item/gun/energy/gravity_gun
	required_competency = null

/obj/item/gun/energy/plasmacutter
	required_competency = null

/obj/item/gun/energy/recharge/kinetic_accelerator
	required_competency = null

/obj/item/gun/energy/wormhole_projector
	required_competency = null

// Fired by turrets, not people
/obj/item/gun/energy/e_gun/turret
	required_competency = null

// Anyone can use these, and hitting things with them is how you practice
/obj/item/gun/energy/e_gun/mini/practice_phaser
	required_competency = null
	trains_competency = /datum/skill/combat/laser

/obj/item/gun/energy/laser/bluetag
	required_competency = null
	trains_competency = /datum/skill/combat/laser

/obj/item/gun/energy/laser/carbine/practice
	required_competency = null
	trains_competency = /datum/skill/combat/laser

/obj/item/gun/energy/laser/practice
	required_competency = null
	trains_competency = /datum/skill/combat/laser

/obj/item/gun/energy/laser/redtag
	required_competency = null
	trains_competency = /datum/skill/combat/laser
