/**
 * Skillchip that grants one competency while it is active, the same way job skillchips grant their traits.
 * Implanted and removed at a Skillsoft station. Prerequisites still apply, so a chip for an advanced skill will not activate without the basics.
 * Removing the chip only takes back what the chip gave: competencies the user had already learned are kept.
 */
/obj/item/skillchip/competency
	name = "competency skillchip"
	abstract_type = /obj/item/skillchip/competency
	skill_icon = "graduation-cap"
	/// [/datum/skill] typepath granted while this chip is active.
	var/competency_type
	/// The mind this chip granted its competency to, so deactivating only takes back what the chip gave.
	var/datum/weakref/granted_mind_ref

/obj/item/skillchip/competency/Initialize(mapload, is_removable = TRUE)
	. = ..()
	var/datum/skill/comp = GetSkillRef(competency_type)
	if(!comp)
		return
	name = "[comp.name] skillchip"
	desc = "A Nanotrasen training skillchip. While active, it lets the user work as if they had been trained in [comp.name]."
	skill_name = comp.name
	skill_description = comp.desc
	activate_message = span_notice("[comp.name] training floods your mind.")
	deactivate_message = span_notice("Your [comp.name] training fades from your mind.")

/obj/item/skillchip/competency/Destroy()
	take_back()
	if(holding_brain && !QDELING(holding_brain))
		LAZYREMOVE(holding_brain.skillchips, src)
	holding_brain = null
	active = FALSE
	return ..()

/obj/item/skillchip/competency/has_activate_incompatibility(obj/item/organ/brain/brain)
	. = ..()
	if(.)
		return
	if(CONFIG_GET(flag/disable_skill_competencies))
		return "Skill competencies are disabled."
	var/datum/mind/mind = brain.owner?.mind
	if(!mind)
		return "No mind detected."
	var/datum/skill/comp = GetSkillRef(competency_type)
	var/list/missing = comp.get_prerequisite_names(mind)
	if(length(missing))
		return "Requires [english_list(missing)] training first."

/obj/item/skillchip/competency/on_activate(mob/living/carbon/user, silent = FALSE)
	. = ..()
	// The chip sits in the brain, so whoever controls this body gets its training, even after a mind swap
	RegisterSignal(user, COMSIG_MOB_MIND_TRANSFERRED_INTO, PROC_REF(on_mind_entered))
	grant_to(user.mind)

/obj/item/skillchip/competency/on_deactivate(mob/living/carbon/user, silent = FALSE)
	UnregisterSignal(user, COMSIG_MOB_MIND_TRANSFERRED_INTO)
	take_back()
	return ..()

/// Grants this chip's competency to `mind`. Forced activations, such as a changeling copying chips, skip the prerequisite check like every other skillchip check.
/obj/item/skillchip/competency/proc/grant_to(datum/mind/mind)
	if(mind?.add_chip_competency(competency_type))
		set_granted_mind(mind)

/// Remembers `mind` as the one this chip granted its competency to, and watches for it leaving this body.
/obj/item/skillchip/competency/proc/set_granted_mind(datum/mind/mind)
	var/datum/mind/old_mind = granted_mind_ref?.resolve()
	if(old_mind == mind)
		return
	if(old_mind)
		UnregisterSignal(old_mind, COMSIG_MIND_TRANSFERRED)
	granted_mind_ref = WEAKREF(mind)
	// Sent before the new body hears of the mind's arrival, so an identical chip in there finds the competency gone and grants its own
	RegisterSignal(mind, COMSIG_MIND_TRANSFERRED, PROC_REF(on_mind_left))

/// Takes back whatever this chip granted.
/obj/item/skillchip/competency/proc/take_back()
	var/datum/mind/granted_mind = granted_mind_ref?.resolve()
	granted_mind_ref = null
	if(!granted_mind)
		return
	UnregisterSignal(granted_mind, COMSIG_MIND_TRANSFERRED)
	granted_mind.remove_chip_competency(competency_type)

/obj/item/skillchip/competency/proc/on_mind_entered(mob/living/source, mob/old_current, datum/mind/mind)
	SIGNAL_HANDLER
	take_back()
	if(!mind)
		return
	var/datum/skill/comp = GetSkillRef(competency_type)
	if(comp && length(comp.get_prerequisite_names(mind)))
		try_deactivate_skillchip(silent = TRUE, force = TRUE)
		return
	grant_to(mind)

/obj/item/skillchip/competency/proc/on_mind_left(datum/mind/source, mob/old_current)
	SIGNAL_HANDLER
	take_back()

/obj/item/skillchip/competency/laser
	competency_type = /datum/skill/combat/laser

/obj/item/skillchip/competency/firearms
	competency_type = /datum/skill/combat/firearms

/obj/item/skillchip/competency/heavy
	competency_type = /datum/skill/combat/heavy

/obj/item/skillchip/competency/forensics
	competency_type = /datum/skill/security/forensics

/obj/item/skillchip/competency/basic_medicine
	competency_type = /datum/skill/medical/basic

/obj/item/skillchip/competency/surgery
	competency_type = /datum/skill/medical/surgery

/obj/item/skillchip/competency/pharmacology
	competency_type = /datum/skill/chemistry/pharmacology

/obj/item/skillchip/competency/basic_construction
	competency_type = /datum/skill/engineering/basic

/obj/item/skillchip/competency/machinery
	competency_type = /datum/skill/engineering/machinery

/obj/item/skillchip/competency/atmospherics
	competency_type = /datum/skill/engineering/atmospherics

/obj/item/skillchip/competency/robotics
	competency_type = /datum/skill/science/robotics

/obj/item/skillchip/competency/botany
	competency_type = /datum/skill/service/botany

/obj/item/skillchip/competency/mixology
	competency_type = /datum/skill/service/mixology

/obj/item/skillchip/competency/cooking
	competency_type = /datum/skill/service/cooking

/// Spawns a skillchip for a random basic or intermediate competency. Sold by cargo and found in maintenance.
/obj/effect/spawner/random/competency_skillchip
	name = "random competency skillchip"
	icon = 'icons/obj/devices/circuitry_n_data.dmi'
	icon_state = "skillchip"

/obj/effect/spawner/random/competency_skillchip/Initialize(mapload)
	if(CONFIG_GET(flag/disable_skill_competencies))
		loot = list(/obj/effect/spawner/random/maintenance)
		return ..()
	var/static/list/chip_types
	if(isnull(chip_types))
		chip_types = list()
		for(var/obj/item/skillchip/competency/chip_type as anything in subtypesof(/obj/item/skillchip/competency))
			var/datum/skill/comp = GetSkillRef(initial(chip_type.competency_type))
			if(comp.tier != COMPETENCY_TIER_ADVANCED)
				chip_types += chip_type
	loot = chip_types.Copy()
	return ..()

/// Box of competency skillchips for a head of staff, with one chip for each of their department's competencies.
/obj/item/storage/box/competency_chips
	name = "box of competency skillchips"
	desc = "Spare Nanotrasen training skillchips for cross-training department staff. Implant them at a Skillsoft station."
	illustration = "disk_kit"
	/// [/obj/item/skillchip/competency] typepaths to put in this box.
	var/list/chip_types = list()

/obj/item/storage/box/competency_chips/Initialize(mapload)
	. = ..()
	if(CONFIG_GET(flag/disable_skill_competencies))
		return INITIALIZE_HINT_QDEL

/obj/item/storage/box/competency_chips/PopulateContents()
	if(CONFIG_GET(flag/disable_skill_competencies))
		return
	for(var/chip_type in chip_types)
		new chip_type(src)

/obj/item/storage/box/competency_chips/engineering
	name = "box of engineering competency skillchips"
	chip_types = list(
		/obj/item/skillchip/competency/basic_construction,
		/obj/item/skillchip/competency/machinery,
		/obj/item/skillchip/competency/atmospherics,
	)

/obj/item/storage/box/competency_chips/medical
	name = "box of medical competency skillchips"
	chip_types = list(
		/obj/item/skillchip/competency/basic_medicine,
		/obj/item/skillchip/competency/surgery,
		/obj/item/skillchip/competency/pharmacology,
	)

/obj/item/storage/box/competency_chips/science
	name = "box of science competency skillchips"
	chip_types = list(
		/obj/item/skillchip/competency/basic_construction,
		/obj/item/skillchip/competency/machinery,
		/obj/item/skillchip/competency/robotics,
	)

/obj/item/storage/box/competency_chips/security
	name = "box of security competency skillchips"
	chip_types = list(
		/obj/item/skillchip/competency/laser,
		/obj/item/skillchip/competency/firearms,
		/obj/item/skillchip/competency/heavy,
		/obj/item/skillchip/competency/forensics,
	)

/obj/item/storage/box/competency_chips/service
	name = "box of service competency skillchips"
	chip_types = list(
		/obj/item/skillchip/competency/botany,
		/obj/item/skillchip/competency/mixology,
		/obj/item/skillchip/competency/cooking,
	)

/obj/item/storage/box/competency_chips/cargo
	name = "box of cargo competency skillchips"
	chip_types = list(
		/obj/item/skillchip/competency/basic_construction,
		/obj/item/skillchip/competency/basic_medicine,
		/obj/item/skillchip/competency/laser,
	)

// Every head of staff finds their department's box in their locker
/obj/structure/closet/secure_closet/chief_medical/PopulateContents()
	..()
	new /obj/item/storage/box/competency_chips/medical(src)

/obj/structure/closet/secure_closet/engineering_chief/PopulateContents()
	..()
	new /obj/item/storage/box/competency_chips/engineering(src)

/obj/structure/closet/secure_closet/hop/PopulateContents()
	..()
	new /obj/item/storage/box/competency_chips/service(src)

/obj/structure/closet/secure_closet/hos/PopulateContents()
	..()
	new /obj/item/storage/box/competency_chips/security(src)

/obj/structure/closet/secure_closet/quartermaster/PopulateContents()
	..()
	new /obj/item/storage/box/competency_chips/cargo(src)

/obj/structure/closet/secure_closet/research_director/PopulateContents()
	..()
	new /obj/item/storage/box/competency_chips/science(src)

/datum/supply_pack/service/skill_training
	name = "Crew Training Skillchips Crate"
	desc = "Accelerate crew cross-training with two randomized Nanotrasen competency skillchips. Implant them at a Skillsoft station."
	cost = CARGO_CRATE_VALUE * 3
	contains = list(/obj/effect/spawner/random/competency_skillchip = 2)
	crate_name = "crew training crate"

/datum/supply_pack/service/skill_training/New()
	. = ..()
	if(CONFIG_GET(flag/disable_skill_competencies))
		order_flags |= ORDER_INVISIBLE
