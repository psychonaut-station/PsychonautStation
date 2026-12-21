/// Runs every life tick, even while dead in Torpor.
/datum/antagonist/bloodsucker/proc/life_tick(mob/living/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	if(final_dead)
		return
	var/in_torpor = !!source.has_status_effect(/datum/status_effect/torpor)
	if(in_torpor)
		check_end_torpor(source)
	else if(source.stat == STABLE && !HAS_TRAIT(source, TRAIT_IMMOBILIZED))
		source.adjust_blood_volume(-0.3) // Around an hour from a full stomach to Frenzy, without using any powers.
	if(SSsun.sol_active && !spared_from_sol)
		handle_sol(source)
	handle_healing(source, in_torpor)
	handle_starving(source, in_torpor)
	update_hud()

/datum/antagonist/bloodsucker/proc/handle_healing(mob/living/user, in_torpor)
	if(user.get_blood_volume() <= 0 || user.am_staked() || HAS_TRAIT(user, TRAIT_MASQUERADE))
		return
	if(!in_torpor && user.has_status_effect(/datum/status_effect/bloodsucker_sol))
		return
	var/regen = regen_rate + additional_regen
	user.adjust_tox_loss(-regen * 4, forced = TRUE) // Forced, or toxin loving species would never heal.
	user.adjust_organ_loss(ORGAN_SLOT_BRAIN, -regen * 4)
	if(!iscarbon(user))
		return
	var/mob/living/carbon/carbon_user = user
	var/mult = 1
	var/cost_mult = 1
	var/brute_heal = min(carbon_user.get_brute_loss_for_type(BODYTYPE_ORGANIC), regen)
	var/burn_heal = 0
	if(in_torpor)
		burn_heal = min(carbon_user.get_fire_loss_for_type(BODYTYPE_ORGANIC), regen)
		if(IN_COFFIN(carbon_user))
			mult = 5
			cost_mult = 0.5
			carbon_user.extinguish_mob()
			carbon_user.remove_all_embedded_objects()
			if(regrow_limb(carbon_user, cost_mult))
				return
		else
			burn_heal /= 1.2
			mult = 3
	if(brute_heal + burn_heal <= 0)
		return
	carbon_user.heal_overall_damage(brute = brute_heal * mult, burn = burn_heal * mult)
	carbon_user.adjust_blood_volume(-(brute_heal * 0.5 + burn_heal) * cost_mult * mult)

/// Regrows one missing limb for blood. Returns TRUE if a limb grew back.
/datum/antagonist/bloodsucker/proc/regrow_limb(mob/living/carbon/user, cost_mult)
	var/cost = 50 * cost_mult
	if(user.get_blood_volume() < cost)
		return FALSE
	for(var/zone in user.get_missing_limbs())
		if(!user.regenerate_limb(zone))
			continue
		var/obj/item/bodypart/limb = user.get_bodypart(zone)
		limb?.receive_damage(brute = 60)
		user.adjust_blood_volume(-cost)
		to_chat(user, span_notice("Your flesh knits as it regrows your [limb]!"))
		playsound(user, 'sound/effects/magic/demon_consume.ogg', 50, TRUE)
		return TRUE
	return FALSE

/// Restores organs, wounds and life, then stops the heart again. Used when gaining the datum and leaving Torpor.
/datum/antagonist/bloodsucker/proc/heal_vampire_organs()
	var/mob/living/carbon/user = owner.current
	if(!iscarbon(user))
		return
	user.cure_husk()
	user.regenerate_organs(remove_hazardous = FALSE)
	for(var/obj/item/organ/organ as anything in user.organs)
		organ.set_organ_damage(0)
		if(is_type_in_typecache(organ, yucky_organ_typecache))
			organ.Remove(user)
			organ.forceMove(user.drop_location())
	user.cure_all_traumas(TRAUMA_RESILIENCE_MAGIC)
	if(user.stat == DEAD)
		user.revive()
	for(var/datum/wound/wound as anything in user.all_wounds)
		wound.remove_wound()
	if(!HAS_TRAIT(user, TRAIT_MASQUERADE))
		var/obj/item/organ/heart/heart = user.get_organ_slot(ORGAN_SLOT_HEART)
		heart?.Stop()

/datum/antagonist/bloodsucker/proc/get_frenzy_threshold()
	return min(BLOODSUCKER_FRENZY_EXIT - 20, BLOODSUCKER_FRENZY_ENTER + humanity_lost * 5)

/datum/antagonist/bloodsucker/proc/add_humanity_lost(amount)
	humanity_lost = min(humanity_lost + amount, 500)
	to_chat(owner.current, span_warning("You feel as if you lost some of your humanity, you will now enter Frenzy at [get_frenzy_threshold()] Blood."))

/// Frenzy, hunger effects, and the regeneration bonus from a full stomach.
/datum/antagonist/bloodsucker/proc/handle_starving(mob/living/user, in_torpor)
	// Borged or turned into a bloodless species. There is no hunger to sate, so a Frenzy could never end.
	if(!CAN_HAVE_BLOOD(user))
		user.remove_status_effect(/datum/status_effect/frenzy)
		return
	var/blood = user.get_blood_volume()
	if(frenzied && blood >= BLOODSUCKER_FRENZY_EXIT)
		user.remove_status_effect(/datum/status_effect/frenzy)
	else if(!frenzied && !in_torpor && blood < get_frenzy_threshold() && COOLDOWN_FINISHED(src, frenzy_cooldown))
		user.apply_status_effect(/datum/status_effect/frenzy)
	if(blood < BLOOD_VOLUME_BAD && prob(0.5) && !in_torpor && !HAS_TRAIT(user, TRAIT_MASQUERADE))
		user.set_jitter_if_lower(3 SECONDS)
	if(blood < BLOOD_VOLUME_SURVIVE)
		user.set_eye_blur_if_lower((8 - 8 * (blood / BLOOD_VOLUME_BAD)) * 2 SECONDS)
	if(blood < BLOOD_VOLUME_BAD)
		additional_regen = 0.1
	else if(blood < BLOOD_VOLUME_OKAY)
		additional_regen = 0.2
	else if(blood < BLOOD_VOLUME_NORMAL)
		additional_regen = 0.3
	else if(blood < BLOODSUCKER_MAX_REGEN_BLOOD)
		additional_regen = 0.4
	else
		additional_regen = 0.5

/// Burns us while Sol is up. A closed coffin is always safe, a closed closet only for fledglings.
/datum/antagonist/bloodsucker/proc/handle_sol(mob/living/user)
	if(IN_COFFIN(user))
		if(!user.has_status_effect(/datum/status_effect/torpor) && user.stat != DEAD)
			user.apply_status_effect(/datum/status_effect/torpor)
			user.add_mood_event("vampsleep", /datum/mood_event/coffinsleep)
		return
	var/in_closet = istype(user.loc, /obj/structure/closet)
	if(in_closet && bloodsucker_level <= 1)
		return
	if(user.stat == DEAD)
		to_chat(user, span_userdanger("The morning sun completely incinerates your dead form into dust!"))
		INVOKE_ASYNC(src, PROC_REF(final_death), TRUE)
		return
	user.apply_status_effect(/datum/status_effect/bloodsucker_sol)
	var/burn = in_closet ? 5 * bloodsucker_level : 10 + 5 * bloodsucker_level
	if(!in_closet)
		user.adjust_fire_stacks(1)
		user.ignite_mob()
		new /obj/effect/temp_visual/small_smoke/halfsecond(get_turf(user))
		playsound(user, 'sound/effects/fire_puff.ogg', 40, TRUE)
	if(COOLDOWN_FINISHED(src, sol_message_cooldown))
		COOLDOWN_START(src, sol_message_cooldown, 6 SECONDS)
		to_chat(user, span_userdanger((in_closet ? "The thin closet fails to block the solar radiation! Your ancient blood boils from within!" : "The morning sun scorches your unholy flesh! Seek shelter in a coffin immediately!")))
	user.apply_damage(burn, BURN)
	if(user.stat == DEAD || user.get_fire_loss() >= user.maxHealth * 2)
		to_chat(user, span_userdanger("The relentless morning sun incinerates your soul and body into dust!"))
		INVOKE_ASYNC(src, PROC_REF(final_death), TRUE)

/// Death puts us into Torpor, unless the body was burned to a crisp or staked.
/datum/antagonist/bloodsucker/proc/on_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	if(gibbed || source.am_staked() || source.get_fire_loss() >= source.maxHealth * 2.5)
		INVOKE_ASYNC(src, PROC_REF(final_death), SSsun.sol_active)
		return
	if(source.has_status_effect(/datum/status_effect/torpor))
		return
	to_chat(source, span_userdanger("Your immortal body will not yet relinquish your soul to the abyss. You enter Torpor."))
	source.apply_status_effect(/datum/status_effect/torpor)

/// Enters Torpor when resting hurt in a coffin outside of Sol.
/datum/antagonist/bloodsucker/proc/check_begin_torpor(mob/living/user)
	if(SSsun.sol_active || user.has_status_effect(/datum/status_effect/torpor))
		return
	if(user.get_brute_loss() + user.get_fire_loss() >= 10)
		user.apply_status_effect(/datum/status_effect/torpor)

/datum/antagonist/bloodsucker/proc/check_end_torpor(mob/living/user)
	if(SSsun.sol_active)
		return
	var/brute = user.get_brute_loss()
	var/burn = user.get_fire_loss()
	if(burn >= 199)
		return
	// Organ failure can kill us with toxins alone. Leaving Torpor before they heal would fail to revive us, for good.
	if(user.health <= user.dead_threshold)
		return
	if(brute + burn <= 10 || (!IN_COFFIN(user) && brute <= 10))
		user.remove_status_effect(/datum/status_effect/torpor)

/// Gibs or dusts us for good and frees our vassals.
/datum/antagonist/bloodsucker/proc/final_death(dusted = FALSE)
	if(final_dead)
		return
	final_dead = TRUE
	SSsun.remove_bloodsucker(src)
	free_all_vassals()
	disable_all_powers()
	var/mob/living/user = owner.current
	if(QDELETED(user))
		return
	user.drop_all_held_items()
	user.unequip_everything()
	playsound(user, 'sound/effects/tendril_destroyed.ogg', 40, TRUE)
	if(dusted || bloodsucker_level >= 4)
		user.visible_message(
			span_warning("[user]'s skin crackles and dries, their skin and bones withering to dust. A hollow cry whips from what is now a sandy pile of remains."),
			span_userdanger("Your soul escapes your withering body as the abyss welcomes you to your Final Death."),
			span_hear("You hear a dry, crackling sound."))
		addtimer(CALLBACK(user, TYPE_PROC_REF(/atom/movable, dust)), 2 SECONDS, TIMER_UNIQUE)
		return
	user.visible_message(
		span_warning("[user]'s skin bursts forth in a spray of gore and detritus. A horrible cry echoes from what is now a wet pile of decaying meat."),
		span_userdanger("Your soul escapes your withering body as the abyss welcomes you to your Final Death."),
		span_hear("You hear a wet, bursting sound."))
	addtimer(CALLBACK(user, TYPE_PROC_REF(/mob/living, gib)), 2 SECONDS, TIMER_UNIQUE)
