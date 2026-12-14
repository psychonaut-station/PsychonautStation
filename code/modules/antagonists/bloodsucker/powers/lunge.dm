/datum/action/cooldown/bloodsucker/lunge
	name = "Predatory Rush"
	desc = "Brace and unleash a terrifying beastial charge, violently slamming and pinning your prey to the deck."
	button_icon_state = "power_lunge"
	power_explanation = "Predatory Rush:\n\
		Brace your unholy sinews and surge forward in a terrifying high-speed charge toward your quarry.\n\
		Colliding with a victim violently tackles them to the deck, inflicting heavy physical trauma and securing an aggressive hold over their body.\n\
		Deepening mastery sharpens your predatory savagery: upon impact, you voraciously tear into the victim to gorge on their vital blood while inflicting escalating physical ruin, tearing open bleeding lacerations, wrenching limbs from their sockets, and ultimately shattering bones to dust."
	click_to_activate = TRUE
	bloodcost = 10
	sol_multiplier = 15
	cooldown_time = 8 SECONDS
	/// Hidden core charge that does the moving.
	var/datum/action/cooldown/mob_cooldown/charge/basic_charge/lunge/charge

/datum/action/cooldown/bloodsucker/lunge/Grant(mob/grant_to)
	. = ..()
	charge ||= new(src)
	charge.Grant(grant_to)

/datum/action/cooldown/bloodsucker/lunge/Remove(mob/removed_from)
	charge?.Remove(removed_from)
	return ..()

/datum/action/cooldown/bloodsucker/lunge/Destroy()
	QDEL_NULL(charge)
	return ..()

/datum/action/cooldown/bloodsucker/lunge/Activate(atom/target)
	var/mob/living/user = owner
	if(user.pulling || user.pulledby?.grab_state >= GRAB_AGGRESSIVE || user.body_position == LYING_DOWN || get_dist(user, target) > 8 || !isturf(user.loc))
		user.balloon_alert(user, "can't charge now!")
		return FALSE
	charge.level = level_current
	user.balloon_alert(user, "preparing charge...")
	playsound(user, 'sound/effects/magic/demon_attack1.ogg', 40, TRUE)
	INVOKE_ASYNC(charge, TYPE_PROC_REF(/datum/action/cooldown/mob_cooldown/charge, charge_sequence), user, target)
	return ..()

/datum/action/cooldown/mob_cooldown/charge/basic_charge/lunge
	name = "Predatory Rush"
	owner_has_control = FALSE
	charge_delay = 1 SECONDS
	charge_distance = 8
	destroy_objects = FALSE
	recoil_duration = 0
	/// Level of the power that started us.
	var/level = 0

/datum/action/cooldown/mob_cooldown/charge/basic_charge/lunge/hit_target(atom/movable/source, atom/target, damage_dealt)
	GLOB.move_manager.stop_looping(source)
	if(!isliving(target))
		return ..()
	var/mob/living/charger = source
	var/mob/living/victim = target
	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		if(human_victim.check_block(charger, 0, "\the [charger]", attack_type = LEAP_ATTACK))
			return
	victim.visible_message(span_danger("[charger] ferociously charges into [victim]!"), span_userdanger("[charger] charges into you!"))
	victim.apply_damage(15 + level * 3, BRUTE, wound_bonus = CANT_WOUND)
	victim.Knockdown(2 SECONDS + level * 0.5 SECONDS)
	playsound(victim, 'sound/effects/meteorimpact.ogg', 80, TRUE)
	shake_camera(victim, 4, 3)
	victim.grabbedby(charger, supress_message = TRUE)
	if(charger.pulling == victim)
		victim.grippedby(charger, instant = TRUE)
	if(!iscarbon(victim))
		return
	var/mob/living/carbon/carbon_victim = victim
	var/tier = clamp(level, 1, 4)
	var/stolen = -carbon_victim.adjust_blood_volume(-(10 + tier * 5))
	if(stolen)
		var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(charger)
		charger.adjust_blood_volume(stolen, maximum = vamp?.max_blood_volume || BLOOD_VOLUME_MAXIMUM)
		playsound(victim, 'sound/items/weapons/bite.ogg', 60, TRUE)
	var/obj/item/bodypart/limb = pick(carbon_victim.bodyparts)
	carbon_victim.cause_wound_of_type_and_severity(WOUND_SLASH, limb, tier >= 4 ? WOUND_SEVERITY_CRITICAL : (tier >= 2 ? WOUND_SEVERITY_SEVERE : WOUND_SEVERITY_MODERATE), wound_source = "predatory rush")
	if(tier >= 3 && prob(30))
		carbon_victim.cause_wound_of_type_and_severity(WOUND_BLUNT, limb, tier >= 4 ? WOUND_SEVERITY_CRITICAL : WOUND_SEVERITY_MODERATE, wound_source = "predatory rush")
