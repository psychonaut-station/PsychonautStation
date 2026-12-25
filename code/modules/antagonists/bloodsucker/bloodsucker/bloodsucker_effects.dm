/// Deathless sleep. Entered on death, under Sol in a coffin, or when resting hurt in a coffin.
/datum/status_effect/torpor
	id = "torpor"
	alert_type = null
	tick_interval = STATUS_EFFECT_NO_TICK
	var/static/list/torpor_traits = list(
		TRAIT_DEATHCOMA,
		TRAIT_FAKEDEATH,
		TRAIT_NODEATH,
		TRAIT_RESISTHIGHPRESSURE,
		TRAIT_RESISTLOWPRESSURE,
	)

/datum/status_effect/torpor/on_apply()
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(owner)
	if(!vamp)
		return FALSE
	to_chat(owner, span_notice("You enter the horrible slumber of deathless Torpor. You will heal until you are renewed."))
	// Powers go first, dropping Masquerade hands back our traits and we are not in Torpor yet to strip them.
	vamp.disable_all_powers()
	REMOVE_TRAIT(owner, TRAIT_SLEEPIMMUNE, BLOODSUCKER_TRAIT)
	owner.add_traits(torpor_traits, TRAIT_STATUS_EFFECT(id))
	owner.remove_status_effect(/datum/status_effect/jitter)
	// A frenzy would keep burning our corpse with no way to ever feed our way out of it.
	owner.remove_status_effect(/datum/status_effect/frenzy)
	return TRUE

/datum/status_effect/torpor/on_remove()
	owner.remove_traits(torpor_traits, TRAIT_STATUS_EFFECT(id))
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(owner)
	// The body is being deleted, usually after Final Death, so there is nothing to wake up.
	if(!vamp || vamp.final_dead || QDELETED(owner))
		return
	if(!HAS_TRAIT(owner, TRAIT_MASQUERADE))
		ADD_TRAIT(owner, TRAIT_SLEEPIMMUNE, BLOODSUCKER_TRAIT)
	owner.remove_status_effect(/datum/status_effect/bloodsucker_sol)
	owner.grab_ghost()
	to_chat(owner, span_warning("You have recovered from Torpor."))
	vamp.heal_vampire_organs()
	owner.update_stat()

/// Starving rage. Strong and fast, but burning and unable to use most powers.
/datum/status_effect/frenzy
	id = "frenzy"
	tick_interval = 1 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/frenzy
	var/datum/antagonist/bloodsucker/vamp
	var/static/list/frenzy_traits = list(
		TRAIT_BATON_RESISTANCE,
		TRAIT_DEAF,
		TRAIT_DISCOORDINATED_TOOL_USER,
		TRAIT_IGNORESLOWDOWN,
		TRAIT_MUTE,
		TRAIT_PUSHIMMUNE,
		TRAIT_SLEEPIMMUNE,
		TRAIT_STRONG_GRABBER,
		TRAIT_STUNIMMUNE,
	)

/datum/status_effect/frenzy/on_apply()
	vamp = IS_BLOODSUCKER(owner)
	if(!vamp)
		return FALSE
	vamp.disable_all_powers()
	vamp.frenzied = TRUE
	to_chat(owner, span_userdanger("Blood! You need Blood, now! You enter a total Frenzy!"))
	to_chat(owner, span_announce("* Bloodsucker Tip: While in Frenzy, you instantly aggressively grab, have stun resistance, and cannot speak, hear, or use any powers outside of Feed and Trespass."))
	owner.add_traits(frenzy_traits, TRAIT_STATUS_EFFECT(id))
	owner.add_movespeed_modifier(/datum/movespeed_modifier/bloodsucker_frenzy)
	owner.add_client_colour(/datum/client_colour/manual_heart_blood, TRAIT_STATUS_EFFECT(id))
	if(iscarbon(owner))
		var/mob/living/carbon/carbon_owner = owner
		carbon_owner.uncuff()
	return TRUE

/datum/status_effect/frenzy/on_remove()
	owner.balloon_alert(owner, "you come back to your senses")
	owner.remove_traits(frenzy_traits, TRAIT_STATUS_EFFECT(id))
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/bloodsucker_frenzy)
	owner.remove_client_colour(TRAIT_STATUS_EFFECT(id))
	vamp.frenzied = FALSE
	COOLDOWN_START(vamp, frenzy_cooldown, 30 SECONDS)
	vamp = null

/datum/status_effect/frenzy/tick(seconds_between_ticks)
	owner.adjust_fire_loss(1.5 + vamp.humanity_lost / 10)

/datum/status_effect/frenzy/get_examine_text()
	return span_warning("[owner.p_They()] seem[owner.p_s()] inhumane and feral!")

/atom/movable/screen/alert/status_effect/frenzy
	name = "Frenzy"
	desc = "You are in a Frenzy! You are entirely feral and fighting for your life!"
	icon = 'icons/bloodsuckers/actions_bloodsucker.dmi'
	icon_state = "power_recover"
	alerttooltipstyle = "cult"

/datum/movespeed_modifier/bloodsucker_frenzy
	multiplicative_slowdown = -0.4

/// Burden of being out in the open under Sol. Powers cost more, see get_blood_cost().
/datum/status_effect/bloodsucker_sol
	id = "bloodsucker_sol"
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/bloodsucker_sol

/datum/status_effect/bloodsucker_sol/on_apply()
	if(!SSsun.sol_active || IN_COFFIN(owner))
		return FALSE
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	ADD_TRAIT(owner, TRAIT_EASILY_WOUNDED, TRAIT_STATUS_EFFECT(id))
	owner.add_filter(id, 2, drop_shadow_filter(x = 0, y = 0, size = 3, offset = 1.5, color = "#ee7440"))
	owner.add_movespeed_modifier(/datum/movespeed_modifier/bloodsucker_sol)
	owner.add_actionspeed_modifier(/datum/actionspeed_modifier/bloodsucker_sol)
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		MODIFY_PHYSIOLOGY(human_owner, BURN, 1.5)
	to_chat(owner, span_userdanger("Sol has risen! Your powers are suppressed, your body is burdened, and you will not heal outside of a coffin!"))
	return TRUE

/datum/status_effect/bloodsucker_sol/on_remove()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	REMOVE_TRAIT(owner, TRAIT_EASILY_WOUNDED, TRAIT_STATUS_EFFECT(id))
	owner.remove_filter(id)
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/bloodsucker_sol)
	owner.remove_actionspeed_modifier(/datum/actionspeed_modifier/bloodsucker_sol)
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		MODIFY_PHYSIOLOGY(human_owner, BURN, 1 / 1.5)

/datum/status_effect/bloodsucker_sol/get_examine_text()
	return span_warning("[owner.p_They()] seem[owner.p_s()] sickly and painfully overburned!")

/datum/status_effect/bloodsucker_sol/proc/on_moved(datum/source)
	SIGNAL_HANDLER
	if(IN_COFFIN(owner))
		qdel(src)

/atom/movable/screen/alert/status_effect/bloodsucker_sol
	name = "Solar Flares"
	desc = "Solar flares bombard the station, heavily weakening your vampiric abilities and burdening your body!\nSleep in a coffin to avoid the effects of the solar flare!"
	icon = 'icons/bloodsuckers/actions_bloodsucker.dmi'
	icon_state = "sol_alert"

/datum/actionspeed_modifier/bloodsucker_sol
	multiplicative_slowdown = 1

/datum/movespeed_modifier/bloodsucker_sol
	multiplicative_slowdown = 0.45
