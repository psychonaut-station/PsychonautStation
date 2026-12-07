/// Single-use training chip that teaches one competency. Heads of staff keep a few for their department in their lockers.
/// Works like the neural skill injector, but respects prerequisites, so a chip for an advanced skill is useless without the basics.
/obj/item/skill_injector/chip
	name = "competency chip"
	desc = "A Nanotrasen training chip loaded with compressed competency engrams."
	icon = 'icons/obj/devices/circuitry_n_data.dmi'
	icon_state = "skillchip"
	inhand_icon_state = null
	worn_icon_state = null
	lefthand_file = null
	righthand_file = null
	w_class = WEIGHT_CLASS_SMALL

/obj/item/skill_injector/chip/sync_competency_metadata()
	. = ..()
	if(!competency_type)
		return
	var/datum/competency/comp = SSskills?.initialized ? GetCompetencyRef(competency_type) : null
	var/datum/competency/comp_path = competency_type
	var/comp_name = comp ? comp.name : initial(comp_path.name)
	base_desc = "A single-use Nanotrasen training chip loaded with [comp_name] engrams. Use it in-hand to learn the skill, or on someone else to teach it to them. Prerequisites still apply."

/obj/item/skill_injector/chip/update_icon_state()
	. = ..()
	// The parent swaps to an "empty injector" sprite, which chips do not have
	icon_state = initial(icon_state)
	inhand_icon_state = initial(inhand_icon_state)

/obj/item/skill_injector/chip/basic_construction
	competency_type = /datum/competency/engineering/basic

/obj/item/skill_injector/chip/machinery
	competency_type = /datum/competency/engineering/machinery

/obj/item/skill_injector/chip/advanced_machinery
	competency_type = /datum/competency/engineering/advanced

/obj/item/skill_injector/chip/basic_medicine
	competency_type = /datum/competency/medical/basic

/obj/item/skill_injector/chip/surgery
	competency_type = /datum/competency/medical/surgery

/obj/item/skill_injector/chip/pharmacology
	competency_type = /datum/competency/chemistry/pharmacology

/obj/item/skill_injector/chip/pharmaceuticals
	competency_type = /datum/competency/chemistry/pharmaceuticals

/obj/item/skill_injector/chip/laser
	competency_type = /datum/competency/combat/laser

/obj/item/skill_injector/chip/firearms
	competency_type = /datum/competency/combat/firearms

/obj/item/skill_injector/chip/heavy
	competency_type = /datum/competency/combat/heavy
