/datum/action/cooldown/bloodsucker/fortitude
	name = "Fortitude"
	desc = "Harden your flesh and bone like tempered steel to shrug off physical trauma, piercing strikes, and debilitating shocks."
	button_icon_state = "power_fortitude"
	power_explanation = "Fortitude:\n\
		Harden flesh, sinew, and bone to shrug off piercing strikes, severe impacts, and dismemberment.\n\
		The immense supernatural density prevents running; attempting to sprint will crush you under your own unyielding mass.\n\
		The crushing weight of Fortitude cannot be sustained alongside Immortal Haste.\n\
		As your rank increases, your resilience hardens further against physical trauma and exhausting blows, ultimately granting absolute immunity to stunning shocks."
	toggled = TRUE
	prevent_running = TRUE
	exclusive_power = /datum/action/cooldown/bloodsucker/haste
	bloodcost = 30
	constant_bloodcost = 0.2
	sol_multiplier = 3
	cooldown_time = 8 SECONDS
	/// Brute and stamina damage multiplier applied, so it can be taken back.
	var/resist

/datum/action/cooldown/bloodsucker/fortitude/IsAvailable(feedback = FALSE)
	return ishuman(owner) && ..()

/datum/action/cooldown/bloodsucker/fortitude/Activate(atom/target)
	var/mob/living/carbon/human/user = owner
	user.add_traits(list(TRAIT_PIERCEIMMUNE, TRAIT_ANALGESIA, TRAIT_NODISMEMBER, TRAIT_PUSHIMMUNE), REF(src))
	if(level_current >= 4)
		ADD_TRAIT(user, TRAIT_STUNIMMUNE, REF(src))
	resist = max(0.3, 0.7 - level_current * 0.1)
	MODIFY_PHYSIOLOGY(user, BRUTE, resist)
	MODIFY_PHYSIOLOGY(user, STAMINA, resist)
	user.balloon_alert(user, "fortitude turned on")
	to_chat(user, span_notice("Your flesh, skin, and muscles become as steel."))
	return ..()

/datum/action/cooldown/bloodsucker/fortitude/upkeep(mob/living/user, seconds_per_tick)
	if(istype(user.buckled, /obj/vehicle))
		user.buckled.unbuckle_mob(user, force = TRUE)
	return ..()

/datum/action/cooldown/bloodsucker/fortitude/deactivate_power()
	if(!active)
		return
	var/mob/living/carbon/human/user = owner
	MODIFY_PHYSIOLOGY(user, BRUTE, 1 / resist)
	MODIFY_PHYSIOLOGY(user, STAMINA, 1 / resist)
	user.remove_traits(list(TRAIT_PIERCEIMMUNE, TRAIT_ANALGESIA, TRAIT_NODISMEMBER, TRAIT_PUSHIMMUNE, TRAIT_STUNIMMUNE), REF(src))
	user.balloon_alert(user, "fortitude turned off")
	return ..()
