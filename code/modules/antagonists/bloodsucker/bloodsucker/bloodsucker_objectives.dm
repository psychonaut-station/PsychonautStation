/datum/objective/bloodsucker
	martyr_compatible = TRUE

/datum/objective/bloodsucker/New()
	update_explanation_text()
	return ..()

/// Returns the jobs of all our vassals.
/datum/objective/bloodsucker/proc/get_vassal_jobs()
	var/datum/antagonist/bloodsucker/vamp = owner.has_antag_datum(/datum/antagonist/bloodsucker)
	. = list()
	for(var/datum/antagonist/vassal/vassal as anything in vamp?.vassals)
		if(vassal.owner.assigned_role)
			. += vassal.owner.assigned_role

/datum/objective/bloodsucker/lair
	name = "claim lair"
	explanation_text = "Create a lair by claiming a coffin, and protect it until the end of the shift."

/datum/objective/bloodsucker/lair/check_completion()
	var/datum/antagonist/bloodsucker/vamp = owner.has_antag_datum(/datum/antagonist/bloodsucker)
	return !!vamp?.coffin

/datum/objective/survive/bloodsucker
	name = "bloodsucker survive"
	explanation_text = "Survive the entire shift without succumbing to Final Death."

/// Torpor is not death, only Final Death is.
/datum/objective/survive/bloodsucker/check_completion()
	var/datum/antagonist/bloodsucker/vamp = owner.has_antag_datum(/datum/antagonist/bloodsucker)
	return vamp && !vamp.final_dead && !QDELETED(owner.current)

/datum/objective/bloodsucker/conversion/command
	name = "vassalize command"
	explanation_text = "Guarantee a Vassal ends up as a Department Head or in a Leadership role."

/datum/objective/bloodsucker/conversion/command/check_completion()
	for(var/datum/job/job as anything in get_vassal_jobs())
		if(job.departments_bitflags & DEPARTMENT_BITFLAG_COMMAND)
			return TRUE
	return FALSE

/datum/objective/bloodsucker/conversion/department
	name = "vassalize department"
	var/datum/job_department/target_department

/datum/objective/bloodsucker/conversion/department/New()
	target_department = SSjob.get_department_type(pick(/datum/job_department/security, /datum/job_department/engineering, /datum/job_department/medical, /datum/job_department/science, /datum/job_department/cargo, /datum/job_department/service))
	target_amount = rand(2, 3)
	return ..()

/datum/objective/bloodsucker/conversion/department/update_explanation_text()
	explanation_text = "Have [target_amount] Vassals in the [target_department.department_name] department."

/datum/objective/bloodsucker/conversion/department/check_completion()
	var/count = 0
	for(var/datum/job/job as anything in get_vassal_jobs())
		if(job.departments_bitflags & target_department.department_bitflags)
			count++
	return count >= target_amount

/datum/objective/bloodsucker/gourmand
	name = "gourmand"

/datum/objective/bloodsucker/gourmand/New()
	target_amount = rand(1200, 1800)
	return ..()

/datum/objective/bloodsucker/gourmand/update_explanation_text()
	explanation_text = "Using your Feed ability, drink [target_amount] units of Blood."

/datum/objective/bloodsucker/gourmand/check_completion()
	var/datum/antagonist/bloodsucker/vamp = owner.has_antag_datum(/datum/antagonist/bloodsucker)
	return vamp?.total_blood_drank >= target_amount
