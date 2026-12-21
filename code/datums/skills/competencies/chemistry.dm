/datum/skill/chemistry
	abstract_type = /datum/skill/chemistry
	affected_by_exp_multiplier = FALSE
	department_color = COMPETENCY_COLOR_CHEMISTRY

/datum/skill/chemistry/pharmacology
	name = "Pharmacology"
	desc = "Operating chemical dispensers, understanding standard reagents, recording recipes, and looking up chemical reactions."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list()
	can_practice = TRUE

// Reactions count as Pharmacology practice by default. These do not: they are kitchen work, or happen without any chemistry skill.
/datum/chemical_reaction/food
	trains_competency = null

/datum/chemical_reaction/mix_virus
	trains_competency = null

/datum/chemical_reaction/slime
	trains_competency = null
