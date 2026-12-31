/// Skill competency tests: registry integrity, mind storage, bypasses and learning by doing.
/// Competencies are picked from the registry where possible, so adding, removing or retuning skills does not break the tests.
/datum/unit_test/competencies

/// Returns a mob with a fresh mind and no competencies.
/datum/unit_test/competencies/proc/allocate_learner()
	var/mob/living/carbon/human/consistent/learner = allocate(/mob/living/carbon/human/consistent)
	learner.mind_initialize()
	return learner

/// Returns a registered competency that has prerequisites.
/datum/unit_test/competencies/proc/find_competency_with_prerequisites()
	for(var/comp_type in SSskills.competency_skills)
		var/datum/skill/comp = SSskills.competency_skills[comp_type]
		if(length(comp.prerequisites))
			return comp

/// Returns a registered competency without prerequisites that can be learned by doing.
/datum/unit_test/competencies/proc/find_practicable_competency()
	for(var/comp_type in SSskills.competency_skills)
		var/datum/skill/comp = SSskills.competency_skills[comp_type]
		if(!length(comp.prerequisites) && get_competency_practice_threshold(comp_type) > 0)
			return comp

/// Returns the skillchip type that grants `competency_type`.
/datum/unit_test/competencies/proc/find_competency_skillchip(competency_type)
	for(var/obj/item/skillchip/competency/chip_type as anything in subtypesof(/obj/item/skillchip/competency))
		if(initial(chip_type.competency_type) == competency_type)
			return chip_type
	TEST_FAIL("No skillchip grants [competency_type].")

/datum/unit_test/competencies/proc/has_prerequisite_cycle(comp_type, list/visit_state)
	if(visit_state[comp_type] == 2)
		return FALSE
	if(visit_state[comp_type] == 1)
		return TRUE
	visit_state[comp_type] = 1
	var/datum/skill/comp = GetSkillRef(comp_type)
	for(var/prereq in comp.prerequisites)
		if(has_prerequisite_cycle(prereq, visit_state))
			return TRUE
	visit_state[comp_type] = 2
	return FALSE

/datum/unit_test/competencies/Run()
	var/list/visit_state = list()
	for(var/comp_type in SSskills.competency_skills)
		var/datum/skill/comp = SSskills.competency_skills[comp_type]
		for(var/prereq in comp.prerequisites)
			TEST_ASSERT(prereq in SSskills.competency_skills, "[comp_type] requires unregistered competency [prereq].")
		TEST_ASSERT(!has_prerequisite_cycle(comp_type, visit_state), "Prerequisite cycle involving [comp_type].")

	var/datum/skill/advanced = find_competency_with_prerequisites()
	var/mob/living/carbon/human/consistent/learner = allocate_learner()
	var/mob/living/carbon/human/consistent/unskilled = allocate_learner()
	TEST_ASSERT(!learner.mind.add_competency(advanced.type, silent = TRUE), "Prerequisites must be enforced.")
	TEST_ASSERT(learner.mind.add_competency(advanced.type, bypass_prereqs = TRUE, silent = TRUE), "bypass_prereqs should skip prerequisites.")
	TEST_ASSERT(!learner.mind.add_competency(advanced.type, silent = TRUE), "A known competency must not be added twice.")
	for(var/skill_type in GLOB.skill_types)
		if(skill_type in SSskills.competency_skills)
			continue
		TEST_ASSERT(!learner.mind.add_competency(skill_type, bypass_prereqs = TRUE, silent = TRUE), "Levelled skill [skill_type] must not be learnable as a competency.")
		break
	TEST_ASSERT(unskilled.get_competency_delay(advanced.type, 1 SECONDS) > learner.get_competency_delay(advanced.type, 1 SECONDS), "Unskilled actions should be slower.")

	ADD_TRAIT(unskilled, TRAIT_OMNICOMPETENT, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(unskilled.has_competency(advanced.type), "TRAIT_OMNICOMPETENT should pass every competency check.")
	REMOVE_TRAIT(unskilled, TRAIT_OMNICOMPETENT, TRAIT_SOURCE_UNIT_TESTS)
	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot)
	TEST_ASSERT(borg.has_competency(advanced.type), "Silicons should pass every competency check.")

	var/mob/living/carbon/human/consistent/new_body = allocate(/mob/living/carbon/human/consistent)
	learner.mind.transfer_to(new_body)
	TEST_ASSERT(new_body.has_competency(advanced.type), "Competencies should follow the mind.")
	new_body.mind.copy_competencies_to(unskilled.mind)
	TEST_ASSERT(unskilled.has_competency(advanced.type), "copy_competencies_to should copy known competencies.")
	unskilled.mind.forget_all_competencies()
	for(var/comp_type in SSskills.competency_skills)
		TEST_ASSERT(!unskilled.mind.has_competency(comp_type), "forget_all_competencies should forget [comp_type].")

	// Learning by doing
	TEST_ASSERT(!unskilled.mind.add_competency_practice(advanced.type), "Practice must not count without prerequisites.")
	var/datum/skill/practicable = find_practicable_competency()
	var/threshold = get_competency_practice_threshold(practicable.type)
	for(var/i in 1 to threshold - 1)
		unskilled.mind.add_competency_practice(practicable.type)
	TEST_ASSERT(!unskilled.has_competency(practicable.type), "Practice must not teach before the threshold.")
	unskilled.mind.add_competency_practice(practicable.type)
	TEST_ASSERT(unskilled.has_competency(practicable.type), "Reaching the practice threshold should teach the competency.")

	var/mob/living/carbon/human/consistent/repeater = allocate_learner()
	TEST_ASSERT(repeater.practice_competency_once(practicable.type, get_practice_spot("cable", repeater)), "Work on something new should count as practice.")
	TEST_ASSERT(!repeater.practice_competency_once(practicable.type, get_practice_spot("cable", repeater)), "Redoing the same work must not count as practice.")
	TEST_ASSERT(repeater.practice_competency_once(practicable.type, get_practice_spot("wall", repeater)), "Different work on the same spot should count as practice.")
	TEST_ASSERT_EQUAL(repeater.mind.get_competency_practice(practicable.type), 2, "Only new work should give practice points.")

/// Books, teaching, skillchips and the library printer.
/datum/unit_test/competencies/learning

/datum/unit_test/competencies/learning/Run()
	var/datum/skill/advanced = find_competency_with_prerequisites()
	var/datum/skill/basic = find_practicable_competency()
	var/mob/living/carbon/human/consistent/student = allocate_learner()

	var/obj/item/book/competency/book = allocate(SSlibrary.printable_skill_books[advanced.type])
	TEST_ASSERT(!book.attempt_self_study(student, skip_do_after = TRUE), "Books must enforce prerequisites.")
	for(var/prereq in advanced.prerequisites)
		student.mind.add_competency(prereq, bypass_prereqs = TRUE, silent = TRUE)
	TEST_ASSERT(book.attempt_self_study(student, skip_do_after = TRUE), "Books should teach once the prerequisites are known.")

	var/mob/living/carbon/human/consistent/pupil = allocate_learner()
	var/mob/living/carbon/human/consistent/teacher = allocate_learner()
	var/obj/item/book/competency/basic_book = allocate(SSlibrary.printable_skill_books[basic.type])
	TEST_ASSERT(!basic_book.can_teach(teacher), "Someone who does not know a skill must not teach it.")
	ADD_TRAIT(teacher.mind, TRAIT_UNIVERSAL_TEACHER, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(basic_book.attempt_teach(pupil, teacher, skip_do_after = TRUE), "TRAIT_UNIVERSAL_TEACHER should allow teaching any skill.")

	var/mob/living/carbon/human/consistent/chip_user = allocate_learner()
	var/obj/item/skillchip/competency/advanced_chip = allocate(find_competency_skillchip(advanced.type))
	chip_user.implant_skillchip(advanced_chip, force = TRUE)
	TEST_ASSERT(advanced_chip.try_activate_skillchip(silent = TRUE), "Skillchips must enforce prerequisites.")
	var/obj/item/skillchip/competency/basic_chip = allocate(find_competency_skillchip(basic.type))
	chip_user.implant_skillchip(basic_chip, force = TRUE)
	basic_chip.try_activate_skillchip(silent = TRUE)
	TEST_ASSERT(chip_user.has_competency(basic.type), "An active skillchip should grant its competency.")
	chip_user.remove_skillchip(basic_chip, silent = TRUE)
	TEST_ASSERT(!chip_user.has_competency(basic.type), "Removing a skillchip should take its competency back.")
	chip_user.mind.add_competency(basic.type, silent = TRUE)
	chip_user.implant_skillchip(basic_chip, force = TRUE)
	basic_chip.try_activate_skillchip(silent = TRUE, force = TRUE)
	chip_user.remove_skillchip(basic_chip, silent = TRUE)
	TEST_ASSERT(chip_user.has_competency(basic.type), "Removing a skillchip must not take away a competency learned some other way.")

	// Swapping between two bodies that both have the same chip
	var/mob/living/carbon/human/consistent/first_body = allocate_learner()
	var/mob/living/carbon/human/consistent/second_body = allocate_learner()
	for(var/mob/living/carbon/human/consistent/body as anything in list(first_body, second_body))
		var/obj/item/skillchip/competency/body_chip = allocate(find_competency_skillchip(basic.type))
		body.implant_skillchip(body_chip, force = TRUE)
		body_chip.try_activate_skillchip(silent = TRUE)
	var/datum/mind/first_mind = first_body.mind
	var/datum/mind/second_mind = second_body.mind
	first_mind.transfer_to(second_body)
	second_mind.transfer_to(first_body)
	TEST_ASSERT(first_mind.has_competency(basic.type), "The first mind to swap should get the competency of the identical chip in its new body.")
	TEST_ASSERT(second_mind.has_competency(basic.type), "The second mind to swap should get the competency of the identical chip in its new body.")
	var/mob/living/carbon/human/consistent/chipless_body = allocate(/mob/living/carbon/human/consistent)
	first_mind.transfer_to(chipless_body)
	TEST_ASSERT(!first_mind.has_competency(basic.type), "A chip's competency must stay behind with the body it is in.")

	var/obj/machinery/computer/libraryconsole/bookmanagement/console = allocate(/obj/machinery/computer/libraryconsole/bookmanagement)
	SSskills.skeleton_crew_override = FALSE
	TEST_ASSERT(!console.can_print_skill_books(student), "Crew without library access must not print skill books.")
	SSskills.skeleton_crew_override = TRUE
	TEST_ASSERT(console.can_print_skill_books(student), "On a skeleton crew anyone should be able to print skill books.")

/datum/unit_test/competencies/learning/Destroy()
	SSskills.skeleton_crew_override = null
	return ..()

/// Penalties for working without the right competency.
/datum/unit_test/competencies/penalties

/datum/unit_test/competencies/penalties/Run()
	var/mob/living/carbon/human/consistent/unskilled = allocate_learner()
	var/mob/living/carbon/human/consistent/trained = allocate_learner()
	trained.mind.grant_all_competencies()

	// Guns
	var/obj/item/gun/ballistic/automatic/pistol/pistol = allocate(/obj/item/gun/ballistic/automatic/pistol)
	TEST_ASSERT(pistol.get_unskilled_spread(unskilled) > pistol.get_unskilled_spread(trained), "Unskilled shooters should get extra spread.")
	TEST_ASSERT(!pistol.roll_unskilled_jam(trained, chance = 100), "Trained shooters must never jam.")
	TEST_ASSERT(pistol.roll_unskilled_jam(unskilled, chance = 100), "Unskilled shooters should be able to jam.")
	var/mob/living/carbon/human/consistent/npc = allocate(/mob/living/carbon/human/consistent)
	TEST_ASSERT(!pistol.is_unskilled_user(npc), "Mindless mobs must not get weapon penalties.")
	var/mob/living/carbon/human/consistent/trainee = allocate_learner()
	trainee.mind.add_competency(/datum/skill/combat/laser, silent = TRUE)
	pistol.practice_handling(trainee)
	TEST_ASSERT_EQUAL(trainee.mind.get_competency_practice(/datum/skill/combat/firearms), 0, "Handling a gun that was not fired must not count as practice.")
	pistol.shoot_live_shot(trainee, pbtarget = npc, message = FALSE)
	pistol.practice_handling(trainee)
	pistol.practice_handling(trainee)
	TEST_ASSERT_EQUAL(trainee.mind.get_competency_practice(/datum/skill/combat/firearms), 1, "Handling a gun should count as practice once per shot fired.")
	var/obj/item/gun/ballistic/automatic/m90/unrestricted/carbine = allocate(/obj/item/gun/ballistic/automatic/m90/unrestricted)
	carbine.underbarrel.roll_unskilled_jam(unskilled, chance = 100)
	TEST_ASSERT(carbine.underbarrel.competency_jammed, "Unskilled shooters should be able to jam an underbarrel grenade launcher.")
	carbine.attack_self(trained)
	TEST_ASSERT(!carbine.underbarrel.competency_jammed, "Using the carbine in hand should clear its underbarrel's jam.")
	for(var/practice_type in list(/obj/item/gun/energy/e_gun/mini/practice_phaser, /obj/item/gun/energy/laser/carbine/practice, /obj/item/gun/energy/laser/practice))
		var/obj/item/gun/practice_gun = allocate(practice_type)
		TEST_ASSERT(!practice_gun.is_unskilled_user(unskilled), "[practice_type] is for practice, so anyone should be able to use it.")
		TEST_ASSERT_EQUAL(practice_gun.get_trained_competency(), /datum/skill/combat/laser, "[practice_type] should train Laser Weapons.")

	// Medicine
	var/obj/item/stack/medical/suture/suture = allocate(/obj/item/stack/medical/suture)
	TEST_ASSERT(suture.get_treatment_delay(unskilled, suture.other_delay) > suture.get_treatment_delay(trained, suture.other_delay), "Unskilled first aid should be slower.")
	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent)
	var/datum/surgery_operation/limb/amputate/operation = GLOB.operations.operations_by_typepath[/datum/surgery_operation/limb/amputate]
	TEST_ASSERT(UNLINT(operation.get_surgeon_surgery_speed_mod(patient, unskilled, scalpel)) > UNLINT(operation.get_surgeon_surgery_speed_mod(patient, trained, scalpel)), "Unskilled surgery should be slower.")

	// Chemistry: unskilled labels must tell every dispenser button apart
	var/obj/machinery/chem_dispenser/dispenser = allocate(/obj/machinery/chem_dispenser)
	var/list/seen_labels = list()
	for(var/reagent_type in dispenser.dispensable_reagents | dispenser.upgrade_reagents | dispenser.emagged_reagents)
		var/datum/reagent/reagent = GLOB.chemical_reagents_list[reagent_type]
		var/label = reagent.get_unskilled_label()
		TEST_ASSERT(!(label in seen_labels), "Two dispenser reagents share the unskilled label [label].")
		seen_labels += label
	for(var/list/entry as anything in dispenser.ui_data(unskilled)["chemicals"])
		TEST_ASSERT_NOTEQUAL(entry["title"], entry["id"], "Unskilled users must not see dispenser reagent names.")

	var/water = /datum/reagent/water::name
	var/obj/machinery/chem_master/master = allocate(/obj/machinery/chem_master)
	var/obj/item/reagent_containers/cup/beaker/beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	beaker.reagents.add_reagent(/datum/reagent/water, 10)
	beaker.forceMove(master)
	master.beaker = beaker
	TEST_ASSERT_NOTEQUAL(master.ui_data(unskilled)["beaker"]["contents"][1]["name"], water, "Unskilled users must not see reagent names in the ChemMaster.")
	TEST_ASSERT_EQUAL(master.ui_data(trained)["beaker"]["contents"][1]["name"], water, "Trained users should see reagent names in the ChemMaster.")
	ADD_TRAIT(unskilled, TRAIT_REAGENT_SCANNER, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(!findtext(jointext(beaker.examine(unskilled), " "), "units of [water]"), "Unskilled users must not see reagent names on examine.")

/// Job grants, power crisis training and the job greeting.
/datum/unit_test/competencies/jobs

/datum/unit_test/competencies/jobs/Run()
	for(var/datum/job/job_type as anything in subtypesof(/datum/job))
		if(job_type == initial(job_type.abstract_type))
			continue
		var/datum/job/job = SSjob.get_job_type(job_type) || allocate(job_type)
		for(var/comp_type in job.get_starting_competencies())
			var/datum/skill/comp = GetSkillRef(comp_type)
			TEST_ASSERT(comp?.is_competency(), "[job_type] grants unregistered competency [comp_type].")

	var/mob/living/carbon/human/consistent/engineer = allocate_learner()
	var/datum/job/engineer_job = SSjob.get_job_type(/datum/job/station_engineer)
	engineer_job.after_spawn(engineer)
	for(var/comp_type in engineer_job.get_starting_competencies())
		TEST_ASSERT(engineer.has_competency(comp_type), "Spawning into a job should grant [comp_type].")
		var/datum/skill/comp = GetSkillRef(comp_type)
		for(var/prereq in comp.prerequisites)
			TEST_ASSERT(engineer.has_competency(prereq), "Spawning into a job should also grant [comp_type]'s prerequisite [prereq].")

	var/mob/living/carbon/human/consistent/glitch = allocate_learner()
	glitch.mind.set_assigned_role(SSjob.get_job_type(/datum/job/bitrunning_glitch))
	TEST_ASSERT(glitch.has_competency(/datum/skill/combat/firearms), "Virtual antagonists should know how to use the guns they spawn with.")

	var/mob/living/carbon/human/consistent/avatar = allocate_learner()
	avatar.mind.set_assigned_role(SSjob.get_job_type(/datum/job/bit_avatar))
	for(var/comp_type in SSskills.competency_skills)
		TEST_ASSERT(avatar.has_competency(comp_type), "Bitrunning avatars should know [comp_type].")

	var/mob/living/carbon/human/consistent/latejoiner = allocate_learner()
	TEST_ASSERT(SSskills.grant_power_crisis_training(latejoiner), "Latejoiners should get power crisis training.")
	for(var/comp_type in SSskills.power_crisis_competencies)
		TEST_ASSERT(latejoiner.has_competency(comp_type), "Power crisis training should teach [comp_type].")

	var/greeting = engineer_job.get_skill_information()
	for(var/comp_type in engineer_job.get_starting_competencies())
		var/datum/skill/comp = GetSkillRef(comp_type)
		TEST_ASSERT(findtext(greeting, comp.name), "The job greeting should name [comp_type].")
		for(var/datum/skill/prereq as anything in comp.prerequisites)
			TEST_ASSERT(findtext(greeting, initial(prereq.name)), "The job greeting should also name [comp_type]'s prerequisite [prereq].")
