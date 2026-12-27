/datum/action/cooldown/bloodsucker/brawn
	name = "Brawn"
	desc = "Unleash monstrous physical strength to shatter restraints, knock away foes, and tear through sturdy barriers."
	button_icon_state = "power_strength"
	power_explanation = "Brawn:\n\
		Channel monstrous physical strength into your limbs to shatter restraining bonds, throw foes to the ground, or bash away those who hold you.\n\
		Striking synthetic cyborgs discharges devastating electromagnetic shockwaves alongside devastating trauma.\n\
		As your ancient blood thickens, your blows become increasingly concussive, allowing you to forcefully smash open locked lockers and tear through unbolted airlocks."
	check_flags = AB_CHECK_CONSCIOUS
	click_to_activate = TRUE
	bloodcost = 8
	sol_multiplier = 5
	cooldown_time = 9 SECONDS

/// Breaking free happens on the button press itself, punching needs a click.
/datum/action/cooldown/bloodsucker/brawn/Trigger(mob/clicker, trigger_flags, atom/target)
	if(!target && !active && IsAvailable(feedback = TRUE) && (break_free() || (level_current >= 3 && escape_puller())))
		return Activate()
	return ..()

/datum/action/cooldown/bloodsucker/brawn/Activate(atom/target)
	var/mob/living/user = owner
	if(!target)
		return ..()
	if(!isturf(user.loc) || !user.Adjacent(target))
		user.balloon_alert(user, "too far!")
		return FALSE
	if(isliving(target))
		punch(target)
	else if(istype(target, /obj/structure/closet) && level_current >= 3)
		user.balloon_alert(user, "bashing open...")
		if(!do_after(user, 2.5 SECONDS, target, interaction_key = REF(src)))
			return FALSE
		var/obj/structure/closet/closet = target
		closet.visible_message(span_danger("[closet] breaks open as [user] bashes it!"))
		closet.bust_open()
		playsound(user, 'sound/effects/grillehit.ogg', 80, TRUE, -1)
	else if(istype(target, /obj/machinery/door) && level_current >= 4)
		user.balloon_alert(user, "tearing open...")
		playsound(user, 'sound/machines/airlock/airlock_alien_prying.ogg', 40, TRUE, -1)
		if(!do_after(user, 2.5 SECONDS, target, interaction_key = REF(src)))
			return FALSE
		var/obj/machinery/door/door = target
		user.do_attack_animation(door, ATTACK_EFFECT_SMASH)
		// Bolted and welded doors hold.
		if(!door.open(BYPASS_DOOR_CHECKS))
			user.balloon_alert(user, "it won't budge!")
			return FALSE
		door.visible_message(span_danger("[door] breaks open as [user] bashes it!"))
		playsound(door, 'sound/effects/bang.ogg', 30, TRUE, -1)
	else
		user.balloon_alert(user, "not strong enough!")
		return FALSE
	return ..()

/datum/action/cooldown/bloodsucker/brawn/proc/punch(mob/living/target)
	var/mob/living/carbon/user = owner
	var/obj/item/bodypart/arm = iscarbon(user) ? user.get_active_hand() : null
	var/power = min(5, 1 + level_current)
	if(rand(5 + power) >= 5)
		target.visible_message(span_danger("[user] lands a vicious punch, sending [target] away!"), span_userdanger("[user] has landed a horrifying punch on you, sending you flying!"))
		target.Knockdown(rand(1 SECONDS, 1 SECONDS + power * 0.5 SECONDS))
	user.do_attack_animation(target, ATTACK_EFFECT_SMASH)
	playsound(target, 'sound/items/weapons/punch4.ogg', 60, TRUE, -1)
	target.apply_damage((arm?.unarmed_damage_high || 10) * 1.25 + 2, BRUTE, ran_zone(user.zone_selected))
	target.throw_at(get_ranged_target_turf(target, get_dir(user, target), power), power, TRUE, user)
	user.newtonian_move(get_angle(target, user))
	if(issilicon(target))
		target.emp_act(EMP_HEAVY)
	log_combat(user, target, "punched with Brawn")

/// Bursts a closet we are in, or our cuffs, or our straitjacket. One per use.
/datum/action/cooldown/bloodsucker/brawn/proc/break_free()
	var/mob/living/user = owner
	var/mob/living/carbon/carbon_user = owner
	var/mob/living/carbon/human/human_user = owner

	if(istype(user.loc, /obj/structure/closet))
		var/obj/structure/closet/closet = user.loc
		closet.visible_message(span_warning("[closet] tears apart as [user] bashes it open from within!"))
		closet.bust_open()
	else if(iscarbon(user) && (carbon_user.handcuffed || carbon_user.legcuffed))
		user.visible_message(span_warning("[user] discards [user.p_their()] restraints like it's nothing!"), span_warning("We break through our restraints!"))
		if(carbon_user.handcuffed)
			carbon_user.clear_cuffs(carbon_user.handcuffed, TRUE)
		if(carbon_user.legcuffed)
			carbon_user.clear_cuffs(carbon_user.legcuffed, TRUE)
	else if(ishuman(user) && human_user.wear_suit?.breakouttime)
		var/obj/item/jacket = human_user.wear_suit
		user.visible_message(span_warning("[user] rips straight through [user.p_their()] [jacket]!"), span_warning("We tear through our [jacket]!"))
		qdel(jacket)
	else
		return FALSE

	playsound(user, 'sound/effects/grillehit.ogg', 80, TRUE, -1)
	return TRUE

/datum/action/cooldown/bloodsucker/brawn/proc/escape_puller()
	var/mob/living/puller = owner.pulledby
	if(!puller)
		return FALSE
	var/grab_power = puller.grab_state
	owner.visible_message(span_warning("[owner] tears free of [puller]'s grasp!"), span_warning("You shrug off [puller]'s grasp!"))
	playsound(puller, 'sound/effects/woodhit.ogg', 75, TRUE, -1)
	puller.stop_pulling()
	puller.Knockdown(grab_power * 1 SECONDS + 2 SECONDS)
	puller.throw_at(get_ranged_target_turf(puller, get_dir(owner, puller), grab_power), grab_power, TRUE, owner, FALSE)
	log_combat(owner, puller, "broke free with Brawn")
	return TRUE
