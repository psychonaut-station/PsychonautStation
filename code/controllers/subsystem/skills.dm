/*!
This subsystem mostly exists to populate and manage the skill singletons.
*/

SUBSYSTEM_DEF(skills)
	name = "Skills"
	ss_flags = SS_NO_FIRE
	///Dictionary of skill.type || skill ref
	var/list/all_skills = list()
	///List of level names with index corresponding to skill level
	var/list/level_names = list("None", "Novice", "Apprentice", "Journeyman", "Expert", "Master", "Legendary") //List of skill level names. Note that indexes can be accessed like so: level_names[SKILL_LEVEL_NOVICE]
	/// Dictionary of competency.type -> [/datum/competency] singleton.
	var/list/all_competencies = list()
	/// Dictionary of competency string id -> [/datum/competency] singleton.
	var/list/competencies_by_id = list()
	/// List of competency tier names indexed by COMPETENCY_TIER_*.
	var/list/competency_tier_names = list("Basic", "Intermediate", "Advanced")

/datum/controller/subsystem/skills/Initialize()
	InitializeSkills()
	InitializeCompetencies()
	return SS_INIT_SUCCESS

///Ran on initialize, populates the skills dictionary
/datum/controller/subsystem/skills/proc/InitializeSkills()
	for(var/type in GLOB.skill_types)
		var/datum/skill/ref = new type
		all_skills[type] = ref

/// Populates the competency singleton dictionaries from concrete [/datum/competency] subtypes.
/datum/controller/subsystem/skills/proc/InitializeCompetencies()
	for(var/datum/competency/comp_type as anything in subtypesof(/datum/competency))
		if(comp_type == initial(comp_type.abstract_type))
			continue
		var/datum/competency/comp = new comp_type()
		if(!comp.id)
			stack_trace("Competency [comp_type] has no id set.")
			continue
		all_competencies[comp_type] = comp
		competencies_by_id[comp.id] = comp
