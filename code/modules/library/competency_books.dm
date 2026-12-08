/// Base training manual for studying or teaching a discrete skill competency.
/obj/item/book/competency
	name = "training manual"
	desc = "A Nanotrasen standardized technical training manual."
	icon = 'icons/obj/service/competency_books.dmi'
	icon_state = "book_basic_construction"
	unique = TRUE
	/// Typepath of the [/datum/competency] taught by this manual.
	var/competency_type

/obj/item/book/competency/Initialize(mapload)
	starting_title = name
	starting_author = "Nanotrasen Training Division"
	starting_content = build_starting_content()
	return ..()

/obj/item/book/competency/proc/build_starting_content()
	if(!competency_type)
		return "Standardized Nanotrasen training manual."
	var/datum/competency/comp = SSskills?.initialized ? GetCompetencyRef(competency_type) : null
	var/datum/competency/comp_path = competency_type
	var/comp_name = comp ? comp.name : initial(comp_path.name)
	var/comp_desc = comp ? comp.desc : initial(comp_path.desc)
	var/tier_name = comp ? comp.get_tier_name() : "Tier [initial(comp_path.tier)]"
	var/list/lines = list(
		"# [name]",
		"",
		"**Competency:** [comp_name]",
		"**Tier:** [tier_name]",
	)
	if(comp && length(comp.prerequisites))
		var/list/prereq_names = list()
		for(var/prereq_type in comp.prerequisites)
			var/datum/competency/prereq = GetCompetencyRef(prereq_type)
			if(prereq)
				prereq_names += prereq.name
		if(length(prereq_names))
			lines += "**Prerequisites:** [english_list(prereq_names)]"
	else
		lines += "**Prerequisites:** None"
	if(comp_desc)
		lines += ""
		lines += comp_desc
	return lines.Join("\n")

/obj/item/book/competency/examine(mob/user)
	. = ..()
	if(CONFIG_GET(flag/disable_skill_competencies) || !competency_type)
		return
	var/datum/competency/comp = GetCompetencyRef(competency_type)
	if(!comp)
		return
	. += span_notice("Covers <b>[comp.name]</b> ([comp.get_tier_name()]).")
	if(length(comp.prerequisites))
		var/list/prereq_names = list()
		for(var/prereq_type in comp.prerequisites)
			var/datum/competency/prereq = GetCompetencyRef(prereq_type)
			if(prereq)
				prereq_names += prereq.name
		if(length(prereq_names))
			. += span_notice("Requires: [english_list(prereq_names)].")
	. += span_notice("Use in-hand to study ([DisplayTimeText(comp.study_time)]), or bonk someone over the head while not in combat mode to teach them (requires Curator training or knowing the skill).")

/obj/item/book/competency/gen_random_icon_state()
	return

/obj/item/book/competency/get_attack_self_context(mob/living/user)
	return "Study"

/obj/item/book/competency/proc/can_teach(mob/living/teacher)
	if(!teacher || !competency_type)
		return FALSE
	return HAS_MIND_TRAIT(teacher, TRAIT_UNIVERSAL_TEACHER) || teacher.has_competency(competency_type)

/obj/item/book/competency/proc/check_study_eligibility(mob/living/student, mob/living/feedback_target, silent = FALSE)
	if(CONFIG_GET(flag/disable_skill_competencies))
		if(!silent && feedback_target)
			balloon_alert(feedback_target, "skill competencies are disabled!")
		return FALSE
	var/datum/competency/comp = competency_type ? GetCompetencyRef(competency_type) : null
	if(!comp)
		return FALSE
	if(carved)
		if(!silent && feedback_target)
			balloon_alert(feedback_target, "book is carved out!")
		return FALSE
	if(!isliving(student) || !student.mind)
		if(!silent && feedback_target)
			balloon_alert(feedback_target, "cannot learn from this!")
		return FALSE
	if(student.stat == DEAD)
		if(!silent && feedback_target)
			balloon_alert(feedback_target, "they are dead!")
		return FALSE
	if(student.mind.has_competency(competency_type))
		if(!silent && feedback_target)
			balloon_alert(feedback_target, student == feedback_target ? "you already know this!" : "already knows this!")
		return FALSE
	var/list/missing = student.mind.get_missing_competency_prerequisites(competency_type)
	if(length(missing))
		if(!silent && feedback_target)
			var/list/missing_names = list()
			for(var/datum/competency/prereq as anything in missing)
				missing_names += prereq.name
			balloon_alert(feedback_target, "requires [english_list(missing_names)] first!")
		return FALSE
	return TRUE

/obj/item/book/competency/proc/attempt_self_study(mob/living/user, skip_do_after = FALSE)
	if(!isliving(user))
		return FALSE
	if(!can_read_book(user))
		return FALSE
	if(!check_study_eligibility(user, user))
		return FALSE

	var/datum/competency/comp = GetCompetencyRef(competency_type)
	playsound(user, 'sound/items/handling/paper_pickup.ogg', 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	balloon_alert(user, "studying [comp.name]...")
	user.visible_message(span_notice("[user] opens [src] and begins studying [comp.name]."))

	if(!skip_do_after && !do_after(user, comp.study_time, target = user))
		return FALSE
	if(!check_study_eligibility(user, user))
		return FALSE
	if(!user.mind.add_competency(competency_type))
		return FALSE
	credit_book_to_reader(user)
	return TRUE

/obj/item/book/competency/proc/attempt_teach(mob/living/target_mob, mob/living/user, skip_do_after = FALSE)
	if(!ISADVANCEDTOOLUSER(user))
		return FALSE
	if(!can_teach(user))
		balloon_alert(user, "you don't know this skill!")
		return FALSE
	if(!check_study_eligibility(target_mob, user))
		return FALSE

	var/datum/competency/comp = GetCompetencyRef(competency_type)
	playsound(target_mob, SFX_PUNCH, 25, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	target_mob.visible_message(
		span_notice("[user] bonks [target_mob] over the head with [src] and starts drilling [comp.name] into [target_mob.p_their()] skull!"),
		span_notice("[user] bonks you over the head with [src] and starts teaching you [comp.name]!"),
	)
	balloon_alert(user, "teaching [comp.name]...")

	if(!skip_do_after && !do_after(user, comp.study_time, target = target_mob))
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
	return TRUE

/obj/item/book/competency/attack_self(mob/user)
	attempt_self_study(user)

/obj/item/book/competency/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isliving(interacting_with))
		return NONE
	if(interacting_with == user)
		attempt_self_study(user)
		return ITEM_INTERACT_SUCCESS
	attempt_teach(interacting_with, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/book/competency/laser
	name = "Energy Weapons Primer"
	icon_state = "book_laser"
	competency_type = /datum/competency/combat/laser

/obj/item/book/competency/firearms
	name = "Ballistic Firearms Manual"
	icon_state = "book_firearms"
	competency_type = /datum/competency/combat/firearms

/obj/item/book/competency/heavy
	name = "Heavy Ordnance Field Guide"
	icon_state = "book_heavy"
	competency_type = /datum/competency/combat/heavy

/obj/item/book/competency/basic_medicine
	name = "First Aid & Field Triage"
	icon_state = "book_basic_medicine"
	competency_type = /datum/competency/medical/basic

/obj/item/book/competency/surgery
	name = "Principles of Modern Surgery"
	icon_state = "book_surgery"
	competency_type = /datum/competency/medical/surgery

/obj/item/book/competency/pharmacology
	name = "Applied Pharmacology"
	icon_state = "book_pharmacology"
	competency_type = /datum/competency/chemistry/pharmacology

/obj/item/book/competency/basic_construction
	name = "Station Construction Basics"
	icon_state = "book_basic_construction"
	competency_type = /datum/competency/engineering/basic

/obj/item/book/competency/machinery
	name = "Industrial Machinery Assembly"
	icon_state = "book_machinery"
	competency_type = /datum/competency/engineering/machinery

/obj/item/book/competency/atmospherics
	name = "Atmospherics & Gas Handling"
	icon_state = "book_atmospherics"
	competency_type = /datum/competency/engineering/atmospherics

/obj/item/book/competency/robotics
	name = "Cybernetics & Exosuit Engineering"
	icon_state = "book_robotics"
	competency_type = /datum/competency/science/robotics

/obj/item/book/competency/botany
	name = "Hydroponics Field Manual"
	icon_state = "book_botany"
	competency_type = /datum/competency/service/botany

/obj/item/book/competency/mixology
	name = "The Bartender's Companion"
	icon_state = "book_mixology"
	competency_type = /datum/competency/service/mixology

/obj/item/book/competency/cooking
	name = "Galley Cookery Handbook"
	icon_state = "book_cooking"
	competency_type = /datum/competency/service/cooking

/// Uplink manual that teaches a Syndicate agent every competency at once. Fireproof, so it cannot be burned to destroy evidence by accident.
/obj/item/book/syndicate_training
	name = "Syndicate Accelerated Training Manual"
	desc = "A heavy, blood-red binder of compressed Syndicate field training, covering every skill an operative could need. 		Its pages are printed on fireproof polymer, so it will not burn. Only a Syndicate agent can make sense of its coded shorthand."
	icon = 'icons/obj/service/competency_books.dmi'
	icon_state = "book_syndicate"
	unique = TRUE
	resistance_flags = FIRE_PROOF
	starting_title = "Syndicate Accelerated Training Manual"
	starting_author = "Syndicate Training Directorate"
	starting_content = "The pages are dense with coded shorthand."
	/// How long reading the manual takes.
	var/study_time = 5 SECONDS

/obj/item/book/syndicate_training/gen_random_icon_state()
	return

/obj/item/book/syndicate_training/get_attack_self_context(mob/living/user)
	return "Study"

/// Returns TRUE if `user` works for the Syndicate and can read the manual.
/obj/item/book/syndicate_training/proc/is_syndicate_agent(mob/living/user)
	return IS_TRAITOR(user) || IS_NUKE_OP(user) || (ROLE_SYNDICATE in user.faction)

/obj/item/book/syndicate_training/attack_self(mob/living/user)
	if(!isliving(user) || !user.mind)
		return
	if(CONFIG_GET(flag/disable_skill_competencies))
		balloon_alert(user, "nothing to learn!")
		return
	if(!can_read_book(user))
		return
	if(!is_syndicate_agent(user))
		balloon_alert(user, "it's all coded gibberish!")
		return
	balloon_alert(user, "studying...")
	if(!do_after(user, study_time, target = user))
		return
	var/list/learned = list()
	for(var/comp_type in SSskills.all_competencies)
		if(user.mind.has_competency(comp_type))
			continue
		var/datum/competency/comp = GetCompetencyRef(comp_type)
		learned += comp.name
	if(!length(learned))
		balloon_alert(user, "you already know it all!")
		return
	user.mind.grant_all_competencies(silent = TRUE)
	to_chat(user, span_notice("You absorb the Syndicate's accelerated training and learn [english_list(learned)]."))
