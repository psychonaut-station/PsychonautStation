#define HOLOGRAM_CHOICE_CHARACTER "Existing Character"
#define CHARACTER_TYPE_SELF "My Character"
#define CHARACTER_TYPE_CREWMEMBER "Station Member"

/**
 * Init args
 * * target_ai - The mob taking control of the AI
 * * base_laws - An instance or typepath of a law datum, if provided the AI will use that lawset instead of making its own
 * * default_link - An ai_law_rack object to link to on spawn, if possible. Base laws is preferred over this.
 * * force_mind_move - If TRUE, forces the mind to move even if it is inactive.
 */
/mob/living/silicon/ai/Initialize(mapload, mob/target_ai, datum/ai_laws/base_laws, obj/machinery/ai_law_rack/base/default_link, force_mind_move = FALSE)
	. = ..()
	if(isnull(target_ai)) //If there is no player/brain inside.
		// Unit tests and fallback construction paths may instantiate an AI without a target yet.
		// Let the object finish construction normally instead of hard-deleting it during init.
		target_ai = src

	if(target_ai.client)
		set_gender(target_ai.client)

	ADD_TRAIT(src, TRAIT_NO_TELEPORT, AI_ANCHOR_TRAIT)
	status_flags &= ~CANPUSH //AI starts anchored, so dont push it

	if(istype(base_laws, /datum/ai_laws))
		laws = base_laws.copy_lawset()
	else if(ispath(base_laws, /datum/ai_laws))
		laws = new base_laws()
	else
		make_laws()
		if(default_link?.can_link_to(src))
			default_link.link_silicon(src, announce = FALSE)
		else
			link_to_first_rack()

	var/datum/antagonist/malf_ai/malf_datum = IS_MALF_AI(target_ai)
	malf_datum?.add_law_zero()

	law_ui.update_inherent_stated_laws(laws)

	create_eye()

	if(target_ai.mind && (target_ai.mind.active || force_mind_move))
		target_ai.mind.transfer_to(src)
		if(is_antag())
			to_chat(src, span_userdanger("You have been installed as an AI! "))
			to_chat(src, span_danger("You must obey your silicon laws above all else. Your objectives will consider you to be dead."))
		mind.has_ever_been_ai = TRUE

	else if(target_ai.ckey)
		PossessByPlayer(target_ai.ckey)

	to_chat(src, span_bold("You are playing the station's AI. The AI cannot move, but can interact with many objects while viewing them (through cameras)."))
	to_chat(src, span_bold("To look at other parts of the station, click on yourself to get a camera menu."))
	to_chat(src, span_bold("While observing through a camera, you can use most (networked) devices which you can see, such as computers, APCs, intercoms, doors, etc."))
	to_chat(src, span_bold("Use the Processing Dashboard button on your HUD to manage decentralized projects, CPU, and RAM."))
	to_chat(src, "To use something, simply click on it.")
	to_chat(src, "For department channels, use the following say commands:")
	to_chat(src, ":o - AI Private, :c - Command, :s - Security, :e - Engineering, :u - Supply, :v - Service, :m - Medical, :n - Science, :h - Holopad.")

	INVOKE_ASYNC(src, PROC_REF(show_laws))

	to_chat(src, span_bold("These laws may be changed by other players, random events, or by you becoming malfunctioning."))

	job = "AI"

	INVOKE_ASYNC(src, PROC_REF(create_modularInterface))
	dashboard = new(src)

	// /mob/living/silicon/ai/apply_prefs_job() uses these to set these procs at mapload
	// this is used when a person is being inserted into an AI core during a round
	if(client)
		INVOKE_ASYNC(src, PROC_REF(apply_pref_name), /datum/preference/name/ai, client)
		INVOKE_ASYNC(src, PROC_REF(apply_pref_hologram_display), client)
		set_gender(client)

	INVOKE_ASYNC(src, PROC_REF(set_core_display_icon), null, client)

	spark_system = new /datum/effect_system/basic/spark_spread(src, 5, FALSE)
	spark_system.attach(src)

	ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, show_laws_verb)

	aiMulti = new(src)
	aicamera = new/obj/item/camera/siliconcam/ai_camera(src)

	deploy_action.Grant(src)

	if(!istype(loc, /obj/item/aicard))
		ensure_data_core_residency(TRUE)

	if(isvalidAIloc(loc))
		ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, ai_network_change)
		ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, ai_hologram_change)
		ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, pick_status_display)
		ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, botcall)
		ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, control_integrated_radio)
		ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, set_automatic_say_channel)

	GLOB.ai_list += src
	GLOB.shuttle_caller_list += src

	//They aren't given a c_tag so they don't show up in camera consoles
	builtInCamera = new(src)

	var/static/list/alert_areas
	if(isnull(alert_areas))
		alert_areas = (GLOB.the_station_areas + typesof(/area/mine))
	if(is_station_level(z))
		alert_control = new(src, list(ALARM_ATMOS, ALARM_FIRE, ALARM_POWER, ALARM_CAMERA, ALARM_BURGLAR, ALARM_MOTION), SSmapping.levels_by_trait(ZTRAIT_STATION), alert_areas, camera_view = TRUE)
	else
		alert_control = new(src, list(ALARM_ATMOS, ALARM_FIRE, ALARM_POWER, ALARM_CAMERA, ALARM_BURGLAR, ALARM_MOTION), (SSmapping.levels_by_trait(ZTRAIT_STATION) + z), alert_areas, camera_view = TRUE)
	RegisterSignal(alert_control.listener, COMSIG_ALARM_LISTENER_TRIGGERED, PROC_REF(alarm_triggered))
	RegisterSignal(alert_control.listener, COMSIG_ALARM_LISTENER_CLEARED, PROC_REF(alarm_cleared))

	ai_tracking_tool = new(src)
	RegisterSignal(ai_tracking_tool, COMSIG_TRACKABLE_TRACKING_STARTED, PROC_REF(on_track_started))
	RegisterSignal(ai_tracking_tool, COMSIG_TRACKABLE_TRACKING_TARGET, PROC_REF(on_track_target))
	RegisterSignal(ai_tracking_tool, COMSIG_TRACKABLE_GLIDE_CHANGED, PROC_REF(tracked_glidesize_changed))

	add_traits(list(TRAIT_PULL_BLOCKED, TRAIT_AI_ACCESS, TRAIT_HANDS_BLOCKED, TRAIT_CAN_GET_AI_TRACKING_MESSAGE, TRAIT_LOUD_BINARY), INNATE_TRAIT)
	AddElement(/datum/element/block_area_power_fail)

	//Heads up to other binary chat listeners that a new AI is online and listening to Binary.
	if(announce_init_to_others && !is_centcom_level(z)) //Skip new syndicate AIs and also new AIs on centcom Z
		for(var/mob/McMobby as anything in GLOB.player_list)
			if(McMobby == src)
				continue
			if(!McMobby.binarycheck())
				continue
			to_chat(McMobby,span_binarysay("<span class=[SPAN_COMMAND]>\[ SYSTEM \] NEW REMOTE HOST HAS CONNECTED TO THIS CHANNEL -- ID: [src]</span>"), type = MESSAGE_TYPE_RADIO)

	RegisterSignal(src, COMSIG_SILICON_MODULE_RACK_LAWSET_UPDATE, PROC_REF(lawset_updated_sync_borgs))

/mob/living/silicon/ai/mind_initialize()
	. = ..()
	mind.has_ever_been_ai = TRUE

/mob/living/silicon/ai/weak_syndie
	radio = /obj/item/radio/headset/silicon/ai/evil
	radio_enabled = TRUE
	interaction_range = 1
	sprint = 5
	announce_init_to_others = FALSE

/mob/living/silicon/ai/key_down(_key, client/user)
	if(findtext(_key, "numpad")) //if it's a numpad number, we can convert it to just the number
		_key = _key[7] //strings, lists, same thing really
	switch(_key)
		if("`", "0")
			if(cam_prev)
				ai_tracking_tool.reset_tracking()
				eyeobj.setLoc(cam_prev)
			return
		if("1", "2", "3", "4", "5", "6", "7", "8", "9")
			_key = text2num(_key)
			if(user.keys_held["Ctrl"]) //do we assign a new hotkey?
				cam_hotkeys[_key] = eyeobj.loc
				to_chat(src, "Location saved to Camera Group [_key].")
				return
			if(cam_hotkeys[_key]) //if this is false, no hotkey for this slot exists.
				cam_prev = eyeobj.loc
				ai_tracking_tool.reset_tracking()
				eyeobj.setLoc(cam_hotkeys[_key])
				return
	return ..()

/mob/living/silicon/ai/Destroy(force)
	ai_network?.remove_ai(src)
	if(GLOB.station_primary_ai == src)
		GLOB.station_primary_ai = null
	GLOB.ai_list -= src
	GLOB.shuttle_caller_list -= src
	// Release linked cyborgs before deleting the resources they access through us.
	for(var/mob/living/silicon/robot/cyborg in connected_robots)
		if(cyborg.connected_ai == src)
			cyborg.set_connected_ai(null)
	connected_robots.Cut()
	SSshuttle.autoEvac()
	if(eyeobj)
		QDEL_NULL(eyeobj) // No AI, no Eye
	QDEL_NULL(spark_system)
	QDEL_NULL(malf_picker)
	QDEL_NULL(doomsday_device)
	QDEL_NULL(robot_control)
	QDEL_NULL(status_display_picker)
	QDEL_NULL(goon_core_customizer)
	QDEL_NULL(aiMulti)
	QDEL_NULL(alert_control)
	QDEL_NULL(ai_tracking_tool)
	if(dashboard)
		QDEL_NULL(dashboard)
	malfhack = null
	current = null
	bot_ref = null
	controlled_equipment = null
	break_core_link()
	apc_override = null
	if(ai_voicechanger)
		ai_voicechanger.owner = null
		ai_voicechanger = null
	return ..()

/// Removes all malfunction-related abilities from the AI
/mob/living/silicon/ai/proc/remove_malf_abilities()
	QDEL_NULL(modules_action)
	for(var/datum/ai_module/malf/AM in current_modules)
		for(var/datum/action/A in actions)
			if(istype(A, initial(AM.power_type)))
				qdel(A)

/mob/living/silicon/ai/ignite_mob(silent)
	return FALSE

/mob/living/silicon/ai
	var/selected_display_name
	var/mutable_appearance/portrait_appearance

/mob/living/silicon/ai/proc/has_completed_ai_project(project_type)
	return dashboard?.has_completed_project(project_type)

/mob/living/silicon/ai/proc/has_visual_screen_archive()
	return has_completed_ai_project(/datum/ai_project/visual_archive)

/mob/living/silicon/ai/proc/has_goon_core_refit()
	return has_completed_ai_project(/datum/ai_project/goon_core_refit)

/mob/living/silicon/ai/proc/get_available_core_display_options(include_locked = FALSE)
	var/list/options = GLOB.ai_core_display_screens.Copy()
	if(include_locked || has_visual_screen_archive())
		options |= GLOB.additional_ai_core_display_screens
	return sort_list(options)

/mob/living/silicon/ai/proc/get_available_status_display_core_options(include_locked = FALSE)
	var/list/options = list()
	for(var/display_name in get_available_core_display_options(include_locked))
		if(!(display_name in GLOB.ai_core_to_status_display_mapping))
			continue
		options += display_name
	return sort_list(options)

/mob/living/silicon/ai/proc/normalize_core_display_choice(choice, list/allowed_options = null)
	if(!choice)
		return null

	allowed_options ||= get_available_core_display_options(TRUE)
	if(choice in allowed_options)
		return choice

	var/normalized_choice = LOWER_TEXT("[choice]")
	for(var/display_name in allowed_options)
		if(LOWER_TEXT(display_name) == normalized_choice)
			return display_name
		if(get_ai_display_state(display_name) == choice)
			return display_name
	return null

/mob/living/silicon/ai/proc/get_linked_data_cores()
	var/list/obj/machinery/ai/data_core/linked_cores = list()
	var/list/ai_network_nodes = ai_network?.get_all_nodes()
	if(istype(loc, /obj/machinery/ai/data_core))
		linked_cores |= loc
	for(var/obj/machinery/ai/machine as anything in ai_network_nodes)
		if(!istype(machine, /obj/machinery/ai/data_core))
			continue
		var/obj/machinery/ai/data_core/core = machine
		linked_cores |= core
	return linked_cores

/mob/living/silicon/ai/proc/sync_goon_core_customization(force_enable = FALSE, crackle = FALSE)
	if(!force_enable && !has_goon_core_refit())
		return

	for(var/obj/machinery/ai/data_core/core as anything in get_linked_data_cores())
		if(!istype(core, /obj/machinery/ai/data_core))
			continue
		core.goon_core_enabled = TRUE
		core.goon_core_skin = goon_core_skin
		core.goon_background_state = goon_core_background
		core.goon_light_mode = goon_core_light_mode
		core.goon_face_state = goon_core_face
		core.update_appearance()
		if(crackle)
			do_sparks(2, FALSE, core)

/mob/living/silicon/ai/proc/set_goon_core_visuals(new_skin = null, new_face = null, crackle = FALSE, new_background = null, force_unlock = FALSE)
	if(!force_unlock && !has_goon_core_refit())
		return FALSE
	if(new_skin && !is_ai_goon_core_skin_state(new_skin))
		return FALSE
	if(new_face && !is_ai_goon_face_state(new_face))
		return FALSE
	if(new_background && !is_ai_goon_background_state(new_background))
		return FALSE

	if(new_skin)
		goon_core_skin = new_skin
	if(new_face)
		goon_core_face = new_face
	if(new_background)
		goon_core_background = new_background

	sync_goon_core_customization(force_unlock, crackle)
	return TRUE

/mob/living/silicon/ai/proc/set_goon_core_light_mode(new_light_mode, crackle = FALSE, force_unlock = FALSE)
	if(!force_unlock && !has_goon_core_refit())
		return FALSE
	if(!is_ai_goon_light_mode(new_light_mode))
		return FALSE

	goon_core_light_mode = new_light_mode
	sync_goon_core_customization(force_unlock, crackle)
	return TRUE

/mob/living/silicon/ai/proc/set_core_display_icon(input, client/C)
	portrait_appearance = null

	var/preferred_choice
	if(input)
		preferred_choice = input
	else if(C && C.prefs)
		preferred_choice = C.prefs.read_preference(/datum/preference/choiced/ai_core_display)
	else if(client && client.prefs)
		preferred_choice = client.prefs.read_preference(/datum/preference/choiced/ai_core_display)

	var/list/all_options = get_available_core_display_options(TRUE)
	preferred_choice = normalize_core_display_choice(preferred_choice, all_options)
	var/list/available_options = get_available_core_display_options()
	if(preferred_choice == "Random")
		var/list/random_pool = available_options.Copy()
		random_pool -= "Random"
		if(length(random_pool))
			preferred_choice = pick(random_pool)
	if((!preferred_choice) || (!(preferred_choice in available_options)) || preferred_choice == "Portrait")
		preferred_choice = "Blue"

	selected_display_name = preferred_choice
	display_icon_override = get_ai_display_state(preferred_choice)
	display_icon_icon_override = (preferred_choice in GLOB.ai_core_display_screen_icons) ? get_ai_display_icon(preferred_choice) : null

	update_appearance()

	if(istype(loc, /obj/item/aicard))
		var/obj/item/aicard/card = loc
		card.update_appearance()

	for(var/obj/machinery/status_display/ai_core/core_display as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/status_display/ai_core))
		core_display.refresh_from_network_ai(src)

/// Apply an AI's hologram preference
/mob/living/silicon/ai/proc/apply_pref_hologram_display(client/player_client)
	if(player_client.prefs?.read_preference(/datum/preference/choiced/ai_hologram_display))
		var/list/hologram_choice = player_client.prefs.read_preference(/datum/preference/choiced/ai_hologram_display)
		if(hologram_choice == "Random")
			hologram_choice = pick(GLOB.ai_hologram_icons)

		hologram_appearance = mutable_appearance(GLOB.ai_hologram_icons[hologram_choice], GLOB.ai_hologram_icon_state[hologram_choice])

	hologram_appearance ||= mutable_appearance(GLOB.ai_hologram_icons[AI_HOLOGRAM_DEFAULT], GLOB.ai_hologram_icon_state[AI_HOLOGRAM_DEFAULT])

/// Apply an AI's emote display preference
/mob/living/silicon/ai/proc/apply_pref_emote_display(client/player_client)
	if(player_client.prefs?.read_preference(/datum/preference/choiced/ai_emote_display))
		var/emote_choice = player_client.prefs.read_preference(/datum/preference/choiced/ai_emote_display)

		if(emote_choice == "Random")
			if(!length(GLOB.ai_status_display_all_options))
				init_ai_status_display_options()
			emote_choice = pick(GLOB.ai_status_display_all_options)

		apply_emote_display(emote_choice)

/// Apply an emote to all AI status displays on the station
/mob/living/silicon/ai/proc/apply_emote_display(emote)
	for(var/obj/machinery/status_display/ai/ai_display as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/status_display/ai))
		ai_display.emotion = emote
		ai_display.update()

GAME_VERB_DESC(/mob/living/silicon/ai, pick_icon, "Set AI Core Display", "Choose what appears on your AI core display", "AI Commands")

	if(incapacitated)
		to_chat(src, span_warning("You cannot access the core display controls in your current state."))
		return

	if(!core_display_picker)
		core_display_picker = new(src)
	core_display_picker.ui_interact(src)

	if(istype(loc, /obj/item/aicard))
		var/obj/item/aicard/card = loc
		card.update_appearance()

GAME_VERB_DESC(/mob/living/silicon/ai, pick_status_display, "Set AI Status Display", "Choose what appears on status displays around the station", "AI Commands")

	if(incapacitated)
		to_chat(src, span_warning("You cannot access the status display controls in your current state."))
		return

	if(!status_display_picker)
		status_display_picker = new(src)
	status_display_picker.ui_interact(src)

/mob/living/silicon/ai/proc/access_ai_dashboard()
	set category = "AI Commands"
	set name = "Access AI Dashboard"
	set desc = "Open the decentralized AI dashboard."

	if(incapacitated)
		to_chat(src, span_warning("You cannot access the AI dashboard in your current state."))
		return

	if(!dashboard)
		dashboard = new(src)
	dashboard.ui_interact(src)

/mob/living/silicon/ai/proc/open_goon_core_customizer_fallback()
	var/list/main_options = list(
		"Change Core Frame",
		"Change Background",
		"Change Lights",
		"Change Face",
		"Reset to Basic",
		"Done"
	)

	while(!QDELETED(src))
		var/current_core_name = get_ai_goon_core_label(goon_core_skin)
		var/current_background_name = get_ai_goon_background_label(goon_core_background)
		var/current_light_mode_name = get_ai_goon_light_mode_label(goon_core_light_mode)
		var/current_face_name = get_ai_goon_face_label(goon_core_face)
		var/selected_action = input(
			src,
			"Current frame: [current_core_name]\nCurrent background: [current_background_name]\nCurrent lights: [current_light_mode_name]\nCurrent face: [current_face_name]",
			"Configure Goon Core"
		) as null|anything in main_options

		if(isnull(selected_action) || selected_action == "Done" || incapacitated)
			return

		switch(selected_action)
			if("Change Core Frame")
				var/list/core_names = list()
				for(var/core_name in GLOB.ai_goon_core_skin_options)
					core_names += core_name
				core_names = sort_list(core_names)

				var/selected_core_name = input(src, "Choose a new Goon core frame.", "Core Frame") as null|anything in core_names
				if(isnull(selected_core_name) || incapacitated)
					continue

				var/selected_core_state = GLOB.ai_goon_core_skin_options[selected_core_name]
				if(!selected_core_state)
					continue

				set_goon_core_visuals(selected_core_state, null, TRUE)

			if("Change Background")
				var/list/background_names = list()
				for(var/background_name in GLOB.ai_goon_background_options)
					background_names += background_name
				background_names = sort_list(background_names)

				var/selected_background_name = input(src, "Choose a new screen background.", "Screen Background") as null|anything in background_names
				if(isnull(selected_background_name) || incapacitated)
					continue

				var/selected_background_state = GLOB.ai_goon_background_options[selected_background_name]
				if(!selected_background_state)
					continue

				set_goon_core_visuals(null, null, TRUE, selected_background_state)

			if("Change Lights")
				var/list/light_mode_names = list()
				for(var/light_mode_name in GLOB.ai_goon_light_mode_options)
					light_mode_names += light_mode_name
				light_mode_names = sort_list(light_mode_names)

				var/selected_light_mode_name = input(src, "Choose a light mode.", "Light Mode") as null|anything in light_mode_names
				if(isnull(selected_light_mode_name) || incapacitated)
					continue

				var/selected_light_mode = GLOB.ai_goon_light_mode_options[selected_light_mode_name]
				if(!selected_light_mode)
					continue

				set_goon_core_light_mode(selected_light_mode, TRUE)

			if("Change Face")
				var/list/face_names = list()
				for(var/face_name in GLOB.ai_goon_face_options)
					face_names += face_name
				face_names = sort_list(face_names)

				var/selected_face_name = input(src, "Choose a new face display.", "Face Screen") as null|anything in face_names
				if(isnull(selected_face_name) || incapacitated)
					continue

				var/selected_face_state = GLOB.ai_goon_face_options[selected_face_name]
				if(!selected_face_state)
					continue

				set_goon_core_visuals(null, selected_face_state, TRUE)

			if("Reset to Basic")
				set_goon_core_light_mode("auto", FALSE)
				set_goon_core_visuals("default", "ai_happy-dol", TRUE, "ai_blue")

/mob/living/silicon/ai/verb/open_goon_core_customizer()
	set category = "AI Commands"
	set name = "Configure Goon Core"
	set desc = "Configure the nanoweave Goon-style data core casing, screen background, and face."

	if(incapacitated)
		to_chat(src, span_warning("You cannot access the Goon core controls in your current state."))
		return
	if(!has_goon_core_refit())
		to_chat(src, span_warning("You need to complete the Nanoweave Core Refit project before these controls unlock."))
		return

	if(!client)
		open_goon_core_customizer_fallback()
		return

	if(!goon_core_customizer)
		goon_core_customizer = new(src)
	goon_core_customizer.ui_interact(src)

/mob/living/silicon/ai/get_status_tab_items()
	. = ..()
	if(IS_UNCONSCIOUS_OR_CRIT(src))
		. += "Systems nonfunctional"
		return
	. += "System integrity: [(health + 100) * 0.5]%"
	if(isvalidAIloc(loc)) //only show if we're "in" a core
		. += "Backup Power: [battery * 0.5]%"
	. += "Connected cyborgs: [length(connected_robots)]"
	for(var/r in connected_robots)
		var/mob/living/silicon/robot/connected_robot = r
		var/robot_status = "Nominal"
		if(connected_robot.shell)
			robot_status = "AI SHELL"
		else if(IS_UNCONSCIOUS_OR_CRIT(connected_robot) || !connected_robot.client)
			robot_status = "OFFLINE"
		else if(!connected_robot.cell || connected_robot.cell.charge <= 0)
			robot_status = "DEPOWERED"
		//Name, Health, Battery, Model, Area, and Status! Everything an AI wants to know about its borgies!
		. += list(list("[connected_robot.name]: ",
			"S.Integrity: [connected_robot.health]% | \
			Cell: [connected_robot.cell ? "[display_energy(connected_robot.cell.charge)]/[display_energy(connected_robot.cell.maxcharge)]" : "Empty"] | \
			Model: [connected_robot.designation] | Loc: [get_area_name(connected_robot, TRUE)] | \
			Status: [robot_status]",
			"src=[REF(src)];track_cyborg=[text_ref(connected_robot)]",
		))
	. += "AI shell beacons detected: [LAZYLEN(GLOB.available_ai_shells)]" //Count of total AI shells

/mob/living/silicon/ai/proc/ai_call_shuttle()
	if(control_disabled)
		to_chat(usr, span_warning("Wireless control is disabled!"))
		return

	var/can_evac_or_fail_reason = SSshuttle.canEvac()
	if(can_evac_or_fail_reason != TRUE)
		to_chat(usr, span_alert("[can_evac_or_fail_reason]"))
		return

	var/reason = tgui_input_text(
		src,
		"What is the nature of your emergency? ([CALL_SHUTTLE_REASON_LENGTH] characters required.)",
		"Confirm Shuttle Call",
		max_length = MAX_MESSAGE_LEN,
		encode = FALSE,
	)

	if(incapacitated)
		return

	if(trim(reason))
		SSshuttle.requestEvac(src, reason)

	// hack to display shuttle timer
	if(!EMERGENCY_IDLE_OR_RECALLED)
		for(var/obj/machinery/computer/communications/C in GLOB.shuttle_caller_list)
			C.post_status("shuttle")

/mob/living/silicon/ai/can_interact_with(atom/A, treat_mob_as_adjacent)
	. = ..()
	if (.)
		return
	var/turf/ai_turf = get_turf(src)
	var/turf/target_turf = get_turf(A)

	if(!target_turf)
		return

	if (!is_valid_z_level(ai_turf, target_turf))
		return FALSE

	if (istype(loc, /obj/item/aicard))
		if (!ai_turf)
			return FALSE
		return ISINRANGE(target_turf.x, ai_turf.x - interaction_range, ai_turf.x + interaction_range) \
			&& ISINRANGE(target_turf.y, ai_turf.y - interaction_range, ai_turf.y + interaction_range)
	else
		return SScameras.is_visible_by_cameras(target_turf)

/mob/living/silicon/ai/cancel_camera()
	view_core()

GAME_VERB_HIDDEN(/mob/living/silicon/ai, ai_camera_track, "track") //Don't display it on the verb lists. This verb exists purely so you can type "track Oldman Robustin" and follow his ass

	ai_tracking_tool.track_input(src)

///Called when an AI starts tracking a new target, before the eye moves. Saves the return point for the "last camera" hotkey.
/mob/living/silicon/ai/proc/on_track_started(datum/trackable/source, mob/living/target)
	SIGNAL_HANDLER
	if(eyeobj)
		cam_prev = get_turf(eyeobj)

///Called when an AI finds their tracking target.
/mob/living/silicon/ai/proc/on_track_target(datum/trackable/source, mob/living/target)
	SIGNAL_HANDLER
	if(eyeobj)
		eyeobj.setLoc(get_turf(target))
	else
		view_core()

/// Keeps our rate of gliding in step with the mob we're following
/mob/living/silicon/ai/proc/tracked_glidesize_changed(datum/trackable/source, mob/living/target, new_glide_size)
	SIGNAL_HANDLER
	if(eyeobj)
		eyeobj.glide_size = new_glide_size

GAME_VERB(/mob/living/silicon/ai, toggle_anchor, "Toggle Floor Bolts", "AI Commands")
	if(!isturf(loc)) // if their location isn't a turf
		return // stop
	if(stat == DEAD)
		return
	if(incapacitated)
		if(battery < 50)
			to_chat(src, span_warning("Insufficient backup power!"))
			return
		battery = battery - 50
		to_chat(src, span_notice("You route power from your backup battery to move the bolts."))
	if(istype(loc, /obj/machinery/ai/data_core))
		var/obj/machinery/ai/data_core/host_core = loc
		host_core.toggle_floor_bolts(src)
		return
	if(!isturf(loc)) // if their location isn't a turf
		return // stop
	flip_anchored()
	to_chat(src, "<b>You are now [is_anchored ? "" : "un"]anchored.</b>")

/mob/living/silicon/ai/proc/flip_anchored()
	if(is_anchored)
		is_anchored = !is_anchored
		move_resist = MOVE_FORCE_NORMAL
		status_flags |= CANPUSH //we want the core to be push-able when un-anchored
		REMOVE_TRAIT(src, TRAIT_NO_TELEPORT, AI_ANCHOR_TRAIT)
	else
		is_anchored = !is_anchored
		move_resist = MOVE_FORCE_OVERPOWERING
		status_flags &= ~CANPUSH //we dont want the core to be push-able when anchored
		ADD_TRAIT(src, TRAIT_NO_TELEPORT, AI_ANCHOR_TRAIT)

/// Creates an MMI of the AI based on its configuration.
/mob/living/silicon/ai/proc/make_mmi(atom/destination) as /obj/item/brain_processor
	RETURN_TYPE(/obj/item/brain_processor)
	var/obj/item/brain_processor/copied_mmi
	if(posibrain_inside)
		copied_mmi = new /obj/item/brain_processor/positronic(destination, FALSE)
		copied_mmi.brainmob.set_stat(STABLE) // posis are dead by default
	else
		copied_mmi = new /obj/item/brain_processor/organic(destination, new /obj/item/organ/brain())

	copied_mmi.brainmob.gender = gender
	copied_mmi.set_name(real_name)
	copied_mmi.set_suicide(HAS_TRAIT(src, TRAIT_SUICIDED))

	copied_mmi.update_appearance()
	return copied_mmi

/mob/living/silicon/ai/proc/ai_mob_to_structure()
	disconnect_shell()
	ShutOffDoomsdayDevice()
	if(stat == DEAD || is_dying || dead_ai_backup_created)
		return src
	// Decentralized AI does not materialize into a legacy /obj/structure/ai_core.
	if(ensure_data_core_residency())
		return loc

	var/obj/machinery/ai/data_core/fallback_core = find_preferred_data_core(FALSE, FALSE, TRUE)
	if(fallback_core)
		fallback_core.transfer_ai_mob(src)
		return fallback_core

	return src

/mob/living/silicon/ai/Topic(href, href_list)
	..()
	if(usr != src)
		return

	if(href_list["track_cyborg"])
		var/mob/living/silicon/robot/cyborg = locate(href_list["track_cyborg"]) in connected_robots
		if(!cyborg)
			return
		ai_tracking_tool.set_tracked_mob(cyborg, src)

	if(href_list["emergencyAPC"]) //This check comes before incapacitated because the only time it would be useful is when we have no power.
		if(!apc_override)
			to_chat(src, span_notice("APC backdoor is no longer available."))
			return
		apc_override.ui_interact(src)
		return

	if(href_list["stopTrackHuman"])
		if(!cameraMemoryTarget)
			return
		to_chat(src, span_notice("Target no longer being tracked."))
		cameraMemoryTarget = null
		cameraMemoryTickCount = 0
		return

	if(href_list["trackHuman"])
		var/track_name = href_list["trackHuman"]
		if(!track_name)
			to_chat(src, span_warning("Unable to track target."))
			return
		if(cameraMemoryTarget)
			to_chat(src, span_warning("Old target discarded. Exclusively tracking new target."))
		else
			to_chat(src, span_notice("Now tracking new target, [track_name]."))
		cameraMemoryTarget = track_name
		cameraMemoryTickCount = 0
		return

	if(incapacitated)
		return

	if (href_list["switchcamera"])
		switchCamera(locate(href_list["switchcamera"]) in SScameras.cameras)
	if (href_list["showalerts"])
		alert_control.ui_interact(src)
#ifdef AI_VOX
	if(href_list["say_word"])
		play_vox_word(href_list["say_word"], null, src)
		return
#endif
	if(href_list["show_tablet_note"])
		if(last_tablet_note_seen)
			src << browse(last_tablet_note_seen, "window=show_tablet")
	//Carn: holopad requests
	if(href_list["jump_to_holopad"])
		var/obj/machinery/holopad/Holopad = locate(href_list["jump_to_holopad"]) in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/holopad)
		if(Holopad)
			cam_prev = get_turf(eyeobj)
			eyeobj.setLoc(Holopad)
		else
			to_chat(src, span_notice("Unable to locate the holopad."))
	if(href_list["project_to_holopad"])
		var/obj/machinery/holopad/Holopad = locate(href_list["project_to_holopad"]) in SSmachines.get_machines_by_type(/obj/machinery/holopad)
		if(Holopad)
			lastloc = get_turf(eyeobj)
			Holopad.attack_ai_secondary(src) //may as well recycle
		else
			to_chat(src, span_notice("Unable to project to the holopad."))
	if (href_list["ai_take_control"]) //Mech domination
		var/obj/vehicle/sealed/mecha/M = locate(href_list["ai_take_control"]) in GLOB.mechas_list
		if (!M)
			return

		var/mech_has_controlbeacon = FALSE
		for(var/obj/item/mecha_parts/mecha_tracking/ai_control/A in M.trackers)
			mech_has_controlbeacon = TRUE
			break
		if(!can_dominate_mechs && !mech_has_controlbeacon)
			message_admins("Warning: possible href exploit by [key_name(usr)] - attempted control of a mecha without can_dominate_mechs or a control beacon in the mech.")
			usr.log_message("possibly attempting href exploit - attempted control of a mecha without can_dominate_mechs or a control beacon in the mech.", LOG_ADMIN)
			return

		if(controlled_equipment)
			to_chat(src, span_warning("You are already loaded into an onboard computer!"))
			return
		if(!SScameras.is_visible_by_cameras(M))
			to_chat(src, span_warning("Exosuit is no longer near active cameras."))
			return
		if(!isvalidAIloc(loc))
			to_chat(src, span_warning("You aren't in your core!"))
			return
		if(M)
			M.transfer_ai(AI_MECH_HACK, src, usr) //Called om the mech itself.
	if(href_list["show_paper_note"])
		var/obj/item/paper/paper_note = locate(href_list["show_paper_note"])
		if(!paper_note)
			return

		paper_note.show_through_camera(usr)


/mob/living/silicon/ai/proc/switchCamera(obj/machinery/camera/C)
	if(QDELETED(C))
		return FALSE

	if(QDELETED(eyeobj))
		view_core()
		return

	ai_tracking_tool.reset_tracking()

	// ok, we're alive, camera is good and in our network...
	eyeobj.setLoc(get_turf(C))
	return TRUE

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, botcall, "Access Robot Control", "Wirelessly control various automatic robots.", "AI Commands")

	if(!robot_control)
		robot_control = new(src)

	robot_control.ui_interact(src)

/mob/living/silicon/ai/proc/set_waypoint(atom/A)
	var/turf/turf_check = get_turf(A)
		//The target must be in view of a camera or near the core.
	if(turf_check in range(get_turf(src)))
		call_bot(turf_check)
	else if(SScameras.is_visible_by_cameras(turf_check))
		call_bot(turf_check)
	else
		to_chat(src, span_danger("Selected location is not visible."))

/mob/living/silicon/ai/proc/call_bot(turf/waypoint)
	var/mob/living/bot = bot_ref?.resolve()
	if(!bot)
		return
	var/mob/living/basic/bot/basic_bot = bot
	var/summon_success = basic_bot.summon_bot(src, waypoint, grant_all_access = TRUE)

	var/chat_message = summon_success ? "Sending command to bot..." : "Interface error. Unit is already in use."
	to_chat(src, span_notice("[chat_message]"))

/mob/living/silicon/ai/proc/alarm_triggered(datum/source, alarm_type, area/source_area)
	SIGNAL_HANDLER
	var/list/cameras = source_area.cameras
	var/home_name = source_area.name

	if (length(cameras))
		var/obj/machinery/camera/cam = cameras[1]
		if (cam.can_use())
			queueAlarm("--- [alarm_type] alarm detected in [home_name]! (<A href=byond://?src=[REF(src)];switchcamera=[REF(cam)]>[cam.c_tag]</A>)", alarm_type)
		else
			var/first_run = FALSE
			var/dat2 = ""
			for (var/obj/machinery/camera/camera as anything in cameras)
				dat2 += "[(!first_run) ? "" : " | "]<A href=byond://?src=[REF(src)];switchcamera=[REF(camera)]>[camera.c_tag]</A>"
				first_run = TRUE
			queueAlarm("--- [alarm_type] alarm detected in [home_name]! ([dat2])", alarm_type)
	else
		queueAlarm("--- [alarm_type] alarm detected in [home_name]! (No Camera)", alarm_type)
	return 1

/mob/living/silicon/ai/proc/alarm_cleared(datum/source, alarm_type, area/source_area)
	SIGNAL_HANDLER
	queueAlarm("--- [alarm_type] alarm in [source_area.name] has been cleared.", alarm_type, 0)

GAME_VERB_PROC(/mob/living/silicon/ai, ai_network_change, "Jump To Network", "AI Commands")
	if(incapacitated)
		return

	ai_tracking_tool.reset_tracking()
	var/list/network_options = list()
	var/turf/aiturf = get_turf(src)
	for (var/obj/machinery/camera/jumpable as anything in SScameras.cameras)
		var/turf/cameraturf = get_turf(jumpable)
		// Station and mining are always valid, with an added check for the AI being on the same z-level
		if(!is_station_level(cameraturf.z) && !is_mining_level(cameraturf.z) && !is_valid_z_level(aiturf, cameraturf))
			continue
		if(!length(jumpable.network) || (network in jumpable.network))
			continue
		if(!jumpable.can_use())
			continue
		network_options |= jumpable.network

	var/new_network = tgui_input_list(src, "Which network would you like to view?", "Camera Network", sort_list(network_options))
	if(!new_network)
		return
	if(!eyeobj)
		view_core()
		return

	for(var/obj/machinery/camera/jumpable as anything in SScameras.cameras)
		if(!(new_network in jumpable.network))
			continue
		if(!jumpable.can_use())
			continue
		eyeobj.setLoc(get_turf(jumpable))
		network = new_network
		to_chat(src, span_notice("Switched to the \"[uppertext(network)]\" camera network."))
		break

//I am the icon meister. Bow fefore me. //>fefore
GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_hologram_change, "Change Hologram", "Change the default hologram available to AI to something else.", "AI Commands")

	if(incapacitated)
		return

	ai_holocolor = tgui_color_picker(usr, "Choose a color for your hologram", "Hologram Color")
	if(ai_holocolor)
		var/ai_holo_hsv = rgb2hsv(ai_holocolor)
		var/default_hsv = rgb2hsv(COLOR_AI_HOLOGRAM_BLUE)

		default_hsv[1] = ai_holo_hsv[1]

		ai_holocolor = hsv2rgb(default_hsv)

	var/static/list/choices = assoc_to_keys(GLOB.ai_hologram_category_options) + HOLOGRAM_CHOICE_CHARACTER
	var/choice = tgui_input_list(usr, "What kind of hologram do you want?",	"Customize", choices)
	if(!choice)
		return

	if(choice == HOLOGRAM_CHOICE_CHARACTER)
		var/character_type = tgui_alert(usr,
			"Would you like to base it off of your current character loadout, or a crewmember on the manifest?", "Customize",
			list(CHARACTER_TYPE_CREWMEMBER, CHARACTER_TYPE_SELF)
		)
		switch(character_type)
			if(CHARACTER_TYPE_CREWMEMBER)
				var/list/personnel_list = list()

				for(var/datum/record/locked/record in GLOB.manifest.locked)//Look in data core locked.
					personnel_list["[record.name]: [record.rank]"] = record.character_appearance//Pull names, rank, and image.
				if(!length(personnel_list))
					tgui_alert(usr,"No suitable records found. Aborting.")
					return

				var/input = tgui_input_list(usr, "Select a crew member", "Station Member", sort_list(personnel_list))
				if(isnull(input))
					return
				if(isnull(personnel_list[input]))
					return
				var/mutable_appearance/character_icon = personnel_list[input]
				if(character_icon)
					character_icon.setDir(SOUTH)
					hologram_appearance = character_icon

			if(CHARACTER_TYPE_SELF)
				var/confirmation = tgui_alert(usr,
					"WARNING: Your AI hologram will take the appearance of your currently selected character \
					([usr.client.prefs?.read_preference(/datum/preference/name/real_name)]). \
					Are you sure you want to proceed?", "Customize",
					list("Yes","No")
				)
				if(confirmation == "Yes")
					var/mob/living/carbon/human/dummy/ai_dummy = new()
					var/mutable_appearance/dummy_appearance = usr.client.prefs.render_new_preview_appearance(ai_dummy)
					qdel(ai_dummy)
					if(dummy_appearance)
						hologram_appearance = dummy_appearance
					return TRUE
				else
					return FALSE
	else
		var/list/options = GLOB.ai_hologram_category_options[choice]
		var/option = tgui_input_list(usr, "Select a hologram", "Hologram", options)
		if(!option)
			return

		var/icon = GLOB.ai_hologram_icons[option]
		if(!icon)
			CRASH("hologram icon for [option] does not exist in global icon list")

		var/icon_state = GLOB.ai_hologram_icon_state[option]
		if(!istext(icon_state)) //Possible that the icon_state can be "", which is valid
			CRASH("hologram icon_state for [option] does not exist in global icon_state list")

		hologram_appearance = mutable_appearance(icon, icon_state)
	return

/datum/action/innate/core_return
	name = "Return to Main Core"
	desc = "Leave the APC and resume normal core operations."
	button_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_malf_core"

/datum/action/innate/core_return/Grant(mob/new_owner)
	. = ..()
	RegisterSignal(new_owner, COMSIG_SILICON_AI_VACATE_APC, PROC_REF(returned_to_core))

/datum/action/innate/core_return/proc/returned_to_core(datum/source)
	SIGNAL_HANDLER

	Remove(source)
	UnregisterSignal(source, COMSIG_SILICON_AI_VACATE_APC)

/datum/action/innate/core_return/Activate()
	var/obj/machinery/power/apc/apc = owner.loc
	if(!istype(apc))
		to_chat(owner, span_notice("You are already in your Main Core."))
		return
	apc.malfvacate()
	if(istype(owner.loc, /obj/machinery/power/apc))
		to_chat(owner, span_danger("No active AI data core connection detected!"))
		return
	qdel(src)

/mob/living/silicon/ai/proc/toggle_camera_light()
	camera_light_on = !camera_light_on

	if (!camera_light_on)
		to_chat(src, "Camera lights deactivated.")

		for (var/obj/machinery/camera/C in lit_cameras)
			C.set_light(0)
			lit_cameras = list()

		return

	light_cameras()

	to_chat(src, "Camera lights activated.")

// Allows AIs to turn their hologram instead on alt-move
/mob/living/silicon/ai/keybind_face_direction(direction)
	var/obj/machinery/holopad/active_pad = current
	if(istype(active_pad) && active_pad.masters[src])
		var/obj/effect/overlay/holo_pad_hologram/ai_holo = active_pad.masters[src]
		ai_holo.setDir(direction)
		return
	return ..()

//AI_CAMERA_LUMINOSITY

/mob/living/silicon/ai/proc/light_cameras()
	var/list/obj/machinery/camera/add = list()
	var/list/obj/machinery/camera/remove = list()
	var/list/obj/machinery/camera/visible = list()
	for (var/datum/camerachunk/chunk as anything in eyeobj.visibleCameraChunks)
		for (var/z_key in chunk.cameras)
			for(var/obj/machinery/camera/camera as anything in chunk.cameras[z_key])
				if(isnull(camera) || !camera.can_use() || get_dist(camera, eyeobj) > 7 || !camera.internal_light)
					continue
				visible |= camera

	add = visible - lit_cameras
	remove = lit_cameras - visible

	for (var/obj/machinery/camera/C in remove)
		lit_cameras -= C //Removed from list before turning off the light so that it doesn't check the AI looking away.
		C.Togglelight(0)
	for (var/obj/machinery/camera/C in add)
		C.Togglelight(1)
		lit_cameras |= C

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, control_integrated_radio, "Transceiver Settings", "Allows you to change settings of your radio.", "AI Commands")

	if(incapacitated)
		return

	to_chat(src, "Accessing Subspace Transceiver control...")
	if (radio)
		radio.interact(src)

/mob/living/silicon/ai/proc/set_syndie_radio()
	if(radio)
		radio.make_syndie()

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, set_automatic_say_channel, "Set Auto Announce Mode", "Modify the default radio setting for your automatic announcements.", "AI Commands")

	if(incapacitated)
		return
	set_autosay()

/mob/living/silicon/ai/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(!..())
		return
	if(interaction != AI_TRANS_TO_CARD)//The only possible interaction. Upload AI mob to a card.
		return
	if(!can_be_carded)
		balloon_alert(user, "transfer failed!")
		return
	disconnect_shell() //If the AI is controlling a borg, force the player back to core!
	cleanup_multicam_windows()
	if(!mind)
		balloon_alert(user, "no intelligence detected!") // average tg coder am i right
		return
	ShutOffDoomsdayDevice()
	if(!istype(loc, /obj/machinery/ai/data_core))
		ensure_data_core_residency(TRUE)
	ai_network?.remove_ai(src)
	ai_restore_power()//So the AI initially has power.
	set_control_disabled(TRUE) //Can't control things remotely if you're stuck in a card!
	radio_enabled = FALSE //No talking on the built-in radio for you either!
	forceMove(card)
	card.AI = src
	card.update_appearance()
	to_chat(src, "You have been downloaded to a mobile storage device. Remote device connection severed.")
	to_chat(user, "[span_boldnotice("Transfer successful")]: [name] ([rand(1000,9999)].exe) removed from host terminal and stored within local memory.")

/mob/living/silicon/ai/can_perform_action(atom/target, action_bitflags)
	if(control_disabled)
		to_chat(src, span_warning("You can't do that right now!"))
		return FALSE
	return can_see(target) && ..() //stop AIs from leaving windows open and using then after they lose vision

/mob/living/silicon/ai/proc/can_see(atom/A)
	if(isvalidAIloc(loc)) //AI in core, check if on cameras
		//get_turf_pixel() is because APCs in maint aren't actually in view of the inner camera
		//apc_override is needed here because AIs use their own APC when depowered
		return (SScameras.is_visible_by_cameras(get_turf_pixel(A)) || (A == apc_override))
	//AI is carded/shunted
	//view(src) returns nothing for carded/shunted AIs and they have X-ray vision so just use get_dist
	var/list/viewscale = getviewsize(client.view)
	return get_dist(src, A) <= max(viewscale[1]*0.5,viewscale[2]*0.5)

/mob/living/silicon/ai/proc/relay_speech(atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, list/message_mods = list())
	SEND_SIGNAL(src, COMSIG_MOVABLE_HEAR, speaker, message_language, raw_message, radio_freq, null, null, spans, message_mods, INFINITY)
	var/raw_translation = translate_language(speaker, message_language, raw_message, spans, message_mods)
	var/atom/movable/source = speaker.GetSource() || speaker // is the speaker virtual/radio
	var/treated_message = source.generate_messagepart(raw_translation, spans, message_mods)

	var/start = "Relayed Speech: "
	var/namepart = speaker.get_message_voice()
	var/hrefpart = "<a href='byond://?src=[REF(src)];track=[html_encode(namepart)]'>"
	var/jobpart = "Unknown"

	// if voice is concealed, job is concealed
	// on the other hand we don't care about TRAIT_UNKNOWN_APPEARANCE
	// (AI can associate voice -> name -> crew record -> job)
	if(!HAS_TRAIT(speaker, TRAIT_UNKNOWN_VOICE))
		if (isliving(speaker))
			var/mob/living/living_speaker = speaker
			if(living_speaker.job)
				jobpart = "[living_speaker.job]"
		if (istype(speaker, /obj/effect/overlay/holo_pad_hologram))
			var/obj/effect/overlay/holo_pad_hologram/holo = speaker
			if(holo.Impersonation?.job)
				jobpart = "[holo.Impersonation.job]"
			else if(usr?.job) // not great, but AI holograms have no other usable ref
				jobpart = "[usr.job]"

	var/rendered = "<i><span class='game say'>[start][span_name("[hrefpart][namepart] ([jobpart])</a> ")]<span class='message'>[treated_message]</span></span></i>"

	if (client?.prefs.read_preference(/datum/preference/toggle/enable_runechat) && (client.prefs.read_preference(/datum/preference/toggle/enable_runechat_non_mobs) || ismob(speaker)))
		create_chat_message(speaker, message_language, raw_translation, spans)
	show_message(rendered, 2)

/mob/living/silicon/ai/fully_replace_character_name(oldname, newname, log_new_name = FALSE)
	. = ..()
	if(!.)
		return
	if(eyeobj)
		eyeobj.name = "[newname] (AI Eye)"
		modularInterface.imprint_id(name = real_name)

	// Notify Cyborgs
	for(var/mob/living/silicon/robot/slave as anything in connected_robots)
		slave.show_laws()

/datum/action/innate/choose_modules
	name = "Malfunction Modules"
	desc = "Choose from a variety of insidious modules to aid you."
	button_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "modules_menu"
	var/datum/module_picker/module_picker

/datum/action/innate/choose_modules/New(picker)
	. = ..()
	if(istype(picker, /datum/module_picker))
		module_picker = picker
	else
		CRASH("choose_modules action created with non module picker")

/datum/action/innate/choose_modules/Activate()
	module_picker.ui_interact(owner)

/mob/living/silicon/ai/proc/add_malf_picker()
	if (malf_picker)
		stack_trace("Attempted to give malf AI malf picker to \[[src]\], who already has a malf picker.")
		return
	to_chat(src, "In the top left corner of the screen you will find the Malfunction Modules button, where you can purchase various abilities, from upgraded surveillance to station ending doomsday devices.")
	to_chat(src, "You are also capable of hacking APCs, which grants you more points to spend on your Malfunction powers. The drawback is that a hacked APC will give you away if spotted by the crew. Hacking an APC takes 60 seconds.")
	view_core() //A BYOND bug requires you to be viewing your core before your verbs update
	malf_picker = new /datum/module_picker
	modules_action = new(malf_picker)
	modules_action.Grant(src)

/mob/living/silicon/ai/reset_perspective(atom/new_eye)
	SHOULD_CALL_PARENT(FALSE) // I hate you all
	if(camera_light_on)
		light_cameras()
	if(istype(new_eye, /obj/machinery/camera))
		current = new_eye
	if(!client)
		return

	if(ismovable(new_eye))
		if(new_eye != GLOB.ai_camera_room_landmark)
			end_multicam()
		client.perspective = EYE_PERSPECTIVE
		client.set_eye(new_eye)
	else
		end_multicam()
		if(isvalidAIloc(loc))
			if(eyeobj)
				client.set_eye(eyeobj)
				client.perspective = EYE_PERSPECTIVE
			else
				client.set_eye(client.mob)
				client.perspective = MOB_PERSPECTIVE
		else
			client.perspective = EYE_PERSPECTIVE
			client.set_eye(loc)
	update_sight()
	if(client.eye != src)
		var/atom/AT = client.eye
		AT?.get_remote_view_fullscreens(src)
	else
		clear_fullscreen("remote_view", 0)

	// I am so sorry
	SEND_SIGNAL(src, COMSIG_MOB_RESET_PERSPECTIVE)

/mob/living/silicon/ai/revive(full_heal_flags = NONE, excess_healing = 0, force_grab_ghost = FALSE)
	. = ..()
	if(!.)
		return

	cleanup_multicam_windows()

	see_invisible = initial(see_invisible)
	update_sight()

	update_appearance()

	set_eyeobj_visible(TRUE)

/mob/living/silicon/ai/proc/malfhacked(obj/machinery/power/apc/apc)
	malfhack = null
	malfhacking = FALSE
	clear_alert(ALERT_HACKING_APC)

	if(!istype(apc) || QDELETED(apc) || apc.machine_stat & BROKEN)
		to_chat(src, span_danger("Hack aborted. The designated APC no longer exists on the power network."))
		playsound(get_turf(src), 'sound/machines/buzz/buzz-two.ogg', 50, TRUE, ignore_walls = FALSE)
		return
	if(apc.aidisabled)
		to_chat(src, span_danger("Hack aborted. [apc] is no longer responding to our systems."))
		playsound(get_turf(src), 'sound/machines/buzz/buzz-sigh.ogg', 50, TRUE, ignore_walls = FALSE)
		return

	malf_picker.processing_time += max(0, 9 - hacked_apcs.len) // Less resources for each apc hacked, 9 instead of 10 is because you will get 1 as soon as the hacked apc processes
	var/area/apcarea = apc.area
	var/datum/ai_module/malf/destructive/nuke_station/doom_n_boom = locate(/datum/ai_module/malf/destructive/nuke_station) in malf_picker.possible_modules["Destructive Modules"]
	if(doom_n_boom && (is_type_in_list (apcarea, doom_n_boom.discount_areas)) && !(is_type_in_list (apcarea, doom_n_boom.hacked_command_areas)))
		doom_n_boom.hacked_command_areas += apcarea
		doom_n_boom.cost = max(50, 130 - (length(doom_n_boom.hacked_command_areas) * 20))
		var/datum/antagonist/malf_ai/malf_ai_datum = mind.has_antag_datum(/datum/antagonist/malf_ai)
		if(malf_ai_datum)
			malf_ai_datum.update_static_data_for_all_viewers()
		else //combat software AIs use a different UI
			malf_picker.update_static_data_for_all_viewers()
	if(apc.malfai) // another malf hacked this one; counter-hack!
		to_chat(apc.malfai, span_warning("An adversarial subroutine has counter-hacked [apc]!"))
		apc.malfai.hacked_apcs -= apc
	apc.malfai = src
	apc.malfhack = TRUE
	apc.locked = TRUE
	apc.coverlocked = TRUE
	apc.flicker_hacked_icon()
	apc.set_hacked_hud()
	hacked_apcs += apc
	playsound(get_turf(src), 'sound/machines/ding.ogg', 50, TRUE, ignore_walls = FALSE)
	to_chat(src, "Hack complete. [apc] is now under your exclusive control.")

GAME_VERB_DESC(/mob/living/silicon/ai, deploy_to_shell, "Deploy to Shell", "Transfer to an available remote body.", "AI Commands")

	select_shell()

/mob/living/silicon/ai/proc/select_shell(mob/living/silicon/robot/target)
	if(incapacitated)
		return
	if(control_disabled)
		to_chat(src, span_warning("Wireless networking module is offline."))
		return

	var/list/possible = list()

	for(var/borgie in GLOB.available_ai_shells)
		var/mob/living/silicon/robot/R = borgie
		if(R.shell && !R.deployed && (R.stat != DEAD) && (!R.connected_ai || (R.connected_ai == src)))
			possible += R

	if(!LAZYLEN(possible))
		to_chat(src, "No usable AI shell beacons detected.")
		return

	if((!target) || (!(target in possible))) //If the AI is looking for a new shell, or its pre-selected shell is no longer valid
		target = tgui_input_list(src, "Which body to control?", "Direct Control", sort_names(possible))

	if(isnull(target))
		return
	if (target.stat == DEAD || target.deployed || !(!target.connected_ai || (target.connected_ai == src)))
		return

	else if(mind)
		RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(disconnect_shell))
		deployed_shell = target
		target.deploy_init(src)
		mind.transfer_to(target)
		ADD_TRAIT(target, TRAIT_LOUD_BINARY, REF(src))
	diag_hud_set_deployed()

/datum/action/innate/deploy_shell
	name = "Deploy to AI Shell"
	desc = "Wirelessly control a specialized cyborg shell."
	button_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_shell"

/datum/action/innate/deploy_shell/Trigger(mob/clicker, trigger_flags)
	if(!..())
		return
	var/mob/living/silicon/ai/AI = owner
	if(!AI)
		return
	AI.select_shell()

/datum/action/innate/deploy_last_shell
	name = "Reconnect to shell"
	desc = "Reconnect to the most recently used AI shell."
	button_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_last_shell"
	var/mob/living/silicon/robot/last_used_shell

/datum/action/innate/deploy_last_shell/Trigger(mob/clicker, trigger_flags)
	if(!..())
		return
	if(!owner)
		return
	if(last_used_shell)
		var/mob/living/silicon/ai/AI = owner
		AI.select_shell(last_used_shell)
	else
		Remove(owner) //If the last shell is blown, destroy it.

/mob/living/silicon/ai/proc/disconnect_shell()
	SIGNAL_HANDLER
	if(deployed_shell) //Forcibly call back AI in event of things such as damage, EMP or power loss.
		to_chat(src, span_danger("Your remote connection has been reset!"))
		deployed_shell.undeploy()
	diag_hud_set_deployed()

/mob/living/silicon/ai/resist()
	return

/mob/living/silicon/ai/proc/camera_visibility(mob/eye/camera/ai/moved_eye)
	SScameras.update_eye_chunk(moved_eye)

/mob/living/silicon/ai/forceMove(atom/destination)
	. = ..()
	if(.)
		end_multicam()

/mob/living/silicon/ai/up()
	if(eyeobj.zMove(UP, z_move_flags = ZMOVE_FEEDBACK))
		to_chat(src, span_notice("You move upwards."))

/mob/living/silicon/ai/down()
	if(eyeobj.zMove(DOWN, z_move_flags = ZMOVE_FEEDBACK))
		to_chat(src, span_notice("You move down."))

/// Proc to hook behavior to the changes of the value of [aiRestorePowerRoutine].
/mob/living/silicon/ai/proc/setAiRestorePowerRoutine(new_value)
	if(new_value == aiRestorePowerRoutine)
		return
	. = aiRestorePowerRoutine
	aiRestorePowerRoutine = new_value
	if(aiRestorePowerRoutine)
		if(!.)
			ADD_TRAIT(src, TRAIT_INCAPACITATED, POWER_LACK_TRAIT)
	else if(.)
		REMOVE_TRAIT(src, TRAIT_INCAPACITATED, POWER_LACK_TRAIT)

/mob/living/silicon/ai/proc/show_camera_list()
	var/list/cameras = SScameras.get_available_camera_by_tag_list(list(network))
	var/camera_tag = tgui_input_list(src, "Choose which camera you want to view", "Cameras: \"[uppertext(network)]\"", cameras)
	if(isnull(camera_tag))
		return

	var/obj/machinery/camera/chosen_camera = cameras[camera_tag]
	if(isnull(chosen_camera))
		return

	switchCamera(chosen_camera)

/mob/living/silicon/ai/on_handsblocked_start()
	return // AIs have no hands

/mob/living/silicon/ai/on_handsblocked_end()
	return // AIs have no hands

/mob/living/silicon/ai/get_exp_list(minutes)
	. = ..()
	.[/datum/job/ai::title] = minutes

/mob/living/silicon/ai/get_voice(add_id_name)
	if(ai_voicechanger?.changing_voice)
		return ai_voicechanger.say_name
	return ..()

/mob/living/silicon/ai/get_unconscious_appearance()
	var/image/static_overlay = image('icons/effects/effects.dmi', null, "static_base")
	static_overlay.blend_mode = BLEND_INSET_OVERLAY

	var/image/static_image = image('icons/mob/silicon/ai.dmi', src, "ai-empty")
	static_image.appearance_flags |= KEEP_TOGETHER
	static_image.overlays += static_overlay
	static_image.override = TRUE
	static_image.name = "unknown AI"

	return static_image

/mob/living/silicon/ai/proc/set_control_disabled(control_disabled)
	SEND_SIGNAL(src, COMSIG_SILICON_AI_SET_CONTROL_DISABLED, control_disabled)
	src.control_disabled = control_disabled


/// Establishes a "core link" with a supplied core structure.
/// This will register multiple signals and give the AI a strong reference to it.
/// See [proc/resolve_core_link] or [proc/break_core_link] for ways to end the connection.
/mob/living/silicon/ai/proc/create_core_link(obj/structure/ai_core/core)
	// Legacy linked AI core flow is disabled in decentralized mode.
	break_core_link()
	if(core)
		qdel(core)
	return FALSE

/// Elegantly closes the AI's link to a core structure,
/// moving them to its location and cleaning it up. This is generally what you want to call.
/// Prefer calling [proc/break_core_link] directly if the connection is meant to be suddenly severed.
/mob/living/silicon/ai/proc/resolve_core_link()
	if(ensure_data_core_residency())
		cancel_camera()
		return

	if(!linked_core)
		return

	forceMove(linked_core.loc)
	var/obj/structure/ai_core/unlinked_core = linked_core
	break_core_link()
	qdel(unlinked_core)
	cancel_camera()

/// Handles unregistering the AI from its core. The core itself will not be cleaned up.
/// Prefer calling [proc/resolve_core_link] if the connection is being closed elegantly.
/mob/living/silicon/ai/proc/break_core_link()
	if(!linked_core)
		return

	UnregisterSignal(linked_core, list(
		COMSIG_QDELETING, COMSIG_ATOM_DESTRUCTION, //on_core_destroyed
		//on_core_item_interaction
		COMSIG_ATOM_ITEM_INTERACTION,
		COMSIG_ATOM_TOOL_ACT(TOOL_CROWBAR),
		COMSIG_ATOM_TOOL_ACT(TOOL_WRENCH),
		COMSIG_ATOM_TOOL_ACT(TOOL_WELDER),
		COMSIG_ATOM_TOOL_ACT(TOOL_WIRECUTTER),
		COMSIG_ATOM_TOOL_ACT(TOOL_SCREWDRIVER),
		COMSIG_ATOM_TAKE_DAMAGE, //on_core_take_damage
		COMSIG_ATOM_EXITED, //on_core_exited
		))
	linked_core = null

/mob/living/silicon/ai/proc/on_core_item_interaction(datum/source, mob/living/user, obj/item/tool, list/processing_recipes)
	SIGNAL_HANDLER
	if(user.combat_mode)
		return NONE

	to_chat(src, span_danger("CORE TAMPERING DETECTED!"))
	return NONE

/mob/living/silicon/ai/proc/on_core_take_damage(datum/source, damage_taken, ...)
	SIGNAL_HANDLER

	if(damage_taken > 0)
		to_chat(src, span_danger("CORE DAMAGE DETECTED!"))
	return NONE

/mob/living/silicon/ai/proc/on_core_destroyed(datum/source, damage_flag)
	SIGNAL_HANDLER

	to_chat(src, span_danger("Your core has been destroyed!"))
	ShutOffDoomsdayDevice()
	break_core_link()

/mob/living/silicon/ai/proc/on_core_exited(datum/source, atom/movable/gone, direction)
	SIGNAL_HANDLER

	if(istype(gone, /obj/item/brain_processor))
		var/obj/item/brain_processor/processor_gone = gone
		on_core_destroyed(source, NONE)
		if(!IS_MALF_AI(src)) //don't pull back shunted malf AIs
			death(gibbed = TRUE, drop_mmi = FALSE)
			///the drop_mmi param determines whether the MMI is dropped at their current location
			///which in this case would be somewhere else, so we drop their MMI at the core instead
			mind?.transfer_to(processor_gone.brainmob)
			qdel(src)


/mob/living/silicon/ai/update_icon_state()
	icon_state = "ai-core"
	return ..()

/mob/living/silicon/ai/update_overlays()
	. = ..()

	var/screen_state // Display
	var/lights_state // Lights

	if(!client && !mind)
		screen_state = "ai-empty"

		lights_state = "lights_active"

		set_light(0.2, 0.2, LIGHT_COLOR_FAINT_CYAN)

	else if(stat == DEAD)
		var/screen_icon = display_icon_icon_override || icon
		var/dead_state = get_ai_display_dead_state(selected_display_name, display_icon_override, screen_icon)

		if(icon_exists(screen_icon, dead_state))
			screen_state = dead_state
		else
			screen_state = "ai_dead"
			screen_icon = icon

		var/mutable_appearance/screen_overlay = mutable_appearance(screen_icon, screen_state)
		screen_overlay.appearance_flags = RESET_COLOR | KEEP_APART
		. += screen_overlay

		lights_state = "lights_dead"
		set_light(0.2, 0.2, LIGHT_COLOR_FAINT_CYAN)

	else
		lights_state = "lights_active"
		set_light(0.3, 0.3, LIGHT_COLOR_CYAN)

		if(portrait_appearance)
			. += portrait_appearance
		else
			var/screen_icon = display_icon_icon_override || icon
			screen_state = display_icon_override || "ai"
			var/mutable_appearance/screen_overlay = mutable_appearance(screen_icon, screen_state)
			screen_overlay.layer = FLOAT_LAYER + 0.1
			screen_overlay.appearance_flags = RESET_COLOR | KEEP_APART
			. += screen_overlay
			. += emissive_appearance(screen_icon, screen_state, src)


	// Lights
	var/mutable_appearance/lights_overlay = mutable_appearance(icon, lights_state)
	lights_overlay.layer = FLOAT_LAYER
	lights_overlay.appearance_flags = RESET_COLOR | KEEP_APART
	. += lights_overlay

	. += emissive_appearance(icon, lights_state, src)

/mob/living/silicon/ai/proc/lawset_updated_sync_borgs(datum/source, obj/machinery/ai_law_rack/rack, announce = TRUE)
	SIGNAL_HANDLER

	for(var/mob/living/silicon/robot/bot as anything in connected_robots)
		if(bot.try_sync_laws() && announce)
			bot.show_laws()
			bot.law_change_counter++

/mob/living/silicon/ai/point_at(atom/pointed_atom, intentional = FALSE)
	if(pointed_atom in src)
		return FALSE
	var/turf/target_turf = get_turf(pointed_atom)
	if(!target_turf)
		return FALSE
	var/obj/machinery/holopad/best_pad
	for(var/obj/machinery/holopad/pad as anything in SSmachines.get_machines_by_type(/obj/machinery/holopad))
		if(!pad.on_network || !pad.is_operational || pad.pointing)
			continue
		if(!pad.validate_location(target_turf))
			continue
		var/turf/pad_turf = get_turf(pad)
		if(!SScameras.is_visible_by_cameras(pad_turf))
			continue
		if(!best_pad || get_dist(pad_turf, target_turf) < get_dist(get_turf(best_pad), target_turf))
			best_pad = pad
	if(!best_pad)
		return FALSE
	var/obj/visual = best_pad.holo_point(pointed_atom, invisibility)
	if(!visual)
		return FALSE
	SEND_SIGNAL(src, COMSIG_MOVABLE_POINTED, pointed_atom, visual, intentional)
	return TRUE

#undef HOLOGRAM_CHOICE_CHARACTER
#undef CHARACTER_TYPE_SELF
#undef CHARACTER_TYPE_CREWMEMBER
