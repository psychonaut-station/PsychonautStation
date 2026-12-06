/datum/antagonist/bloodsucker
	name = "\improper Bloodsucker"
	show_in_antagpanel = TRUE
	roundend_category = "bloodsuckers"
	antagpanel_category = "Bloodsucker"
	pref_flag = ROLE_BLOODSUCKER
	jobban_flag = ROLE_BLOODSUCKER
	antag_hud_name = "bloodsucker"
	show_name_in_check_antagonists = TRUE
	hijack_speed = 0.5
	hud_icon = 'icons/bloodsuckers/bloodsucker_icons.dmi'
	ui_name = "AntagInfoBloodsucker"
	preview_outfit = /datum/outfit/bloodsucker_outfit
	/// How much blood we have, starting off at default blood levels.
	var/bloodsucker_blood_volume = BLOOD_VOLUME_NORMAL
	/// How much blood we can have at once, increases per clan rank.
	var/max_blood_volume = 600

	// TIMERS //
	///Timer between alerts for Burn messages
	COOLDOWN_DECLARE(bloodsucker_spam_sol_burn)
	///Timer between alerts for Healing messages
	COOLDOWN_DECLARE(bloodsucker_spam_healing)
	/// Cooldown for bloodsuckers going into Frenzy.
	COOLDOWN_DECLARE(bloodsucker_frenzy_cooldown)

	///Used for assigning your name
	var/bloodsucker_name
	///Used for assigning your title
	var/bloodsucker_title
	///Used for assigning your reputation
	var/bloodsucker_reputation

	///Amount of Humanity lost
	var/humanity_lost = 0
	///Have we been broken the Masquerade?
	var/broke_masquerade = FALSE
	///How many Masquerade Infractions do we have?
	var/masquerade_infractions = 0
	///Blood required to enter Frenzy
	var/frenzy_threshold = FRENZY_THRESHOLD_ENTER
	///If we are currently in a Frenzy
	var/frenzied = FALSE
	/// Whether the death handling code is active or not.
	var/handling_death = FALSE
	/// Whether this bloodsucker has succumbed to Final Death.
	var/final_dead = FALSE

	///ALL Powers currently owned
	var/list/datum/action/cooldown/bloodsucker/powers = list()
	///Frenzy Grab Martial art given to Bloodsuckers in a Frenzy
	var/datum/martial_art/frenzygrab/frenzygrab = new

	///Vassals under my control. Periodically remove the dead ones.
	var/list/datum/antagonist/vassal/vassals = list()
	///Special vassals I own, to not have double of the same type.
	var/list/special_vassals = list()

	var/bloodsucker_level = 0
	var/bloodsucker_level_unspent = 1
	var/additional_regen
	var/bloodsucker_regen_rate = 0.3

	// Used for Bloodsucker Objectives
	var/area/bloodsucker_lair_area
	var/obj/structure/closet/crate/coffin
	var/total_blood_drank = 0
	/// Weakref to the eye organ whose pre-vampiric cutoffs/traits were modified.
	var/datum/weakref/modified_eyes_ref
	/// Saved pre-vampiric color_cutoffs for restoration on removal.
	var/list/prior_eye_color_cutoffs
	/// Whether prior_eye_color_cutoffs was captured for modified_eyes_ref.
	var/eye_cutoffs_saved = FALSE
	/// Whether we granted TRAIT_THERMAL_VISION to the modified eyes.
	var/granted_thermal_vision = FALSE

	///Blood display HUD
	var/atom/movable/screen/bloodsucker/blood_counter/blood_display
	///Vampire level display HUD
	var/atom/movable/screen/bloodsucker/rank_counter/vamprank_display
	///Sunlight timer HUD
	var/atom/movable/screen/bloodsucker/sunlight_counter/sunlight_display

	/// Static typecache of all bloodsucker powers.
	var/static/list/all_bloodsucker_powers = typecacheof(/datum/action/cooldown/bloodsucker, ignore_root_path = TRUE)
	///Default Bloodsucker traits
	var/static/list/bloodsucker_traits = list(
		TRAIT_NOBREATH,
		TRAIT_SLEEPIMMUNE,
		TRAIT_NOCRITDAMAGE,
		TRAIT_RESISTCOLD,
		TRAIT_RADIMMUNE,
		TRAIT_GENELESS,
		TRAIT_STABLEHEART,
		TRAIT_STABLELIVER,
		TRAIT_NOSOFTCRIT,
		TRAIT_NOHARDCRIT,
		TRAIT_AGEUSIA,
		TRAIT_VIRUSIMMUNE,
		TRAIT_TOXIMMUNE,
		TRAIT_NO_MIRROR_REFLECTION,
		TRAIT_DEFIB_BLACKLISTED,
	)
	/// Traits applied during Torpor.
	var/static/list/torpor_traits = list(
		TRAIT_DEATHCOMA,
		TRAIT_FAKEDEATH,
		TRAIT_NODEATH,
		TRAIT_RESISTHIGHPRESSURE,
		TRAIT_RESISTLOWPRESSURE,
	)
	/// A typecache of organs we'll expel during Torpor.
	var/static/list/yucky_organ_typecache = typecacheof(list(
		/obj/item/organ/body_egg,
		/obj/item/organ/zombie_infection,
	))

/**
 * Apply innate effects is everything given to the mob
 * When a body is tranferred, this is called on the new mob
 * while on_gain is called ONCE per ANTAG, this is called ONCE per BODY.
 */
/datum/antagonist/bloodsucker/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner.current
	RegisterSignal(current_mob, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(current_mob, COMSIG_LIVING_LIFE, PROC_REF(life_tick))
	RegisterSignal(current_mob, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(current_mob, COMSIG_HUMAN_ON_HANDLE_BLOOD, PROC_REF(on_handle_blood))
	RegisterSignal(current_mob, COMSIG_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(on_update_status_tab))
	handle_clown_mutation(current_mob, mob_override ? null : "As a vampiric clown, you are no longer a danger to yourself. Your clownish nature has been subdued by your thirst for blood.")
	add_team_hud(current_mob)
	current_mob.clear_mood_event("vampcandle")

	if(current_mob.hud_used)
		on_hud_created()
	else
		RegisterSignal(current_mob, COMSIG_MOB_HUD_CREATED, PROC_REF(on_hud_created))
#ifdef BLOODSUCKER_TESTING
	var/turf/user_loc = get_turf(current_mob)
	new /obj/structure/closet/crate/coffin(user_loc)
	new /obj/structure/bloodsucker/vassalrack(user_loc)
#endif

/**
 * Remove innate effects is everything given to the mob
 * When a body is tranferred, this is called on the old mob.
 * while on_removal is called ONCE per ANTAG, this is called ONCE per BODY.
 */
/datum/antagonist/bloodsucker/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner?.current
	if(QDELETED(current_mob))
		return
	UnregisterSignal(current_mob, list(
		COMSIG_LIVING_LIFE,
		COMSIG_ATOM_EXAMINE,
		COMSIG_LIVING_DEATH,
		COMSIG_HUMAN_ON_HANDLE_BLOOD,
		COMSIG_MOB_GET_STATUS_TAB_ITEMS,
	))
	handle_clown_mutation(current_mob, removing = FALSE)

	if(current_mob.hud_used)
		var/datum/hud/hud_used = current_mob.hud_used
		hud_used.remove_screen_object(HUD_BLOODSUCKER_BLOOD)
		hud_used.remove_screen_object(HUD_BLOODSUCKER_RANK)
		hud_used.remove_screen_object(HUD_BLOODSUCKER_SUNLIGHT)
		blood_display = null
		vamprank_display = null
		sunlight_display = null

/datum/antagonist/bloodsucker/proc/on_handle_blood(mob/living/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	return HANDLE_BLOOD_HANDLED

/datum/antagonist/bloodsucker/proc/on_update_status_tab(mob/living/source, list/status_items)
	SIGNAL_HANDLER
	status_items += ""
	status_items += "Blood Drank: [total_blood_drank]"

/datum/antagonist/bloodsucker/proc/on_hud_created(datum/source)
	SIGNAL_HANDLER
	var/datum/hud/bloodsucker_hud = owner.current.hud_used
	if(!bloodsucker_hud)
		return

	blood_display = bloodsucker_hud.add_screen_object(/atom/movable/screen/bloodsucker/blood_counter, HUD_BLOODSUCKER_BLOOD, HUD_GROUP_INFO, update_screen = TRUE)
	vamprank_display = bloodsucker_hud.add_screen_object(/atom/movable/screen/bloodsucker/rank_counter, HUD_BLOODSUCKER_RANK, HUD_GROUP_INFO, update_screen = TRUE)
	sunlight_display = bloodsucker_hud.add_screen_object(/atom/movable/screen/bloodsucker/sunlight_counter, HUD_BLOODSUCKER_SUNLIGHT, HUD_GROUP_INFO, update_screen = TRUE)

	update_hud()
	UnregisterSignal(owner.current, COMSIG_MOB_HUD_CREATED)

/datum/antagonist/bloodsucker/get_admin_commands()
	. = ..()
	.["Give Level"] = CALLBACK(src, PROC_REF(rank_up))
	if(bloodsucker_level_unspent > 0)
		.["Remove Unspent Level"] = CALLBACK(src, PROC_REF(rank_down))
		.["Spend Level"] = CALLBACK(src, PROC_REF(spend_rank))
	if(bloodsucker_level > 0)
		.["Demote Rank"] = CALLBACK(src, PROC_REF(demote_rank))

	if(broke_masquerade)
		.["Fix Masquerade"] = CALLBACK(src, PROC_REF(fix_masquerade))
	else
		.["Break Masquerade"] = CALLBACK(src, PROC_REF(break_masquerade))

///Called when you get the antag datum, called only ONCE per antagonist.
/datum/antagonist/bloodsucker/on_gain()
	SSsun.register_bloodsucker(src)

	// A Favorite Vassal that an admin also grants the Bloodsucker datum must not get both sets of benefits.
	if(IS_FAVORITE_VASSAL(owner.current))
		bloodsucker_level_unspent = 0
		show_in_roundend = FALSE
	else
		// Name and Titles
		select_first_name()
		select_title(am_fledgling = TRUE)
		select_reputation(am_fledgling = TRUE)
		// Objectives
		forge_bloodsucker_objectives()

	. = ..()
	// Assign Powers
	give_starting_powers()
	assign_starting_stats()

/// Called by the remove_antag_datum() and remove_all_antag_datums() mind procs for the antag datum to handle its own removal and deletion.
/datum/antagonist/bloodsucker/on_removal()
	clear_powers_and_stats()
	SSsun.unregister_bloodsucker(src)
	return ..()

/datum/antagonist/bloodsucker/on_body_transfer(mob/living/old_body, mob/living/new_body)
	. = ..()
	for(var/datum/action/cooldown/bloodsucker/all_powers as anything in powers)
		if(old_body)
			all_powers.Remove(old_body)
		all_powers.Grant(new_body)
	var/old_left_arm_unarmed_damage_low
	var/old_left_arm_unarmed_damage_high
	var/old_right_arm_unarmed_damage_low
	var/old_right_arm_unarmed_damage_high
	if(old_body && ishuman(old_body))
		var/mob/living/carbon/human/old_user = old_body
		REMOVE_TRAIT(old_user, TRAIT_DRINKS_BLOOD, BLOODSUCKER_TRAIT)
		var/obj/item/bodypart/old_left_arm = old_body.get_bodypart(BODY_ZONE_L_ARM)
		var/obj/item/bodypart/old_right_arm = old_body.get_bodypart(BODY_ZONE_R_ARM)
		if(old_left_arm)
			old_left_arm_unarmed_damage_low = old_left_arm.unarmed_damage_low
			old_left_arm_unarmed_damage_high = old_left_arm.unarmed_damage_high
			old_left_arm.unarmed_damage_low = initial(old_left_arm.unarmed_damage_low)
			old_left_arm.unarmed_damage_high = initial(old_left_arm.unarmed_damage_high)
		if(old_right_arm)
			old_right_arm_unarmed_damage_low = old_right_arm.unarmed_damage_low
			old_right_arm_unarmed_damage_high = old_right_arm.unarmed_damage_high
			old_right_arm.unarmed_damage_low = initial(old_right_arm.unarmed_damage_low)
			old_right_arm.unarmed_damage_high = initial(old_right_arm.unarmed_damage_high)
	if(new_body && ishuman(new_body))
		var/mob/living/carbon/human/new_user = new_body
		ADD_TRAIT(new_user, TRAIT_DRINKS_BLOOD, BLOODSUCKER_TRAIT)
		var/obj/item/bodypart/new_left_arm = new_body.get_bodypart(BODY_ZONE_L_ARM)
		var/obj/item/bodypart/new_right_arm = new_body.get_bodypart(BODY_ZONE_R_ARM)
		if(new_left_arm && !isnull(old_left_arm_unarmed_damage_low))
			new_left_arm.unarmed_damage_low = old_left_arm_unarmed_damage_low
			new_left_arm.unarmed_damage_high = old_left_arm_unarmed_damage_high
		if(new_right_arm && !isnull(old_right_arm_unarmed_damage_low))
			new_right_arm.unarmed_damage_low = old_right_arm_unarmed_damage_low
			new_right_arm.unarmed_damage_high = old_right_arm_unarmed_damage_high

	//Give Bloodsucker Traits
	if(old_body)
		old_body.remove_traits(bloodsucker_traits, BLOODSUCKER_TRAIT)
	new_body.add_traits(bloodsucker_traits, BLOODSUCKER_TRAIT)

/datum/antagonist/bloodsucker/greet()
	. = ..()
	var/fullname = return_full_name()
	to_chat(owner, span_userdanger("You are [fullname], a strain of vampire known as a Bloodsucker!"))
	owner.announce_objectives()
	if(bloodsucker_level_unspent >= 2)
		to_chat(owner, span_announce("As a latejoiner, you have [bloodsucker_level_unspent] bonus Ranks, entering your claimed coffin allows you to spend a Rank."))
	owner.current.playsound_local(null, 'sound/bloodsuckers/BloodsuckerAlert.ogg', 100, FALSE, pressure_affected = FALSE)
	antag_memory += "Although you were born a mortal, in undeath you earned the name <b>[fullname]</b>.<br>"

/datum/antagonist/bloodsucker/farewell()
	to_chat(owner.current, span_userdanger("<FONT size = 3>With a snap, your curse has ended. You are no longer a Bloodsucker. You live once more!</FONT>"))
	// Refill with Blood so they don't instantly die.
	if(!HAS_TRAIT(owner.current, TRAIT_NOBLOOD))
		owner.current.blood_volume = max(owner.current.blood_volume, BLOOD_VOLUME_NORMAL)

// Called when using admin tools to give antag status
/datum/antagonist/bloodsucker/admin_add(datum/mind/new_owner, mob/admin)
	new_owner.add_antag_datum(src)
	message_admins("[key_name_admin(admin)] made [key_name_admin(new_owner)] into \a [name].")
	log_admin("[key_name(admin)] made [key_name(new_owner)] into \a [name].")

/datum/antagonist/bloodsucker/get_preview_icon()
	var/datum/universal_icon/final_icon = render_preview_outfit(preview_outfit)
	var/datum/universal_icon/blood_icon = uni_icon('icons/effects/blood.dmi', "uniformblood")
	blood_icon.blend_color(BLOOD_COLOR_RED, ICON_MULTIPLY)
	final_icon.blend_icon(blood_icon, ICON_OVERLAY)

	return finish_preview_icon(final_icon)

/datum/antagonist/bloodsucker/antag_panel_data()
	return "Level: [bloodsucker_level] (Unspent: [bloodsucker_level_unspent]) | Blood: [bloodsucker_blood_volume]/[max_blood_volume]"

/datum/antagonist/bloodsucker/ui_data(mob/user)
	. = ..()
	.["powers"] = list()
	for(var/datum/action/cooldown/bloodsucker/power as anything in powers)
		var/list/power_data = list(
			"name" = power.name,
			"explanation" = power.power_explanation,
			"icon" = power.button_icon,
			"icon_state" = power.button_icon_state,
			"can_level" = power.can_level,
		)
		if(power.can_level)
			power_data["level"] = power.level_current
			power_data["max_level"] = power.max_level
		.["powers"] += list(power_data)

/datum/antagonist/bloodsucker/ui_static_data(mob/user)
	. = ..()

/datum/antagonist/bloodsucker/roundend_report()
	var/list/report = list()

	// Vamp name
	report += "<br><span class='header'><b>\[[return_full_name()]\]</b></span>"
	report += printplayer(owner)

	// Default Report
	var/objectives_complete = TRUE
	if(length(objectives))
		report += printobjectives(objectives)
		for(var/datum/objective/objective in objectives)
			if(objective.objective_name == "Optional Objective")
				continue
			if(!objective.check_completion())
				objectives_complete = FALSE
				break

	// Now list their vassals
	if(length(vassals))
		report +=  span_header("Their Vassals were...")
		for(var/datum/antagonist/vassal/all_vassals as anything in vassals)
			if(QDELETED(all_vassals?.owner))
				continue
			var/list/vassal_report = list()
			vassal_report += "<b>[all_vassals.owner.name]</b>"

			if(all_vassals.owner.assigned_role)
				vassal_report += " the [all_vassals.owner.assigned_role.title]"
			if(IS_FAVORITE_VASSAL(all_vassals.owner.current))
				vassal_report += " and was the <b>Favorite Vassal</b>"
			report += vassal_report.Join()

	if(!length(objectives) || objectives_complete)
		report += "<span class='greentext big'>The [name] was successful!</span>"
	else
		report += "<span class='redtext big'>The [name] has failed!</span>"

	return report.Join("<br>")

/datum/antagonist/bloodsucker/proc/give_starting_powers()
	for(var/datum/action/cooldown/bloodsucker/all_powers as anything in all_bloodsucker_powers)
		if(!(initial(all_powers.purchase_flags) & BLOODSUCKER_DEFAULT_POWER))
			continue
		buy_power(new all_powers)

/datum/antagonist/bloodsucker/proc/assign_starting_stats()
	//Traits: Species
	if(ishuman(owner.current))
		var/mob/living/carbon/human/user = owner.current
		var/obj/item/bodypart/user_left_arm = user.get_bodypart(BODY_ZONE_L_ARM)
		var/obj/item/bodypart/user_right_arm = user.get_bodypart(BODY_ZONE_R_ARM)
		ADD_TRAIT(user, TRAIT_DRINKS_BLOOD, BLOODSUCKER_TRAIT)
		user.dna?.remove_all_mutations()
		if(user_left_arm)
			user_left_arm.unarmed_damage_low += 1 //lowest possible punch damage - 0
			user_left_arm.unarmed_damage_high += 1 //highest possible punch damage - 9
		if(user_right_arm)
			user_right_arm.unarmed_damage_low += 1 //lowest possible punch damage - 0
			user_right_arm.unarmed_damage_high += 1 //highest possible punch damage - 9
	//Give Bloodsucker Traits
	owner.current.add_traits(bloodsucker_traits, BLOODSUCKER_TRAIT)
	//Clear Addictions
	for(var/addiction_type in subtypesof(/datum/addiction))
		owner.current.mind.remove_addiction_points(addiction_type, MAX_ADDICTION_POINTS)
	//No Skittish "People" allowed
	if(HAS_TRAIT(owner.current, TRAIT_SKITTISH))
		REMOVE_TRAIT(owner.current, TRAIT_SKITTISH, ROUNDSTART_TRAIT)
	// Tongue & Language
	owner.current.grant_all_languages(FALSE, FALSE, TRUE)
	owner.current.grant_language(/datum/language/vampiric)
	/// Clear Disabilities & Organs
	heal_vampire_organs()

/**
 * ##clear_power_and_stats()
 *
 * Removes all Bloodsucker related Powers/Stats changes, setting them back to pre-Bloodsucker
 * Order of steps and reason why:
 * Remove clan - Clans like Nosferatu give Powers on removal, we have to make sure this is given before removing Powers.
 * Powers - Remove all Powers, so things like Masquerade are off.
 * Species traits, Traits, MaxHealth, Language - Misc stuff, has no priority.
 * Organs - At the bottom to ensure everything that changes them has reverted themselves already.
 * Update Sight - Done after Eyes are regenerated.
 */
/datum/antagonist/bloodsucker/proc/clear_powers_and_stats()
	var/mob/living/current_mob = owner?.current
	if(QDELETED(current_mob))
		frenzied = FALSE
		return
	current_mob.remove_status_effect(/datum/status_effect/frenzy)
	current_mob.remove_status_effect(/datum/status_effect/bloodsucker_sol)
	frenzied = FALSE
	// Powers
	for(var/datum/action/cooldown/bloodsucker/all_powers as anything in powers.Copy())
		remove_power(all_powers)
	/// Stats
	if(ishuman(owner.current))
		var/mob/living/carbon/human/user = owner.current
		REMOVE_TRAIT(user, TRAIT_DRINKS_BLOOD, BLOODSUCKER_TRAIT)
		var/obj/item/bodypart/user_left_arm = user.get_bodypart(BODY_ZONE_L_ARM)
		var/obj/item/bodypart/user_right_arm = user.get_bodypart(BODY_ZONE_R_ARM)
		if(user_left_arm)
			user_left_arm.unarmed_damage_low = initial(user_left_arm.unarmed_damage_low)
			user_left_arm.unarmed_damage_high = initial(user_left_arm.unarmed_damage_high)
		if(user_right_arm)
			user_right_arm.unarmed_damage_low = initial(user_right_arm.unarmed_damage_low)
			user_right_arm.unarmed_damage_high = initial(user_right_arm.unarmed_damage_high)
	// Remove all bloodsucker traits
	owner.current.remove_traits(bloodsucker_traits, BLOODSUCKER_TRAIT)
	// Update Health
	owner.current.setMaxHealth(initial(owner.current.maxHealth))
	// Language
	owner.current.remove_language(/datum/language/vampiric)
	// Heart & Eyes
	var/obj/item/organ/heart/newheart = owner.current.get_organ_slot(ORGAN_SLOT_HEART)
	if(newheart)
		newheart.Restart()
	var/obj/item/organ/eyes/user_eyes = owner.current.get_organ_slot(ORGAN_SLOT_EYES)
	if(user_eyes)
		user_eyes.flash_protect = initial(user_eyes.flash_protect)
		if(eye_cutoffs_saved && modified_eyes_ref?.resolve() == user_eyes)
			user_eyes.color_cutoffs = prior_eye_color_cutoffs?.Copy()
		else if(istype(user_eyes, /obj/item/organ/eyes/night_vision))
			var/obj/item/organ/eyes/night_vision/nv_eyes = user_eyes
			nv_eyes.color_cutoffs = nv_eyes.low_light_cutoff?.Copy()
		else
			user_eyes.color_cutoffs = initial(user_eyes.color_cutoffs)
		if(granted_thermal_vision)
			user_eyes.remove_organ_trait(TRAIT_THERMAL_VISION)
	modified_eyes_ref = null
	prior_eye_color_cutoffs = null
	eye_cutoffs_saved = FALSE
	granted_thermal_vision = FALSE
	owner.current.update_sight()

/// Name shown on antag list
/datum/antagonist/bloodsucker/antag_listing_name()
	return ..() + "([return_full_name()])"

/// Whatever interesting things happened to the antag admins should know about
/// Include additional information about antag in this part
/datum/antagonist/bloodsucker/antag_listing_status()
	if(owner && !considered_alive(owner))
		return "<font color=red>Final Death</font>"
	return ..()

/datum/antagonist/bloodsucker/proc/forge_bloodsucker_objectives()
	// Claim a Lair Objective
	var/datum/objective/bloodsucker/lair/lair_objective = new
	lair_objective.owner = owner
	objectives += lair_objective
	// Survive Objective
	var/datum/objective/survive/bloodsucker/survive_objective = new
	survive_objective.owner = owner
	objectives += survive_objective

	// Objective 1: Vassalize a Head/Command, or a specific target
	switch(rand(1, 2))
		if(1) // Conversion Objective
			var/datum/objective/bloodsucker/conversion/chosen_subtype = pick(subtypesof(/datum/objective/bloodsucker/conversion))
			var/datum/objective/bloodsucker/conversion/conversion_objective = new chosen_subtype
			conversion_objective.owner = owner
			conversion_objective.objective_name = "Optional Objective"
			objectives += conversion_objective
		if(2) // Drink Blood Objective
			var/datum/objective/bloodsucker/gourmand/gourmand_objective = new
			gourmand_objective.owner = owner
			gourmand_objective.objective_name = "Optional Objective"
			objectives += gourmand_objective

/datum/antagonist/bloodsucker/proc/apply_time_scaled_ranks()
	var/time_passed_minutes = STATION_TIME_PASSED() / (1 MINUTES)
	if(time_passed_minutes >= 35)
		bloodsucker_level_unspent = 4
	else if(time_passed_minutes >= 15)
		bloodsucker_level_unspent = 3
	else
		bloodsucker_level_unspent = 2

/datum/outfit/bloodsucker_outfit
	name = "Bloodsucker outfit (Preview only)"
	uniform = /obj/item/clothing/under/suit/black
	suit = /obj/item/clothing/suit/costume/dracula
	shoes = /obj/item/clothing/shoes/laceup

/datum/outfit/bloodsucker_outfit/post_equip(mob/living/carbon/human/enrico, visuals_only = FALSE)
	enrico.set_hairstyle("Undercut", update = FALSE)
	enrico.set_haircolor("#FFFFFF", override = FALSE, update = FALSE)
	enrico.skin_tone = "albino"
	enrico.set_eye_color("#AA1010")
	enrico.update_body()
