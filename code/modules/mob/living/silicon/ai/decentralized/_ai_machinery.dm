/obj/machinery/ai
	name = "AI hardware"
	desc = "Server hardware used by a decentralized AI system."
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "RD-server-on"
	density = TRUE
	/// Temperature of the hardware core itself (starts at room temperature).
	var/core_temp = T20C
	var/datum/ai_network/network
	/// Fraction of conducted heatsink energy dumped into the room air (keeps cooling loops meaningful without turning rooms into ovens).
	var/room_heat_share_fraction = 0.2

/obj/machinery/ai/Initialize(mapload)
	. = ..()
	connect_to_ai_network()
	START_PROCESSING(SSmachines, src)
	SSair.start_processing_machine(src)

/obj/machinery/ai/process_atmos(seconds_per_tick)
	var/turf/open/source_turf = get_turf(src)
	if(!istype(source_turf) || isspaceturf(source_turf))
		return

	var/datum/gas_mixture/environment = source_turf.return_air()
	if(!environment)
		return

	var/env_temp = environment.return_temperature()
	var/env_heat_capacity = environment.heat_capacity()
	var/tick_seconds = max(seconds_per_tick || 0.5, 0.1)

	// Direct conduction with live turf air (does not rely on stale temperature_archived).
	if(env_heat_capacity > MINIMUM_HEAT_CAPACITY)
		var/temp_delta = core_temp - env_temp
		if(abs(temp_delta) > MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER)
			var/effective_capacity = (AI_HEATSINK_CAPACITY * env_heat_capacity) / (AI_HEATSINK_CAPACITY + env_heat_capacity)
			var/conduction_rate = min(AI_HEATSINK_CONDUCTION * tick_seconds, 0.9)
			var/heat_energy = temp_delta * effective_capacity * conduction_rate
			core_temp = max(TCMB, core_temp - (heat_energy / AI_HEATSINK_CAPACITY))
			if(heat_energy > 0 && room_heat_share_fraction > 0)
				environment.temperature = max(TCMB, env_temp + ((heat_energy * clamp(room_heat_share_fraction, 0, 1)) / env_heat_capacity))
				SSair.add_to_active(source_turf)

	if(machine_stat & NOPOWER)
		if(core_temp > env_temp)
			var/passive_cooling = AI_POWERED_DOWN_COOLING_RATE * tick_seconds
			core_temp = max(env_temp, core_temp - passive_cooling)

/obj/machinery/ai/Destroy()
	SSair.stop_processing_machine(src)
	STOP_PROCESSING(SSmachines, src)
	disconnect_from_ai_network()
	return ..()

/obj/machinery/ai/proc/valid_holder()
	if(!network)
		connect_to_ai_network()
	if(!network)
		return FALSE
	if(machine_stat & (BROKEN | EMPED) || !has_power())
		return FALSE
	if(core_temp > get_temp_limit())
		return FALSE
	return TRUE

/obj/machinery/ai/proc/has_power()
	return !(machine_stat & NOPOWER)

/obj/machinery/ai/proc/get_holder_status()
	if(machine_stat & (BROKEN | NOPOWER | EMPED))
		return AI_MACHINE_BROKEN_NOPOWER_EMPED
	if(!network)
		return AI_MACHINE_NO_NETWORK
	if(core_temp > get_temp_limit())
		return AI_MACHINE_TOO_HOT

/obj/machinery/ai/proc/get_temp_limit()
	return network?.get_temp_limit() || AI_TEMP_LIMIT

/obj/machinery/ai/proc/connect_to_ai_network()
	var/turf/source_turf = loc
	if(!isturf(source_turf))
		return FALSE

	var/obj/structure/ethernet_cable/cable = source_turf.get_ai_cable_node()
	if(!cable)
		for(var/obj/structure/ethernet_cable/any_cable in source_turf)
			cable = any_cable
			break
	if(cable && !cable.network)
		var/datum/ai_network/new_ai_network = new()
		new_ai_network.add_cable(cable)
		if(cable.d1)
			cable.mergeConnectedNetworks(cable.d1)
		if(cable.d2)
			cable.mergeConnectedNetworks(cable.d2)
		cable.mergeConnectedNetworksOnTurf()
	if(!cable || !cable.network)
		return FALSE

	cable.network.add_machine(src)
	return TRUE

/obj/machinery/ai/proc/disconnect_from_ai_network()
	if(!network)
		return FALSE
	network.remove_machine(src)
	return TRUE

/obj/machinery/ai/attackby(obj/item/tool, mob/user, params)
	if(istype(tool, /obj/item/stack/ethernet_coil))
		var/obj/item/stack/ethernet_coil/coil = tool
		var/turf/machine_turf = get_turf(src)
		if(!isturf(machine_turf) || !machine_turf.can_have_cabling())
			return
		if(get_dist(src, user) > 1)
			return

		var/obj/structure/ethernet_cable/first_cable_on_turf
		for(var/obj/structure/ethernet_cable/existing_cable in machine_turf)
			if(!first_cable_on_turf)
				first_cable_on_turf = existing_cable
			if(!existing_cable.d1 || !existing_cable.d2)
				coil.cable_join(existing_cable, user)
				return

		if(first_cable_on_turf)
			coil.place_turf(machine_turf, user)
		else
			coil.place_turf(machine_turf, user)
		return

	return ..()

/obj/ai_smoke
	name = "smoke"
	desc = "Very hot!"

/obj/ai_smoke/Initialize(mapload)
	. = ..()
	particles = new /particles/smoke/ai()

/obj/ai_smoke/Destroy(force)
	QDEL_NULL(particles)
	return ..()

/particles/smoke/ai
	grow = 0.1
	height = 75
	lifespan = 1.25 SECONDS
	position = list(0, 0, 0)
	velocity = list(0, 0.15, 0)

/// Pre-charged closed-loop nitrogen cooling freezer for decentralized AI server rooms.
/// Connects to a sealed heat-exchange pipe loop filled with pure N2 so room air cools purely via conduction.
/obj/machinery/atmospherics/components/unary/thermomachine/freezer/on/ai_cooling
	name = "AI server cooling unit"
	piping_layer = 2
	target_temperature = 268.15
	/// Initial nitrogen pressure (kPa) loaded into the freezer port before pipeline reconciliation.
	var/starting_n2_pressure = 2500

/obj/machinery/atmospherics/components/unary/thermomachine/freezer/on/ai_cooling/Initialize(mapload)
	. = ..()
	var/datum/gas_mixture/port = airs[1]
	if(port)
		port.temperature = target_temperature
		var/moles = (starting_n2_pressure * port.volume) / (R_IDEAL_GAS_EQUATION * port.temperature)
		port.adjust_gas(/datum/gas/nitrogen, moles)
		port.archive()
