/// Unskilled delays, faulty wiring, and power crisis training.
/datum/unit_test/competency_construction

/datum/unit_test/competency_construction/Run()
	var/mob/living/carbon/human/consistent/unskilled = allocate(/mob/living/carbon/human/consistent)
	unskilled.mind_initialize()
	var/mob/living/carbon/human/consistent/engineer = allocate(/mob/living/carbon/human/consistent)
	engineer.mind_initialize()
	SSjob.get_job_type(/datum/job/station_engineer).after_spawn(engineer)

	// Unskilled actions are slower, never blocked
	var/basic = /datum/competency/engineering/basic
	TEST_ASSERT_EQUAL(unskilled.get_competency_delay(basic, 4 SECONDS), 4 SECONDS * UNSKILLED_TIME_MULTIPLIER, "Unskilled actions should be slowed.")
	TEST_ASSERT_EQUAL(engineer.get_competency_delay(basic, 4 SECONDS), 4 SECONDS, "Skilled actions should keep their normal speed.")

	// Unskilled machine builds can get faulty wiring, which shocks anyone without Advanced Machinery
	var/obj/structure/frame/machine/frame = allocate(/obj/structure/frame/machine)
	var/obj/machinery/recharger/machine = allocate(/obj/machinery/recharger)
	TEST_ASSERT(!frame.roll_faulty_wiring(machine, engineer, chance = 100), "Skilled builds must never get faulty wiring.")
	TEST_ASSERT(frame.roll_faulty_wiring(machine, unskilled, chance = 100), "Unskilled builds should be able to get faulty wiring.")
	var/datum/component/faulty_wiring/wiring = machine.GetComponent(/datum/component/faulty_wiring)
	machine.set_machine_stat(machine.machine_stat & ~NOPOWER)
	TEST_ASSERT(wiring.can_shock(unskilled), "Faulty wiring should shock unskilled users.")
	TEST_ASSERT(!wiring.can_shock(engineer), "Advanced Machinery should protect from faulty wiring.")

	// Latejoiners arriving at a depowered arrivals learn tier 2 engineering
	var/mob/living/carbon/human/consistent/latejoiner = allocate(/mob/living/carbon/human/consistent)
	latejoiner.mind_initialize()
	TEST_ASSERT(SSskills.grant_power_crisis_training(latejoiner), "Latejoiners should get power crisis training.")
	TEST_ASSERT(latejoiner.has_competency(/datum/competency/engineering/machinery), "Power crisis training should teach Machine Construction.")
	TEST_ASSERT(!latejoiner.has_competency(/datum/competency/engineering/advanced), "Power crisis training must stop at tier 2.")
