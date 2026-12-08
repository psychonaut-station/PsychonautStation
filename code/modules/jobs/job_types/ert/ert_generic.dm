/datum/job/ert
	title = "ERT Generic"
	tgui_icon = FA_ICON_PEN_ALT

/datum/job/ert/deatsquad
	title = JOB_ERT_DEATHSQUAD
	grant_all_competencies = TRUE

/datum/job/ert/commander
	title = JOB_ERT_COMMANDER
	tgui_icon = FA_ICON_CROWN
	grant_all_competencies = TRUE

/datum/job/ert/officer
	title = JOB_ERT_OFFICER
	tgui_icon = /datum/job/security_officer::tgui_icon
	starting_competencies = list(
		/datum/skill/competency/combat/laser,
		/datum/skill/competency/combat/firearms,
		/datum/skill/competency/combat/heavy,
		/datum/skill/competency/medical/basic,
	)

/datum/job/ert/engineer
	title = JOB_ERT_ENGINEER
	tgui_icon = /datum/job/station_engineer::tgui_icon
	starting_competencies = list(
		/datum/skill/competency/engineering/basic,
		/datum/skill/competency/engineering/machinery,
		/datum/skill/competency/engineering/atmospherics,
		/datum/skill/competency/combat/laser,
	)

/datum/job/ert/medical_doctor
	title = JOB_ERT_MEDICAL_DOCTOR
	tgui_icon = /datum/job/doctor::tgui_icon
	starting_competencies = list(
		/datum/skill/competency/medical/basic,
		/datum/skill/competency/medical/surgery,
		/datum/skill/competency/chemistry/pharmacology,
		/datum/skill/competency/combat/laser,
	)

/datum/job/ert/chaplain
	title = JOB_ERT_CHAPLAIN
	tgui_icon = /datum/job/chaplain::tgui_icon
	starting_competencies = list(
		/datum/skill/competency/engineering/basic,
		/datum/skill/competency/combat/laser,
	)

/datum/job/ert/janitor
	title = JOB_ERT_JANITOR
	tgui_icon = /datum/job/janitor::tgui_icon
	starting_competencies = list(
		/datum/skill/competency/engineering/basic,
		/datum/skill/competency/combat/laser,
	)

/datum/job/ert/clown
	title = JOB_ERT_CLOWN
	tgui_icon = /datum/job/clown::tgui_icon

/datum/job/ert/official
	title = "CentCom Official"
	tgui_icon = FA_ICON_MEDAL

/datum/job/ert/intern
	title = "CentCom Intern"

/datum/job/ert/intern/leader
	title = "CentCom Head Intern"
	tgui_icon = FA_ICON_PEN_FANCY
