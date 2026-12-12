/datum/ai_project/firelock_control
	name = "Emergency Firelock Override"
	description = "Adds a rechargeable ability to rapidly seal or reopen all operational firelocks in a station area without bolting airlocks."
	research_cost = 1750
	ram_required = 0
	research_requirements_text = "None"
	category = AI_PROJECT_CROWD_CONTROL
	can_be_run = FALSE
	ability_path = /datum/action/innate/ai/ranged/firelock_override
	ability_recharge_cost = 1000

/datum/ai_project/firelock_control/finish()
	add_ability(ability_path)

/datum/action/innate/ai/ranged/firelock_override
	name = "Emergency Firelock Override"
	desc = "Click a station area to seal all open firelocks (or reopen them if already sealed)."
	button_icon_state = "break_fire_alarms"
	uses = 2
	delete_on_empty = FALSE
	enable_text = span_notice("Firelock override signal primed. Click a station area to toggle its firelocks.")
	disable_text = span_notice("Firelock override signal cancelled.")

/datum/action/innate/ai/ranged/firelock_override/do_ability(mob/living/clicker, atom/clicked_on)
	if(!isAI(clicker) || !clicked_on)
		return FALSE

	var/area/target_area = get_area(clicked_on)
	var/turf/target_turf = get_turf(clicked_on)
	if(!target_area || !target_turf || !is_station_level(target_turf.z))
		to_chat(owner, span_warning("Firelock override can only target station areas."))
		return FALSE

	var/list/obj/machinery/door/firedoor/firelocks = list()
	var/has_open_firelock = FALSE
	for(var/obj/machinery/door/firedoor/firelock in target_area)
		if(QDELETED(firelock) || !firelock.is_operational)
			continue
		firelocks += firelock
		if(!firelock.density)
			has_open_firelock = TRUE

	if(!length(firelocks))
		to_chat(owner, span_warning("No operational firelocks found in [target_area]."))
		return FALSE

	for(var/obj/machinery/door/firedoor/firelock as anything in firelocks)
		if(has_open_firelock)
			INVOKE_ASYNC(firelock, TYPE_PROC_REF(/obj/machinery/door/firedoor, close))
		else
			INVOKE_ASYNC(firelock, TYPE_PROC_REF(/obj/machinery/door/firedoor, open))

	adjust_uses(-1)
	unset_ranged_ability(clicker)
	log_game("[key_name(owner)] [has_open_firelock ? "sealed" : "reopened"] [length(firelocks)] firelocks in [target_area] via decentralized AI override.")
	to_chat(owner, span_notice("[has_open_firelock ? "Sealed" : "Reopened"] [length(firelocks)] firelock\s in [target_area]."))
	return TRUE
