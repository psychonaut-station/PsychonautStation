/**
 * Skillchip that grants one competency while it is active, the same way job skillchips grant their traits.
 * Implanted and removed at a Skillsoft station. Prerequisites still apply, so a chip for an advanced skill will not activate without the basics.
 * Removing the chip only takes back what the chip gave: competencies the user had already learned are kept.
 */
/obj/item/skillchip/competency
	name = "competency skillchip"
	abstract_type = /obj/item/skillchip/competency
	skill_icon = "graduation-cap"
	/// [/datum/skill/competency] typepath granted while this chip is active.
	var/competency_type
	/// The mind this chip granted its competency to, so deactivating only takes back what the chip gave.
	var/datum/weakref/granted_mind_ref

/obj/item/skillchip/competency/Initialize(mapload, is_removable = TRUE)
	. = ..()
	var/datum/skill/competency/comp = GetSkillRef(competency_type)
	name = "[comp.name] skillchip"
	desc = "A Nanotrasen training skillchip. While active, it lets the user work as if they had been trained in [comp.name]."
	skill_name = comp.name
	skill_description = comp.desc
	activate_message = span_notice("[comp.name] training floods your mind.")
	deactivate_message = span_notice("Your [comp.name] training fades from your mind.")

/obj/item/skillchip/competency/has_activate_incompatibility(obj/item/organ/brain/brain)
	. = ..()
	if(.)
		return
	var/datum/mind/mind = brain.owner?.mind
	if(!mind)
		return "No mind detected."
	var/datum/skill/competency/comp = GetSkillRef(competency_type)
	var/list/missing = comp.get_prerequisite_names(mind)
	if(length(missing))
		return "Requires [english_list(missing)] training first."

/obj/item/skillchip/competency/on_activate(mob/living/carbon/user, silent = FALSE)
	. = ..()
	// Forced activations, such as a changeling copying chips, skip the prerequisite check like every other skillchip check
	if(user.mind?.add_competency(competency_type, bypass_prereqs = TRUE, silent = TRUE))
		granted_mind_ref = WEAKREF(user.mind)

/obj/item/skillchip/competency/on_deactivate(mob/living/carbon/user, silent = FALSE)
	var/datum/mind/granted_mind = granted_mind_ref?.resolve()
	granted_mind?.remove_competency(competency_type, silent = TRUE)
	granted_mind_ref = null
	return ..()

/obj/item/skillchip/competency/laser
	competency_type = /datum/skill/competency/combat/laser

/obj/item/skillchip/competency/firearms
	competency_type = /datum/skill/competency/combat/firearms

/obj/item/skillchip/competency/heavy
	competency_type = /datum/skill/competency/combat/heavy

/obj/item/skillchip/competency/basic_medicine
	competency_type = /datum/skill/competency/medical/basic

/obj/item/skillchip/competency/surgery
	competency_type = /datum/skill/competency/medical/surgery

/obj/item/skillchip/competency/pharmacology
	competency_type = /datum/skill/competency/chemistry/pharmacology

/obj/item/skillchip/competency/basic_construction
	competency_type = /datum/skill/competency/engineering/basic

/obj/item/skillchip/competency/machinery
	competency_type = /datum/skill/competency/engineering/machinery

/obj/item/skillchip/competency/atmospherics
	competency_type = /datum/skill/competency/engineering/atmospherics

/obj/item/skillchip/competency/robotics
	competency_type = /datum/skill/competency/science/robotics

/obj/item/skillchip/competency/botany
	competency_type = /datum/skill/competency/service/botany

/obj/item/skillchip/competency/mixology
	competency_type = /datum/skill/competency/service/mixology

/obj/item/skillchip/competency/cooking
	competency_type = /datum/skill/competency/service/cooking

/// Spawns a skillchip for a random basic or intermediate competency. Sold by cargo and found in maintenance.
/obj/effect/spawner/random/competency_skillchip
	name = "random competency skillchip"
	icon = 'icons/obj/devices/circuitry_n_data.dmi'
	icon_state = "skillchip"

/obj/effect/spawner/random/competency_skillchip/Initialize(mapload)
	var/static/list/chip_types
	if(isnull(chip_types))
		chip_types = list()
		for(var/obj/item/skillchip/competency/chip_type as anything in subtypesof(/obj/item/skillchip/competency))
			var/datum/skill/competency/comp = GetSkillRef(initial(chip_type.competency_type))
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

/obj/item/storage/box/competency_chips/PopulateContents()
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
