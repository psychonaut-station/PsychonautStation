/datum/skill/science
	abstract_type = /datum/skill/science
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_SCIENCE

/datum/skill/science/robotics
	name = "Robotics"
	desc = "Running the exosuit fabricator, opening mech maintenance panels and cyborg chassis covers, and knowing how both are put together."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list(/datum/skill/engineering/basic)
	can_practice = TRUE
