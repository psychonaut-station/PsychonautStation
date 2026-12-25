/// Structures that only work once their owner bolts them down inside their lair.
/obj/structure/bloodsucker
	icon = 'icons/bloodsuckers/vamp_obj.dmi'
	/// Mind of the bloodsucker that bolted us down.
	var/datum/mind/owner
	var/ghost_desc
	var/vamp_desc
	var/vassal_desc

/obj/structure/bloodsucker/Destroy()
	owner = null
	return ..()

/obj/structure/bloodsucker/examine(mob/user)
	. = ..()
	if(isobserver(user) && ghost_desc)
		. += span_cult(ghost_desc)
	if(IS_BLOODSUCKER(user))
		. += span_cult((owner ? vamp_desc : "It is unsecured. Click on [src] while in your lair to secure it in place."))
	if(IS_VASSAL(user) && vassal_desc)
		. += span_cult(vassal_desc)

/// Unowned structures get bolted down by a bloodsucker in their lair. Returns TRUE if the click was used up.
/obj/structure/bloodsucker/attack_hand(mob/living/user, list/modifiers)
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	if(owner || !vamp)
		return FALSE
	if(vamp.bloodsucker_lair_area != get_area(src))
		to_chat(user, span_danger("You may only secure [src] in your lair[vamp.bloodsucker_lair_area ? ": [vamp.bloodsucker_lair_area]" : ". Claim a coffin to make a lair"]."))
	else if(tgui_alert(user, "Secure [src] here?", "Secure Structure", list("Yes", "No")) == "Yes" && !owner)
		bolt(user)
	return TRUE

/obj/structure/bloodsucker/click_alt(mob/user)
	if(!owner || user.mind != owner || tgui_alert(user, "Unbolt [src]?", "Unbolt Structure", list("Yes", "No")) != "Yes")
		return CLICK_ACTION_BLOCKING
	unbolt()
	return CLICK_ACTION_SUCCESS

/obj/structure/bloodsucker/proc/bolt(mob/living/user)
	owner = user.mind
	set_anchored(TRUE)
	user.playsound_local(null, 'sound/items/tools/ratchet.ogg', 70, FALSE, pressure_affected = FALSE)
	to_chat(user, span_danger("You have secured [src] in place. Examine it to understand how it functions!"))

/obj/structure/bloodsucker/proc/unbolt()
	to_chat(owner, span_danger("You have unsecured [src]."))
	owner = null
	set_anchored(FALSE)
	unbuckle_all_mobs()

/obj/structure/bloodsucker/vassalrack
	name = "persuasion rack"
	desc = "If this wasn't meant for torture, then someone has some fairly horrifying hobbies."
	icon_state = "vassalrack"
	density = TRUE
	can_buckle = TRUE
	buckle_lying = 180
	ghost_desc = "This is a Vassal rack, which allows Bloodsuckers to thrall crewmembers into loyal minions."
	vamp_desc = "This is the Vassal rack, which allows you to thrall crewmembers into loyal minions in your service.\n\
		Drag a victim onto the rack to strap them in, and right-click the rack to release them.\n\
		Click the rack to torture your victim, which costs blood. Holding a weapon in your off hand makes it faster.\n\
		Click the rack with one of your Vassals on it to make them your Favorite Vassal."
	vassal_desc = "This is the vassal rack, which allows your master to thrall crewmembers into their minions.\n\
		Aid your master in bringing their victims here and keeping them secure."
	/// Torture steps left before the victim can be converted.
	var/convert_progress = 3
	/// Whether a loyal victim agreed to serve.
	var/consented = FALSE
	var/torturing = FALSE

/obj/structure/bloodsucker/vassalrack/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/elevation, pixel_shift = 14)

/obj/structure/bloodsucker/vassalrack/user_buckle_mob(mob/living/target, mob/user, check_loc = TRUE)
	if(!owner)
		to_chat(user, span_danger("Until this rack is secured in place, it cannot serve its purpose."))
		return
	if(!target.Adjacent(src) || target == user || has_buckled_mobs() || target.buckled || issilicon(target))
		return
	if(!do_after(user, 5 SECONDS, target) || !buckle_mob(target))
		return
	user.visible_message(span_notice("[user] straps [target] into the rack, immobilizing them."), span_boldnotice("You secure [target] tightly in place. They won't escape you now."))
	playsound(src, 'sound/effects/pop_expl.ogg', 25, TRUE)

/obj/structure/bloodsucker/vassalrack/post_buckle_mob(mob/living/buckled)
	reset_progress()

/obj/structure/bloodsucker/vassalrack/post_unbuckle_mob(mob/living/unbuckled)
	visible_message(span_danger("[unbuckled][unbuckled.stat == DEAD ? "'s corpse" : ""] slides off of the rack."))
	unbuckled.Paralyze(2 SECONDS)
	reset_progress()

/// Strangers need a while to get someone off the rack.
/obj/structure/bloodsucker/vassalrack/user_unbuckle_mob(mob/living/buckled_mob, mob/user)
	if(!IS_BLOODSUCKER(user) && !IS_VASSAL(user))
		buckled_mob.visible_message(span_danger("[user] tries to [buckled_mob == user ? "escape" : "pull [buckled_mob] off"] the rack!"), span_hear("You hear a squishy wet noise."))
		if(!do_after(user, buckled_mob == user ? 20 SECONDS : 10 SECONDS, buckled_mob))
			return
	return ..()

/obj/structure/bloodsucker/vassalrack/attack_hand_secondary(mob/user, modifiers)
	if(has_buckled_mobs() && user.can_perform_action(src))
		user_unbuckle_mob(buckled_mobs[1], user)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/bloodsucker/vassalrack/attack_hand(mob/living/user, list/modifiers)
	if(..() || !owner)
		return TRUE
	if(!has_buckled_mobs())
		balloon_alert(user, "nobody buckled!")
		return TRUE
	var/mob/living/victim = buckled_mobs[1]
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	var/datum/antagonist/vassal/vassal = IS_VASSAL(victim)
	if(!vamp)
		user_unbuckle_mob(victim, user)
	else if(vassal?.master == vamp)
		vamp.try_make_favorite(vassal)
	else
		torture_victim(user, victim)
	return TRUE

/// Three bloody steps, the victim's consent if they are loyal to someone else, then conversion.
/obj/structure/bloodsucker/vassalrack/proc/torture_victim(mob/living/user, mob/living/carbon/human/victim)
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	var/status = vamp.get_vassalization_status(victim)
	if(torturing)
		balloon_alert(user, "already torturing!")
		return
	if(!ishuman(victim) || victim.stat > SOFT_CRIT || status == VASSALIZATION_BANNED)
		balloon_alert(user, "can't be vassalized!")
		return
	if(!vamp.has_vassal_room())
		balloon_alert(user, "too many vassals!")
		return
	torturing = TRUE
	if(convert_progress > 0)
		if(user.get_blood_volume() < TORTURE_BLOOD_COST)
			balloon_alert(user, "not enough blood!")
		else if(do_torture(user, victim))
			convert_progress--
			balloon_alert(user, convert_progress ? "needs more persuasion..." : "ready for communion!")
	else if(status == VASSALIZATION_VOLUNTARY && !consented)
		ask_consent(user, victim)
	else if(user.get_blood_volume() < TORTURE_CONVERSION_COST)
		balloon_alert(user, "not enough blood!")
	else
		user.balloon_alert_to_viewers("smears blood...", "painting bloody marks...")
		if(do_after(user, 5 SECONDS, victim) && (victim in buckled_mobs) && user.get_blood_volume() >= TORTURE_CONVERSION_COST)
			if(vamp.make_vassal(victim))
				user.adjust_blood_volume(-TORTURE_CONVERSION_COST)
				user.playsound_local(null, 'sound/effects/explosion/explosion_distant.ogg', 40, TRUE)
				victim.playsound_local(null, 'sound/effects/singlebeat.ogg', 40, TRUE)
				victim.set_jitter_if_lower(15 SECONDS)
				INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob, emote), "laugh")
	torturing = FALSE

/// 15 seconds bare handed, quicker the stronger and sharper the tool, but never under 5.
/obj/structure/bloodsucker/vassalrack/proc/get_torture_time(obj/item/tool)
	var/torture_time = 15 - (tool ? tool.force / 4 : 0)
	if(tool?.sharpness == SHARP_EDGED)
		torture_time -= 2
	else if(tool?.sharpness == SHARP_POINTY)
		torture_time -= 3
	return max(5, torture_time) SECONDS

/// One torture step. Weapons in the off hand make it faster and change the damage.
/obj/structure/bloodsucker/vassalrack/proc/do_torture(mob/living/user, mob/living/carbon/human/victim)
	var/obj/item/tool = user.get_inactive_held_item()
	balloon_alert(user, "spilling blood...")
	if(!do_after(user, get_torture_time(tool), victim) || !(victim in buckled_mobs))
		return FALSE
	user.adjust_blood_volume(-TORTURE_BLOOD_COST)
	var/obj/item/bodypart/part = pick(victim.bodyparts)
	tool?.play_tool_sound(victim)
	victim.visible_message(
		span_danger("[user] performs a ritual, spilling some of [victim]'s blood from [victim.p_their()] [part.name] and shaking [victim.p_them()] up!"),
		span_userdanger("[user] performs a ritual, spilling some blood from your [part.name], shaking you up!"))
	INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob, emote), "scream")
	victim.set_jitter_if_lower(5 SECONDS)
	victim.apply_damage(tool ? tool.force / 4 : 2, tool?.damtype == BURN ? BURN : BRUTE, part)
	return TRUE

/// Loyal victims have to agree to serve. Refusing costs another round of torture.
/obj/structure/bloodsucker/vassalrack/proc/ask_consent(mob/living/user, mob/living/victim)
	to_chat(user, span_notice("[victim] has been given the opportunity for servitude. You await their decision..."))
	var/answer = tgui_alert(victim, "You are being tortured! Do you want to give in and pledge your undying loyalty to [user]?\n\
		You will not lose your current objectives, but they come second to the will of your new master!", "THE HORRIBLE PAIN! WHEN WILL IT END?!", list("Accept", "Refuse"), 10 SECONDS)
	if(!(victim in buckled_mobs))
		return
	consented = answer == "Accept"
	if(consented)
		balloon_alert(user, "ready for communion!")
	else
		victim.balloon_alert_to_viewers("stares defiantly", "refused vassalization!")
		convert_progress = 1

/obj/structure/bloodsucker/vassalrack/proc/reset_progress()
	convert_progress = initial(convert_progress)
	consented = FALSE

/datum/crafting_recipe/vassalrack
	name = "Persuasion Rack"
	result = /obj/structure/bloodsucker/vassalrack
	tool_behaviors = list(TOOL_WELDER, TOOL_WRENCH)
	reqs = list(
		/obj/item/stack/sheet/mineral/wood = 3,
		/obj/item/stack/sheet/iron = 2,
		/obj/item/restraints/handcuffs/cable = 2,
	)
	time = 15 SECONDS
	category = CAT_STRUCTURE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_MUST_BE_LEARNED | CRAFT_SKIP_MATERIALS_PARITY
