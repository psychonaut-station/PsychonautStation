/**
 * Reads `book` chapter by chapter over `total_time`, showing the next line of `remarks` after each chapter.
 * Returns FALSE if the reader stopped early.
 */
/proc/staged_study(mob/living/reader, obj/item/book, total_time, list/remarks)
	if(QDELETED(book))
		return FALSE
	if(!length(remarks))
		return do_after(reader, total_time, target = list(reader, book), timed_action_flags = READING_ACTION)
	var/chapter_time = total_time / length(remarks)
	for(var/chapter in 1 to length(remarks))
		if(QDELETED(book))
			return FALSE
		if(!do_after(reader, chapter_time, target = list(reader, book), timed_action_flags = READING_ACTION))
			return FALSE
		to_chat(reader, span_notice("Chapter [chapter]: [remarks[chapter]]"))
	return TRUE

/// Called each time a page is turned while `reader` reads this book, in time with the animation over their head.
/obj/item/book/proc/play_page_turn_sound(mob/living/reader)
	playsound(src, /datum/sound_effect/page_turn, 30, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)

/// Base training manual for studying or teaching a discrete skill competency.
/obj/item/book/competency
	name = "training manual"
	desc = "A Nanotrasen standardized technical training manual."
	icon = 'icons/obj/service/competency_books.dmi'
	icon_state = "book_basic_construction"
	unique = TRUE
	/// Typepath of the [/datum/skill] taught by this manual.
	var/competency_type
	/// Three lines shown in order, one per chapter, while someone studies this manual.
	var/list/study_remarks
	/// How many times this manual can teach its competency before it crumbles to ash.
	var/max_reads = 3
	/// How many times this manual has taught its competency so far.
	var/times_read = 0
	/// How many cracks are cut into the manual's sprite each time it is read.
	var/cracks_per_read = 2

/obj/item/book/competency/Initialize(mapload)
	starting_title = name
	starting_author = "Nanotrasen Training Division"
	starting_content = build_starting_content()
	return ..()

/obj/item/book/competency/proc/build_starting_content()
	var/datum/skill/comp = GetSkillRef(competency_type)
	if(!comp)
		return "Standardized Nanotrasen training manual."
	var/list/prereq_names = comp.get_prerequisite_names()
	var/list/lines = list(
		"# [name]",
		"",
		"**Competency:** [comp.name]",
		"**Tier:** [comp.get_tier_name()]",
		"**Prerequisites:** [length(prereq_names) ? english_list(prereq_names) : "None"]",
	)
	if(comp.desc)
		lines += ""
		lines += comp.desc
	return lines.Join("\n")

/obj/item/book/competency/examine(mob/user)
	. = ..()
	if(CONFIG_GET(flag/disable_skill_competencies) || !competency_type)
		return
	var/datum/skill/comp = GetSkillRef(competency_type)
	if(!comp)
		return
	. += span_notice("Covers <b>[comp.name]</b> ([comp.get_tier_name()]).")
	var/list/prereq_names = comp.get_prerequisite_names()
	if(length(prereq_names))
		. += span_notice("Requires: [english_list(prereq_names)].")
	. += span_notice("Use in-hand to study ([DisplayTimeText(comp.study_time)]), or bonk someone over the head while not in combat mode to teach them in only [DisplayTimeText(comp.study_time * SKILL_TEACHING_TIME_MULTIPLIER)] (requires Curator training or knowing the skill).")
	var/reads_left = max_reads - times_read
	if(reads_left <= 1)
		. += span_warning("It is falling apart at the seams. One more read will turn it to ash.")
	else if(times_read)
		. += span_notice("It is dog-eared and worn. It will survive [reads_left] more reads.")
	else
		. += span_notice("It looks brand new. It will survive [reads_left] reads.")

/obj/item/book/competency/gen_random_icon_state()
	return

/// Wears the manual down after it taught someone, crumbling it to ash once it reaches max_reads.
/obj/item/book/competency/proc/wear_down(mob/living/reader)
	times_read++
	if(times_read < max_reads)
		add_wear_cracks(cracks_per_read)
		if(max_reads - times_read == 1 && reader)
			to_chat(reader, span_warning("[src]'s pages are coming loose. It won't survive another read."))
		return
	var/turf/ash_turf = get_turf(src)
	if(ash_turf)
		visible_message(span_warning("[src] falls apart, crumbling into a pile of ashes!"))
		playsound(ash_turf, 'sound/items/handling/paper_pickup.ogg', 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		new /obj/effect/decal/cleanable/ash(ash_turf)
	qdel(src)

/// Cuts `count` randomly placed and rotated cracks out of the manual's sprite, the same way cracked tanks show damage.
/obj/item/book/competency/proc/add_wear_cracks(count)
	var/static/list/icon/crack_masks
	if(!crack_masks)
		crack_masks = list()
		for(var/crack in 1 to 10)
			for(var/angle in list(0, 90, 180, 270))
				var/icon/mask = icon('icons/effects/cracks.dmi', "crack[crack]")
				mask.Turn(angle)
				crack_masks += mask
	for(var/i in 1 to count)
		add_filter("wear_crack_[times_read]_[i]", 1, alpha_mask_filter(x = rand(-6, 6), y = rand(-6, 6), icon = pick(crack_masks), flags = MASK_INVERSE))

/obj/item/book/competency/get_attack_self_context(mob/living/user)
	return "Study"

/obj/item/book/competency/proc/can_teach(mob/living/teacher)
	if(!teacher || !competency_type)
		return FALSE
	return HAS_MIND_TRAIT(teacher, TRAIT_UNIVERSAL_TEACHER) || teacher.has_competency(competency_type)

/obj/item/book/competency/proc/check_study_eligibility(mob/living/student, mob/living/feedback_target, silent = FALSE)
	var/blocker = carved ? "book is carved out!" : get_competency_learning_blocker(student, competency_type, self = (student == feedback_target))
	if(blocker && !silent && feedback_target)
		balloon_alert(feedback_target, blocker)
	return !blocker

/obj/item/book/competency/proc/attempt_self_study(mob/living/user, skip_do_after = FALSE)
	if(!isliving(user))
		return FALSE
	if(!can_read_book(user))
		return FALSE
	if(!check_study_eligibility(user, user))
		return FALSE

	var/datum/skill/comp = GetSkillRef(competency_type)
	playsound(user, 'sound/items/handling/paper_pickup.ogg', 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	balloon_alert(user, "studying [comp.name]...")
	user.visible_message(span_notice("[user] opens [src] and begins studying [comp.name]."))

	if(!skip_do_after && !staged_study(user, src, comp.study_time, study_remarks))
		return FALSE
	if(!check_study_eligibility(user, user))
		return FALSE
	to_chat(user, span_notice("You finish reading [src]!"))
	if(!user.mind.add_competency(competency_type))
		return FALSE
	credit_book_to_reader(user)
	wear_down(user)
	return TRUE

/obj/item/book/competency/proc/attempt_teach(mob/living/target_mob, mob/living/user, skip_do_after = FALSE)
	if(!ISADVANCEDTOOLUSER(user))
		return FALSE
	if(!can_teach(user))
		balloon_alert(user, "you don't know this skill!")
		return FALSE
	if(!check_study_eligibility(target_mob, user))
		return FALSE

	var/datum/skill/comp = GetSkillRef(competency_type)
	playsound(target_mob, /datum/sound_effect/punch, 25, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	target_mob.visible_message(
		span_notice("[user] bonks [target_mob] over the head with [src] and starts drilling [comp.name] into [target_mob.p_their()] skull!"),
		span_notice("[user] bonks you over the head with [src] and starts teaching you [comp.name]!"),
	)
	balloon_alert(user, "teaching [comp.name]...")

	if(!skip_do_after && !do_after(user, comp.study_time * SKILL_TEACHING_TIME_MULTIPLIER, target = target_mob))
		return FALSE
	if(!can_teach(user))
		balloon_alert(user, "you don't know this skill!")
		return FALSE
	if(!check_study_eligibility(target_mob, user))
		return FALSE
	if(!target_mob.mind.add_competency(competency_type))
		return FALSE

	target_mob.add_mood_event("book_nerd", /datum/mood_event/book_nerd)
	balloon_alert(user, "taught [comp.name]!")
	to_chat(user, span_notice("You finish teaching [comp.name] to [target_mob]."))
	wear_down(user)
	return TRUE

/obj/item/book/competency/attack_self(mob/user)
	attempt_self_study(user)

/obj/item/book/competency/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isliving(interacting_with) || user.combat_mode)
		return NONE
	if(interacting_with == user)
		attempt_self_study(user)
		return ITEM_INTERACT_SUCCESS
	attempt_teach(interacting_with, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/book/competency/laser
	name = "Energy Weapons Primer"
	icon_state = "book_laser"
	competency_type = /datum/skill/combat/laser
	study_remarks = list(
		"The glowy end goes towards the enemy.",
		"Shouting \"pew pew\" is not part of the official firing procedure.",
		"Never look down the barrel to check if it's charged.",
	)

/obj/item/book/competency/firearms
	name = "Ballistic Firearms Manual"
	icon_state = "book_firearms"
	competency_type = /datum/skill/combat/firearms
	study_remarks = list(
		"Find out which end the bullets come out of. Underline it twice.",
		"Magazines, and mostly how not to drop them.",
		"A diagram of a jammed gun. The operator in it looks very sad.",
	)

/obj/item/book/competency/heavy
	name = "Heavy Ordnance Field Guide"
	icon_state = "book_heavy"
	competency_type = /datum/skill/combat/heavy
	study_remarks = list(
		"The whole chapter just says \"BRACE.\" in very large letters.",
		"Recoil, described here as \"a learning experience\".",
		"A list of people who skipped chapter one.",
	)

/obj/item/book/competency/forensics
	name = "Crime Scene Handbook"
	icon_state = "book_forensics"
	competency_type = /datum/skill/security/forensics
	study_remarks = list(
		"Wear gloves, or you will be your own prime suspect.",
		"Fingerprints are all different. So are the excuses.",
		"The janitor is not destroying evidence on purpose. Probably.",
	)

/obj/item/book/competency/basic_medicine
	name = "First Aid & Field Triage"
	icon_state = "book_basic_medicine"
	competency_type = /datum/skill/medical/basic
	study_remarks = list(
		"Bandages go on the outside.",
		"Rubbing it better does not count as treatment.",
		"Brute packs for bruises, ointment for burns. Not the other way around.",
	)

/obj/item/book/competency/surgery
	name = "Principles of Modern Surgery"
	icon_state = "book_surgery"
	competency_type = /datum/skill/medical/surgery
	study_remarks = list(
		"Wash your hands, and do not lose the scalpel inside the patient.",
		"Count the organs. There should be the same number afterwards.",
		"Closing up. It is mercifully short.",
	)

/obj/item/book/competency/pharmacology
	name = "Applied Pharmacology"
	icon_state = "book_pharmacology"
	competency_type = /datum/skill/chemistry/pharmacology
	study_remarks = list(
		"Hexagons. Page after page of hexagons. They're starting to stare back.",
		"\"Just mix everything together\" is called an explosion, not medicine.",
		"C, H, O, N... the letters slowly rearrange themselves into names.",
	)

/obj/item/book/competency/basic_construction
	name = "Station Construction Basics"
	icon_state = "book_basic_construction"
	competency_type = /datum/skill/engineering/basic
	study_remarks = list(
		"Floors. They go under you.",
		"How not to weld yourself into a room. It's longer than you'd hope.",
		"Girders are not decorative.",
	)

/obj/item/book/competency/machinery
	name = "Industrial Machinery Assembly"
	icon_state = "book_machinery"
	competency_type = /datum/skill/engineering/machinery
	study_remarks = list(
		"Every diagram contains one very important capacitor.",
		"Someone has scribbled \"JUST USE THE RPED\" across every page.",
		"What a micro-manipulator manipulates. Micro things, apparently.",
	)

/obj/item/book/competency/atmospherics
	name = "Atmospherics & Gas Handling"
	icon_state = "book_atmospherics"
	competency_type = /datum/skill/engineering/atmospherics
	study_remarks = list(
		"Do not breathe the plasma.",
		"Do not breathe the plasma. Again, in bold.",
		"A pie chart of station deaths. The biggest slice reads \"someone opened the wrong valve\".",
	)

/obj/item/book/competency/robotics
	name = "Cybernetics & Exosuit Engineering"
	icon_state = "book_robotics"
	competency_type = /datum/skill/science/robotics
	study_remarks = list(
		"How not to get your hand stuck in a mech.",
		"Cyborg laws, followed by an appendix on how they get broken anyway.",
		"Putting a brain in a jar. It's surprisingly gentle.",
	)

/obj/item/book/competency/botany
	name = "Hydroponics Field Manual"
	icon_state = "book_botany"
	competency_type = /datum/skill/service/botany
	study_remarks = list(
		"Plants need water.",
		"More water.",
		"Weeds. The illustrations are graphic.",
	)

/obj/item/book/competency/mixology
	name = "The Bartender's Companion"
	icon_state = "book_mixology"
	competency_type = /datum/skill/service/mixology
	study_remarks = list(
		"Ice. You feel insulted, but read on.",
		"There's a sticky stain here. It might be a recipe of its own.",
		"Sliding a drink down the bar. Your wrist feels ready.",
	)

/obj/item/book/competency/cooking
	name = "Galley Cookery Handbook"
	icon_state = "book_cooking"
	competency_type = /datum/skill/service/cooking
	study_remarks = list(
		"Turn the oven on. Do not climb into it.",
		"The burger recipe calls for \"meat\" and politely doesn't say whose.",
		"The difference between \"cooked\" and \"carbonized\".",
	)

/// Uplink manual that teaches a Syndicate agent every competency at once. Fireproof, so it cannot be burned to destroy evidence by accident.
/obj/item/book/syndicate_training
	name = "Syndicate Accelerated Training Manual"
	desc = "A heavy, blood-red binder of compressed Syndicate field training, covering every skill an operative could need. Its pages are printed on fireproof polymer, so it will not burn. Only a Syndicate agent can make sense of its coded shorthand."
	icon = 'icons/obj/service/competency_books.dmi'
	icon_state = "book_syndicate"
	unique = TRUE
	resistance_flags = FIRE_PROOF
	starting_title = "Syndicate Accelerated Training Manual"
	starting_author = "Syndicate Training Directorate"
	starting_content = "The pages are dense with coded shorthand."
	/// How long reading the manual takes.
	var/study_time = 5 SECONDS
	/// Three lines shown in order, one per chapter, while reading.
	var/list/study_remarks = list(
		"Everything.",
		"Also everything.",
		"\"Burn after reading.\" Unfortunately, it's fireproof.",
	)

/obj/item/book/syndicate_training/gen_random_icon_state()
	return

/obj/item/book/syndicate_training/get_attack_self_context(mob/living/user)
	return "Study"

/// Returns TRUE if `user` works for the Syndicate and can read the manual.
/obj/item/book/syndicate_training/proc/is_syndicate_agent(mob/living/user)
	return IS_TRAITOR(user) || IS_NUKE_OP(user) || user.has_faction(ROLE_SYNDICATE)

/// Returns the names of registered competencies that `mind` has not permanently learned yet.
/obj/item/book/syndicate_training/proc/get_unlearned_competency_names(datum/mind/mind)
	var/list/learned = list()
	for(var/comp_type in SSskills.competency_skills)
		if(mind.has_learned_competency(comp_type))
			continue
		var/datum/skill/comp = GetSkillRef(comp_type)
		learned += comp.name
	return learned

/obj/item/book/syndicate_training/attack_self(mob/living/user)
	if(!isliving(user) || !user.mind)
		return
	if(CONFIG_GET(flag/disable_skill_competencies))
		balloon_alert(user, "nothing to learn!")
		return
	if(carved)
		balloon_alert(user, "book is carved out!")
		return
	if(!can_read_book(user))
		return
	if(!is_syndicate_agent(user))
		balloon_alert(user, "it's all coded gibberish!")
		return
	if(!length(get_unlearned_competency_names(user.mind)))
		balloon_alert(user, "you already know it all!")
		return
	balloon_alert(user, "studying...")
	if(!staged_study(user, src, study_time, study_remarks))
		return
	if(QDELETED(src) || QDELETED(user) || carved || !user.mind || CONFIG_GET(flag/disable_skill_competencies) || !is_syndicate_agent(user))
		return
	var/list/learned = get_unlearned_competency_names(user.mind)
	if(!length(learned))
		balloon_alert(user, "you already know it all!")
		return
	user.mind.grant_all_competencies(silent = TRUE)
	to_chat(user, span_notice("You finish reading [src]!"))
	to_chat(user, span_notice("You have learned [english_list(learned)]."))

/datum/uplink_item/device_tools/syndicate_training
	name = "Syndicate Accelerated Training Manual"
	desc = "A fireproof training manual that teaches a Syndicate agent every skill there is in a few seconds of reading. It will not burn, and it is useless to anyone who does not work for us."
	item = /obj/item/book/syndicate_training
	cost = 0
	limited_stock = 1
	surplus = 0
	cant_discount = TRUE

/datum/uplink_item/device_tools/syndicate_training/can_be_bought(datum/uplink_handler/source)
	if(CONFIG_GET(flag/disable_skill_competencies))
		return FALSE
	return ..()
