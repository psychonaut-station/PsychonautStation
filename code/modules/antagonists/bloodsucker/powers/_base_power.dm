/datum/action/cooldown/bloodsucker
	name = "Vampiric Gift"
	desc = "A vampiric gift."
	background_icon = 'icons/bloodsuckers/actions_bloodsucker.dmi'
	background_icon_state = "vamp_power_off"
	active_background_icon_state = "vamp_power_on"
	button_icon = 'icons/bloodsuckers/actions_bloodsucker.dmi'
	button_icon_state = "power_feed"
	buttontooltipstyle = "cult"
	transparent_when_unavailable = TRUE
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED
	cooldown_time = 2 SECONDS

	/// Shown in the antag info UI.
	var/power_explanation = ""
	/// Whether this power stays on until clicked again.
	var/toggled = FALSE
	/// Whether a toggled power is currently on.
	var/active = FALSE
	/// Every bloodsucker starts with this power.
	var/default_power = FALSE
	/// Whether this power can be bought with a rank.
	var/purchasable = TRUE
	/// Whether this power works during a Frenzy.
	var/usable_in_frenzy = FALSE
	/// Whether this power works while the owner burns under Sol.
	var/usable_during_sol = TRUE
	/// Power level, raised every time the owner ranks up.
	var/level_current = 0
	var/max_level = 4
	var/can_level = TRUE
	/// Blood paid on activation.
	var/bloodcost = 0
	/// Blood paid every second while a toggled power is on.
	var/constant_bloodcost = 0
	/// Cost multiplier while the owner burns under Sol.
	var/sol_multiplier = 1
	/// Toggled powers that force walking and hurt the owner for running.
	var/prevent_running = FALSE
	/// Whether we should go back to running once the power ends.
	var/was_running = FALSE
	/// A power that cannot be on at the same time as this one.
	var/exclusive_power

/datum/action/cooldown/bloodsucker/New(Target)
	. = ..()
	update_desc()

/datum/action/cooldown/bloodsucker/proc/update_desc()
	desc = initial(desc)
	if(bloodcost)
		desc += "<br><br><b>COST:</b> [bloodcost] Blood"
	if(constant_bloodcost)
		desc += "<br><b>UPKEEP:</b> [constant_bloodcost] Blood per second"
	if(can_level)
		desc += "<br><b>LEVEL:</b> [level_current]"
	build_all_button_icons(UPDATE_BUTTON_NAME)

/datum/action/cooldown/bloodsucker/proc/set_level(new_level)
	if(!can_level)
		return
	level_current = clamp(new_level, 0, max_level)
	update_desc()

/datum/action/cooldown/bloodsucker/proc/get_blood_cost(base_cost = bloodcost)
	if(owner?.has_status_effect(/datum/status_effect/bloodsucker_sol))
		return base_cost * sol_multiplier
	return base_cost

/datum/action/cooldown/bloodsucker/IsAvailable(feedback = FALSE)
	. = ..()
	if(!. || active || !isliving(owner))
		return
	var/mob/living/user = owner
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	var/problem
	if(vamp?.frenzied && !usable_in_frenzy)
		problem = "in a frenzy!"
	else if(!usable_during_sol && user.has_status_effect(/datum/status_effect/bloodsucker_sol))
		problem = "sol is up!"
	else if(user.am_staked())
		problem = "staked!"
	else if(!vamp?.frenzied && CAN_HAVE_BLOOD(user) && user.get_blood_volume() < get_blood_cost())
		problem = "not enough blood!"
	else if(exclusive_power)
		for(var/datum/action/cooldown/bloodsucker/other in user.actions)
			if(other.active && istype(other, exclusive_power))
				problem = "cannot use with [other.name]!"
	if(!problem)
		return TRUE
	if(feedback)
		user.balloon_alert(user, problem)
	return FALSE

/datum/action/cooldown/bloodsucker/Trigger(mob/clicker, trigger_flags, atom/target)
	if(active)
		deactivate_power()
		return TRUE
	return ..()

/// Aimed powers have nothing to do to ourselves, so clicking ourselves falls through to a normal click.
/datum/action/cooldown/bloodsucker/PreActivate(atom/target)
	if(click_to_activate && target == owner)
		return FALSE
	return ..()

/// Targeted powers call this once their effect went off.
/datum/action/cooldown/bloodsucker/Activate(atom/target)
	var/mob/living/user = owner
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	if(!vamp?.frenzied)
		user.adjust_blood_volume(-get_blood_cost())
	for(var/datum/action/cooldown/bloodsucker/cloak/cloak in user.actions)
		cloak.deactivate_power()
	user.log_message("used [src][bloodcost ? " for [get_blood_cost()] blood" : ""].", LOG_ATTACK, color = "red")
	if(!toggled)
		StartCooldown()
		return TRUE
	active = TRUE
	if(prevent_running && user.move_intent == MOVE_INTENT_RUN)
		was_running = TRUE
		user.toggle_move_intent()
	RegisterSignal(user, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	build_all_button_icons(UPDATE_BUTTON_BACKGROUND|UPDATE_BUTTON_STATUS)
	return TRUE

/datum/action/cooldown/bloodsucker/proc/deactivate_power()
	if(!active)
		return
	active = FALSE
	UnregisterSignal(owner, COMSIG_LIVING_LIFE)
	var/mob/living/user = owner
	if(was_running && user.move_intent == MOVE_INTENT_WALK)
		user.toggle_move_intent()
	was_running = FALSE
	StartCooldown()
	build_all_button_icons(UPDATE_BUTTON_BACKGROUND|UPDATE_BUTTON_STATUS)

/datum/action/cooldown/bloodsucker/proc/on_life(mob/living/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	if(!upkeep(source, seconds_per_tick))
		deactivate_power()

/// Runs every life tick while a toggled power is on. Return FALSE to turn the power off.
/datum/action/cooldown/bloodsucker/proc/upkeep(mob/living/user, seconds_per_tick)
	if(prevent_running && user.move_intent == MOVE_INTENT_RUN)
		user.toggle_move_intent()
		user.balloon_alert(user, "you attempt to run, crushing yourself!")
		user.apply_damage(rand(5, 15), BRUTE, damage_flags = DAMAGE_SPREAD)
	if(user.stat != STABLE || !constant_bloodcost)
		return TRUE
	user.adjust_blood_volume(-get_blood_cost(constant_bloodcost) * seconds_per_tick)
	if(user.get_blood_volume() > 0)
		return TRUE
	user.balloon_alert(user, "out of blood!")
	return FALSE

/datum/action/cooldown/bloodsucker/is_action_active(atom/movable/screen/movable/action_button/current_button)
	return active || ..()

// Core only refreshes the status when aiming, we also swap the background to show it.
/datum/action/cooldown/bloodsucker/set_click_ability(mob/on_who)
	. = ..()
	build_all_button_icons(UPDATE_BUTTON_BACKGROUND)

/datum/action/cooldown/bloodsucker/unset_click_ability(mob/on_who, refund_cooldown)
	. = ..()
	build_all_button_icons(UPDATE_BUTTON_BACKGROUND)

/datum/action/cooldown/bloodsucker/Remove(mob/removed_from)
	deactivate_power()
	return ..()

/// Higher levels shorten the cooldown, down to half of it at max level.
/datum/action/cooldown/bloodsucker/StartCooldown(override_cooldown_time, override_melee_cooldown_time)
	if(isnull(override_cooldown_time) && can_level && max_level > 1)
		override_cooldown_time = initial(cooldown_time) * (1 - 0.5 * clamp(level_current - 1, 0, max_level - 1) / (max_level - 1))
	return ..(override_cooldown_time, override_melee_cooldown_time)

/// Whether a mortal who could tell what we are is watching us.
/datum/action/cooldown/bloodsucker/proc/is_seen_by_mortals(range, mob/living/ignored)
	for(var/mob/living/watcher in oviewers(range, owner))
		if(watcher == ignored || !watcher.client || issilicon(watcher) || watcher.stat == DEAD || watcher.is_blind())
			continue
		if(!IS_BLOODSUCKER(watcher) && !IS_VASSAL(watcher))
			return TRUE
	return FALSE
