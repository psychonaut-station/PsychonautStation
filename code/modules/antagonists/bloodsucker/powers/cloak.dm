/datum/action/cooldown/bloodsucker/cloak
	name = "Cloak of Darkness"
	desc = "Mantle yourself in pure shadows, fading from the sight of living beings and artificial surveillance."
	button_icon_state = "power_cloak"
	power_explanation = "Cloak of Darkness:\n\
		Invoke the shadows while unseen to mantle yourself in supernatural obscurity, slipping from the sight of living eyes and artificial watchers alike.\n\
		Attempting to run violently fractures the shadowy mantle, crushing your physical form under supernatural strain.\n\
		Deepening mastery renders the shroud swifter to envelope you and veils your presence far more completely."
	toggled = TRUE
	prevent_running = TRUE
	bloodcost = 5
	constant_bloodcost = 0.2
	sol_multiplier = 2.5
	cooldown_time = 5 SECONDS
	max_level = 8

/datum/action/cooldown/bloodsucker/cloak/Activate(atom/target)
	if(is_seen_by_mortals(9))
		owner.balloon_alert(owner, "you can only vanish unseen!")
		return FALSE
	owner.AddElement(/datum/element/digitalcamo)
	owner.balloon_alert(owner, "cloak turned on")
	return ..()

/datum/action/cooldown/bloodsucker/cloak/upkeep(mob/living/user, seconds_per_tick)
	. = ..()
	if(.)
		animate(user, alpha = max(25, user.alpha - min(75, 11 + 8 * level_current)), time = 1.5 SECONDS)

/datum/action/cooldown/bloodsucker/cloak/deactivate_power()
	if(!active)
		return
	animate(owner, alpha = 255, time = 1 SECONDS)
	owner.RemoveElement(/datum/element/digitalcamo)
	owner.balloon_alert(owner, "cloak turned off")
	return ..()
