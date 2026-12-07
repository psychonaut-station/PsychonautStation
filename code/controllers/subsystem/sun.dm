SUBSYSTEM_DEF(sun)
	name = "Sun"
	wait = 1 MINUTES

	var/azimuth = 0 ///clockwise, top-down rotation from 0 (north) to 359
	var/azimuth_mod = 1 ///multiplier against base_rotation
	var/base_rotation = 6 ///base rotation in degrees per fire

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

/datum/controller/subsystem/sun/proc/complete_movement()
	SEND_SIGNAL(src, COMSIG_SUN_MOVED, azimuth)

/datum/controller/subsystem/sun/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == NAMEOF(src, azimuth))
		complete_movement()

// Sol: the bloodsucker day/night cycle. Only runs while there are bloodsuckers.
#define SOL_DAY_LENGTH (1 MINUTES)
#define SOL_NIGHT_LENGTH (10 MINUTES)
#define SOL_NIGHT_VARIANCE (3 MINUTES)
#define SOL_WARNING_TIME (3 MINUTES)
#define SOL_FINAL_WARNING_TIME (1 MINUTES)

/datum/controller/subsystem/sun
	/// Bloodsuckers notified about Sol.
	var/list/datum/antagonist/bloodsucker/bloodsuckers = list()
	/// Current SOL_STAGE_* define.
	var/sol_stage = SOL_STAGE_NIGHT
	/// Whether it is currently day and bloodsuckers are burning.
	var/sol_active = FALSE
	/// world.time when the next day starts, or the current day ends.
	var/sol_next_transition = 0
	var/sol_timer

/datum/controller/subsystem/sun/proc/add_bloodsucker(datum/antagonist/bloodsucker/vamp)
	bloodsuckers |= vamp
	if(!sol_timer)
		set_sol_stage(SOL_STAGE_NIGHT, silent = TRUE)

/datum/controller/subsystem/sun/proc/remove_bloodsucker(datum/antagonist/bloodsucker/vamp)
	bloodsuckers -= vamp
	if(length(bloodsuckers))
		return
	deltimer(sol_timer)
	sol_timer = null
	sol_active = FALSE
	sol_stage = SOL_STAGE_NIGHT

/// Seconds until the next day starts, or until the current day ends.
/datum/controller/subsystem/sun/proc/get_sol_time_remaining()
	return max(0, round((sol_next_transition - world.time) / (1 SECONDS)))

/datum/controller/subsystem/sun/proc/set_sol_stage(stage, silent = FALSE)
	sol_stage = stage
	var/next_stage_in
	switch(stage)
		if(SOL_STAGE_NIGHT)
			sol_active = FALSE
			var/night_length = rand(SOL_NIGHT_LENGTH - SOL_NIGHT_VARIANCE, SOL_NIGHT_LENGTH + SOL_NIGHT_VARIANCE)
			sol_next_transition = world.time + night_length
			next_stage_in = night_length - SOL_WARNING_TIME
		if(SOL_STAGE_WARNING)
			next_stage_in = SOL_WARNING_TIME - SOL_FINAL_WARNING_TIME
		if(SOL_STAGE_FINAL_WARNING)
			next_stage_in = SOL_FINAL_WARNING_TIME
		if(SOL_STAGE_DAY)
			sol_active = TRUE
			sol_next_transition = world.time + SOL_DAY_LENGTH
			next_stage_in = SOL_DAY_LENGTH
			message_admins("BLOODSUCKER NOTICE: Sol has risen for [DisplayTimeText(SOL_DAY_LENGTH)].")
	sol_timer = addtimer(CALLBACK(src, PROC_REF(set_sol_stage), (stage + 1) % 4), next_stage_in, TIMER_STOPPABLE)
	if(silent)
		return
	for(var/datum/antagonist/bloodsucker/vamp as anything in bloodsuckers)
		vamp.on_sol_stage(stage)

#undef SOL_DAY_LENGTH
#undef SOL_NIGHT_LENGTH
#undef SOL_NIGHT_VARIANCE
#undef SOL_WARNING_TIME
#undef SOL_FINAL_WARNING_TIME
