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
	/// If not null, forces [/datum/controller/subsystem/skills/proc/is_skeleton_crew] to return this. Used by admins and unit tests.
	var/skeleton_crew_override = null
	/// Last result of the player count in [/datum/controller/subsystem/skills/proc/is_skeleton_crew], reused until the recheck cooldown ends so UIs refreshing every second do not recount players.
	var/skeleton_crew_cached = FALSE
	COOLDOWN_DECLARE(skeleton_crew_recheck)
	/// Competencies handed to latejoiners who arrive at a depowered arrivals, in prerequisite order.
	var/list/power_crisis_competencies = list(
		/datum/competency/engineering/basic,
		/datum/competency/engineering/machinery,
	)

// Competencies are set up before anything initializes, so mapped books and injectors can always look them up.
/datum/controller/subsystem/skills/PreInit()
	if(!length(all_competencies))
		InitializeCompetencies()

/datum/controller/subsystem/skills/Initialize()
	InitializeSkills()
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

/// Returns TRUE if the station is running on a skeleton crew, so anyone may print skill books and teach themselves every skill.
/datum/controller/subsystem/skills/proc/is_skeleton_crew()
	if(!isnull(skeleton_crew_override))
		return skeleton_crew_override
	var/threshold = CONFIG_GET(number/skeleton_crew_threshold)
	if(threshold <= 0)
		return FALSE
	if(!COOLDOWN_FINISHED(src, skeleton_crew_recheck))
		return skeleton_crew_cached
	COOLDOWN_START(src, skeleton_crew_recheck, 5 SECONDS)
	skeleton_crew_cached = get_active_player_count(alive_check = TRUE, afk_check = TRUE, human_check = TRUE) <= threshold
	return skeleton_crew_cached

/// Teaches `spawned` Basic Construction and Machine Construction because they arrived at a depowered station. Returns TRUE if they learned anything.
/// Called from latejoin next to the emergency crowbar handout.
/datum/controller/subsystem/skills/proc/grant_power_crisis_training(mob/living/spawned)
	if(CONFIG_GET(flag/disable_skill_competencies))
		return FALSE
	if(!istype(spawned) || !spawned.mind || issilicon(spawned))
		return FALSE
	var/list/learned = list()
	for(var/comp_type in power_crisis_competencies)
		if(spawned.mind.has_competency(comp_type))
			continue
		if(spawned.mind.add_competency(comp_type, silent = TRUE))
			var/datum/competency/comp = GetCompetencyRef(comp_type)
			learned += comp.name
	if(!length(learned))
		return FALSE
	to_chat(spawned, span_boldnotice("Due to the station's power problems, Nanotrasen has provided you with extra engineering education."))
	to_chat(spawned, span_notice("You now know [english_list(learned)]."))
	return TRUE
