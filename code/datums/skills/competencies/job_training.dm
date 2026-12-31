// What every job and ghost role starts out knowing. Kept in one place instead of on each job, so training can be balanced at a glance.

/// Jobs that know every competency, subtypes included. Mostly people from off-station, who cannot reach the library.
GLOBAL_LIST_INIT(omnicompetent_jobs, list(
	/datum/job/abductor_agent,
	/datum/job/abductor_scientist,
	/datum/job/abductor_solo,
	/datum/job/bit_avatar,
	/datum/job/bitrunning_glitch,
	/datum/job/captain,
	/datum/job/ert,
	/datum/job/fugitive,
	/datum/job/lone_operative,
	/datum/job/nuclear_operative,
	/datum/job/santa,
	/datum/job/space_ninja,
	/datum/job/space_wizard,
	/datum/job/wizard_apprentice,
))

/// Assoc list of job typepath -> competencies it starts with, subtypes included. Prerequisites come along, so only list the highest ones.
GLOBAL_LIST_INIT(job_competencies, list(
	// Command
	/datum/job/head_of_personnel = list(
		/datum/skill/combat/laser,
		/datum/skill/medical/basic,
		/datum/skill/engineering/basic,
	),
	/datum/job/bridge_assistant = list(/datum/skill/combat/laser),
	/datum/job/human_ai = list(/datum/skill/engineering/machinery),
	/datum/job/veteran_advisor = list(
		/datum/skill/combat/firearms,
		/datum/skill/medical/basic,
		/datum/skill/engineering/basic,
	),

	// Security
	/datum/job/head_of_security = list(
		/datum/skill/combat/heavy,
		/datum/skill/security/forensics,
		/datum/skill/medical/basic,
	),
	/datum/job/warden = list(
		/datum/skill/combat/heavy,
		/datum/skill/medical/basic,
	),
	/datum/job/security_officer = list(
		/datum/skill/combat/firearms,
		/datum/skill/medical/basic,
	),
	/datum/job/detective = list(
		/datum/skill/combat/firearms,
		/datum/skill/security/forensics,
		/datum/skill/medical/basic,
	),
	/datum/job/brig_physician = list(
		/datum/skill/medical/surgery,
		/datum/skill/chemistry/pharmacology,
		/datum/skill/combat/laser,
	),

	// Engineering
	/datum/job/chief_engineer = list(
		/datum/skill/engineering/machinery,
		/datum/skill/engineering/atmospherics,
	),
	/datum/job/station_engineer = list(/datum/skill/engineering/machinery),
	/datum/job/atmospheric_technician = list(
		/datum/skill/engineering/machinery,
		/datum/skill/engineering/atmospherics,
	),
	/datum/job/worker = list(/datum/skill/engineering/basic),

	// Medical
	/datum/job/chief_medical_officer = list(
		/datum/skill/medical/surgery,
		/datum/skill/chemistry/pharmacology,
	),
	/datum/job/doctor = list(
		/datum/skill/medical/surgery,
		/datum/skill/chemistry/pharmacology,
	),
	/datum/job/chemist = list(
		/datum/skill/medical/basic,
		/datum/skill/chemistry/pharmacology,
	),
	/datum/job/paramedic = list(/datum/skill/medical/basic),
	/datum/job/coroner = list(/datum/skill/medical/surgery),
	/datum/job/psychologist = list(/datum/skill/medical/basic),

	// Science
	/datum/job/research_director = list(
		/datum/skill/engineering/machinery,
		/datum/skill/medical/surgery,
		/datum/skill/chemistry/pharmacology,
		/datum/skill/science/robotics,
		/datum/skill/engineering/atmospherics,
	),
	/datum/job/scientist = list(
		/datum/skill/engineering/machinery,
		/datum/skill/chemistry/pharmacology,
		/datum/skill/engineering/atmospherics,
	),
	/datum/job/roboticist = list(
		/datum/skill/engineering/machinery,
		/datum/skill/medical/surgery,
		/datum/skill/science/robotics,
	),
	/datum/job/geneticist = list(
		/datum/skill/medical/basic,
		/datum/skill/chemistry/pharmacology,
	),

	// Cargo
	/datum/job/quartermaster = list(
		/datum/skill/engineering/basic,
		/datum/skill/combat/laser,
	),
	/datum/job/cargo_technician = list(/datum/skill/engineering/basic),
	/datum/job/shaft_miner = list(
		/datum/skill/engineering/basic,
		/datum/skill/medical/basic,
		/datum/skill/combat/laser,
	),

	// Service
	/datum/job/bartender = list(
		/datum/skill/combat/firearms,
		/datum/skill/service/mixology,
	),
	/datum/job/botanist = list(/datum/skill/service/botany),
	/datum/job/cook = list(/datum/skill/service/cooking),
	/datum/job/janitor = list(/datum/skill/engineering/basic),
))

/// Returns the competency typepaths listed for this job in GLOB.job_competencies.
/datum/job/proc/get_starting_competencies()
	return is_type_in_list(src, GLOB.job_competencies, zebra = TRUE) || list()

/// Returns the line of the job greeting that lists the competencies this job starts with, or null if there is nothing to tell.
/datum/job/proc/get_skill_information()
	if(CONFIG_GET(flag/disable_skill_competencies))
		return null
	if(is_type_in_list(src, GLOB.omnicompetent_jobs))
		return "<b>You know every skill.</b>"
	var/list/skill_names = list()
	var/list/starting_competencies = get_starting_competencies()
	var/list/to_name = starting_competencies.Copy() // The original is shared by everyone with this job
	while(length(to_name))
		var/datum/skill/comp = GetSkillRef(to_name[1])
		to_name.Cut(1, 2)
		if(!comp)
			continue
		skill_names |= comp.name
		to_name |= comp.prerequisites
	if(!length(skill_names))
		return null
	return "<b>You know these skills:</b> [english_list(skill_names)]."

/// Grants this job's starting skill competencies to `target_mind`.
/datum/job/proc/grant_starting_competencies(datum/mind/target_mind)
	if(!target_mind)
		return
	if(is_type_in_list(src, GLOB.omnicompetent_jobs))
		target_mind.grant_all_competencies(silent = TRUE)
		return
	for(var/comp_type in get_starting_competencies())
		target_mind.add_competency_with_prerequisites(comp_type)

// Servant golems are made by someone to work for them, so unlike other ghost roles they do not start out knowing everything
/obj/effect/mob_spawn/ghost_role/human/golem/servant
	grant_all_competencies = FALSE
