/datum/action/cooldown/bloodsucker/mesmerize
	name = "Mesmerize"
	desc = "Ensnare the mind of a mortal with an unyielding hypnotic gaze, paralyzing their body and will."
	button_icon_state = "power_mez"
	power_explanation = "Mesmerize:\n\
		Lock eyes with an unsuspecting mortal to dominate their consciousness, freezing their limbs and will in a profound hypnotic trance.\n\
		Both you and your victim must meet each other's uncovered gaze to forge the unholy mental link.\n\
		As your ancient power deepens, your hypnotic gaze pierces through obscuring face coverings and ensnares quarry regardless of where they look, while prolonging the duration of their helpless stupor."
	click_to_activate = TRUE
	bloodcost = 30
	sol_multiplier = 5
	cooldown_time = 20 SECONDS

/datum/action/cooldown/bloodsucker/mesmerize/Activate(atom/target)
	if(!can_mesmerize(target))
		return FALSE
	var/mob/living/victim = target
	if(issilicon(victim))
		victim.emp_act(EMP_HEAVY)
		owner.balloon_alert(owner, "temporarily shut [victim.p_them()] down")
		return ..()
	owner.balloon_alert(owner, "gazing into [victim.p_their()] eyes...")
	// Aiming stays on during the gaze, the key stops a second click from starting another one.
	if(!do_after(owner, 4 SECONDS, victim, extra_checks = CALLBACK(src, PROC_REF(can_mesmerize), victim), interaction_key = REF(src)))
		return FALSE
	// Has to stay shorter than the gaze plus the cooldown, or a single victim could be held forever.
	var/duration = 6 SECONDS + level_current * 1 SECONDS
	victim.Stun(duration, ignore_canstun = TRUE)
	victim.adjust_silence(duration)
	owner.balloon_alert(owner, "mesmerized [victim.p_them()]!")
	log_combat(owner, victim, "mesmerized")
	return ..()

/// Checks both sets of eyes. Higher levels ignore eye covers, then facing.
/datum/action/cooldown/bloodsucker/mesmerize/proc/can_mesmerize(mob/living/victim)
	var/mob/living/carbon/user = owner
	var/problem
	if(!isturf(user.loc))
		problem = "can't see out!"
	else if(!user.get_organ_slot(ORGAN_SLOT_EYES) || (level_current <= 2 && user.is_eyes_covered()))
		problem = "your eyes are concealed!"
	else if(!isliving(victim) || !(victim in view(8, user)))
		problem = "out of sight!"
	else if(IS_BLOODSUCKER(victim))
		problem = "[victim.p_their()] mind can't be swayed!"
	else if(victim.stat != STABLE)
		problem = "[victim.p_theyre()] not conscious!"
	else if(!issilicon(victim) && (!victim.get_organ_slot(ORGAN_SLOT_EYES) || victim.is_blind()))
		problem = "[victim.p_they()] can't see you!"
	else if(iscarbon(victim) && level_current <= 2 && victim.is_eyes_covered())
		problem = "[victim.p_their()] eyes are covered!"
	else if(!is_source_facing_target(user, victim))
		problem = "you must face [victim.p_them()]!"
	else if(level_current <= 3 && victim.body_position == STANDING_UP && !is_source_facing_target(victim, user))
		problem = "[victim.p_they()] must face you!"
	if(problem)
		user.balloon_alert(user, problem)
	return !problem
