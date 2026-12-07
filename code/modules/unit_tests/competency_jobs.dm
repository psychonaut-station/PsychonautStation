/// Job competency grants and skill sheet privacy.
/datum/unit_test/competency_jobs

/datum/unit_test/competency_jobs/Run()
	// Jobs only grant registered competencies, together with their prerequisites
	for(var/datum/job/job_type as anything in subtypesof(/datum/job))
		if(job_type == initial(job_type.abstract_type))
			continue
		var/datum/job/job = SSjob.get_job_type(job_type)
		if(!job)
			job = allocate(job_type)
		for(var/comp_type in job.starting_competencies)
			var/datum/competency/comp = GetCompetencyRef(comp_type)
			TEST_ASSERT_NOTNULL(comp, "[job_type] grants unregistered competency [comp_type].")
			for(var/prereq in comp.prerequisites)
				TEST_ASSERT((prereq in job.starting_competencies), "[job_type] grants [comp_type] without its prerequisite [prereq].")

	var/mob/living/carbon/human/consistent/engineer = allocate(/mob/living/carbon/human/consistent)
	engineer.mind_initialize()
	SSjob.get_job_type(/datum/job/station_engineer).after_spawn(engineer)
	TEST_ASSERT(engineer.has_competency(/datum/competency/engineering/advanced), "Spawning into a job should grant its competencies.")

	// Nobody else can see your skills
	var/mob/living/carbon/human/consistent/stranger = allocate(/mob/living/carbon/human/consistent)
	stranger.mind_initialize()
	TEST_ASSERT(!findtext(jointext(engineer.examine(stranger), " "), "my_skills"), "Examining someone must not link to their skills.")
	var/datum/competency_sheet/sheet = new(engineer)
	TEST_ASSERT_EQUAL(sheet.ui_status(stranger, sheet.ui_state(stranger)), UI_CLOSE, "Others must not open someone's skill sheet.")
	qdel(sheet)
