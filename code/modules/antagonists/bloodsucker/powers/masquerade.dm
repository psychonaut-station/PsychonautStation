/datum/action/cooldown/bloodsucker/masquerade
	name = "Masquerade"
	desc = "Feign the heartbeat and warmth of a living mortal to walk undetected among human medical and casual scrutiny."
	button_icon_state = "power_human"
	power_explanation = "Masquerade:\n\
		Force your cold heart to beat and mimic the warmth and vitals of a living mortal, thoroughly deceiving medical scanners and casual observers.\n\
		While maintaining the guise of life, your vampiric resilience, immunities, and unnatural healing are suppressed.\n\
		Dropping the mortal guise immediately restores your immortal bloodline and all undead gifts, purging mundane afflictions contracted while playing human."
	toggled = TRUE
	default_power = TRUE
	usable_during_sol = FALSE
	can_level = FALSE
	bloodcost = 10
	constant_bloodcost = 0.1
	cooldown_time = 5 SECONDS
	/// Mutations and diseases we had before, everything else is purged when the guise drops.
	var/list/old_mutations
	var/list/old_disease_ids

/datum/action/cooldown/bloodsucker/masquerade/Activate(atom/target)
	var/mob/living/carbon/user = owner
	old_disease_ids = list()
	for(var/datum/disease/disease as anything in user.diseases)
		old_disease_ids += disease.GetDiseaseID()
	old_mutations = list()
	for(var/datum/mutation/mutation as anything in user.dna?.mutations)
		old_mutations += mutation.type
	user.remove_traits(/datum/antagonist/bloodsucker::bloodsucker_traits, BLOODSUCKER_TRAIT)
	ADD_TRAIT(user, TRAIT_MASQUERADE, REF(src))
	user.apply_status_effect(/datum/status_effect/masquerade)
	var/obj/item/organ/heart/heart = user.get_organ_slot(ORGAN_SLOT_HEART)
	heart?.Restart()
	update_fake_blood(user)
	user.balloon_alert(user, "your heart beats again")
	to_chat(user, span_notice("Your heart beats falsely within your lifeless chest. You may yet pass for a mortal, but your vampiric healing is halted."))
	return ..()

/datum/action/cooldown/bloodsucker/masquerade/upkeep(mob/living/user, seconds_per_tick)
	. = ..()
	if(.)
		update_fake_blood(user)

/// Scanners always see a healthy amount of blood.
/datum/action/cooldown/bloodsucker/masquerade/proc/update_fake_blood(mob/living/user)
	user.set_blood_volume_modifier(REF(src), BLOOD_VOLUME_NORMAL / max(user.get_blood_volume(), 1))

/datum/action/cooldown/bloodsucker/masquerade/deactivate_power()
	if(!active)
		return
	var/mob/living/carbon/user = owner
	user.remove_blood_volume_modifier(REF(src))
	user.remove_status_effect(/datum/status_effect/masquerade)
	for(var/datum/mutation/mutation as anything in user.dna?.mutations?.Copy())
		if(!(mutation.type in old_mutations))
			user.dna.remove_mutation(mutation, GLOB.standard_mutation_sources)
	for(var/datum/disease/disease as anything in user.diseases?.Copy())
		if(!(disease.GetDiseaseID() in old_disease_ids))
			disease.cure()
	old_mutations = null
	old_disease_ids = null
	REMOVE_TRAIT(user, TRAIT_MASQUERADE, REF(src))
	if(IS_BLOODSUCKER(user))
		user.add_traits(/datum/antagonist/bloodsucker::bloodsucker_traits, BLOODSUCKER_TRAIT)
		if(user.has_status_effect(/datum/status_effect/torpor))
			REMOVE_TRAIT(user, TRAIT_SLEEPIMMUNE, BLOODSUCKER_TRAIT)
	var/obj/item/organ/heart/heart = user.get_organ_slot(ORGAN_SLOT_HEART)
	heart?.Stop()
	user.balloon_alert(user, "your heart falls silent")
	to_chat(user, span_notice("Your heart beats one final time, while your skin dries out and your icy pallor returns."))
	return ..()

/datum/status_effect/masquerade
	id = "masquerade"
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/masquerade

/atom/movable/screen/alert/status_effect/masquerade
	name = "Masquerade"
	desc = "You are currently hiding your identity using the Masquerade power. This halts Vampiric healing."
	icon = 'icons/bloodsuckers/actions_bloodsucker.dmi'
	icon_state = "power_human"
	alerttooltipstyle = "cult"
