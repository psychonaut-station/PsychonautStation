/// Pharmacology hides reagent names everywhere; Pharmaceuticals unlocks recipes.
/datum/unit_test/competency_chemistry

/datum/unit_test/competency_chemistry/Run()
	var/mob/living/carbon/human/consistent/unskilled = allocate(/mob/living/carbon/human/consistent)
	unskilled.mind_initialize()
	var/mob/living/carbon/human/consistent/doctor = allocate(/mob/living/carbon/human/consistent)
	doctor.mind_initialize()
	SSjob.get_job_type(/datum/job/doctor).after_spawn(doctor)
	var/water = /datum/reagent/water::name

	var/obj/machinery/chem_dispenser/dispenser = allocate(/obj/machinery/chem_dispenser)
	TEST_ASSERT(!dispenser.can_use_recipes(doctor), "Recipes should need Pharmaceuticals, not just Pharmacology.")
	TEST_ASSERT_EQUAL(dispenser.get_dispense_amount(doctor, 30), 30, "Trained users should dispense exactly.")

	// Unskilled labels (an obvious property or a formula) must tell every dispenser button apart
	var/list/seen_labels = list()
	for(var/reagent_type in dispenser.dispensable_reagents | dispenser.upgrade_reagents | dispenser.emagged_reagents)
		var/datum/reagent/reagent = GLOB.chemical_reagents_list[reagent_type]
		var/label = reagent.get_unskilled_label()
		TEST_ASSERT(!(label in seen_labels), "Two dispenser reagents share the unskilled label [label].")
		seen_labels += label

	// Dispenser buttons and the beaker inside hide the real names, but keep the real id so dispensing works
	var/obj/item/reagent_containers/cup/beaker/beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	beaker.reagents.add_reagent(/datum/reagent/water, 10)
	beaker.forceMove(dispenser)
	dispenser.beaker = beaker
	var/list/dispenser_data = dispenser.ui_data(unskilled)
	for(var/list/entry as anything in dispenser_data["chemicals"])
		TEST_ASSERT_NOTEQUAL(entry["title"], entry["id"], "Unskilled users must not see dispenser reagent names.")
	var/list/beaker_entry = dispenser_data["beaker"]["contents"][1]
	TEST_ASSERT_NOTEQUAL(beaker_entry["name"], water, "Unskilled users must not see reagent names in the dispenser beaker.")

	// ChemMaster
	var/obj/machinery/chem_master/master = allocate(/obj/machinery/chem_master)
	var/obj/item/reagent_containers/cup/beaker/master_beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	master_beaker.reagents.add_reagent(/datum/reagent/water, 10)
	master_beaker.forceMove(master)
	master.beaker = master_beaker
	var/list/master_entry = master.ui_data(unskilled)["beaker"]["contents"][1]
	TEST_ASSERT_NOTEQUAL(master_entry["name"], water, "Unskilled users must not see reagent names in the ChemMaster.")
	master_entry = master.ui_data(doctor)["beaker"]["contents"][1]
	TEST_ASSERT_EQUAL(master_entry["name"], water, "Trained users should see real names in the ChemMaster.")

	// Examining with a reagent scanner
	ADD_TRAIT(unskilled, TRAIT_REAGENT_SCANNER, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(!findtext(jointext(master_beaker.examine(unskilled), " "), "units of [water]"), "Unskilled users must not see reagent names on examine.")
