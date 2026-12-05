/// Unit tests for job starting competencies, lobby safety, and private skill sheet access control.
/datum/unit_test/competency_jobs

/datum/unit_test/competency_jobs/proc/verify_job_grants(job_type, list/expected_competencies, use_after_spawn = TRUE)
	var/datum/job/job = SSjob.get_job_type(job_type)
	TEST_ASSERT_NOTNULL(job, "Job singleton missing for [job_type].")

	var/mob/living/carbon/human/consistent/subject = allocate(/mob/living/carbon/human/consistent)
	subject.mind_initialize()

	if(use_after_spawn)
		job.after_spawn(subject)
	else
		subject.mind.set_assigned_role(job)

	TEST_ASSERT_EQUAL(length(subject.mind.competencies), length(expected_competencies), "[job_type] granted [length(subject.mind.competencies)] competencies, expected [length(expected_competencies)].")
	for(var/comp_type in expected_competencies)
		TEST_ASSERT(subject.mind.has_competency(comp_type), "[job_type] failed to grant expected competency [comp_type].")
	return subject

/datum/unit_test/competency_jobs/Run()
	for(var/datum/job/job_type as anything in subtypesof(/datum/job))
		if(job_type == initial(job_type.abstract_type))
			continue
		var/datum/job/job = SSjob.get_job_type(job_type)
		if(!job)
			job = allocate(job_type)
		for(var/comp_type in job.starting_competencies)
			TEST_ASSERT((comp_type in SSskills.all_competencies), "Job [job_type] references unregistered competency [comp_type].")
			var/datum/competency/comp = GetCompetencyRef(comp_type)
			for(var/prereq in comp.prerequisites)
				TEST_ASSERT((prereq in job.starting_competencies), "Job [job_type] grants [comp_type] without prerequisite [prereq].")

	verify_job_grants(/datum/job/captain, SSskills.all_competencies)

	var/mob/living/carbon/human/consistent/curator = verify_job_grants(/datum/job/curator, list())
	TEST_ASSERT(HAS_MIND_TRAIT(curator, TRAIT_UNIVERSAL_TEACHER), "Curator should receive TRAIT_UNIVERSAL_TEACHER on spawn.")

	verify_job_grants(/datum/job/doctor, list(
		/datum/competency/medical/basic,
		/datum/competency/medical/surgery,
		/datum/competency/chemistry/pharmacology,
	))
	verify_job_grants(/datum/job/paramedic, list(
		/datum/competency/medical/basic,
	))
	verify_job_grants(/datum/job/roboticist, list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
		/datum/competency/medical/basic,
		/datum/competency/medical/surgery,
	))
	verify_job_grants(/datum/job/scientist, list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
		/datum/competency/chemistry/pharmacology,
		/datum/competency/chemistry/pharmaceuticals,
	))
	verify_job_grants(/datum/job/station_engineer, list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
		/datum/competency/engineering/advanced,
	))
	verify_job_grants(/datum/job/worker, list(
		/datum/competency/engineering/basic,
	))
	verify_job_grants(/datum/job/janitor, list(
		/datum/competency/engineering/basic,
	))
	verify_job_grants(/datum/job/bartender, list(
		/datum/competency/combat/laser,
		/datum/competency/combat/firearms,
	))
	verify_job_grants(/datum/job/security_officer, list(
		/datum/competency/combat/laser,
		/datum/competency/combat/firearms,
		/datum/competency/medical/basic,
	))
	verify_job_grants(/datum/job/assistant, list())

	verify_job_grants(/datum/job/ert/commander, SSskills.all_competencies, use_after_spawn = FALSE)
	verify_job_grants(/datum/job/ert/engineer, list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
		/datum/competency/engineering/advanced,
		/datum/competency/combat/laser,
	), use_after_spawn = FALSE)
	verify_job_grants(/datum/job/nuclear_operative, list(
		/datum/competency/combat/laser,
		/datum/competency/combat/firearms,
		/datum/competency/combat/heavy,
		/datum/competency/medical/basic,
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
	), use_after_spawn = FALSE)
	verify_job_grants(/datum/job/space_pirate, list(
		/datum/competency/combat/laser,
		/datum/competency/combat/firearms,
		/datum/competency/engineering/basic,
	), use_after_spawn = FALSE)

	var/mob/dead/new_player/lobby_player = allocate(/mob/dead/new_player)
	lobby_player.mind_initialize()
	lobby_player.mind.set_assigned_role(SSjob.get_job_type(/datum/job/captain))
	TEST_ASSERT_EQUAL(length(lobby_player.mind.competencies), 0, "Lobby new_player must not receive competencies before spawning.")

	var/mob/living/carbon/human/consistent/human_a = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/consistent/human_b = allocate(/mob/living/carbon/human/consistent)
	human_a.mind_initialize()
	human_b.mind_initialize()

	var/other_examine_text = jointext(human_a.examine(human_b), "\n")
	TEST_ASSERT(!findtext(other_examine_text, "my_skills"), "Examining another player must not expose my_skills href.")
	TEST_ASSERT(!findtext(other_examine_text, "My Skills"), "Examining another player must not expose My Skills link.")

	var/self_examine_text = jointext(human_a.examine(human_a), "\n")
	TEST_ASSERT(findtext(self_examine_text, "my_skills"), "Self-examine must include my_skills link.")

	var/datum/competency_sheet/sheet = new(human_a)
	TEST_ASSERT_EQUAL(sheet.ui_status(human_b, sheet.ui_state(human_b)), UI_CLOSE, "Competency sheet must return UI_CLOSE for non-owners.")
	TEST_ASSERT_EQUAL(length(sheet.ui_data(human_b)), 0, "Competency sheet must return empty ui_data for non-owners.")
	TEST_ASSERT_EQUAL(sheet.ui_status(human_a, sheet.ui_state(human_a)), UI_INTERACTIVE, "Competency sheet must return UI_INTERACTIVE for owner.")

	var/list/self_data = sheet.ui_data(human_a)
	TEST_ASSERT_EQUAL(length(self_data["competencies"]), 10, "Competency sheet ui_data should contain all 10 competencies for owner.")
	qdel(sheet)
