/datum/action/cooldown/bloodsucker/haste
	name = "Immortal Haste"
	desc = "Accelerate your perception and reflexes to supernatural extremes, evading gunfire and moving with blurring swiftness."
	button_icon_state = "power_speed"
	power_explanation = "Immortal Haste:\n\
		Accelerate your unholy senses and reflexes to a blinding blur, dodging ranged projectiles and incoming gunfire through supernatural celerity.\n\
		Your hands move with lightning rapidity, completing interactions in fractions of a heartbeat, while your strides leave spectral afterimages.\n\
		Surging into haste instantly slips you free from any physical grasp.\n\
		The hyper-fluid velocity of Haste cannot be maintained alongside the immovable mass of Fortitude.\n\
		Deepening mastery sharpens your reflexes further, heightening your evasion against projectiles and granting even swifter hands."
	toggled = TRUE
	exclusive_power = /datum/action/cooldown/bloodsucker/fortitude
	bloodcost = 10
	constant_bloodcost = 0.2
	sol_multiplier = 3
	cooldown_time = 8 SECONDS
	var/datum/component/after_image/trail

/datum/action/cooldown/bloodsucker/haste/Activate(atom/target)
	var/mob/living/user = owner
	if(user.pulledby)
		to_chat(user.pulledby, span_warning("[user] slips out of your grasp with blinding speed!"))
		user.pulledby.stop_pulling()
	trail = user.AddComponent(/datum/component/after_image, 6, 0.5, FALSE)
	RegisterSignal(user, COMSIG_ATOM_PRE_BULLET_ACT, PROC_REF(dodge_bullets))
	user.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/bloodsucker_haste, multiplicative_slowdown = -min(0.6, max(1, level_current) * 0.15))
	playsound(user, 'sound/items/weapons/punchmiss.ogg', 40, TRUE)
	user.balloon_alert(user, "haste turned on")
	return ..()

/datum/action/cooldown/bloodsucker/haste/deactivate_power()
	if(!active)
		return
	UnregisterSignal(owner, COMSIG_ATOM_PRE_BULLET_ACT)
	QDEL_NULL(trail)
	owner.remove_actionspeed_modifier(/datum/actionspeed_modifier/bloodsucker_haste)
	owner.balloon_alert(owner, "haste turned off")
	return ..()

/datum/action/cooldown/bloodsucker/haste/proc/dodge_bullets(mob/living/source, obj/projectile/hitting_projectile, def_zone)
	SIGNAL_HANDLER
	if(source.stat != STABLE || source.incapacitated || !prob(min(60, max(1, level_current) * 15)))
		return NONE
	source.visible_message(span_danger("[source] blurs in supernatural speed, evading [hitting_projectile]!"), span_danger("You blur in supernatural speed, evading [hitting_projectile]!"))
	playsound(source, /datum/sound_effect/bullet_miss, 75, TRUE)
	return COMPONENT_BULLET_PIERCED

/datum/actionspeed_modifier/bloodsucker_haste
	variable = TRUE
