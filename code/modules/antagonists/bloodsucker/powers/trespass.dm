/datum/action/cooldown/bloodsucker/trespass
	name = "Trespass"
	desc = "Dissolve into formless mist and surge forward, bypassing doors, grilles, and physical barricades."
	button_icon_state = "power_tres"
	power_explanation = "Trespass:\n\
		Dissolve your corporeal body into ethereal mist and surge forward across short distances, effortlessly slipping through doors, grilles, and physical barricades while solid walls remain impassable.\n\
		With greater power and mastery, the ethereal transition becomes nearly silent and dramatically swifter."
	click_to_activate = TRUE
	usable_in_frenzy = TRUE
	bloodcost = 10
	sol_multiplier = 5
	cooldown_time = 8 SECONDS
	var/in_mist = FALSE

/datum/action/cooldown/bloodsucker/trespass/Activate(atom/target)
	var/mob/living/user = owner
	var/turf/start = get_turf(user)
	var/turf/destination = get_destination(get_turf(target))
	if(!isturf(user.loc) || !destination)
		return FALSE
	var/delay = max(5, 20 - (level_current - 1) * 5)
	user.visible_message(span_warning("[user]'s form dissipates into a cloud of mist!"), span_notice("You dissipate into formless mist."))
	puff(start)
	user.Stun(delay * 1.5, ignore_canstun = TRUE)
	user.SetInvisibility(INVISIBILITY_MAXIMUM, REF(src))
	ADD_TRAIT(user, TRAIT_UNDENSE, REF(src))
	in_mist = TRUE
	addtimer(CALLBACK(src, PROC_REF(drift), user, destination), delay / 2)
	addtimer(CALLBACK(src, PROC_REF(reform), user, get_dir(start, destination)), delay)
	return ..()

/// Two steps toward the click, through anything but walls.
/datum/action/cooldown/bloodsucker/trespass/proc/get_destination(turf/target_turf)
	var/turf/current = get_turf(owner)
	if(!target_turf || target_turf == current)
		return null
	var/step_dir
	for(var/i in 1 to 2)
		if(current != target_turf)
			step_dir = get_dir(current, target_turf)
		current = get_step(current, step_dir)
		if(!current || current.density)
			owner.balloon_alert(owner, "wall in the way!")
			return null
	return current

/datum/action/cooldown/bloodsucker/trespass/proc/drift(mob/living/user, turf/destination)
	if(in_mist)
		do_teleport(user, destination, no_effects = TRUE, channel = TELEPORT_CHANNEL_QUANTUM)

/datum/action/cooldown/bloodsucker/trespass/proc/reform(mob/living/user, direction)
	if(!in_mist)
		return
	in_mist = FALSE
	user.RemoveInvisibility(REF(src))
	REMOVE_TRAIT(user, TRAIT_UNDENSE, REF(src))
	user.setDir(direction)
	puff(get_turf(user))

/datum/action/cooldown/bloodsucker/trespass/proc/puff(turf/where)
	playsound(where, 'sound/effects/magic/summon_karp.ogg', max(10, 75 - level_current * 15), TRUE)
	var/datum/effect_system/basic/steam_spread/puff = new(where, 3, FALSE)
	puff.start()

/datum/action/cooldown/bloodsucker/trespass/Remove(mob/removed_from)
	reform(removed_from, removed_from.dir)
	return ..()
