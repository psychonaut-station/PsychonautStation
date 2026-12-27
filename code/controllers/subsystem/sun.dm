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
// Stages are measured in sun moves (one per fire, so one per minute): 10 of night, 1 of day.
#define SOL_CYCLE_STEPS 11
#define SOL_DAY_STEPS 1
#define SOL_FINAL_WARNING_STEPS 2
#define SOL_WARNING_STEPS 4
/// Azimuth is kept on a 0.01 grid, so stage edges are too. Half a grid unit keeps float noise off them.
#define SOL_PHASE_OFFSET 0.005

/datum/controller/subsystem/sun
	/// Bloodsuckers notified about Sol.
	var/list/datum/antagonist/bloodsucker/bloodsuckers = list()
	/// Current SOL_STAGE_* define, derived from azimuth.
	var/sol_stage = SOL_STAGE_NIGHT
	/// Whether it is currently day and bloodsuckers are burning.
	var/sol_active = FALSE
	/// Degrees of rotation per Sol cycle, see update_sol_cycle_arc().
	var/sol_cycle_arc = 360

/datum/controller/subsystem/sun/proc/add_bloodsucker(datum/antagonist/bloodsucker/vamp)
	bloodsuckers |= vamp

/datum/controller/subsystem/sun/proc/remove_bloodsucker(datum/antagonist/bloodsucker/vamp)
	bloodsuckers -= vamp

/// Degrees the sun moves every fire.
/datum/controller/subsystem/sun/proc/get_sol_step()
	return abs(azimuth_mod * base_rotation)

/// Picks the divisor of 360 closest to SOL_CYCLE_STEPS sun moves, so every cycle fits a whole orbit.
/datum/controller/subsystem/sun/proc/update_sol_cycle_arc()
	var/wanted = SOL_CYCLE_STEPS * get_sol_step()
	sol_cycle_arc = 360
	for(var/cycles in 2 to 360)
		if(360 % cycles)
			continue
		if(abs(360 / cycles - wanted) < abs(sol_cycle_arc - wanted))
			sol_cycle_arc = 360 / cycles

/// Progress in [0, sol_cycle_arc) along the sun's direction of travel.
/datum/controller/subsystem/sun/proc/get_sol_phase()
	var/normalized = MODULUS(azimuth, 360)
	var/oriented = azimuth_mod < 0 ? (360 - normalized) : normalized
	return MODULUS(oriented + SOL_PHASE_OFFSET, sol_cycle_arc)

/// Degrees into the cycle where the given stage begins.
/datum/controller/subsystem/sun/proc/get_sol_stage_start(steps_before_end)
	return sol_cycle_arc - steps_before_end * get_sol_step()

/datum/controller/subsystem/sun/proc/get_sol_stage()
	var/phase = get_sol_phase()
	if(phase >= get_sol_stage_start(SOL_DAY_STEPS))
		return SOL_STAGE_DAY
	if(phase >= get_sol_stage_start(SOL_FINAL_WARNING_STEPS))
		return SOL_STAGE_FINAL_WARNING
	if(phase >= get_sol_stage_start(SOL_WARNING_STEPS))
		return SOL_STAGE_WARNING
	return SOL_STAGE_NIGHT

/// Seconds until the next day starts, or until the current day ends.
/datum/controller/subsystem/sun/proc/get_sol_time_remaining()
	var/step = get_sol_step()
	if(step <= 0)
		return 0
	var/degrees_left = (sol_active ? sol_cycle_arc : get_sol_stage_start(SOL_DAY_STEPS)) - get_sol_phase()
	var/ticks_left = ROUND_UP(degrees_left / step)
	var/time_to_next_tick = state == SS_RUNNING ? wait : max(0, next_fire - world.time)
	return max(0, round((time_to_next_tick + max(0, ticks_left - 1) * wait) / (1 SECONDS)))

/datum/controller/subsystem/sun/proc/update_sol(silent = FALSE)
	update_sol_cycle_arc()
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

#undef SOL_CYCLE_STEPS
#undef SOL_DAY_STEPS
#undef SOL_FINAL_WARNING_STEPS
#undef SOL_WARNING_STEPS
#undef SOL_PHASE_OFFSET
