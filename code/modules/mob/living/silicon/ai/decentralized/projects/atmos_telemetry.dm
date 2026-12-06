/datum/ai_project/atmos_telemetry
	name = "Atmospheric Telemetry Scanner"
	description = "Streams live atmospheric pressure, temperature, and gas composition readouts from any camera-visible turf while active."
	research_cost = 1500
	ram_required = 1
	research_requirements_text = "None"
	category = AI_PROJECT_SURVEILLANCE
	var/datum/action/innate/ai/ranged/atmos_telemetry/granted_action

/datum/ai_project/atmos_telemetry/run_project(force_run = FALSE)
	. = ..(force_run)
	if(!.)
		return .
	if(!granted_action)
		granted_action = add_ability(/datum/action/innate/ai/ranged/atmos_telemetry)

/datum/ai_project/atmos_telemetry/stop()
	. = ..()
	if(!.)
		return .
	if(granted_action)
		QDEL_NULL(granted_action)

/datum/action/innate/ai/ranged/atmos_telemetry
	name = "Atmospheric Telemetry"
	desc = "Click any camera-visible tile to read its atmospheric pressure, temperature, and gas mix."
	button_icon = 'icons/psychonaut/obj/device.dmi'
	button_icon_state = "analyzer"
	uses = 0
	delete_on_empty = FALSE
	enable_text = span_notice("Atmospheric telemetry probe armed. Click any camera-visible turf to scan.")
	disable_text = span_notice("Atmospheric telemetry probe disarmed.")

/datum/action/innate/ai/ranged/atmos_telemetry/do_ability(mob/living/clicker, atom/clicked_on)
	if(!isAI(clicker))
		return FALSE

	var/turf/open/target_turf = get_turf(clicked_on)
	if(!istype(target_turf))
		to_chat(owner, span_warning("Telemetry requires an open turf."))
		return FALSE

	var/datum/gas_mixture/air = target_turf.return_air()
	if(!air)
		to_chat(owner, span_warning("No atmospheric data available at [get_area(target_turf)]."))
		return FALSE

	var/total_moles = air.total_moles()
	var/pressure = round(air.return_pressure(), 0.1)
	var/temp_k = round(air.return_temperature(), 0.1)
	var/temp_c = round(temp_k - T0C, 0.1)

	var/list/lines = list(
		span_boldnotice("Atmospheric Telemetry — [get_area_name(target_turf, format_text = TRUE)] ([target_turf.x], [target_turf.y], [target_turf.z]):"),
		span_notice("Pressure: <b>[pressure] kPa</b> | Temperature: <b>[temp_c]&deg;C</b> ([temp_k] K)"),
	)
	if(total_moles <= 0.01)
		lines += span_warning("Composition: Vacuum (0 mol)")
	else
		var/list/gas_parts = list()
		for(var/gas_path in air.moles)
			var/moles = air.moles[gas_path]
			if(moles <= 0.01)
				continue
			var/pct = round((moles / total_moles) * 100, 0.1)
			var/gas_name = GLOB.meta_gas_info[META_GAS_NAME][gas_path] || "[gas_path]"
			gas_parts += "[gas_name]: [pct]%"
		lines += span_notice("Composition: [jointext(gas_parts, ", ")]")

	to_chat(owner, jointext(lines, "<br>"))
	unset_ranged_ability(clicker)
	return TRUE
