/datum/competency/science
	abstract_type = /datum/competency/science
	department_color = COMPETENCY_COLOR_SCIENCE

/datum/competency/science/robotics
	id = "robotics"
	name = "Robotics"
	desc = "Running the exosuit fabricator, opening mech maintenance panels and cyborg chassis covers."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/competency/engineering/basic)
