#define TIME_BLOODSUCKER_DAY (60 SECONDS)
#define TIME_BLOODSUCKER_NIGHT (10 MINUTES)
#define TIME_BLOODSUCKER_DAY_WARN (3 MINUTES)
#define TIME_BLOODSUCKER_DAY_FINAL_WARN (1 MINUTES)
#define TIME_BLOODSUCKER_BURN_INTERVAL (5 SECONDS)
#define TIME_BLOODSUCKER_SOL_DELAY (3 MINUTES)

SUBSYSTEM_DEF(sun)
	name = "Sun"
	wait = 1 MINUTES

	var/azimuth = 0 ///clockwise, top-down rotation from 0 (north) to 359
	var/azimuth_mod = 1 ///multiplier against base_rotation
	var/base_rotation = 6 ///base rotation in degrees per fire

	var/sol_active = FALSE
	var/sol_next_transition = 0
	var/sol_warn_stage = 0
	var/list/datum/weakref/tracked_bloodsuckers = list()
	var/list/datum/weakref/tracked_vassals = list()
	var/list/sol_timers = list()
	var/sol_tick_timer_id

/datum/controller/subsystem/sun/Initialize()
	azimuth = rand(0, 359)
	azimuth_mod = round(rand(50, 200)/100, 0.01) // 50% - 200% of standard rotation
	if(prob(50))
		azimuth_mod *= -1
	return SS_INIT_SUCCESS

/datum/controller/subsystem/sun/fire(resumed = FALSE)
	azimuth += azimuth_mod * base_rotation
	azimuth = round(azimuth, 0.01)
	if(azimuth >= 360)
		azimuth -= 360
	if(azimuth < 0)
		azimuth += 360
	complete_movement()
	if(length(tracked_bloodsuckers))
		process_sol()

/datum/controller/subsystem/sun/proc/complete_movement()
	SEND_SIGNAL(src, COMSIG_SUN_MOVED, azimuth)

/datum/controller/subsystem/sun/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == NAMEOF(src, azimuth))
		complete_movement()

/datum/controller/subsystem/sun/proc/add_tracked_ref(list/datum/weakref/ref_list, datum/target)
	var/datum/weakref/target_ref = WEAKREF(target)
	if(!target_ref)
		return
	var/already_tracked = FALSE
	for(var/i = length(ref_list); i >= 1; i--)
		var/datum/weakref/ref = ref_list[i]
		var/datum/resolved = ref?.resolve()
		if(QDELETED(resolved))
			ref_list.Cut(i, i + 1)
			continue
		if(resolved == target)
			already_tracked = TRUE
	if(!already_tracked)
		ref_list += target_ref

/datum/controller/subsystem/sun/proc/remove_tracked_ref(list/datum/weakref/ref_list, datum/target)
	for(var/i = length(ref_list); i >= 1; i--)
		var/datum/weakref/ref = ref_list[i]
		var/datum/resolved = ref?.resolve()
		if(QDELETED(resolved) || resolved == target || IS_WEAKREF_OF(target, ref))
			ref_list.Cut(i, i + 1)

/datum/controller/subsystem/sun/proc/resolve_tracked(list/datum/weakref/ref_list)
	var/list/resolved_datums = list()
	for(var/i = length(ref_list); i >= 1; i--)
		var/datum/weakref/ref = ref_list[i]
		var/datum/resolved = ref?.resolve()
		if(QDELETED(resolved))
			ref_list.Cut(i, i + 1)
			continue
		resolved_datums += resolved
	return resolved_datums

/datum/controller/subsystem/sun/proc/register_bloodsucker(datum/antagonist/bloodsucker/vamp)
	if(QDELETED(vamp))
		return
	add_tracked_ref(tracked_bloodsuckers, vamp)
	if(!sol_active && !sol_next_transition && length(tracked_bloodsuckers))
		sol_next_transition = world.time + TIME_BLOODSUCKER_NIGHT
		sol_warn_stage = 0
		message_admins("New Sol has been created due to Bloodsucker assignment.")

/datum/controller/subsystem/sun/proc/unregister_bloodsucker(datum/antagonist/bloodsucker/vamp)
	remove_tracked_ref(tracked_bloodsuckers, vamp)
	if(!length(tracked_bloodsuckers) && (sol_active || sol_next_transition))
		var/was_sol_active = sol_active
		reset_sol()
		message_admins("Sol has been deleted due to the lack of Bloodsuckers")
		if(was_sol_active && !QDELETED(vamp))
			vamp.clear_sol_state()

/datum/controller/subsystem/sun/proc/register_vassal(datum/antagonist/vassal/vassal)
	if(QDELETED(vassal))
		return
	add_tracked_ref(tracked_vassals, vassal)

/datum/controller/subsystem/sun/proc/unregister_vassal(datum/antagonist/vassal/vassal)
	remove_tracked_ref(tracked_vassals, vassal)

/datum/controller/subsystem/sun/proc/get_sol_time_remaining()
	return sol_next_transition ? max(0, round((sol_next_transition - world.time) / (1 SECONDS), 1)) : 0

/datum/controller/subsystem/sun/proc/process_sol()
	if(!length(resolve_tracked(tracked_bloodsuckers)))
		reset_sol()
		return
	if(sol_active)
		return
	var/remaining = sol_next_transition - world.time
	if(remaining <= TIME_BLOODSUCKER_DAY_WARN + wait && sol_warn_stage < 1)
		sol_warn_stage = 1
		sol_timers += addtimer(CALLBACK(src, PROC_REF(send_sol_first_warning)), max(0, remaining - TIME_BLOODSUCKER_DAY_WARN), TIMER_STOPPABLE)
	if(remaining <= TIME_BLOODSUCKER_DAY_FINAL_WARN + wait && sol_warn_stage < 2)
		sol_warn_stage = 2
		sol_timers += addtimer(CALLBACK(src, PROC_REF(send_sol_final_warning)), max(0, remaining - TIME_BLOODSUCKER_DAY_FINAL_WARN), TIMER_STOPPABLE)

/datum/controller/subsystem/sun/proc/send_sol_first_warning()
	if(sol_active)
		return
	var/list/active_vamps = resolve_tracked(tracked_bloodsuckers)
	if(!length(active_vamps))
		reset_sol()
		return
	for(var/datum/antagonist/bloodsucker/vamp as anything in active_vamps)
		if(!QDELETED(vamp))
			vamp.sol_near_start()
	warn_daylight(
		danger_level = DANGER_LEVEL_FIRST_WARNING,
		vampire_warning_message = span_danger("Solar Flares will bombard the station with dangerous UV radiation in [DisplayTimeText(TIME_BLOODSUCKER_DAY_WARN)]. <b>Prepare to seek cover in a coffin or closet.</b>"),
	)

/datum/controller/subsystem/sun/proc/send_sol_final_warning()
	if(sol_active)
		return
	if(!length(resolve_tracked(tracked_bloodsuckers)))
		reset_sol()
		return
	message_admins("BLOODSUCKER NOTICE: Daylight beginning in [DisplayTimeText(TIME_BLOODSUCKER_DAY_FINAL_WARN)].")
	warn_daylight(
		danger_level = DANGER_LEVEL_SECOND_WARNING,
		vampire_warning_message = span_userdanger("Solar Flares are about to bombard the station! You have [DisplayTimeText(TIME_BLOODSUCKER_DAY_FINAL_WARN)] to find cover!"),
		vassal_warning_message = span_danger("In [DisplayTimeText(TIME_BLOODSUCKER_DAY_FINAL_WARN)], your master will be at risk of a Solar Flare. Make sure they find cover!"),
	)
	var/remaining = max(0, sol_next_transition - world.time)
	if(remaining > TIME_BLOODSUCKER_BURN_INTERVAL)
		sol_timers += addtimer(CALLBACK(src, PROC_REF(send_sol_imminent_warning)), remaining - TIME_BLOODSUCKER_BURN_INTERVAL, TIMER_STOPPABLE)
	sol_timers += addtimer(CALLBACK(src, PROC_REF(start_sol)), remaining, TIMER_STOPPABLE)

/datum/controller/subsystem/sun/proc/send_sol_imminent_warning()
	if(sol_active)
		return
	if(!length(resolve_tracked(tracked_bloodsuckers)))
		reset_sol()
		return
	warn_daylight(
		danger_level = DANGER_LEVEL_THIRD_WARNING,
		vampire_warning_message = span_userdanger("Seek cover, for Sol rises!"),
	)

/datum/controller/subsystem/sun/proc/start_sol()
	if(sol_active)
		return
	if(!length(resolve_tracked(tracked_bloodsuckers)))
		reset_sol()
		return
	clear_sol_timers()
	sol_active = TRUE
	sol_next_transition = world.time + TIME_BLOODSUCKER_DAY
	message_admins("BLOODSUCKER NOTICE: Daylight Beginning (Lasts for [DisplayTimeText(TIME_BLOODSUCKER_DAY)])")
	warn_daylight(
		danger_level = DANGER_LEVEL_SOL_ROSE,
		vampire_warning_message = span_userdanger("Solar flares bombard the station with deadly UV light! Stay in cover for the next [DisplayTimeText(TIME_BLOODSUCKER_DAY)] or risk Final Death!"),
		vassal_warning_message = span_userdanger("Solar flares bombard the station with UV light!"),
	)
	sol_timers += addtimer(CALLBACK(src, PROC_REF(grant_sol_xp)), TIME_BLOODSUCKER_DAY * 0.5, TIMER_STOPPABLE)
	sol_timers += addtimer(CALLBACK(src, PROC_REF(end_sol)), TIME_BLOODSUCKER_DAY, TIMER_STOPPABLE)
	tick_sol()

/datum/controller/subsystem/sun/proc/tick_sol()
	sol_tick_timer_id = null
	if(!sol_active)
		return
	var/list/active_vamps = resolve_tracked(tracked_bloodsuckers)
	if(!length(active_vamps))
		reset_sol()
		return
	for(var/datum/antagonist/bloodsucker/vamp as anything in active_vamps)
		if(!QDELETED(vamp))
			vamp.handle_sol()
	if(sol_active && length(tracked_bloodsuckers))
		sol_tick_timer_id = addtimer(CALLBACK(src, PROC_REF(tick_sol)), 1 SECONDS, TIMER_STOPPABLE)

/datum/controller/subsystem/sun/proc/grant_sol_xp()
	if(!sol_active)
		return
	for(var/datum/antagonist/bloodsucker/vamp as anything in resolve_tracked(tracked_bloodsuckers))
		if(!QDELETED(vamp))
			vamp.sol_rank_up()

/datum/controller/subsystem/sun/proc/end_sol()
	if(!sol_active)
		return
	clear_sol_timers()
	sol_active = FALSE
	sol_warn_stage = 0
	var/next_night = round(rand(TIME_BLOODSUCKER_NIGHT - TIME_BLOODSUCKER_SOL_DELAY, TIME_BLOODSUCKER_NIGHT + TIME_BLOODSUCKER_SOL_DELAY), 1 SECONDS)
	sol_next_transition = world.time + next_night
	message_admins("BLOODSUCKER NOTICE: Daylight Ended. Resetting to Night (Lasts for [DisplayTimeText(next_night)])")
	for(var/datum/antagonist/bloodsucker/vamp as anything in resolve_tracked(tracked_bloodsuckers))
		if(!QDELETED(vamp))
			vamp.on_sol_end()
	warn_daylight(
		danger_level = DANGER_LEVEL_SOL_ENDED,
		vampire_warning_message = span_announce("The solar flare has ended, and the daylight danger has passed... for now."),
		vassal_warning_message = span_announce("The solar flare has ended, and the daylight danger has passed... for now."),
	)

/datum/controller/subsystem/sun/proc/warn_daylight(danger_level, vampire_warning_message, vassal_warning_message)
	for(var/datum/antagonist/bloodsucker/vamp as anything in resolve_tracked(tracked_bloodsuckers))
		if(!QDELETED(vamp))
			vamp.give_warning(danger_level, vampire_warning_message, vassal_warning_message)
	for(var/datum/antagonist/vassal/vassal as anything in resolve_tracked(tracked_vassals))
		if(!QDELETED(vassal))
			vassal.give_warning(danger_level, vampire_warning_message, vassal_warning_message)

/datum/controller/subsystem/sun/proc/clear_sol_timers()
	for(var/timer_id in sol_timers)
		deltimer(timer_id)
	sol_timers.Cut()
	if(sol_tick_timer_id)
		deltimer(sol_tick_timer_id)
		sol_tick_timer_id = null

/datum/controller/subsystem/sun/proc/reset_sol()
	clear_sol_timers()
	sol_active = FALSE
	sol_next_transition = 0
	sol_warn_stage = 0

#undef TIME_BLOODSUCKER_DAY
#undef TIME_BLOODSUCKER_NIGHT
#undef TIME_BLOODSUCKER_DAY_WARN
#undef TIME_BLOODSUCKER_DAY_FINAL_WARN
#undef TIME_BLOODSUCKER_BURN_INTERVAL
#undef TIME_BLOODSUCKER_SOL_DELAY
