/// Vassal power. Heals the vassal using their master's blood.
/datum/action/cooldown/bloodsucker/recuperate
	name = "Sanguine Recuperation"
	desc = "Draw upon your Master's immortal bloodline to slowly knit your flesh and purge toxins, at the expense of your stamina."
	button_icon_state = "power_recup"
	power_explanation = "Sanguine Recuperation:\n\
		Channel the supernatural vitae gifted by your Master to slowly knit torn flesh and purge dangerous toxins from your bloodstream.\n\
		The grueling process exhausts your mortal endurance and sips vitality from both you and your Master, collapsing should you succumb to incapacitation."
	check_flags = AB_CHECK_CONSCIOUS
	toggled = TRUE
	purchasable = FALSE
	can_level = FALSE
	bloodcost = 1.5
	constant_bloodcost = 1.5
	cooldown_time = 10 SECONDS

/datum/action/cooldown/bloodsucker/recuperate/proc/get_master()
	var/datum/antagonist/vassal/vassal = IS_VASSAL(owner)
	return vassal?.master?.owner.current

/datum/action/cooldown/bloodsucker/recuperate/IsAvailable(feedback = FALSE)
	. = ..()
	if(!. || active)
		return
	var/mob/living/master = get_master()
	if(master?.get_blood_volume() > 5)
		return TRUE
	if(feedback)
		owner.balloon_alert(owner, "master lacks blood!")
	return FALSE

/datum/action/cooldown/bloodsucker/recuperate/Activate(atom/target)
	to_chat(owner, span_notice("Your muscles clench as your master's immortal blood mixes with your own, knitting your wounds."))
	return ..()

/datum/action/cooldown/bloodsucker/recuperate/upkeep(mob/living/carbon/user, seconds_per_tick)
	. = ..()
	var/mob/living/master = get_master()
	if(!. || master?.get_blood_volume() <= 5 || user.incapacitated)
		return FALSE
	master.adjust_blood_volume(-seconds_per_tick)
	user.set_jitter_if_lower(5 SECONDS)
	user.adjust_stamina_loss(1.65 * seconds_per_tick)
	user.heal_overall_damage(brute = 2.5 * seconds_per_tick, burn = CAN_HAVE_BLOOD(user) ? 1.5 * seconds_per_tick : 0)
	user.adjust_tox_loss(-2 * seconds_per_tick, forced = TRUE)
	for(var/obj/item/bodypart/part as anything in user.bodyparts)
		part.generic_bleedstacks = max(0, part.generic_bleedstacks - seconds_per_tick)
