/datum/skill/competency/science
	abstract_type = /datum/skill/competency/science
	department_color = COMPETENCY_COLOR_SCIENCE

/datum/skill/competency/science/robotics
	id = "robotics"
	name = "Robotics"
	desc = "Running the exosuit fabricator, opening mech maintenance panels and cyborg chassis covers."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/competency/engineering/basic)
	can_practice = TRUE
