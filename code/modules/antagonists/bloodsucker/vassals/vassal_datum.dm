/datum/antagonist/vassal
	name = "\improper Vassal"
	roundend_category = "vassals"
	antagpanel_category = "Bloodsucker"
	jobban_flag = ROLE_BLOODSUCKER
	antag_hud_name = "vassal"
	show_in_roundend = FALSE
	hud_icon = 'icons/bloodsuckers/bloodsucker_icons.dmi'
	var/datum/antagonist/bloodsucker/master
	var/list/datum/action/cooldown/bloodsucker/powers = list()
	/// Factions we only have because of our master, taken back when we are freed.
	var/list/gained_factions

/datum/antagonist/vassal/can_be_owned(datum/mind/new_owner)
	return ..() && !is_vassal_banned(new_owner || owner)

/// Minds that can never be vassalized.
/proc/is_vassal_banned(datum/mind/tested)
	// Mindshields only make the victim agree first, see get_vassalization_status().
	if(HAS_TRAIT_NOT_FROM(tested.current, TRAIT_UNCONVERTABLE, IMPLANT_TRAIT) || HAS_TRAIT(tested, TRAIT_UNCONVERTABLE))
		return TRUE
	for(var/datum/antagonist/antag as anything in tested.antag_datums)
		if(is_type_in_list(antag, list(/datum/antagonist/bloodsucker, /datum/antagonist/changeling, /datum/antagonist/cult)))
			return TRUE
	return FALSE

/datum/antagonist/vassal/get_team()
	return master?.court

/datum/antagonist/vassal/on_gain()
	master.vassals += src
	master.court.add_member(owner)
	master.select_title()
	var/list/old_factions = owner.current.get_faction()
	owner.enslave_mind_to_creator(master.owner.current)
	var/list/new_factions = owner.current.get_faction()
	gained_factions = new_factions?.Copy()
	gained_factions?.Remove(old_factions)
	for(var/obj/item/implant/mindshield/shield in owner.current.implants)
		shield.removed(owner.current, silent = TRUE)
		qdel(shield)
	grant_power(/datum/action/cooldown/bloodsucker/recuperate)
	var/datum/objective/protect/nonhuman/protect = new
	protect.owner = owner
	protect.target = master.owner
	protect.update_explanation_text()
	objectives += protect
	var/mob/living/master_mob = master.owner.current
	var/datum/component/mind_linker/blood_bond/blood_bond = master_mob.LoadComponent(/datum/component/mind_linker/blood_bond, "Blood Bond", "#B5002E")
	blood_bond.link_mob(owner.current)
	return ..()

/datum/antagonist/vassal/on_removal()
	if(master)
		master.vassals -= src
		master.court?.remove_member(owner)
		var/datum/component/mind_linker/blood_bond/blood_bond = master.owner.current?.GetComponent(/datum/component/mind_linker/blood_bond)
		blood_bond?.unlink_mob(owner.current)
		// No one left to talk to.
		if(!length(master.vassals))
			qdel(blood_bond)
	// Undoes enslave_mind_to_creator(). Allies are stored as refs, so this works even if our master's body is gone.
	owner.current?.remove_faction(gained_factions)
	owner.current?.remove_ally(owner.enslaved_to?.reference)
	owner.enslaved_to = null
	QDEL_LIST(powers)
	return ..()

/datum/antagonist/vassal/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/user = mob_override || owner.current
	RegisterSignal(user, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	user.grant_all_languages(UNDERSTOOD_LANGUAGE, grant_omnitongue = FALSE, source = LANGUAGE_BLOODSUCKER)
	user.grant_language(/datum/language/vampiric, source = LANGUAGE_BLOODSUCKER)
	user.apply_status_effect(/datum/status_effect/agent_pinpointer/vassal)
	add_team_hud(user)

/datum/antagonist/vassal/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/user = mob_override || owner.current
	UnregisterSignal(user, COMSIG_ATOM_EXAMINE)
	user.remove_all_languages(LANGUAGE_BLOODSUCKER)
	user.remove_status_effect(/datum/status_effect/agent_pinpointer/vassal)

/datum/antagonist/vassal/proc/grant_power(power_type)
	var/datum/action/cooldown/bloodsucker/power = new power_type(owner)
	powers += power
	power.Grant(owner.current)
	return power

/datum/antagonist/vassal/antag_panel_data()
	return "Master: [master?.owner.name || "None"]"

/datum/antagonist/vassal/pre_mindshield(mob/implanter, mob/living/mob_override)
	return COMPONENT_MINDSHIELD_PASSED

/datum/antagonist/vassal/on_mindshield(mob/implanter, mob/living/mob_override)
	owner.current.log_message("has been deconverted from Vassalization by [implanter]!", LOG_ATTACK, color = "#960000")
	owner.remove_antag_datum(type)
	return COMPONENT_MINDSHIELD_DECONVERTED

/// Bloodsuckers and vassals can tell whose mark a vassal bears.
/datum/antagonist/vassal/proc/on_examine(mob/living/source, mob/examiner, list/examine_text)
	SIGNAL_HANDLER
	var/datum/antagonist/vassal/examiner_vassal = IS_VASSAL(examiner)
	var/is_master = examiner.mind == master.owner
	var/shares_master = examiner_vassal?.master == master
	var/mark
	if(is_master)
		mark = "[source.p_They()] bear[source.p_s()] YOUR mark!"
	else if(shares_master)
		mark = "[source.p_They()] bear[source.p_s()] the mark of your Master."
	else if(IS_BLOODSUCKER(examiner))
		mark = "[source.p_They()] bear[source.p_s()] the mark of <b>[master.get_full_name()]</b>[master.broke_masquerade ? ", who has broken the Masquerade" : ""]."
	else if(examiner_vassal)
		mark = "[source.p_They()] bear[source.p_s()] the mark of another Bloodsucker."
	if(mark)
		examine_text += "[icon2html('icons/bloodsuckers/vampiric.dmi', examiner, is_master || shares_master ? "vassal" : "vassal_grey")] [span_warning(mark)]"

/datum/antagonist/vassal/greet()
	. = ..()
	var/mob/living/master_mob = master.owner.current
	to_chat(owner, span_userdanger("You are now the mortal servant of [master_mob], a Bloodsucker!"))
	to_chat(owner, span_boldannounce("The power of [master_mob.p_their()] immortal blood compels you to obey [master_mob.p_them()] in all things, even offering your own life to prolong theirs.\n\
		You are not required to obey any other Bloodsucker, for only [master_mob] is your master."))
	owner.current.playsound_local(null, 'sound/effects/magic/mutate.ogg', 100, FALSE, pressure_affected = FALSE)
	antag_memory += "You, becoming the mortal servant of <b>[master_mob]</b>, a bloodsucking vampire!<br>"
	to_chat(master.owner, span_userdanger("[owner.current] has become addicted to your immortal blood. [owner.current.p_They()] [owner.current.p_are()] now your undying servant!"))
	master_mob.playsound_local(null, 'sound/effects/magic/mutate.ogg', 100, FALSE, pressure_affected = FALSE)

/datum/antagonist/vassal/farewell()
	owner.current.visible_message(
		span_deconversion_message("[owner.current]'s eyes dart feverishly from side to side, and then stop. [owner.current.p_They()] seem[owner.current.p_s()] calm, like [owner.current.p_they()] [owner.current.p_have()] regained some lost part of [owner.current.p_them()]self."),
		span_deconversion_message("With a snap, you are no longer enslaved to [master.owner]! You breathe in heavily, having regained your free will."))
	owner.current.playsound_local(null, 'sound/effects/magic/mutate.ogg', 100, FALSE, pressure_affected = FALSE)
	to_chat(master.owner, span_cult_bold("You feel the bond with your vassal [owner.current] has somehow been broken!"))

/datum/antagonist/vassal/admin_add(datum/mind/new_owner, mob/admin)
	var/list/datum/mind/vampires = list()
	for(var/datum/antagonist/bloodsucker/vamp in GLOB.antagonists)
		if(vamp.owner?.current && !vamp.final_dead)
			vampires += vamp.owner
	var/datum/mind/choice = tgui_input_list(admin, "Which bloodsucker should this vassal belong to?", "Bloodsucker", vampires)
	if(!choice || QDELETED(new_owner) || QDELETED(admin))
		return
	master = choice.has_antag_datum(/datum/antagonist/bloodsucker)
	new_owner.add_antag_datum(src)
	log_admin("[key_name(admin)] turned [key_name(new_owner)] into a vassal of [key_name(choice)].")
	message_admins("[key_name_admin(admin)] turned [key_name_admin(new_owner)] into a vassal of [key_name_admin(choice)].")

/// Gets Brawn, levels with the master and cannot be mindshielded.
/datum/antagonist/vassal/favorite
	name = "\improper Favorite Vassal"
	show_in_antagpanel = FALSE
	antag_hud_name = "vassal6"

/datum/antagonist/vassal/favorite/on_gain()
	. = ..()
	master.favorite_vassal = src
	grant_power(/datum/action/cooldown/bloodsucker/brawn)
	sync_levels()

/datum/antagonist/vassal/favorite/on_removal()
	if(master?.favorite_vassal == src)
		master.favorite_vassal = null
	return ..()

/datum/antagonist/vassal/favorite/pre_mindshield(mob/implanter, mob/living/mob_override)
	return COMPONENT_MINDSHIELD_RESISTED

/datum/antagonist/vassal/favorite/proc/sync_levels()
	for(var/datum/action/cooldown/bloodsucker/power as anything in powers)
		power.set_level(master.bloodsucker_level)

/// Kept apart from other mind links, so it never takes over one our master already has, like a slimeperson's.
/datum/component/mind_linker/blood_bond

/// Always points to the master.
/datum/status_effect/agent_pinpointer/vassal
	id = "vassal_pinpointer"
	alert_type = /atom/movable/screen/alert/status_effect/agent_pinpointer/vassal
	minimum_range = 5
	tick_interval = 2 SECONDS
	duration = STATUS_EFFECT_PERMANENT
	range_fuzz_factor = 0

/datum/status_effect/agent_pinpointer/vassal/scan_for_target()
	var/datum/antagonist/vassal/vassal = IS_VASSAL(owner)
	scan_target = vassal?.master?.owner.current

/atom/movable/screen/alert/status_effect/agent_pinpointer/vassal
	name = "Blood Bond"
	desc = "You always know where your master is."

/// Most vassals we can have at once, scaling with population.
/datum/antagonist/bloodsucker/proc/get_max_vassals()
	var/players = length(GLOB.joined_player_list)
	return players <= 20 ? 3 : (players <= 30 ? 5 : 8)

/// Whether we can take another vassal, letting go of a dead one if we have to.
/datum/antagonist/bloodsucker/proc/has_vassal_room()
	return length(vassals) < get_max_vassals() || !isnull(get_dead_vassal())

/// Returns a dead vassal that can make room for a new one. The Favorite is only picked if no one else is dead.
/datum/antagonist/bloodsucker/proc/get_dead_vassal()
	for(var/datum/antagonist/vassal/vassal as anything in vassals)
		var/mob/living/body = vassal.owner.current
		if(!QDELETED(body) && body.stat != DEAD)
			continue
		if(vassal != favorite_vassal)
			return vassal
		. = vassal

/// Whether the target can be vassalized, and if they have to agree to it first.
/datum/antagonist/bloodsucker/proc/get_vassalization_status(mob/living/target)
	if(!target.mind || !target.client || is_vassal_banned(target.mind))
		return VASSALIZATION_BANNED
	var/datum/antagonist/vassal/vassal = IS_VASSAL(target)
	if(vassal && (vassal.master == src || !vassal.master.broke_masquerade))
		return VASSALIZATION_BANNED
	if(length(target.mind.antag_datums) || HAS_TRAIT(target, TRAIT_MINDSHIELD))
		return VASSALIZATION_VOLUNTARY
	return VASSALIZATION_ALLOWED

/// Turns the target into our vassal, stealing them if their master broke the Masquerade.
/datum/antagonist/bloodsucker/proc/make_vassal(mob/living/target)
	if(!has_vassal_room())
		to_chat(owner.current, span_danger("You are already at your maximum amount of vassals!"))
		return FALSE
	var/datum/antagonist/vassal/replaced = length(vassals) >= get_max_vassals() ? get_dead_vassal() : null
	target.mind.remove_antag_datum(/datum/antagonist/vassal)
	var/datum/antagonist/vassal/vassal = new
	vassal.master = src
	if(!target.mind.add_antag_datum(vassal))
		return FALSE
	if(replaced)
		to_chat(owner.current, span_warning("Your bond with the late [replaced.owner.name] fades to make room for another."))
		replaced.silent = TRUE
		replaced.owner.remove_antag_datum(replaced.type)
	message_admins("[ADMIN_LOOKUPFLW(target)] has become a vassal of [ADMIN_LOOKUPFLW(owner.current)].")
	return TRUE

/// Elevates one of our vassals to Favorite for blood.
/datum/antagonist/bloodsucker/proc/try_make_favorite(datum/antagonist/vassal/vassal)
	var/mob/living/user = owner.current
	if(favorite_vassal)
		to_chat(user, span_notice("You already have a Favorite Vassal."))
		return
	if(!(vassal.owner.current.mob_biotypes & MOB_ORGANIC) || user.get_blood_volume() < 150)
		to_chat(user, span_warning("You need 150 blood and an organic vassal to elevate them!"))
		return
	if(tgui_alert(user, "Elevate [vassal.owner.current] to Favorite Vassal? (Costs 150 blood)", "Elevate Vassal", list("Yes", "No")) != "Yes")
		return
	if(QDELETED(user) || QDELETED(vassal) || favorite_vassal || user.get_blood_volume() < 150)
		return
	user.adjust_blood_volume(-150)
	var/datum/mind/vassal_mind = vassal.owner
	vassal.silent = TRUE
	vassal_mind.remove_antag_datum(vassal.type)
	var/datum/antagonist/vassal/favorite/favorite = new
	favorite.master = src
	favorite.silent = TRUE
	vassal_mind.add_antag_datum(favorite)
	favorite.silent = FALSE
	to_chat(user, span_danger("You have turned [vassal_mind.current] into your Favorite Vassal! They will no longer be deconverted upon Mindshielding!"))
	to_chat(vassal_mind, span_notice("As Blood drips over your body, you feel closer to your Master... You are now the Favorite Vassal!"))
