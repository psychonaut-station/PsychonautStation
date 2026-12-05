/datum/competency/chemistry
	abstract_type = /datum/competency/chemistry
	department_color = COMPETENCY_COLOR_CHEMISTRY

/datum/competency/chemistry/pharmacology
	id = "pharmacology"
	name = "Pharmacology"
	desc = "Operating chemical dispensers and understanding standard reagents."
	tier = COMPETENCY_TIER_INTERMEDIATE
	prerequisites = list()

/datum/competency/chemistry/pharmaceuticals
	id = "pharmaceuticals"
	name = "Pharmaceuticals"
	desc = "Advanced pharmaceutical synthesis, recipe recording, and chemical reaction lookup."
	tier = COMPETENCY_TIER_ADVANCED
	prerequisites = list(/datum/competency/chemistry/pharmacology)
