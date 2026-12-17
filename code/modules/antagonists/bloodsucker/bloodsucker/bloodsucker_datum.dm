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

	/// Blood cap, raised with every rank.
	var/max_blood_volume = 600
	/// Base healing per life tick, raised with every rank.
	var/regen_rate = 0.3
	/// Extra healing from being well fed, see handle_starving().
	var/additional_regen = 0
	var/bloodsucker_level = 0
	var/bloodsucker_level_unspent = 1
	/// Punch damage added to our arms, so it can be taken back.
	var/punch_bonus = 0
	var/bloodsucker_name
	var/bloodsucker_title
	var/bloodsucker_reputation
	/// Raises the Frenzy threshold.
	var/humanity_lost = 0
	var/broke_masquerade = FALSE
	/// Became a bloodsucker while Sol was already up, so we were never warned. Cleared when it sets.
	var/spared_from_sol = FALSE
	var/masquerade_infractions = 0
	var/frenzied = FALSE
	var/final_dead = FALSE
	var/total_blood_drank = 0
	var/list/datum/action/cooldown/bloodsucker/powers = list()
	var/list/datum/antagonist/vassal/vassals = list()
	var/datum/antagonist/vassal/favorite/favorite_vassal
	/// Shared HUD between us and our vassals.
	var/datum/team/vampire_court/court
	var/area/bloodsucker_lair_area
	var/obj/structure/closet/crate/coffin/coffin
	COOLDOWN_DECLARE(frenzy_cooldown)
	COOLDOWN_DECLARE(sol_message_cooldown)

	var/static/list/bloodsucker_traits = list(
		TRAIT_AGEUSIA,
		TRAIT_DEFIB_BLACKLISTED,
		TRAIT_DRINKS_BLOOD,
		TRAIT_GENELESS,
		TRAIT_NIGHT_VISION,
		TRAIT_NOBREATH,
		TRAIT_NOCRITDAMAGE,
		TRAIT_NOHARDCRIT,
		TRAIT_NOSOFTCRIT,
		TRAIT_NO_MIRROR_REFLECTION,
		TRAIT_RADIMMUNE,
		TRAIT_RESISTCOLD,
		TRAIT_SLEEPIMMUNE,
		TRAIT_STABLEHEART,
		TRAIT_STABLELIVER,
		TRAIT_THERMAL_VISION,
		TRAIT_TOXIMMUNE,
		TRAIT_VIRUSIMMUNE,
	)
	/// Organs expelled whenever we wake from Torpor.
	var/static/list/yucky_organ_typecache = typecacheof(list(
		/obj/item/organ/body_egg,
		/obj/item/organ/zombie_infection,
	))

/datum/antagonist/bloodsucker/on_gain()
	SSsun.add_bloodsucker(src)
	spared_from_sol = SSsun.sol_active
	court = new
	court.name = "Court of [owner.name]"
	court.add_member(owner)
	select_first_name()
	select_reputation(am_fledgling = TRUE)
	forge_objectives()
	. = ..()
	for(var/datum/action/cooldown/bloodsucker/power as anything in subtypesof(/datum/action/cooldown/bloodsucker))
		if(initial(power.default_power))
			buy_power(power)
	var/mob/living/carbon/human/user = owner.current
	if(ishuman(user))
		user.dna.remove_all_mutations()
	for(var/addiction_type in subtypesof(/datum/addiction))
		owner.remove_addiction_points(addiction_type, MAX_ADDICTION_POINTS)
	heal_vampire_organs()

/datum/antagonist/bloodsucker/on_removal()
	SSsun.remove_bloodsucker(src)
	var/mob/living/user = owner.current
	user?.remove_status_effect(/datum/status_effect/frenzy)
	user?.remove_status_effect(/datum/status_effect/torpor)
	user?.remove_status_effect(/datum/status_effect/bloodsucker_sol)
	QDEL_LIST(powers)
	// We kept our heart stopped, a mortal body needs it beating again.
	var/obj/item/organ/heart/heart = user?.get_organ_slot(ORGAN_SLOT_HEART)
	heart?.Restart()
	free_all_vassals()
	QDEL_NULL(court)
	return ..()

/// Blood is all we run on, a body that cannot hold any would starve forever.
/datum/antagonist/bloodsucker/can_be_owned(datum/mind/new_owner)
	var/datum/mind/tested = new_owner || owner
	var/mob/living/body = tested.current
	return ..() && isliving(body) && CAN_HAVE_BLOOD(body)

/datum/antagonist/bloodsucker/get_team()
	return court

/datum/antagonist/bloodsucker/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/user = mob_override || owner.current
	RegisterSignal(user, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(user, COMSIG_LIVING_LIFE, PROC_REF(life_tick))
	RegisterSignal(user, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(user, COMSIG_HUMAN_ON_HANDLE_BLOOD, PROC_REF(on_handle_blood))
	RegisterSignal(user, COMSIG_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(on_status_tab))
	RegisterSignal(user, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_interaction))
	RegisterSignal(user, COMSIG_CARBON_POST_ATTACH_LIMB, PROC_REF(on_limb_attached))
	RegisterSignal(user, COMSIG_CARBON_REMOVE_LIMB, PROC_REF(on_limb_removed))
	user.add_traits(bloodsucker_traits, BLOODSUCKER_TRAIT)
	user.grant_all_languages(UNDERSTOOD_LANGUAGE, grant_omnitongue = FALSE, source = LANGUAGE_BLOODSUCKER)
	user.grant_language(/datum/language/vampiric, source = LANGUAGE_BLOODSUCKER)
	apply_punch_bonus(user, punch_bonus)
	handle_clown_mutation(user, mob_override ? null : "As a vampiric clown, you are no longer a danger to yourself. Your clownish nature has been subdued by your thirst for blood.")
	add_team_hud(user)
	if(user.hud_used)
		on_hud_created(user)
	else
		RegisterSignal(user, COMSIG_MOB_HUD_CREATED, PROC_REF(on_hud_created))

/datum/antagonist/bloodsucker/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/user = mob_override || owner.current
	if(QDELETED(user))
		return
	UnregisterSignal(user, list(COMSIG_ATOM_EXAMINE, COMSIG_LIVING_LIFE, COMSIG_LIVING_DEATH, COMSIG_HUMAN_ON_HANDLE_BLOOD, COMSIG_MOB_GET_STATUS_TAB_ITEMS, COMSIG_MOB_HUD_CREATED, COMSIG_ATOM_ITEM_INTERACTION, COMSIG_CARBON_POST_ATTACH_LIMB, COMSIG_CARBON_REMOVE_LIMB))
	user.remove_traits(bloodsucker_traits, BLOODSUCKER_TRAIT)
	user.remove_all_languages(LANGUAGE_BLOODSUCKER)
	apply_punch_bonus(user, -punch_bonus)
	handle_clown_mutation(user, removing = FALSE)
	// Blood drinking species, like vampires, keep the blood counter of their own.
	if(!HAS_TRAIT(user, TRAIT_DRINKS_BLOOD))
		user.hud_used?.remove_screen_object(HUD_MOB_BLOOD_LEVEL)
	user.hud_used?.remove_screen_object(HUD_BLOODSUCKER_RANK)
	user.hud_used?.remove_screen_object(HUD_BLOODSUCKER_SUNLIGHT)

/// Our blood does not regenerate or run low like a mortal's does.
/datum/antagonist/bloodsucker/proc/on_handle_blood(mob/living/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	return HANDLE_BLOOD_HANDLED

/datum/antagonist/bloodsucker/proc/on_status_tab(mob/living/source, list/status_items)
	SIGNAL_HANDLER
	status_items += "Blood Drank: [total_blood_drank]"

/datum/antagonist/bloodsucker/proc/on_examine(mob/living/source, mob/examiner, list/examine_text)
	SIGNAL_HANDLER
	var/icon = icon2html('icons/bloodsuckers/vampiric.dmi', examiner, "bloodsucker")
	if(examiner.mind?.has_antag_datum(/datum/antagonist/vassal) in vassals)
		examine_text += "[icon] [span_warning("<EM>This is your Master!</EM>")]"
	else if(broke_masquerade || IS_BLOODSUCKER(examiner))
		examine_text += "[icon] [span_warning("<EM>[return_full_name()]</EM>")]"

/// Adds punch damage to both arms. Pass a negative amount to take it back.
/// Arms only carry the bonus while attached to us, see on_limb_attached() and on_limb_removed().
/datum/antagonist/bloodsucker/proc/apply_punch_bonus(mob/living/user, amount)
	if(!amount || !iscarbon(user))
		return
	var/mob/living/carbon/carbon_user = user
	for(var/obj/item/bodypart/arm/arm in carbon_user.bodyparts)
		adjust_arm_damage(arm, amount)

/datum/antagonist/bloodsucker/proc/adjust_arm_damage(obj/item/bodypart/arm/arm, amount)
	arm.unarmed_damage_low += amount
	arm.unarmed_damage_high += amount

/// New and regrown arms gain our strength.
/datum/antagonist/bloodsucker/proc/on_limb_attached(mob/living/carbon/source, obj/item/bodypart/limb, special, lazy)
	SIGNAL_HANDLER
	if(punch_bonus && istype(limb, /obj/item/bodypart/arm))
		adjust_arm_damage(limb, punch_bonus)

/// Severed arms lose it, so they cannot be grafted onto someone else.
/datum/antagonist/bloodsucker/proc/on_limb_removed(mob/living/carbon/source, obj/item/bodypart/limb, special, dismembered)
	SIGNAL_HANDLER
	if(punch_bonus && istype(limb, /obj/item/bodypart/arm))
		adjust_arm_damage(limb, -punch_bonus)

/datum/antagonist/bloodsucker/proc/add_punch_bonus(amount)
	punch_bonus += amount
	apply_punch_bonus(owner.current, amount)

/datum/antagonist/bloodsucker/proc/buy_power(power_type)
	if(locate(power_type) in powers)
		return FALSE
	var/datum/action/cooldown/bloodsucker/power = new power_type(owner)
	power.set_level(bloodsucker_level)
	powers += power
	power.Grant(owner.current)
	log_uplink("[key_name(owner.current)] purchased [power].")
	return TRUE

/datum/antagonist/bloodsucker/proc/remove_power(datum/action/cooldown/bloodsucker/power)
	powers -= power
	qdel(power)

/datum/antagonist/bloodsucker/proc/disable_all_powers()
	for(var/datum/action/cooldown/bloodsucker/power as anything in powers)
		power.deactivate_power()

/datum/antagonist/bloodsucker/greet()
	. = ..()
	to_chat(owner, span_userdanger("You are [return_full_name()], a strain of vampire known as a Bloodsucker!"))
	owner.announce_objectives()
	if(bloodsucker_level_unspent >= 2)
		to_chat(owner, span_announce("As a latejoiner, you have [bloodsucker_level_unspent] bonus Ranks. Rest in your claimed coffin, then climb out of it or click the Rank counter to spend them."))
	owner.current.playsound_local(null, 'sound/bloodsuckers/BloodsuckerAlert.ogg', 100, FALSE, pressure_affected = FALSE)
	antag_memory += "Although you were born a mortal, in undeath you earned the name <b>[return_full_name()]</b>.<br>"

/datum/antagonist/bloodsucker/farewell()
	to_chat(owner.current, span_userdanger("<FONT size = 3>With a snap, your curse has ended. You are no longer a Bloodsucker. You live once more!</FONT>"))
	if(owner.current.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		owner.current.set_blood_volume(BLOOD_VOLUME_NORMAL)

/datum/antagonist/bloodsucker/get_admin_commands()
	. = ..()
	.["Give Rank"] = CALLBACK(src, PROC_REF(rank_up))
	if(bloodsucker_level_unspent > 0)
		.["Spend Rank"] = CALLBACK(src, PROC_REF(spend_rank))
		.["Remove Unspent Rank"] = CALLBACK(src, PROC_REF(rank_down))
	if(broke_masquerade)
		.["Fix Masquerade"] = CALLBACK(src, PROC_REF(fix_masquerade))
	else
		.["Break Masquerade"] = CALLBACK(src, PROC_REF(break_masquerade))

/datum/antagonist/bloodsucker/get_preview_icon()
	var/datum/universal_icon/final_icon = render_preview_outfit(preview_outfit)
	var/datum/universal_icon/blood_icon = uni_icon('icons/effects/blood.dmi', "uniformblood")
	blood_icon.blend_color(BLOOD_COLOR_RED, ICON_MULTIPLY)
	final_icon.blend_icon(blood_icon, ICON_OVERLAY)
	return finish_preview_icon(final_icon)

/datum/antagonist/bloodsucker/antag_panel_data()
	return "Rank: [bloodsucker_level] (Unspent: [bloodsucker_level_unspent]) | Blood: [round(owner.current?.get_blood_volume())]/[max_blood_volume]"

/datum/antagonist/bloodsucker/antag_listing_name()
	return ..() + "([return_full_name()])"

/datum/antagonist/bloodsucker/antag_listing_status()
	if(final_dead)
		return "<font color=red>Final Death</font>"
	return ..()

/datum/antagonist/bloodsucker/ui_data(mob/user)
	. = ..()
	var/list/power_data = list()
	for(var/datum/action/cooldown/bloodsucker/power as anything in powers)
		power_data += list(list(
			"name" = power.name,
			"explanation" = power.power_explanation,
			"icon" = power.button_icon,
			"icon_state" = power.button_icon_state,
			"can_level" = power.can_level,
			"level" = power.level_current,
			"max_level" = power.max_level,
		))
	.["powers"] = power_data

/datum/antagonist/bloodsucker/roundend_report()
	var/list/report = list("<span class='header'><b>\[[return_full_name()]\]</b></span>", ..())
	if(length(vassals))
		report += span_header("Their Vassals were...")
		for(var/datum/antagonist/vassal/vassal as anything in vassals)
			var/datum/mind/vassal_mind = vassal.owner
			report += "<b>[vassal_mind.name]</b> the [vassal_mind.assigned_role.title][vassal == favorite_vassal ? " and was the <b>Favorite Vassal</b>" : ""]"
	return report.Join("<br>")

/// Latejoin and midround bloodsuckers start with extra ranks to catch up.
/datum/antagonist/bloodsucker/proc/apply_time_scaled_ranks()
	var/minutes_passed = STATION_TIME_PASSED() / (1 MINUTES)
	bloodsucker_level_unspent = minutes_passed >= 35 ? 4 : (minutes_passed >= 15 ? 3 : 2)

/datum/antagonist/bloodsucker/proc/rank_up()
	bloodsucker_level_unspent++
	update_hud()
	to_chat(owner, span_notice("<EM>You have grown more ancient! Awaken from your claimed coffin to thicken your blood and embrace new power.</EM>"))

/datum/antagonist/bloodsucker/proc/rank_down()
	bloodsucker_level_unspent = max(bloodsucker_level_unspent - 1, 0)
	update_hud()

/// Lets the player pick a new power, then raises every stat. Chains while ranks are left.
/datum/antagonist/bloodsucker/proc/spend_rank()
	if(bloodsucker_level_unspent <= 0 || !owner.current?.client)
		return
	var/list/radial_options = list()
	var/list/power_by_name = list()
	for(var/datum/action/cooldown/bloodsucker/power as anything in subtypesof(/datum/action/cooldown/bloodsucker))
		if(!initial(power.purchasable) || (locate(power) in powers))
			continue
		var/datum/radial_menu_choice/option = new
		option.image = image(initial(power.button_icon), icon_state = initial(power.button_icon_state))
		option.info = "[initial(power.name)] - [span_boldnotice(initial(power.desc))]"
		radial_options[initial(power.name)] = option
		power_by_name[initial(power.name)] = power
	var/choice = "Ancient Mastery"
	if(length(radial_options))
		to_chat(owner.current, span_notice("As you awaken from your slumber, your ancient blood thickens. Select a gift to advance your Rank."))
		choice = show_radial_menu(owner.current, owner.current, radial_options)
		if(!choice || QDELETED(src) || bloodsucker_level_unspent <= 0)
			return
		buy_power(power_by_name[choice])
	to_chat(owner.current, span_notice(choice == "Ancient Mastery" ? "Having mastered all gifts, your ancient blood thickens, empowering your existing abilities!" : "You have unlocked the gift of [choice]!"))
	bloodsucker_level_unspent--
	bloodsucker_level++
	regen_rate += 0.05
	max_blood_volume += 100
	add_punch_bonus(0.5)
	for(var/datum/action/cooldown/bloodsucker/power as anything in powers)
		power.set_level(bloodsucker_level)
	favorite_vassal?.sync_levels()
	if(bloodsucker_level == 4)
		select_reputation(am_fledgling = FALSE)
	to_chat(owner.current, span_notice("You are now a rank [bloodsucker_level] Bloodsucker. Your strength, feed rate, regeneration, maximum blood and powers have all improved!"))
	owner.current.playsound_local(null, 'sound/effects/pope_entry.ogg', 25, TRUE, pressure_affected = FALSE)
	update_hud()
	spend_rank()

/datum/antagonist/bloodsucker/proc/break_masquerade()
	if(broke_masquerade)
		return
	broke_masquerade = TRUE
	owner.current.playsound_local(null, 'sound/bloodsuckers/lunge_warn.ogg', 100, FALSE, pressure_affected = FALSE)
	to_chat(owner.current, span_cult_bold_italic("You have broken the Masquerade! Your Vassals can now be stolen by other Bloodsuckers."))
	antag_hud_name = "masquerade_broken"
	add_team_hud(owner.current)

/datum/antagonist/bloodsucker/proc/fix_masquerade()
	broke_masquerade = FALSE
	masquerade_infractions = 0
	to_chat(owner.current, span_cult_bold_italic("You have re-entered the Masquerade."))
	antag_hud_name = initial(antag_hud_name)
	add_team_hud(owner.current)

/datum/antagonist/bloodsucker/proc/give_masquerade_infraction()
	if(broke_masquerade)
		return
	masquerade_infractions++
	if(masquerade_infractions >= 3)
		break_masquerade()
		return
	to_chat(owner.current, span_cult_bold("You violated the Masquerade! Break it [3 - masquerade_infractions] more times and you will become a criminal to the Bloodsucker's Cause!"))

/datum/antagonist/bloodsucker/proc/on_sol_stage(stage)
	var/mob/living/user = owner.current
	if(!user)
		return
	switch(stage)
		if(SOL_STAGE_WARNING)
			to_chat(user, span_danger("Solar flares will bombard the station with dangerous UV radiation in [round(SSsun.get_sol_time_remaining() / 60, 0.1)] minutes. <b>Prepare to seek cover in a coffin or closet.</b>"))
			user.playsound_local(null, 'sound/bloodsuckers/griffin_3.ogg', 50, TRUE)
		if(SOL_STAGE_FINAL_WARNING)
			message_court(span_userdanger("Solar flares are about to bombard the station! You have [SSsun.get_sol_time_remaining()] seconds to find cover!"), span_danger("In [SSsun.get_sol_time_remaining()] seconds, your master will be at risk of a Solar Flare. Make sure they find cover!"))
			user.playsound_local(null, 'sound/bloodsuckers/griffin_5.ogg', 50, TRUE)
		if(SOL_STAGE_DAY)
			message_court(span_userdanger("Solar flares bombard the station with deadly UV light! Stay in cover for the next [SSsun.get_sol_time_remaining()] seconds or risk Final Death!"), span_userdanger("Solar flares bombard the station with UV light!"))
			user.playsound_local(null, 'sound/ambience/misc/ambimystery.ogg', 75, TRUE)
		if(SOL_STAGE_NIGHT)
			spared_from_sol = FALSE
			user.remove_status_effect(/datum/status_effect/bloodsucker_sol)
			to_chat(user, span_announce("The solar flare has ended, and the daylight danger has passed... for now."))
			user.playsound_local(null, 'sound/ambience/weather/ashstorm/outside/weak_end.ogg', 90, TRUE)
			rank_up()
	update_hud()

/// Sends one message to us and another to our vassals.
/datum/antagonist/bloodsucker/proc/message_court(master_message, vassal_message)
	to_chat(owner.current, master_message)
	for(var/datum/antagonist/vassal/vassal as anything in vassals)
		to_chat(vassal.owner.current, vassal_message)

/datum/antagonist/bloodsucker/proc/free_all_vassals()
	for(var/datum/antagonist/vassal/vassal as anything in vassals.Copy())
		vassal.owner.remove_antag_datum(vassal.type)

/datum/antagonist/bloodsucker/forge_objectives()
	var/optional_type = pick(/datum/objective/bloodsucker/conversion/command, /datum/objective/bloodsucker/conversion/department, /datum/objective/bloodsucker/gourmand)
	for(var/objective_type in list(/datum/objective/bloodsucker/lair, /datum/objective/survive/bloodsucker, optional_type))
		var/datum/objective/objective = new objective_type
		objective.owner = owner
		objectives += objective

/datum/team/vampire_court
	name = "Vampire Court"
	member_name = "vassal"
	show_roundend_report = FALSE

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
