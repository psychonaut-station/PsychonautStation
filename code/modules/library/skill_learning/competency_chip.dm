/// Single-use training chip that teaches one competency. Heads of staff keep a box of them for their department in their lockers.
/// Works like the neural skill injector, and prerequisites still apply, so a chip for an advanced skill is useless without the basics.
/obj/item/skill_injector/chip
	name = "competency chip"
	desc = "A Nanotrasen training chip loaded with compressed competency engrams."
	icon = 'icons/obj/devices/circuitry_n_data.dmi'
	icon_state = "skillchip"
	inhand_icon_state = null
	worn_icon_state = null
	lefthand_file = null
	righthand_file = null
	w_class = WEIGHT_CLASS_TINY

/obj/item/skill_injector/chip/sync_competency_metadata()
	. = ..()
	var/datum/competency/comp = GetCompetencyRef(competency_type)
	if(!comp)
		return
	base_desc = "A single-use Nanotrasen training chip loaded with [comp.name] engrams. Use it in-hand to learn the skill, or on someone else to teach it to them. Prerequisites still apply."

/obj/item/skill_injector/chip/update_icon_state()
	. = ..()
	// The parent swaps to an "empty injector" sprite, which chips do not have
	icon_state = initial(icon_state)
	inhand_icon_state = initial(inhand_icon_state)

/// Box of competency chips for a head of staff, with CHIPS_PER_COMPETENCY chips for each of their department's competencies.
/obj/item/storage/box/competency_chips
	name = "box of competency chips"
	desc = "Spare Nanotrasen training chips for cross-training department staff."
	illustration = "disk_kit"
	/// [/datum/competency] typepaths to put chips of in this box.
	var/list/competency_types = list()

/obj/item/storage/box/competency_chips/create_storage(max_slots, max_specific_storage, max_total_storage, list/canhold, list/canthold, storage_type)
	. = ..()
	atom_storage.max_slots = max(atom_storage.max_slots, length(competency_types) * CHIPS_PER_COMPETENCY)
	atom_storage.max_total_storage = max(atom_storage.max_total_storage, atom_storage.max_slots * WEIGHT_CLASS_TINY)

/obj/item/storage/box/competency_chips/PopulateContents()
	for(var/comp_type in competency_types)
		for(var/i in 1 to CHIPS_PER_COMPETENCY)
			new /obj/item/skill_injector/chip(src, comp_type)

/obj/item/storage/box/competency_chips/engineering
	name = "box of engineering competency chips"
	competency_types = list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
		/datum/competency/engineering/atmospherics,
	)

/obj/item/storage/box/competency_chips/medical
	name = "box of medical competency chips"
	competency_types = list(
		/datum/competency/medical/basic,
		/datum/competency/medical/surgery,
		/datum/competency/chemistry/pharmacology,
	)

/obj/item/storage/box/competency_chips/science
	name = "box of science competency chips"
	competency_types = list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
		/datum/competency/science/robotics,
	)

/obj/item/storage/box/competency_chips/security
	name = "box of security competency chips"
	competency_types = list(
		/datum/competency/combat/laser,
		/datum/competency/combat/firearms,
		/datum/competency/combat/heavy,
	)

/obj/item/storage/box/competency_chips/service
	name = "box of service competency chips"
	competency_types = list(
		/datum/competency/service/botany,
		/datum/competency/service/mixology,
		/datum/competency/service/cooking,
	)

/obj/item/storage/box/competency_chips/cargo
	name = "box of cargo competency chips"
	competency_types = list(
		/datum/competency/engineering/basic,
		/datum/competency/medical/basic,
		/datum/competency/combat/laser,
	)
