/// Unit tests for competency training manuals, head-bonk teaching, library console printing, and skill injectors.
/datum/unit_test/competency_books

/datum/unit_test/competency_books/Run()
	for(var/comp_type in SSskills.all_competencies)
		var/datum/competency/comp = SSskills.all_competencies[comp_type]
		TEST_ASSERT_EQUAL(comp.study_time, 20 SECONDS, "Competency [comp_type] study_time must be 20 SECONDS.")
		var/obj/item/book/competency/book_type = SSlibrary.printable_skill_books[comp.id]
		TEST_ASSERT_NOTNULL(book_type, "Competency [comp.id] is missing a printable skill book.")
		TEST_ASSERT_EQUAL(initial(book_type.competency_type), comp_type, "Printable skill book [book_type] competency_type mismatch.")
		TEST_ASSERT_EQUAL(initial(book_type.unique), TRUE, "Skill book [book_type] must have unique = TRUE.")

	var/mob/living/carbon/human/consistent/student = allocate(/mob/living/carbon/human/consistent)
	student.mind_initialize()
	var/obj/item/book/competency/basic_med_book = allocate(/obj/item/book/competency/basic_medicine)
	var/obj/item/book/competency/surgery_book = allocate(/obj/item/book/competency/surgery)

	TEST_ASSERT_EQUAL(surgery_book.attempt_self_study(student, skip_do_after = TRUE), FALSE, "Unskilled human should fail self-study of Surgery without Basic Medicine.")
	TEST_ASSERT_EQUAL(student.has_competency(/datum/competency/medical/surgery), FALSE, "Student must not gain Surgery after failed study.")

	TEST_ASSERT_EQUAL(basic_med_book.attempt_self_study(student, skip_do_after = TRUE), TRUE, "Unskilled human should succeed self-studying Basic Medicine.")
	TEST_ASSERT_EQUAL(student.has_competency(/datum/competency/medical/basic), TRUE, "Student should have Basic Medicine after studying.")
	TEST_ASSERT(!QDELETED(basic_med_book), "Skill book must not be consumed on self-study.")
	TEST_ASSERT_EQUAL(basic_med_book.attempt_self_study(student, skip_do_after = TRUE), FALSE, "Repeat self-study of already known competency must fail.")

	TEST_ASSERT_EQUAL(surgery_book.attempt_self_study(student, skip_do_after = TRUE), TRUE, "Student with Basic Medicine should succeed self-studying Surgery.")
	TEST_ASSERT_EQUAL(student.has_competency(/datum/competency/medical/surgery), TRUE, "Student should have Surgery after studying.")

	var/mob/living/carbon/human/consistent/assistant = allocate(/mob/living/carbon/human/consistent)
	assistant.mind_initialize()
	SSjob.get_job_type(/datum/job/assistant).after_spawn(assistant)

	var/mob/living/carbon/human/consistent/pupil = allocate(/mob/living/carbon/human/consistent)
	pupil.mind_initialize()

	TEST_ASSERT_EQUAL(basic_med_book.can_teach(assistant), FALSE, "Unskilled assistant should not be able to teach Basic Medicine.")
	TEST_ASSERT_EQUAL(basic_med_book.attempt_teach(pupil, assistant, skip_do_after = TRUE), FALSE, "Unskilled assistant head-bonk teaching must fail.")

	var/mob/living/carbon/human/consistent/curator = allocate(/mob/living/carbon/human/consistent)
	curator.mind_initialize()
	SSjob.get_job_type(/datum/job/curator).after_spawn(curator)
	TEST_ASSERT(HAS_MIND_TRAIT(curator, TRAIT_UNIVERSAL_TEACHER), "Curator must have TRAIT_UNIVERSAL_TEACHER.")
	TEST_ASSERT_EQUAL(length(curator.mind.competencies), 0, "Curator should start with 0 competencies.")

	TEST_ASSERT_EQUAL(surgery_book.attempt_teach(pupil, curator, skip_do_after = TRUE), FALSE, "Curator teaching Surgery must fail before pupil learns Basic Medicine.")
	TEST_ASSERT_EQUAL(basic_med_book.attempt_teach(pupil, curator, skip_do_after = TRUE), TRUE, "Curator should teach Basic Medicine via head-bonk.")
	TEST_ASSERT_EQUAL(pupil.has_competency(/datum/competency/medical/basic), TRUE, "Pupil should have Basic Medicine after Curator teaching.")
	TEST_ASSERT_EQUAL(surgery_book.attempt_teach(pupil, curator, skip_do_after = TRUE), TRUE, "Curator should teach Surgery once pupil has Basic Medicine.")
	TEST_ASSERT_EQUAL(pupil.has_competency(/datum/competency/medical/surgery), TRUE, "Pupil should have Surgery after Curator teaching.")

	var/mob/living/carbon/human/consistent/builder = allocate(/mob/living/carbon/human/consistent)
	builder.mind_initialize()
	builder.mind.add_competency(/datum/competency/engineering/basic, silent = TRUE)
	var/obj/item/book/competency/construction_book = allocate(/obj/item/book/competency/basic_construction)
	TEST_ASSERT_EQUAL(construction_book.can_teach(builder), TRUE, "Skilled non-Curator should be able to teach known competency.")
	TEST_ASSERT_EQUAL(construction_book.attempt_teach(pupil, builder, skip_do_after = TRUE), TRUE, "Skilled non-Curator should teach Basic Construction.")
	TEST_ASSERT_EQUAL(pupil.has_competency(/datum/competency/engineering/basic), TRUE, "Pupil should have Basic Construction after peer teaching.")

	var/obj/machinery/computer/libraryconsole/bookmanagement/console = allocate(/obj/machinery/computer/libraryconsole/bookmanagement)
	TEST_ASSERT_EQUAL(console.can_print_skill_books(curator), TRUE, "Curator should be authorized to print skill books.")
	TEST_ASSERT_EQUAL(console.can_print_skill_books(assistant), FALSE, "Unskilled assistant without library access should not be authorized to print skill books.")

	var/obj/item/book/competency/printed = console.print_skill_book("surgery")
	TEST_ASSERT(istype(printed, /obj/item/book/competency/surgery), "print_skill_book('surgery') must spawn /obj/item/book/competency/surgery.")
	TEST_ASSERT_EQUAL(printed.loc, console.loc, "Printed skill book must spawn at console.loc.")
	qdel(printed)

	var/mob/living/carbon/human/consistent/injector_subject = allocate(/mob/living/carbon/human/consistent)
	injector_subject.mind_initialize()

	var/obj/item/skill_injector/surgery_injector = allocate(/obj/item/skill_injector, null, /datum/competency/medical/surgery)
	TEST_ASSERT_EQUAL(surgery_injector.inject_target(injector_subject, injector_subject, skip_do_after = TRUE), FALSE, "Standard skill injector must enforce prerequisites.")
	TEST_ASSERT_EQUAL(surgery_injector.used, FALSE, "Failed standard injector must remain unused.")

	var/obj/item/skill_injector/basic_injector = allocate(/obj/item/skill_injector, null, /datum/competency/medical/basic)
	TEST_ASSERT_EQUAL(basic_injector.inject_target(injector_subject, injector_subject, skip_do_after = TRUE), TRUE, "Standard skill injector should grant Basic Medicine.")
	TEST_ASSERT_EQUAL(basic_injector.used, TRUE, "Standard skill injector must be marked used after injection.")
	TEST_ASSERT_EQUAL(injector_subject.has_competency(/datum/competency/medical/basic), TRUE, "Subject should have Basic Medicine after injection.")
	TEST_ASSERT_EQUAL(basic_injector.inject_target(pupil, injector_subject, skip_do_after = TRUE), FALSE, "Used skill injector must fail on second use.")

	var/mob/living/carbon/human/consistent/syndie_subject = allocate(/mob/living/carbon/human/consistent)
	syndie_subject.mind_initialize()
	var/obj/item/skill_injector/syndicate/syndie_injector = allocate(/obj/item/skill_injector/syndicate, null, /datum/competency/combat/heavy)
	TEST_ASSERT_EQUAL(syndie_injector.inject_target(syndie_subject, syndie_subject, skip_do_after = TRUE), TRUE, "Syndicate skill injector must bypass prerequisites.")
	TEST_ASSERT_EQUAL(syndie_injector.used, TRUE, "Syndicate skill injector must be marked used after injection.")
	TEST_ASSERT_EQUAL(syndie_subject.has_competency(/datum/competency/combat/heavy), TRUE, "Subject should have Heavy Ordnance after Syndicate injector.")
	TEST_ASSERT_EQUAL(syndie_injector.inject_target(injector_subject, syndie_subject, skip_do_after = TRUE), FALSE, "Used Syndicate skill injector must fail on second use.")

	var/obj/item/skill_injector/random/random_injector = allocate(/obj/item/skill_injector/random)
	TEST_ASSERT_NOTNULL(random_injector.competency_type, "Random skill injector must initialize with a competency_type.")
	var/datum/competency/random_comp = GetCompetencyRef(random_injector.competency_type)
	TEST_ASSERT_NOTNULL(random_comp, "Random skill injector competency_type must be registered.")
	TEST_ASSERT(random_comp.tier == COMPETENCY_TIER_BASIC || random_comp.tier == COMPETENCY_TIER_INTERMEDIATE, "Random skill injector must pick a Basic or Intermediate competency.")
