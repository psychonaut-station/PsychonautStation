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
	/// Typepath of the [/datum/competency] imprinted by this injector.
	var/competency_type
	/// Whether this injector bypasses prerequisite requirements.
	var/bypass_prereqs = FALSE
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
	if(!competency_type)
		base_desc = initial(desc)
		return
	var/datum/competency/comp = SSskills?.initialized ? GetCompetencyRef(competency_type) : null
	var/datum/competency/comp_path = competency_type
	var/comp_name = comp ? comp.name : initial(comp_path.name)
	name = "[initial(name)] ([comp_name])"
	if(bypass_prereqs)
		base_desc = "A single-use neural injector loaded with [comp_name] engrams. Bypasses prerequisites."
	else
		base_desc = "A single-use neural injector loaded with [comp_name] engrams."

/obj/item/skill_injector/update_icon_state()
	icon_state = inhand_icon_state = "[initial(icon_state)][used ? "0" : null]"
	return ..()

/obj/item/skill_injector/update_desc(updates)
	. = ..()
	desc = used ? "[base_desc] This one is used up." : base_desc

/obj/item/skill_injector/proc/can_inject_target(mob/living/target, mob/living/user, silent = FALSE)
	if(CONFIG_GET(flag/disable_skill_competencies))
		if(!silent && user)
			balloon_alert(user, "skill competencies are disabled!")
		return FALSE
	if(used)
		if(!silent && user)
			balloon_alert(user, "injector is empty!")
		return FALSE
	if(!isliving(target) || !target.mind)
		if(!silent && user)
			balloon_alert(user, "cannot inject that!")
		return FALSE
	if(target.stat == DEAD)
		if(!silent && user)
			balloon_alert(user, "they are dead!")
		return FALSE
	var/datum/competency/comp = competency_type ? GetCompetencyRef(competency_type) : null
	if(!comp)
		if(!silent && user)
			balloon_alert(user, "no competency loaded!")
		return FALSE
	if(target.mind.has_competency(competency_type))
		if(!silent && user)
			balloon_alert(user, target == user ? "you already know this!" : "already knows this!")
		return FALSE
	if(!bypass_prereqs)
		var/list/missing = target.mind.get_missing_competency_prerequisites(competency_type)
		if(length(missing))
			if(!silent && user)
				var/list/missing_names = list()
				for(var/datum/competency/prereq as anything in missing)
					missing_names += prereq.name
				balloon_alert(user, "requires [english_list(missing_names)] first!")
			return FALSE
	return TRUE

/obj/item/skill_injector/proc/inject_target(mob/living/target, mob/living/user, skip_do_after = FALSE)
	if(!can_inject_target(target, user))
		return FALSE

	if(target != user && !skip_do_after)
		balloon_alert(user, "injecting [target]...")
		if(!do_after(user, 3 SECONDS, target = target))
			return FALSE
		if(!can_inject_target(target, user))
			return FALSE

	if(!target.mind.add_competency(competency_type, bypass_prereqs = bypass_prereqs))
		return FALSE

	var/datum/competency/comp = GetCompetencyRef(competency_type)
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
		if(SSskills?.initialized)
			for(var/comp_type in SSskills.all_competencies)
				var/datum/competency/comp = SSskills.all_competencies[comp_type]
				if(comp.tier == COMPETENCY_TIER_BASIC || comp.tier == COMPETENCY_TIER_INTERMEDIATE)
					candidates += comp_type
		else
			for(var/datum/competency/comp_type as anything in subtypesof(/datum/competency))
				if(comp_type == initial(comp_type.abstract_type))
					continue
				var/tier_val = initial(comp_type.tier)
				if(tier_val == COMPETENCY_TIER_BASIC || tier_val == COMPETENCY_TIER_INTERMEDIATE)
					candidates += comp_type
		if(length(candidates))
			competency_type = pick(candidates)
	return ..()

/obj/item/skill_injector/syndicate
	name = "Syndicate neural skill injector"
	desc = "An illicit single-use neural injector capable of imprinting any competency directly, bypassing all prerequisites."
	bypass_prereqs = TRUE

/obj/item/skill_injector/syndicate/attack_self(mob/user)
	if(!used && !competency_type)
		if(CONFIG_GET(flag/disable_skill_competencies))
			balloon_alert(user, "skill competencies are disabled!")
			return
		var/list/datum/competency/sorted_comps = list()
		for(var/comp_type in SSskills.all_competencies)
			sorted_comps += SSskills.all_competencies[comp_type]
		sort_list(sorted_comps, GLOBAL_PROC_REF(cmp_competency_tier_name_asc))
		var/list/choices = list()
		for(var/datum/competency/comp as anything in sorted_comps)
			choices[comp.name] = comp.type
		var/choice = tgui_input_list(user, "Select a skill competency to imprint:", "Syndicate Neural Skill Injector", choices)
		if(!choice || used || QDELETED(src) || QDELETED(user) || user.get_active_held_item() != src)
			return
		competency_type = choices[choice]
		sync_competency_metadata()
		update_appearance()
	return inject_target(user, user)
