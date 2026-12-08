/// Mild trauma that makes the patient forget one of their skill competencies until it is cured.
/datum/brain_trauma/mild/skill_amnesia
	name = "Retrograde Amnesia"
	desc = "Patient has lost the memory of some of their professional training."
	scan_desc = "retrograde amnesia"
	symptoms = "Forgets how to do part of their job; the knowledge returns once the trauma is cured."
	gain_text = span_warning("You feel like you've forgotten something important...")
	lose_text = span_notice("Your memories come flooding back!")
	/// Typepath of the [/datum/skill/competency] this trauma made the patient forget, returned when it is cured.
	var/forgotten_competency
	/// The mind that forgot it, so the skill goes back to the same person even if the brain changes hands.
	var/datum/weakref/forgetful_mind

/datum/brain_trauma/mild/skill_amnesia/on_gain()
	. = ..()
	var/datum/mind/mind = owner.mind
	if(!mind || CONFIG_GET(flag/disable_skill_competencies))
		return
	var/list/learned_competencies = list()
	for(var/comp_type in SSskills.competency_skills)
		if(mind.has_competency(comp_type))
			learned_competencies += comp_type
	if(!length(learned_competencies))
		return
	forgotten_competency = pick(learned_competencies)
	if(!mind.remove_competency(forgotten_competency, silent = TRUE))
		forgotten_competency = null
		return
	forgetful_mind = WEAKREF(mind)
	var/datum/skill/competency/comp = GetSkillRef(forgotten_competency)
	to_chat(owner, span_warning("You can't remember anything about [comp.name]!"))

/datum/brain_trauma/mild/skill_amnesia/on_lose(silent)
	var/datum/mind/mind = forgetful_mind?.resolve()
	if(forgotten_competency && mind?.add_competency(forgotten_competency, bypass_prereqs = TRUE, silent = TRUE) && !silent && mind.current)
		var/datum/skill/competency/comp = GetSkillRef(forgotten_competency)
		to_chat(mind.current, span_notice("You remember everything about [comp.name] again."))
	forgotten_competency = null
	forgetful_mind = null
	return ..()
