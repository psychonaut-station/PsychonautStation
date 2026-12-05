/// Unit tests for the skill competency registry, mind storage, prerequisites, and mob bypasses.
/datum/unit_test/competencies

/datum/unit_test/competencies/proc/has_prerequisite_cycle(comp_type, list/visit_state)
	if(visit_state[comp_type] == 2)
		return FALSE
	if(visit_state[comp_type] == 1)
		return TRUE
	visit_state[comp_type] = 1
	var/datum/competency/comp = GetCompetencyRef(comp_type)
	for(var/prereq in comp.prerequisites)
		if(has_prerequisite_cycle(prereq, visit_state))
			return TRUE
	visit_state[comp_type] = 2
	return FALSE

/datum/unit_test/competencies/Run()
	TEST_ASSERT_EQUAL(length(SSskills.all_competencies), 10, "Expected 10 registered competencies.")
	TEST_ASSERT_EQUAL(length(SSskills.competencies_by_id), 10, "Expected 10 competencies indexed by ID.")

	var/list/visit_state = list()
	for(var/datum/competency/comp_type as anything in SSskills.all_competencies)
		var/datum/competency/comp = SSskills.all_competencies[comp_type]
		TEST_ASSERT_NOTEQUAL(comp_type, initial(comp_type.abstract_type), "Abstract competency [comp_type] must not be registered.")
		TEST_ASSERT(istype(comp, comp_type), "Registered competency for [comp_type] has mismatched instance.")
		TEST_ASSERT_EQUAL(SSskills.competencies_by_id[comp.id], comp, "ID lookup mismatch for [comp_type].")
		TEST_ASSERT_NOTNULL(comp.get_tier_name(), "Competency [comp_type] has invalid tier [comp.tier].")

		for(var/prereq in comp.prerequisites)
			TEST_ASSERT((prereq in SSskills.all_competencies), "Prerequisite [prereq] for [comp_type] is not registered.")
			var/datum/competency/prereq_comp = GetCompetencyRef(prereq)
			TEST_ASSERT(prereq_comp.tier <= comp.tier, "Prerequisite [prereq] tier exceeds dependent [comp_type] tier.")

		TEST_ASSERT(!has_prerequisite_cycle(comp_type, visit_state), "Prerequisite cycle detected involving [comp_type].")

	var/mob/living/carbon/human/consistent/learner = allocate(/mob/living/carbon/human/consistent)
	learner.mind_initialize()

	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/medical/surgery, silent = TRUE), FALSE, "Surgery should fail without Basic Medicine.")
	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/combat/firearms, silent = TRUE), FALSE, "Firearms should fail without Laser Weapons.")
	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/chemistry/pharmaceuticals, silent = TRUE), FALSE, "Pharmaceuticals should fail without Pharmacology.")

	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/chemistry/pharmacology, silent = TRUE), TRUE, "Pharmacology should succeed with no prerequisites.")
	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/medical/basic, silent = TRUE), TRUE, "Basic Medicine should succeed with no prerequisites.")
	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/medical/surgery, silent = TRUE), TRUE, "Surgery should succeed after Basic Medicine.")
	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/combat/heavy, bypass_prereqs = TRUE, silent = TRUE), TRUE, "bypass_prereqs should bypass prerequisites.")

	TEST_ASSERT_EQUAL(learner.mind.add_competency(/datum/competency/medical/surgery, silent = TRUE), FALSE, "Duplicate competency add must return FALSE.")
	TEST_ASSERT(learner.mind.has_competency(/datum/competency/medical/surgery), "Learner should still retain Surgery after duplicate add.")
	TEST_ASSERT_EQUAL(learner.mind.remove_competency(/datum/competency/medical/surgery, silent = TRUE), TRUE, "Removing owned competency should return TRUE.")
	TEST_ASSERT_EQUAL(learner.mind.remove_competency(/datum/competency/medical/surgery, silent = TRUE), FALSE, "Removing unowned competency should return FALSE.")
	TEST_ASSERT(!learner.mind.has_competency(/datum/competency/medical/surgery), "Surgery should no longer be owned after removal.")

	var/mob/living/carbon/human/consistent/unskilled = allocate(/mob/living/carbon/human/consistent)
	unskilled.mind_initialize()

	TEST_ASSERT_EQUAL(unskilled.has_competency(/datum/competency/engineering/basic), FALSE, "Unskilled human should lack Basic Construction.")
	TEST_ASSERT_EQUAL(unskilled.get_competency_time_multiplier(/datum/competency/engineering/basic), UNSKILLED_TIME_MULTIPLIER, "Unskilled human should get UNSKILLED_TIME_MULTIPLIER.")
	TEST_ASSERT_EQUAL(unskilled.has_competency(null), TRUE, "Null competency requirement should always pass.")

	TEST_ASSERT_EQUAL(unskilled.mind.add_competency(/datum/competency/engineering/basic, silent = TRUE), TRUE, "Unskilled human should learn Basic Construction.")
	TEST_ASSERT_EQUAL(unskilled.has_competency(/datum/competency/engineering/basic), TRUE, "Human should have Basic Construction after learning.")
	TEST_ASSERT_EQUAL(unskilled.get_competency_time_multiplier(/datum/competency/engineering/basic), 1, "Trained human should have time multiplier 1.")

	ADD_TRAIT(unskilled, TRAIT_OMNICOMPETENT, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT_EQUAL(unskilled.has_competency(/datum/competency/combat/heavy), TRUE, "TRAIT_OMNICOMPETENT should grant all competency checks.")
	TEST_ASSERT_EQUAL(unskilled.get_competency_time_multiplier(/datum/competency/combat/heavy), 1, "TRAIT_OMNICOMPETENT should yield multiplier 1.")
	REMOVE_TRAIT(unskilled, TRAIT_OMNICOMPETENT, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT_EQUAL(unskilled.has_competency(/datum/competency/combat/heavy), FALSE, "Removing TRAIT_OMNICOMPETENT should revoke bypass.")

	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot)
	TEST_ASSERT_EQUAL(borg.has_competency(/datum/competency/combat/heavy), TRUE, "Silicons should pass all competency checks.")
	TEST_ASSERT_EQUAL(borg.get_competency_time_multiplier(/datum/competency/combat/heavy), 1, "Silicons should have time multiplier 1.")

	unskilled.mind.grant_all_competencies()
	TEST_ASSERT_EQUAL(length(unskilled.mind.competencies), 10, "grant_all_competencies should grant all 10 competencies.")
	for(var/comp_type in SSskills.all_competencies)
		TEST_ASSERT_EQUAL(unskilled.has_competency(comp_type), TRUE, "grant_all_competencies missed [comp_type].")

	var/mob/living/carbon/human/consistent/source_mob = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/consistent/target_mob = allocate(/mob/living/carbon/human/consistent)
	source_mob.mind_initialize()
	source_mob.mind.add_competency(/datum/competency/engineering/basic, silent = TRUE)
	source_mob.mind.transfer_to(target_mob)

	TEST_ASSERT_EQUAL(target_mob.has_competency(/datum/competency/engineering/basic), TRUE, "Competencies should persist across mind transfer.")
	TEST_ASSERT_EQUAL(source_mob.has_competency(/datum/competency/engineering/basic), FALSE, "Old body should lose mind competencies after transfer.")

	var/mob/living/carbon/human/consistent/copy_mob = allocate(/mob/living/carbon/human/consistent)
	copy_mob.mind_initialize()
	target_mob.mind.copy_competencies_to(copy_mob.mind)

	TEST_ASSERT_EQUAL(copy_mob.mind.has_competency(/datum/competency/engineering/basic), TRUE, "copy_competencies_to should copy owned competencies.")
	TEST_ASSERT_NOTEQUAL(target_mob.mind.competencies, copy_mob.mind.competencies, "copy_competencies_to must not share the same list reference.")
	copy_mob.mind.add_competency(/datum/competency/medical/basic, silent = TRUE)
	TEST_ASSERT_EQUAL(target_mob.mind.has_competency(/datum/competency/medical/basic), FALSE, "Mutating copied competencies must not affect source mind.")
