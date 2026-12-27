/datum/action/cooldown/bloodsucker/feed
	name = "Feed"
	desc = "Sink your fangs into a living creature to drink their warm blood."
	button_icon_state = "power_feed"
	power_explanation = "Feed:\n\
		Sink your fangs into a nearby living vessel to drain their vital vitae and replenish your stolen unlife.\n\
		An aggressive hold soothes and lulls your quarry into slumber as you drink.\n\
		Feeding before unsuspecting mortals risks the wrath of the Masquerade.\n\
		In dire starvation, humble vermin may sustain you, though at great indignity and spiritual toll.\n\
		The thin blood of monkeys and the dead offers but a third of the nourishment.\n\
		As your ancient blood thickens with greater rank, feeding begins far swifter and demands less recovery between victims."
	toggled = TRUE
	default_power = TRUE
	usable_in_frenzy = TRUE
	cooldown_time = 15 SECONDS
	var/datum/weakref/target_ref
	/// Blood drunk during this feed, for logging.
	var/blood_taken = 0
	var/started_alive = TRUE
	/// Whether the feed started from an aggressive grab, which makes it loud.
	var/aggressive = FALSE
	/// Last blood level of the target we warned about.
	var/warning_volume = BLOOD_VOLUME_MAX_LETHAL

/datum/action/cooldown/bloodsucker/feed/Activate(atom/target)
	var/mob/living/carbon/user = owner
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	if(!vamp || target_ref)
		return FALSE
	if(user.is_mouth_covered() && !isplasmaman(user))
		user.balloon_alert(user, "mouth covered!")
		return FALSE
	var/mob/living/feed_target = find_target()
	if(!feed_target)
		user.balloon_alert(user, "nothing to feed on!")
		return FALSE
	if(istype(feed_target, /mob/living/basic/mouse))
		to_chat(user, span_notice("You recoil at the taste of a lesser lifeform."))
		user.add_mood_event("drankblood", /datum/mood_event/drankblood_bad)
		vamp.add_humanity_lost(1)
		user.adjust_blood_volume(25, maximum = vamp.max_blood_volume)
		feed_target.death()
		StartCooldown()
		return TRUE
	target_ref = WEAKREF(feed_target)
	started_alive = feed_target.stat != DEAD
	user.balloon_alert(user, "feeding off [feed_target]...")
	if(!do_after(user, vamp.frenzied ? 2 SECONDS : 10 SECONDS / (1.25 * max(level_current, 1)), feed_target))
		user.balloon_alert(user, "feed stopped")
		target_ref = null
		return FALSE
	aggressive = user.pulling == feed_target && user.grab_state >= GRAB_AGGRESSIVE
	if(aggressive)
		if(!IS_BLOODSUCKER(feed_target) && !IS_VASSAL(feed_target))
			feed_target.Unconscious((5 + level_current) SECONDS)
		if(!feed_target.density)
			feed_target.Move(user.loc)
		user.visible_message(span_warning("[user] closes [user.p_their()] mouth around [feed_target]'s neck!"), span_warning("You sink your fangs into [feed_target]'s neck."))
	else
		user.visible_message(span_notice("[user] puts [feed_target]'s wrist up to [user.p_their()] mouth."), span_notice("You slip your fangs into [feed_target]'s wrist."), vision_distance = 2, ignored_mobs = feed_target)
	if(is_seen_by_mortals(2, feed_target))
		user.balloon_alert(user, "feed noticed!")
		vamp.give_masquerade_infraction()
	user.add_traits(list(TRAIT_MUTE, TRAIT_IMMOBILIZED), REF(src))
	return ..()

/datum/action/cooldown/bloodsucker/feed/upkeep(mob/living/user, seconds_per_tick)
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	var/mob/living/feed_target = target_ref?.resolve()
	if(!vamp || QDELETED(feed_target))
		return FALSE
	if(user.stat != STABLE || user.incapacitated || user.am_staked() || !user.Adjacent(feed_target))
		if(aggressive)
			rip_out(feed_target)
		return FALSE
	var/strength = 0.3
	if(vamp.frenzied)
		strength = 2
	else if(user.pulling == feed_target && user.grab_state >= GRAB_AGGRESSIVE)
		strength = 1
	drink_blood(vamp, feed_target, strength * seconds_per_tick)
	if(feed_target.stat == DEAD)
		user.clear_mood_event("drankblood")
		user.add_mood_event("drankdead", /datum/mood_event/drankblood_dead)
	else if(strength >= 1)
		user.add_mood_event("drankblood", /datum/mood_event/drankblood)
	var/target_blood = feed_target.get_blood_volume()
	for(var/level in list(BLOOD_VOLUME_SAFE, BLOOD_VOLUME_OKAY, BLOOD_VOLUME_BAD))
		if(target_blood <= level && warning_volume > level)
			user.balloon_alert(user, level == BLOOD_VOLUME_BAD ? "victim's blood is fatally low!" : "victim's blood is getting low")
	warning_volume = target_blood
	if(user.get_blood_volume() >= vamp.max_blood_volume)
		user.balloon_alert(user, "full on blood!")
		return FALSE
	if(target_blood <= 0)
		user.balloon_alert(user, "no blood left!")
		if(!HAS_TRAIT(feed_target, TRAIT_NODEATH))
			feed_target.death()
		return FALSE
	user.playsound_local(null, 'sound/effects/singlebeat.ogg', 40, TRUE)
	return TRUE

/datum/action/cooldown/bloodsucker/feed/proc/drink_blood(datum/antagonist/bloodsucker/vamp, mob/living/feed_target, mult)
	var/mob/living/user = owner
	var/taken = -feed_target.adjust_blood_volume(-(15 + level_current * 2) * mult)
	if(feed_target.stat == DEAD || ismonkey(feed_target))
		taken /= 3
	var/our_blood = user.get_blood_volume()
	if(our_blood + taken > 0)
		user.bodytemperature = (our_blood * user.bodytemperature + taken * feed_target.bodytemperature) / (our_blood + taken)
	user.adjust_blood_volume(taken, maximum = vamp.max_blood_volume)
	feed_target.reagents?.trans_to(user, 1, methods = INGEST)
	vamp.total_blood_drank += taken
	blood_taken += taken

/// Tearing our fangs out of a neck makes a mess.
/datum/action/cooldown/bloodsucker/feed/proc/rip_out(mob/living/feed_target)
	owner.visible_message(
		span_warning("[owner] is ripped from [feed_target]'s throat. [feed_target.p_Their()] blood sprays everywhere!"),
		span_warning("Your teeth are ripped from [feed_target]'s throat. [feed_target.p_Their()] blood sprays everywhere!"))
	playsound(feed_target, 'sound/effects/splat.ogg', 40, TRUE)
	feed_target.adjust_blood_volume(-15)
	feed_target.add_splatter_floor(get_turf(feed_target))
	owner.add_mob_blood(feed_target)
	feed_target.apply_damage(10, BRUTE, BODY_ZONE_HEAD, wound_bonus = CANT_WOUND)
	INVOKE_ASYNC(feed_target, TYPE_PROC_REF(/mob, emote), "scream")

/datum/action/cooldown/bloodsucker/feed/deactivate_power()
	if(!active)
		return
	var/mob/living/user = owner
	var/mob/living/feed_target = target_ref?.resolve()
	target_ref = null
	user.remove_traits(list(TRAIT_MUTE, TRAIT_IMMOBILIZED), REF(src))
	if(feed_target)
		log_combat(user, feed_target, "fed on blood", addition = "(and took [blood_taken] blood)")
		to_chat(user, span_notice("You slowly release [feed_target]."))
		if(ishuman(feed_target) && feed_target.stat == DEAD && started_alive)
			user.add_mood_event("drankkilled", /datum/mood_event/drankkilled)
			var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
			vamp?.add_humanity_lost(10)
	blood_taken = 0
	warning_volume = BLOOD_VOLUME_MAX_LETHAL
	return ..()

/// Whoever we are pulling, else the first adjacent living human, else the first adjacent dead one.
/datum/action/cooldown/bloodsucker/feed/proc/find_target()
	if(isliving(owner.pulling))
		return can_feed_from(owner.pulling, give_warnings = TRUE) ? owner.pulling : null
	var/mob/living/dead_target
	for(var/mob/living/nearby in oview(1, owner))
		if(!owner.Adjacent(nearby) || !can_feed_from(nearby))
			continue
		if(nearby.stat != DEAD)
			return nearby
		dead_target ||= nearby
	return dead_target

/datum/action/cooldown/bloodsucker/feed/proc/can_feed_from(mob/living/target, give_warnings = FALSE)
	if(istype(target, /mob/living/basic/mouse))
		return TRUE
	if(!ishuman(target))
		return FALSE
	var/mob/living/carbon/human/human_target = target
	if(!CAN_HAVE_BLOOD(human_target) || !(human_target.mob_biotypes & MOB_ORGANIC))
		if(give_warnings)
			owner.balloon_alert(owner, "no blood!")
		return FALSE
	if(!human_target.can_inject(owner, BODY_ZONE_HEAD, INJECT_CHECK_PENETRATE_THICK))
		if(give_warnings)
			owner.balloon_alert(owner, "suit too thick!")
		return FALSE
	return TRUE

/datum/action/cooldown/bloodsucker/feed/StartCooldown(override_cooldown_time, override_melee_cooldown_time)
	return ..(override_cooldown_time || max(3 SECONDS, initial(cooldown_time) - level_current * 2 SECONDS), override_melee_cooldown_time)
