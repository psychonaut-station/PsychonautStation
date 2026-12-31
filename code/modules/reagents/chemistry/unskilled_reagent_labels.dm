/// Reagents that count as chemistry even though they are food or can be served in a drinking glass: Pharmacology names them, and people without it see a formula.
/// Keyed by exact type, so subtypes (every alcoholic drink is a kind of ethanol) still count as drinks.
GLOBAL_LIST_INIT(chemistry_reagents, list(
	/datum/reagent/consumable/ethanol = TRUE,
	/datum/reagent/consumable/sugar = TRUE,
	/datum/reagent/fuel = TRUE,
	/datum/reagent/hydrogen_peroxide = TRUE,
	/datum/reagent/water = TRUE,
	/datum/reagent/water/salt = TRUE,
))

/// Returns TRUE if this reagent is a drink, which Mixology teaches rather than Pharmacology.
/datum/reagent/proc/is_drink()
	if(GLOB.chemistry_reagents[type]) // Water, fuel, pure ethanol and the like are chemistry
		return FALSE
	if(istype(src, /datum/reagent/consumable/ethanol))
		return TRUE
	var/list/glass_styles = GLOB.glass_style_singletons[/obj/item/reagent_containers/cup/glass/drinkingglass]
	return !!glass_styles?[type]

/// Returns TRUE if this reagent is food that anyone recognises without training.
/datum/reagent/proc/is_plain_food()
	return istype(src, /datum/reagent/consumable) && !GLOB.chemistry_reagents[type] && !is_drink()

/// Returns the [/datum/skill] needed to recognise this reagent by name, or null if anyone can.
/datum/reagent/proc/get_identifying_competency()
	// Fixed per type, so worked out once. FALSE stands for "anyone can".
	var/static/list/competency_cache = list()
	var/cached = competency_cache[type]
	if(!isnull(cached))
		return cached || null
	var/competency = /datum/skill/chemistry/pharmacology
	if(is_drink())
		competency = /datum/skill/service/mixology
	else if(is_plain_food())
		competency = null
	competency_cache[type] = competency || FALSE
	return competency

/// Returns what `user` sees for this reagent: its name if they know it, otherwise its unskilled label.
/// `knowledge` is an optional list from get_reagent_knowledge(), so labelling many reagents for one user checks their skills only once.
/datum/reagent/proc/get_label_for(mob/user, list/knowledge)
	if(knowledge)
		var/competency = get_identifying_competency()
		return (!competency || knowledge[competency]) ? name : get_unskilled_label()
	return user?.can_identify_reagent(src) ? name : get_unskilled_label()

/// Returns what someone who does not know this reagent sees instead of its name: how a drink tastes, or a chemical formula. Fixed for the round, so cached.
/datum/reagent/proc/get_unskilled_label()
	var/static/list/label_cache = list()
	var/label = label_cache[type]
	if(label)
		return label
	if(is_drink())
		label = get_unskilled_drink_label()
	else if(is_plain_food())
		label = name
	else
		label = generate_unskilled_formula()
	label_cache[type] = label
	return label

/// Obvious property of a drink for people without Mixology: how it tastes.
/datum/reagent/proc/get_unskilled_drink_label()
	if(!taste_description)
		return "Some kind of drink"
	var/label = capitalize(taste_description)
	var/datum/reagent/consumable/ethanol/alcohol = src
	if(istype(alcohol) && alcohol.boozepwr > 0 && !findtext(label, "alcohol") && !findtext(label, "booze"))
		label = "[label], alcoholic"
	return label

/**
 * Made-up chemical formula shown instead of this reagent's name.
 * Rolled again every round, so players cannot memorise which formula is which chemical; never shared by two reagents in the same round.
 */
/datum/reagent/proc/generate_unskilled_formula()
	var/static/list/formula_cache = list()
	var/static/list/used_formulas = list()
	if(formula_cache[type])
		return formula_cache[type]
	var/static/list/extra_elements = list("", "", "", "Cl", "S", "F", "Br", "P")
	var/formula
	do
		var/carbon = rand(4, 21)
		formula = "C[carbon]H[rand(carbon, carbon * 2 + 3)][formula_part("N", rand(0, 3))][formula_part("O", rand(0, 5))][pick(extra_elements)]"
	while(used_formulas[formula])
	used_formulas[formula] = TRUE
	formula_cache[type] = formula
	return formula

/// Formats one element of a chemical formula: nothing for 0, the bare symbol for 1, symbol and count otherwise.
/proc/formula_part(symbol, count)
	if(count <= 0)
		return ""
	return count == 1 ? symbol : "[symbol][count]"

/// Returns which kinds of reagents `user` recognises by name: identifying competency -> TRUE/FALSE. Pass it to get_label_for() when labelling many reagents.
/// `knows_all` makes every name readable, for machines that label their reagents for anyone.
/proc/get_reagent_knowledge(mob/user, knows_all = FALSE)
	var/knows_everything = knows_all || isobserver(user)
	return list(
		/datum/skill/chemistry/pharmacology = knows_everything || !!user?.has_competency(/datum/skill/chemistry/pharmacology),
		/datum/skill/service/mixology = knows_everything || !!user?.has_competency(/datum/skill/service/mixology),
	)

/// Returns what `user` sees for the reagent `reagent_type`: its name if they know it, otherwise its unskilled label.
/proc/get_reagent_label_for(mob/user, datum/reagent/reagent_type, list/knowledge)
	var/datum/reagent/reagent = GLOB.chemical_reagents_list[reagent_type]
	return reagent ? reagent.get_label_for(user, knowledge) : initial(reagent_type.name)

/// Returns an assoc list of displayed name -> reagent typepath for picking a reagent from a list.
/// Reagents the user does not know show their unskilled label; labels that are shared get a number so every entry stays pickable.
/// The list only depends on which kinds of reagents the user knows, so each variant is built once and shared. Do not modify the result.
/proc/get_reagent_selection_list(mob/user)
	if(isobserver(user))
		return GLOB.name2reagent
	var/list/knowledge = get_reagent_knowledge(user)
	var/cache_key = "[knowledge[/datum/skill/chemistry/pharmacology]]-[knowledge[/datum/skill/service/mixology]]"
	var/static/list/selection_cache = list()
	if(selection_cache[cache_key])
		return selection_cache[cache_key]
	var/list/choices = list()
	for(var/reagent_name in GLOB.name2reagent)
		var/reagent_type = GLOB.name2reagent[reagent_name]
		var/label = get_reagent_label_for(user, reagent_type, knowledge)
		var/unique_label = label
		var/copy = 1
		while(choices[unique_label])
			copy++
			unique_label = "[label] #[copy]"
		choices[unique_label] = reagent_type
	var/list/sorted_choices = list()
	for(var/label in sort_list(choices.Copy()))
		sorted_choices[label] = choices[label]
	selection_cache[cache_key] = sorted_choices
	return sorted_choices

GLOBAL_LIST_EMPTY(reagent_opaque_ids)
GLOBAL_LIST_EMPTY(opaque_id_to_reagent)

/// Returns a per-round opaque token for `reagent_type` so untrained TGUI payloads do not expose real names or paths.
/proc/get_reagent_opaque_id(datum/reagent/reagent_type)
	if(isdatum(reagent_type))
		reagent_type = reagent_type.type
	if(!ispath(reagent_type, /datum/reagent))
		return null
	var/token = GLOB.reagent_opaque_ids[reagent_type]
	if(!token)
		do
			token = "r_[rand(100000, 999999)]"
		while(GLOB.opaque_id_to_reagent[token])
		GLOB.reagent_opaque_ids[reagent_type] = token
		GLOB.opaque_id_to_reagent[token] = reagent_type
	return token

/// Resolves an opaque UI token, reagent display name, or reagent typepath string back to a `/datum/reagent` typepath.
/proc/resolve_reagent_ui_id(id_or_name)
	if(ispath(id_or_name, /datum/reagent))
		return id_or_name
	if(!istext(id_or_name) || !id_or_name)
		return null
	var/datum/reagent/resolved = GLOB.opaque_id_to_reagent[id_or_name]
	if(resolved)
		return resolved
	resolved = GLOB.name2reagent[id_or_name]
	if(resolved)
		return resolved
	var/path = text2path(id_or_name)
	return ispath(path, /datum/reagent) ? path : null
