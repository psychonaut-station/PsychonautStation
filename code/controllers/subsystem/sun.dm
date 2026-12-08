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
	update_sol(silent = TRUE)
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
	update_sol()

/datum/controller/subsystem/sun/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == NAMEOF(src, azimuth))
		complete_movement()

// Sol: the bloodsucker day/night cycle, driven by azimuth.
/// Degrees of sun rotation per full Sol cycle (4 cycles per 360 degree orbit).
#define SOL_CYCLE_ARC 90
/// Width of each pre-day/day stage in degrees (>= max step of 12 degrees so no stage is skipped).
#define SOL_DAY_ARC 12
#define SOL_FINAL_WARNING_ARC 12
#define SOL_WARNING_ARC 12
#define SOL_DAY_START (SOL_CYCLE_ARC - SOL_DAY_ARC)
#define SOL_FINAL_WARNING_START (SOL_DAY_START - SOL_FINAL_WARNING_ARC)
#define SOL_WARNING_START (SOL_FINAL_WARNING_START - SOL_WARNING_ARC)

/datum/controller/subsystem/sun
	/// Bloodsuckers notified about Sol.
	var/list/datum/antagonist/bloodsucker/bloodsuckers = list()
	/// Current SOL_STAGE_* define, derived from azimuth.
	var/sol_stage = SOL_STAGE_NIGHT
	/// Whether it is currently day and bloodsuckers are burning.
	var/sol_active = FALSE

/datum/controller/subsystem/sun/proc/add_bloodsucker(datum/antagonist/bloodsucker/vamp)
	bloodsuckers |= vamp

/datum/controller/subsystem/sun/proc/remove_bloodsucker(datum/antagonist/bloodsucker/vamp)
	bloodsuckers -= vamp

/// Progress in [0, SOL_CYCLE_ARC) along the sun's direction of travel.
/datum/controller/subsystem/sun/proc/get_sol_phase()
	var/normalized = ((azimuth % 360) + 360) % 360
	var/oriented = azimuth_mod < 0 ? (360 - normalized) : normalized
	return oriented % SOL_CYCLE_ARC

/datum/controller/subsystem/sun/proc/get_sol_stage()
	var/phase = get_sol_phase()
	if(phase >= SOL_DAY_START)
		return SOL_STAGE_DAY
	if(phase >= SOL_FINAL_WARNING_START)
		return SOL_STAGE_FINAL_WARNING
	if(phase >= SOL_WARNING_START)
		return SOL_STAGE_WARNING
	return SOL_STAGE_NIGHT

/// Seconds until the next day starts, or until the current day ends.
/datum/controller/subsystem/sun/proc/get_sol_time_remaining()
	var/step = abs(azimuth_mod * base_rotation)
	if(step <= 0)
		return 0
	var/phase = get_sol_phase()
	var/degrees_left = sol_active ? (SOL_CYCLE_ARC - phase) : (SOL_DAY_START - phase)
	var/ticks_left = ROUND_UP(degrees_left / step)
	var/time_to_next_tick = state == SS_RUNNING ? wait : max(0, next_fire - world.time)
	return max(0, round((time_to_next_tick + max(0, ticks_left - 1) * wait) / (1 SECONDS)))

/datum/controller/subsystem/sun/proc/update_sol(silent = FALSE)
	var/new_stage = get_sol_stage()
	sol_active = (new_stage == SOL_STAGE_DAY)
	if(new_stage == sol_stage)
		return
	sol_stage = new_stage
	if(silent || !length(bloodsuckers))
		return
	if(sol_stage == SOL_STAGE_DAY)
		message_admins("BLOODSUCKER NOTICE: Sol has risen for [DisplayTimeText(get_sol_time_remaining() * (1 SECONDS))].")
	for(var/datum/antagonist/bloodsucker/vamp as anything in bloodsuckers)
		vamp.on_sol_stage(sol_stage)

#undef SOL_CYCLE_ARC
#undef SOL_DAY_ARC
#undef SOL_FINAL_WARNING_ARC
#undef SOL_WARNING_ARC
#undef SOL_DAY_START
#undef SOL_FINAL_WARNING_START
#undef SOL_WARNING_START
