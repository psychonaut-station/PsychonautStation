#define FORMAT_BLOODSUCKER_HUD_TEXT(valuecolor, value) MAPTEXT("<div align='center' valign='middle' style='position:relative; top:0px; left:6px'><font color='[valuecolor]'>[value]</font></div>")
/// Sits in the dark box under the sun, leaving the NIGHT/DAY label visible.
#define FORMAT_BLOODSUCKER_SUNLIGHT_TEXT(valuecolor, value) MAPTEXT("<div align='center' valign='bottom' style='position:relative; top:0px; left:6px'><font color='[valuecolor]'>[value]</font></div>")

/datum/antagonist/bloodsucker/proc/on_hud_created(mob/living/source)
	SIGNAL_HANDLER
	var/datum/hud/hud = source.hud_used
	if(!hud.screen_objects[HUD_MOB_BLOOD_LEVEL])
		hud.add_screen_object(/atom/movable/screen/blood_level, HUD_MOB_BLOOD_LEVEL, HUD_GROUP_INFO, update_screen = TRUE)
	hud.add_screen_object(/atom/movable/screen/bloodsucker/rank_counter, HUD_BLOODSUCKER_RANK, HUD_GROUP_INFO, update_screen = TRUE)
	hud.add_screen_object(/atom/movable/screen/bloodsucker/sunlight_counter, HUD_BLOODSUCKER_SUNLIGHT, HUD_GROUP_INFO, update_screen = TRUE)
	UnregisterSignal(source, COMSIG_MOB_HUD_CREATED)
	update_hud()

/datum/antagonist/bloodsucker/proc/update_hud()
	var/datum/hud/hud = owner.current?.hud_used
	if(!hud)
		return
	var/atom/movable/screen/bloodsucker/rank_display = hud.screen_objects[HUD_BLOODSUCKER_RANK]
	rank_display?.set_display(bloodsucker_level_unspent > 0 ? "rank_up" : "rank", FORMAT_BLOODSUCKER_HUD_TEXT("#FFDDDD", bloodsucker_level))
	var/atom/movable/screen/bloodsucker/sunlight_display = hud.screen_objects[HUD_BLOODSUCKER_SUNLIGHT]
	if(!sunlight_display)
		return
	var/seconds_left = SSsun.get_sol_time_remaining()
	var/valuecolor = "#FFFFFF"
	var/state = "sunlight_night"
	if(SSsun.sol_active)
		valuecolor = "#FF5555"
		state = "sunlight_day"
	else if(seconds_left <= 30)
		valuecolor = "#FFCCCC"
		state = "sunlight_30"
	else if(seconds_left <= 60)
		valuecolor = "#FFE6CC"
		state = "sunlight_60"
	else if(seconds_left <= 90)
		valuecolor = "#FFFFCC"
		state = "sunlight_90"
	sunlight_display.set_display(state, FORMAT_BLOODSUCKER_SUNLIGHT_TEXT(valuecolor, seconds_left >= 60 ? "[round(seconds_left / 60, 1)] m" : "[seconds_left] s"))

/atom/movable/screen/bloodsucker
	icon = 'icons/bloodsuckers/actions_bloodsucker.dmi'

/// Only touches the appearance when something actually changed.
/atom/movable/screen/bloodsucker/proc/set_display(new_icon_state, new_maptext)
	if(icon_state != new_icon_state)
		icon_state = new_icon_state
	if(maptext != new_maptext)
		maptext = new_maptext

/atom/movable/screen/bloodsucker/rank_counter
	name = "Bloodsucker Rank"
	icon_state = "rank"
	screen_loc = "WEST:6,CENTER-1:-2"

/atom/movable/screen/bloodsucker/rank_counter/Click()
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(usr)
	if(!vamp)
		return
	if(vamp.bloodsucker_level_unspent <= 0)
		to_chat(usr, span_notice("You are currently Rank [vamp.bloodsucker_level]. You have no unspent Ranks."))
	else if(!vamp.coffin || usr.loc != vamp.coffin)
		to_chat(usr, span_notice("You have [vamp.bloodsucker_level_unspent] unspent Rank\s! Awaken from your claimed coffin to thicken your blood and embrace new power."))
	else
		INVOKE_ASYNC(vamp, TYPE_PROC_REF(/datum/antagonist/bloodsucker, spend_rank))

/atom/movable/screen/bloodsucker/sunlight_counter
	name = "Solar Flare Timer"
	icon_state = "sunlight_night"
	screen_loc = "WEST:6,CENTER+1:-2"

#undef FORMAT_BLOODSUCKER_HUD_TEXT
#undef FORMAT_BLOODSUCKER_SUNLIGHT_TEXT
