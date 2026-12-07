/// Unskilled gun handling penalties.
/datum/unit_test/competency_weapons

/datum/unit_test/competency_weapons/Run()
	var/mob/living/carbon/human/consistent/unskilled = allocate(/mob/living/carbon/human/consistent)
	unskilled.mind_initialize()
	var/mob/living/carbon/human/consistent/officer = allocate(/mob/living/carbon/human/consistent)
	officer.mind_initialize()
	SSjob.get_job_type(/datum/job/security_officer).after_spawn(officer)
	var/mob/living/carbon/human/consistent/npc = allocate(/mob/living/carbon/human/consistent)

	var/obj/item/gun/ballistic/automatic/pistol/pistol = allocate(/obj/item/gun/ballistic/automatic/pistol)
	TEST_ASSERT(pistol.get_unskilled_spread(unskilled) > 0, "Unskilled shooters should get extra spread.")
	TEST_ASSERT_EQUAL(pistol.get_unskilled_spread(officer), 0, "Trained shooters should get no extra spread.")
	TEST_ASSERT(!pistol.roll_unskilled_jam(officer, chance = 100), "Trained shooters must never jam.")
	TEST_ASSERT(pistol.roll_unskilled_jam(unskilled, chance = 100), "Unskilled shooters should be able to jam.")
	TEST_ASSERT(!pistol.is_unskilled_user(npc), "Mindless mobs must not get weapon penalties.")
