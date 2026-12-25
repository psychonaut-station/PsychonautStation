/datum/skill/service
	abstract_type = /datum/skill/service
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_SERVICE

/datum/skill/service/mixology
	name = "Mixology"
	desc = "Mixing cocktails, pouring drinks, and running a bar."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/skill/service/botany
	name = "Botany"
	desc = "Reading plant analyzers to judge a plant's genetics, traits and growth."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/skill/service/cooking
	name = "Cooking"
	desc = "Preparing ingredients, following recipes, and running a kitchen."
	tier = COMPETENCY_TIER_BASIC
	prerequisites = list()
	can_practice = TRUE

/datum/chemical_reaction/drink
	trains_competency = /datum/skill/service/mixology
