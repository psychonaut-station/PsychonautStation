/// Single-use neural injector that imprints a skill competency onto a living mob.
/obj/item/skill_injector
	name = "neural skill injector"
	desc = "A single-use neural injector loaded with compressed competency engrams."
	icon = 'icons/obj/medical/syringe.dmi'
	icon_state = "dnainjector"
	inhand_icon_state = "dnainjector"
	worn_icon_state = "pen"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	/// Typepath of the [/datum/skill/competency] imprinted by this injector.
	var/competency_type
	/// Whether this injector has already been expended.
	var/used = FALSE
	/// Base description before used-state suffix is applied.
	var/base_desc

/obj/item/skill_injector/Initialize(mapload, chosen_competency)
	if(chosen_competency)
		competency_type = chosen_competency
	base_desc = desc
	sync_competency_metadata()
	AddElement(/datum/element/update_icon_updates_onmob)
	update_appearance()
	return ..()

/obj/item/skill_injector/proc/sync_competency_metadata()
	var/datum/skill/competency/comp = GetSkillRef(competency_type)
	if(!comp)
		base_desc = initial(desc)
		return
	name = "[initial(name)] ([comp.name])"
	base_desc = "A single-use neural injector loaded with [comp.name] engrams."

/obj/item/skill_injector/update_icon_state()
	icon_state = inhand_icon_state = "[initial(icon_state)][used ? "0" : null]"
	return ..()

/obj/item/skill_injector/update_desc(updates)
	. = ..()
	desc = used ? "[base_desc] This one is used up." : base_desc

/obj/item/skill_injector/proc/can_inject_target(mob/living/target, mob/living/user, silent = FALSE)
	var/blocker = used ? "injector is empty!" : get_competency_learning_blocker(target, competency_type, self = (target == user))
	if(blocker && !silent && user)
		balloon_alert(user, blocker)
	return !blocker

/obj/item/skill_injector/proc/inject_target(mob/living/target, mob/living/user, skip_do_after = FALSE)
	if(!can_inject_target(target, user))
		return FALSE

	if(target != user && !skip_do_after)
		balloon_alert(user, "injecting [target]...")
		if(!do_after(user, 3 SECONDS, target = target))
			return FALSE
		if(!can_inject_target(target, user))
			return FALSE

	if(!target.mind.add_competency(competency_type))
		return FALSE

	var/datum/skill/competency/comp = GetSkillRef(competency_type)
	used = TRUE
	update_appearance()
	playsound(target, 'sound/items/hypospray.ogg', 50, TRUE)
	if(user)
		balloon_alert(user, target == user ? "learned [comp.name]!" : "injected [comp.name]!")
	return TRUE

/obj/item/skill_injector/attack_self(mob/user)
	inject_target(user, user)

/obj/item/skill_injector/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isliving(interacting_with))
		return NONE
	inject_target(interacting_with, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/skill_injector/random
	name = "neural skill injector"

/obj/item/skill_injector/random/Initialize(mapload, chosen_competency)
	if(!chosen_competency && !competency_type)
		var/list/candidates = list()
		for(var/comp_type in SSskills.competency_skills)
			var/datum/skill/competency/comp = SSskills.competency_skills[comp_type]
			if(comp.tier != COMPETENCY_TIER_ADVANCED)
				candidates += comp_type
		if(length(candidates))
			competency_type = pick(candidates)
	return ..()
