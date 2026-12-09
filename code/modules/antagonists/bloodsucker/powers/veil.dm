/datum/action/cooldown/bloodsucker/veil
	name = "Veil of Many Faces"
	desc = "Weave a cloud of deceptive shadows to cloak yourself in an entirely different face and identity."
	button_icon_state = "power_veil"
	power_explanation = "Veil of Many Faces:\n\
		Weave a thick shroud of deceptive smoke to conceal your true countenance and assume an entirely different mortal identity.\n\
		Your clothing and carried equipment remain untouched by the illusion.\n\
		The deceptive veil may be dispelled at will whenever you wish to reclaim your true appearance."
	toggled = TRUE
	default_power = TRUE
	usable_during_sol = FALSE
	can_level = FALSE
	bloodcost = 15
	constant_bloodcost = 0.1
	cooldown_time = 10 SECONDS
	/// A copy of our real DNA, restored when the veil drops.
	var/datum/dna/old_dna
	var/old_gender
	var/old_physique
	var/old_voice

/datum/action/cooldown/bloodsucker/veil/IsAvailable(feedback = FALSE)
	return ishuman(owner) && ..()

/datum/action/cooldown/bloodsucker/veil/Activate(atom/target)
	var/mob/living/carbon/human/user = owner
	old_dna = new
	user.dna.copy_dna(old_dna)
	old_gender = user.gender
	old_physique = user.physique
	old_voice = user.voice
	randomize_human_normie(user)
	puff()
	user.balloon_alert(user, "veil turned on")
	return ..()

/datum/action/cooldown/bloodsucker/veil/deactivate_power()
	if(!active)
		return
	var/mob/living/carbon/human/user = owner
	user.gender = old_gender
	user.physique = old_physique
	user.voice = old_voice
	old_dna.copy_dna(user.dna)
	user.real_name = old_dna.real_name
	user.updateappearance(mutcolor_update = TRUE)
	user.domutcheck()
	user.name = user.get_visible_name()
	QDEL_NULL(old_dna)
	puff()
	user.balloon_alert(user, "veil turned off")
	return ..()

/datum/action/cooldown/bloodsucker/veil/Destroy()
	// Core Destroy() calls Remove(), which would try to restore from an already deleted copy.
	deactivate_power()
	QDEL_NULL(old_dna)
	return ..()

/datum/action/cooldown/bloodsucker/veil/proc/puff()
	playsound(owner, 'sound/effects/magic/smoke.ogg', 20, TRUE)
	var/datum/effect_system/basic/steam_spread/puff = new(get_turf(owner), 3, FALSE)
	puff.start()
	owner.spin(8, 1)
