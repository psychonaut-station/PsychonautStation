/// Learning competencies from books, teaching, the library printer, and injectors.
/datum/unit_test/competency_books

/datum/unit_test/competency_books/Run()
	var/mob/living/carbon/human/consistent/student = allocate(/mob/living/carbon/human/consistent)
	student.mind_initialize()
	var/obj/item/book/competency/basic_med_book = allocate(/obj/item/book/competency/basic_medicine)
	var/obj/item/book/competency/surgery_book = allocate(/obj/item/book/competency/surgery)

	// Self-study respects prerequisites
	TEST_ASSERT(!surgery_book.attempt_self_study(student, skip_do_after = TRUE), "Surgery must not be learnable before Basic Medicine.")
	TEST_ASSERT(basic_med_book.attempt_self_study(student, skip_do_after = TRUE), "Basic Medicine should be learnable from its book.")
	TEST_ASSERT(surgery_book.attempt_self_study(student, skip_do_after = TRUE), "Surgery should be learnable once Basic Medicine is known.")

	// Only someone who knows a skill, or the Curator, can teach it
	var/mob/living/carbon/human/consistent/pupil = allocate(/mob/living/carbon/human/consistent)
	pupil.mind_initialize()
	var/mob/living/carbon/human/consistent/curator = allocate(/mob/living/carbon/human/consistent)
	curator.mind_initialize()
	SSjob.get_job_type(/datum/job/curator).after_spawn(curator)
	TEST_ASSERT(!basic_med_book.can_teach(pupil), "Someone who does not know a skill must not teach it.")
	TEST_ASSERT(basic_med_book.attempt_teach(pupil, curator, skip_do_after = TRUE), "The Curator should be able to teach any skill.")

	// Printing needs library access, except on a skeleton crew
	var/mob/living/carbon/human/consistent/visitor = allocate(/mob/living/carbon/human/consistent)
	visitor.mind_initialize()
	var/obj/machinery/computer/libraryconsole/bookmanagement/console = allocate(/obj/machinery/computer/libraryconsole/bookmanagement)
	SSskills.skeleton_crew_override = FALSE
	TEST_ASSERT(!console.can_print_skill_books(visitor), "Crew without library access must not print skill books.")
	SSskills.skeleton_crew_override = TRUE
	TEST_ASSERT(console.can_print_skill_books(visitor), "On a skeleton crew anyone should be able to print skill books.")

	// Chips and injectors respect prerequisites, Syndicate ones do not, and all are single use
	var/obj/item/skill_injector/chip/machinery_chip = allocate(/obj/item/skill_injector/chip/machinery)
	TEST_ASSERT(!machinery_chip.inject_target(visitor, visitor, skip_do_after = TRUE), "Chips must respect prerequisites.")
	var/obj/item/skill_injector/syndicate/syndie_injector = allocate(/obj/item/skill_injector/syndicate, null, /datum/competency/combat/heavy)
	TEST_ASSERT(syndie_injector.inject_target(visitor, visitor, skip_do_after = TRUE), "Syndicate injectors should bypass prerequisites.")
	TEST_ASSERT(!syndie_injector.inject_target(pupil, visitor, skip_do_after = TRUE), "Injectors are single use.")

/datum/unit_test/competency_books/Destroy()
	SSskills.skeleton_crew_override = null
	return ..()
