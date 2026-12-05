/datum/job/nuclear_operative
	title = ROLE_OPERATIVE
	starting_competencies = list(
		/datum/competency/combat/laser,
		/datum/competency/combat/firearms,
		/datum/competency/combat/heavy,
		/datum/competency/medical/basic,
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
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
