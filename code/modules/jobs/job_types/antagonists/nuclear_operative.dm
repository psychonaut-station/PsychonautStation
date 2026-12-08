/datum/job/nuclear_operative
	title = ROLE_OPERATIVE
	starting_competencies = list(
		/datum/skill/competency/combat/laser,
		/datum/skill/competency/combat/firearms,
		/datum/skill/competency/combat/heavy,
		/datum/skill/competency/medical/basic,
		/datum/skill/competency/engineering/basic,
		/datum/skill/competency/engineering/machinery,
	)

/datum/job/nuclear_operative/get_roundstart_spawn_point()
	return pick(GLOB.nukeop_elevator_start)

/datum/job/nuclear_operative/get_latejoin_spawn_point()
	return pick(GLOB.nukeop_base_start)

/datum/job/nuclear_operative/leader

/datum/job/nuclear_operative/leader/get_latejoin_spawn_point()
	return pick(GLOB.nukeop_base_leader_start)

/datum/job/nuclear_operative/clown_operative
	title = ROLE_CLOWN_OPERATIVE

/datum/job/nuclear_operative/clown_operative/leader

/datum/job/nuclear_operative/clown_operative/leader/get_latejoin_spawn_point()
	return pick(GLOB.nukeop_base_leader_start)
