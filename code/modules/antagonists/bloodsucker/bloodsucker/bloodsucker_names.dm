/datum/antagonist/bloodsucker/proc/return_full_name()
	var/fullname = bloodsucker_name || owner.current.name
	if(bloodsucker_title)
		fullname = "[bloodsucker_title] [fullname]"
	if(bloodsucker_reputation)
		fullname += " the [bloodsucker_reputation]"
	return fullname

/datum/antagonist/bloodsucker/proc/select_first_name()
	bloodsucker_name = pick(strings("names/bloodsucker_names.json", owner.current.gender == MALE ? "first_names_male" : "first_names_female"))

/// Earned with the first vassal.
/datum/antagonist/bloodsucker/proc/select_title()
	if(bloodsucker_title)
		return
	bloodsucker_title = pick(strings("names/bloodsucker_names.json", owner.current.gender == MALE ? "titles_male" : "titles_female"))
	to_chat(owner, span_announce("You have earned a title! You are now known as <i>[return_full_name()]</i>!"))

/// Fledglings get a humble reputation, replaced by a true one at rank 4.
/datum/antagonist/bloodsucker/proc/select_reputation(am_fledgling)
	var/list_name = "reputations_common"
	if(am_fledgling)
		list_name = "reputations_fledgling"
	else if(prob(10) && (owner.current.gender in list(MALE, FEMALE)))
		list_name = owner.current.gender == MALE ? "reputations_rare_male" : "reputations_rare_female"
	bloodsucker_reputation = pick(strings("names/bloodsucker_names.json", list_name))
	if(!am_fledgling)
		to_chat(owner, span_announce("You have earned a reputation! You are now known as <i>[return_full_name()]</i>!"))
