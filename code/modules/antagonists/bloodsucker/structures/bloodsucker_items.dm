/// Bloodsuckers can bite into blood bags to drink them.
/datum/antagonist/bloodsucker/proc/on_item_interaction(mob/living/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	if(user != source || !istype(tool, /obj/item/reagent_containers/blood) || HAS_TRAIT(user, TRAIT_MASQUERADE))
		return NONE
	if(!tool.reagents.total_volume)
		user.balloon_alert(user, "empty!")
		return ITEM_INTERACT_BLOCKING
	if(user.get_blood_volume() >= max_blood_volume)
		user.balloon_alert(user, "full on blood!")
		return ITEM_INTERACT_BLOCKING
	user.visible_message(span_notice("[user] sinks [user.p_their()] fangs into [tool]!"), span_notice("You sink your fangs into [tool] and drink."))
	INVOKE_ASYNC(src, PROC_REF(drain_bloodbag), user, tool)
	return ITEM_INTERACT_BLOCKING

/datum/antagonist/bloodsucker/proc/drain_bloodbag(mob/living/user, obj/item/reagent_containers/blood/bag)
	// Ingested blood goes through the core reagent code, which only caps at BLOOD_VOLUME_MAXIMUM.
	while(bag.reagents.total_volume && user.get_blood_volume() < max_blood_volume && do_after(user, 1 SECONDS, bag))
		bag.reagents.trans_to(user, min(5, max_blood_volume - user.get_blood_volume()), transferred_by = user, methods = INGEST)
		playsound(user, 'sound/items/drink.ogg', 30, TRUE)

/// Whether a stake is lodged in our heart.
/mob/living/proc/am_staked()
	var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
	return !!(locate(/obj/item/stake) in chest?.embedded_objects)

/// Sleeping, downed or torpid bloodsuckers die for good when staked.
/mob/living/proc/can_be_staked_to_death()
	return IsSleeping() || stat >= SOFT_CRIT || has_status_effect(/datum/status_effect/torpor)

/obj/item/stake
	name = "wooden stake"
	desc = "A simple wooden stake carved to a sharp point."
	icon = 'icons/bloodsuckers/stakes.dmi'
	icon_state = "wood"
	inhand_icon_state = "wood"
	lefthand_file = 'icons/bloodsuckers/bs_leftinhand.dmi'
	righthand_file = 'icons/bloodsuckers/bs_rightinhand.dmi'
	slot_flags = ITEM_SLOT_POCKETS
	w_class = WEIGHT_CLASS_SMALL
	hitsound = 'sound/items/weapons/bladeslice.ogg'
	attack_verb_continuous = list("staked", "stabbed", "tore into")
	attack_verb_simple = list("staked", "stabbed", "tore into")
	sharpness = SHARP_EDGED
	embed_type = /datum/embedding/wooden_stake
	force = 6
	throwforce = 10
	max_integrity = 30
	/// Time it takes to drive the stake into someone's chest.
	var/staketime = 12 SECONDS

/datum/embedding/wooden_stake
	embed_chance = 20

/// Aiming at the chest of someone who can't move drives the stake into their heart.
/obj/item/stake/attack(mob/living/target, mob/living/user, list/modifiers, list/attack_modifiers)
	if(target == user || check_zone(user.zone_selected) != BODY_ZONE_CHEST || HAS_TRAIT(user, TRAIT_PACIFISM))
		return ..()
	if(!can_stake(target))
		to_chat(user, span_danger("You can't stake [target] when they are moving about! They have to be laying down or grabbed by the neck!"))
		return TRUE
	if(HAS_TRAIT(target, TRAIT_PIERCEIMMUNE))
		to_chat(user, span_danger("[target]'s chest resists the stake. It won't go in."))
		return TRUE
	to_chat(user, span_notice("You put all your weight into embedding the stake into [target]'s chest..."))
	playsound(user, 'sound/effects/magic/demon_consume.ogg', 50, TRUE)
	if(!do_after(user, staketime, target, extra_checks = CALLBACK(src, PROC_REF(can_stake), target)))
		return TRUE
	if(!force_embed(target, target.get_bodypart(BODY_ZONE_CHEST)))
		return TRUE
	user.visible_message(span_danger("[user] drives [src] into [target]'s chest!"), span_danger("You drive [src] into [target]'s chest!"))
	playsound(target, 'sound/effects/splat.ogg', 40, TRUE)
	target.apply_damage(max(10, force * 1.2), BRUTE, BODY_ZONE_CHEST, sharpness = SHARP_POINTY)
	log_combat(user, target, "staked", src)
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(target)
	if(vamp && target.can_be_staked_to_death())
		vamp.final_death()
	else if(vamp)
		to_chat(target, span_userdanger("You have been staked! Your powers are useless, your death forever, while it remains in place."))
	return TRUE

/obj/item/stake/proc/can_stake(mob/living/target)
	return iscarbon(target) && !(target.mobility_flags & MOBILITY_MOVE)

/datum/crafting_recipe/stake
	name = "Stake"
	result = /obj/item/stake
	reqs = list(/obj/item/stack/sheet/mineral/wood = 3)
	time = 8 SECONDS
	category = CAT_WEAPON_MELEE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_SKIP_MATERIALS_PARITY
