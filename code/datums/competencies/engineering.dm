/datum/competency/engineering
	abstract_type = /datum/competency/engineering
	department_color = COMPETENCY_COLOR_ENGINEERING

/datum/competency/engineering/basic
	id = "basic_construction"
	name = "Basic Construction"
	desc = "Building walls and girders, laying cables, replacing lightbulbs, and basic crafting."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()

/datum/competency/engineering/machinery
	id = "machine_construction"
	name = "Machine Construction"
	desc = "Assembling machine frames, wiring panels safely, and repairing faulty wiring."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/competency/engineering/basic)

/datum/competency/engineering/advanced
	id = "advanced_machinery"
	name = "Advanced Machinery"
	desc = "Rapid component replacement and high-tier machinery maintenance."
	tier = COMPETENCY_TIER_ADVANCED
	prerequisites = list(/datum/competency/engineering/machinery)
