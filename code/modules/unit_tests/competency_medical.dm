/// Basic Medicine and Surgery slowdowns.
/datum/unit_test/competency_medical

/datum/unit_test/competency_medical/Run()
	var/mob/living/carbon/human/consistent/unskilled = allocate(/mob/living/carbon/human/consistent)
	unskilled.mind_initialize()
	var/mob/living/carbon/human/consistent/doctor = allocate(/mob/living/carbon/human/consistent)
	doctor.mind_initialize()
	SSjob.get_job_type(/datum/job/doctor).after_spawn(doctor)

	var/obj/item/stack/medical/suture/suture = allocate(/obj/item/stack/medical/suture)
	TEST_ASSERT(suture.get_treatment_delay(unskilled, suture.other_delay) > suture.get_treatment_delay(doctor, suture.other_delay), "Unskilled first aid should be slower.")

	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent)
	var/datum/surgery_operation/limb/amputate/operation = GLOB.operations.operations_by_typepath[/datum/surgery_operation/limb/amputate]
	var/unskilled_mod = UNLINT(operation.get_surgeon_surgery_speed_mod(patient, unskilled, scalpel))
	TEST_ASSERT(unskilled_mod > UNLINT(operation.get_surgeon_surgery_speed_mod(patient, doctor, scalpel)), "Unskilled surgery should be slower.")
	TEST_ASSERT(unskilled_mod > SURGERY_MODIFIER_FAILURE_THRESHOLD, "Unskilled surgery should be slow enough to risk failure.")
