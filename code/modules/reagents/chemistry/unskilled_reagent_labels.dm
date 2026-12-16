/// What people without Pharmacology see instead of a chemical's name: always a chemical formula.
/// Real chemicals get their real formula; anything that does not exist gets a made-up one from generate_unskilled_formula().
/// Drinks are covered by Mixology instead, see GLOB.unskilled_drink_labels.
/// Keyed by exact type, so subtypes (every alcoholic drink is a kind of ethanol) do not inherit a label.
GLOBAL_LIST_INIT(unskilled_reagent_labels, list(
	// Elements
	/datum/reagent/aluminium = "Al",
	/datum/reagent/bromine = "Br2",
	/datum/reagent/carbon = "C",
	/datum/reagent/chlorine = "Cl2",
	/datum/reagent/copper = "Cu",
	/datum/reagent/fluorine = "F2",
	/datum/reagent/gold = "Au",
	/datum/reagent/hydrogen = "H2",
	/datum/reagent/inverse/technetium = "Tc",
	/datum/reagent/iodine = "I2",
	/datum/reagent/iron = "Fe",
	/datum/reagent/lead = "Pb",
	/datum/reagent/lithium = "Li",
	/datum/reagent/mercury = "Hg",
	/datum/reagent/nitrogen = "N2",
	/datum/reagent/oxygen = "O2",
	/datum/reagent/phosphorus = "P",
	/datum/reagent/potassium = "K",
	/datum/reagent/silicon = "Si",
	/datum/reagent/silver = "Ag",
	/datum/reagent/sodium = "Na",
	/datum/reagent/sulfur = "S",
	/datum/reagent/toxin/polonium = "Po",
	/datum/reagent/uranium = "U",
	/datum/reagent/uranium/radium = "Ra",
	// Inorganic compounds
	/datum/reagent/ammonia = "NH3",
	/datum/reagent/bone_dust = "Ca5(PO4)3OH",
	/datum/reagent/carbondioxide = "CO2",
	/datum/reagent/clf3 = "ClF3",
	/datum/reagent/hydrogen_peroxide = "H2O2",
	/datum/reagent/lye = "NaOH",
	/datum/reagent/medicine/ammoniated_mercury = "HgNH2Cl",
	/datum/reagent/medicine/calomel = "Hg2Cl2",
	/datum/reagent/medicine/potass_iodide = "KI",
	/datum/reagent/nitrous_oxide = "N2O",
	/datum/reagent/saltpetre = "KNO3",
	/datum/reagent/toxin/acid = "H2SO4",
	/datum/reagent/toxin/acid/fluacid = "HSO3F",
	/datum/reagent/toxin/acid/nitracid = "HNO3",
	/datum/reagent/toxin/cyanide = "HCN",
	/datum/reagent/water = "H2O",
	/datum/reagent/water/mineral = "H2O",
	/datum/reagent/water/salt = "NaCl(aq)",
	// Mixtures of real chemicals
	/datum/reagent/gunpowder = "KNO3 + C + S",
	/datum/reagent/medicine/salglu_solution = "NaCl + C6H12O6",
	/datum/reagent/thermite = "Fe2O3 + Al",
	// Organic compounds
	/datum/reagent/acetaldehyde = "C2H4O",
	/datum/reagent/acetone = "C3H6O",
	/datum/reagent/acetone_oxide = "C3H6O2",
	/datum/reagent/cellulose = "(C6H10O5)n",
	/datum/reagent/consumable/ethanol = "C2H6O",
	/datum/reagent/consumable/sugar = "C12H22O11",
	/datum/reagent/diethylamine = "C4H11N",
	/datum/reagent/freon = "CCl2F2",
	/datum/reagent/fuel = "C2H2",
	/datum/reagent/glycerol = "C3H8O3",
	/datum/reagent/halon = "CBrF3",
	/datum/reagent/impurity/methanol = "CH4O",
	/datum/reagent/nitroglycerin = "C3H5N3O9",
	/datum/reagent/pentaerythritol = "C5H12O4",
	/datum/reagent/phenol = "C6H6O",
	/datum/reagent/plastic_polymers = "(C2H4)n",
	/datum/reagent/rdx = "C3H6N6O6",
	/datum/reagent/tatp = "C9H18O6",
	/datum/reagent/toxin/formaldehyde = "CH2O",
	/datum/reagent/toxin/leadacetate = "Pb(C2H3O2)2",
	// Real drugs, medicines and toxins
	/datum/reagent/drug/bath_salts = "C16H21NO3",
	/datum/reagent/drug/cannabis = "C21H30O2",
	/datum/reagent/drug/krokodil = "C17H21NO2",
	/datum/reagent/drug/methamphetamine = "C10H15N",
	/datum/reagent/drug/mushroomhallucinogen = "C12H17N2O4P",
	/datum/reagent/drug/nicotine = "C10H14N2",
	/datum/reagent/inverse/atropine = "C17H23NO3",
	/datum/reagent/inverse/oxandrolone = "C21H32O3",
	/datum/reagent/inverse/sal_acid = "C7H6O2",
	/datum/reagent/inverse/salbutamol = "C12H19NO2",
	/datum/reagent/medicine/albuterol = "C13H21NO3",
	/datum/reagent/medicine/atropine = "C17H23NO3",
	/datum/reagent/medicine/c2/penthrite = "C5H8N4O12",
	/datum/reagent/medicine/diphenhydramine = "C17H21NO",
	/datum/reagent/medicine/ephedrine = "C10H15NO",
	/datum/reagent/medicine/epinephrine = "C9H13NO3",
	/datum/reagent/medicine/haloperidol = "C21H23ClFNO2",
	/datum/reagent/medicine/insulin = "C257H383N65O77S6",
	/datum/reagent/medicine/mannitol = "C6H14O6",
	/datum/reagent/medicine/modafinil = "C15H15NO2S",
	/datum/reagent/medicine/morphine = "C17H19NO3",
	/datum/reagent/medicine/naloxone = "C19H21NO4",
	/datum/reagent/medicine/ondansetron = "C18H19N3O",
	/datum/reagent/medicine/oxandrolone = "C19H30O3",
	/datum/reagent/medicine/pen_acid = "C14H23N3O10",
	/datum/reagent/medicine/sal_acid = "C7H6O3",
	/datum/reagent/medicine/salbutamol = "C13H21NO3",
	/datum/reagent/medicine/silibinin = "C25H22O10",
	/datum/reagent/toxin/amanitin = "C39H54N10O14S",
	/datum/reagent/toxin/chloralhydrate = "C2H3Cl3O2",
	/datum/reagent/toxin/coniine = "C8H17N",
	/datum/reagent/toxin/curare = "C37H41N2O6",
	/datum/reagent/toxin/fentanyl = "C22H28N2O",
	/datum/reagent/toxin/histamine = "C5H9N3",
	/datum/reagent/toxin/pancuronium = "C35H60N2O4",
	/datum/reagent/toxin/sodium_thiopental = "C11H17N2NaO2S",
	/datum/reagent/toxin/sulfonal = "C7H16O4S2",
	/datum/reagent/toxin/tetrodotoxin = "C11H17N3O8",
))

/// What people without Mixology see instead of a drink's name: an obvious property of the drink.
/// Drinks missing here are described by their taste, see get_unskilled_drink_label().
GLOBAL_LIST_INIT(unskilled_drink_labels, list(
	// Soft drinks
	/datum/reagent/consumable/coffee = "Hot, bitter and black",
	/datum/reagent/consumable/cream = "Thick white dairy",
	/datum/reagent/consumable/dr_gibb = "Fizzy, oddly spiced soda",
	/datum/reagent/consumable/grenadine = "Sweet red syrup",
	/datum/reagent/consumable/ice = "Ice cubes",
	/datum/reagent/consumable/icetea = "Cold, sweet brown brew",
	/datum/reagent/consumable/lemon_lime = "Tangy citrus soda",
	/datum/reagent/consumable/lemonjuice = "Sour yellow juice",
	/datum/reagent/consumable/limejuice = "Sour green juice",
	/datum/reagent/consumable/melon_soda = "Sweet fizzy green drink",
	/datum/reagent/consumable/menthol = "Cooling, minty liquid",
	/datum/reagent/consumable/orangejuice = "Sweet, pulpy citrus juice",
	/datum/reagent/consumable/pineapplejuice = "Tart tropical juice",
	/datum/reagent/consumable/pwr_game = "Fizzy blue energy drink",
	/datum/reagent/consumable/shamblers = "Murky, fizzy soda",
	/datum/reagent/consumable/sodawater = "Plain fizzy water",
	/datum/reagent/consumable/sol_dry = "Fizzy ginger soda",
	/datum/reagent/consumable/space_cola = "Fizzy dark-brown soda",
	/datum/reagent/consumable/space_up = "Very airy",
	/datum/reagent/consumable/spacemountainwind = "Fizzy neon-green soda",
	/datum/reagent/consumable/tea = "Hot, earthy brown brew",
	/datum/reagent/consumable/tomatojuice = "Thick red savory juice",
	/datum/reagent/consumable/tonic = "Bitter fizzy water",
	// Alcohol
	/datum/reagent/consumable/ethanol/absinthe = "Green alcohol that burns like fire",
	/datum/reagent/consumable/ethanol/ale = "Dark, bitter frothy alcohol",
	/datum/reagent/consumable/ethanol/applejack = "Strong apple-scented alcohol",
	/datum/reagent/consumable/ethanol/atomicbomb = "Glowing, alarming cocktail",
	/datum/reagent/consumable/ethanol/beer = "Sweetened alcohol",
	/datum/reagent/consumable/ethanol/beer/maltliquor = "Cheap, malty alcohol",
	/datum/reagent/consumable/ethanol/coconut_rum = "Sweet, nutty tropical alcohol",
	/datum/reagent/consumable/ethanol/cognac = "Smooth, aged amber alcohol",
	/datum/reagent/consumable/ethanol/creme_de_cacao = "Sweet chocolate-brown liqueur",
	/datum/reagent/consumable/ethanol/creme_de_coconut = "Creamy white liqueur",
	/datum/reagent/consumable/ethanol/creme_de_menthe = "Minty green liqueur",
	/datum/reagent/consumable/ethanol/curacao = "Bright blue liqueur",
	/datum/reagent/consumable/ethanol/fernet = "Very bitter herbal alcohol",
	/datum/reagent/consumable/ethanol/gin = "Clear alcohol that smells of pine",
	/datum/reagent/consumable/ethanol/hcider = "Fizzy, fruity alcohol",
	/datum/reagent/consumable/ethanol/kahlua = "Coffee-scented liqueur",
	/datum/reagent/consumable/ethanol/navy_rum = "Dark, strong spiced alcohol",
	/datum/reagent/consumable/ethanol/raki = "Clear alcohol that smells of anise",
	/datum/reagent/consumable/ethanol/rice_beer = "Light, dry grain alcohol",
	/datum/reagent/consumable/ethanol/rum = "Sweet brown alcohol",
	/datum/reagent/consumable/ethanol/sake = "Mild, clear grainy alcohol",
	/datum/reagent/consumable/ethanol/tequila = "Harsh, peppery clear alcohol",
	/datum/reagent/consumable/ethanol/thirteenloko = "Fizzy alcohol buzzing with caffeine",
	/datum/reagent/consumable/ethanol/triple_sec = "Sweet orange-scented liqueur",
	/datum/reagent/consumable/ethanol/vermouth = "Herbal, aromatic wine",
	/datum/reagent/consumable/ethanol/vodka = "Clear, odorless alcohol",
	/datum/reagent/consumable/ethanol/whiskey = "Smoky amber alcohol",
	/datum/reagent/consumable/ethanol/whiskey_cola = "Fizzy brown mixed drink",
	/datum/reagent/consumable/ethanol/wine = "Fruity red alcohol",
	/datum/reagent/consumable/ethanol/yuyake = "Sweet melon liqueur",
))

/// Returns TRUE if this reagent is a drink, which Mixology teaches rather than Pharmacology.
/datum/reagent/proc/is_drink()
	if(GLOB.unskilled_reagent_labels[type]) // Pure ethanol and sugar are chemistry
		return FALSE
	if(istype(src, /datum/reagent/consumable/ethanol) || GLOB.unskilled_drink_labels[type])
		return TRUE
	var/list/glass_styles = GLOB.glass_style_singletons[/obj/item/reagent_containers/cup/glass/drinkingglass]
	return !!glass_styles?[type]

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
	else if(istype(src, /datum/reagent/consumable) && !GLOB.unskilled_reagent_labels[type])
		competency = null // Food is recognisable without any training
	competency_cache[type] = competency || FALSE
	return competency

/// Returns what `user` sees for this reagent: its name if they know it, otherwise its unskilled label.
/// `knowledge` is an optional list from get_reagent_knowledge(), so labelling many reagents for one user checks their skills only once.
/datum/reagent/proc/get_label_for(mob/user, list/knowledge)
	if(knowledge)
		var/competency = get_identifying_competency()
		return (!competency || knowledge[competency]) ? name : get_unskilled_label()
	return user?.can_identify_reagent(src) ? name : get_unskilled_label()

/// Returns what someone who does not know this reagent sees instead of its name. Fixed per type, so cached.
/datum/reagent/proc/get_unskilled_label()
	var/static/list/label_cache = list()
	var/label = label_cache[type]
	if(label)
		return label
	label = GLOB.unskilled_reagent_labels[type]
	if(!label)
		if(is_drink())
			label = get_unskilled_drink_label()
		else if(istype(src, /datum/reagent/consumable))
			label = name
		else
			label = generate_unskilled_formula()
	label_cache[type] = label
	return label

/// Obvious property of a drink for people without Mixology: a written label, or else how it tastes.
/datum/reagent/proc/get_unskilled_drink_label()
	var/label = GLOB.unskilled_drink_labels[type]
	if(label)
		return label
	if(!taste_description)
		return "Some kind of drink"
	label = capitalize(taste_description)
	var/datum/reagent/consumable/ethanol/alcohol = src
	if(istype(alcohol) && alcohol.boozepwr > 0 && !findtext(label, "alcohol") && !findtext(label, "booze"))
		label = "[label], alcoholic"
	return label

/// Made-up but stable chemical formula for complex compounds that have no real one.
/datum/reagent/proc/generate_unskilled_formula()
	var/static/list/formula_cache = list()
	if(formula_cache[type])
		return formula_cache[type]
	var/hash = md5("[type]")
	var/carbon = 4 + text2num(copytext(hash, 1, 3), 16) % 18
	var/hydrogen = carbon + text2num(copytext(hash, 3, 5), 16) % (carbon + 4)
	var/nitrogen = text2num(copytext(hash, 5, 7), 16) % 4
	var/oxygen = text2num(copytext(hash, 7, 9), 16) % 6
	var/static/list/extra_elements = list("", "", "", "Cl", "S", "F", "Br", "P")
	var/extra = extra_elements[(text2num(copytext(hash, 9, 11), 16) % length(extra_elements)) + 1]
	var/formula = "C[carbon]H[hydrogen][formula_part("N", nitrogen)][formula_part("O", oxygen)][extra]"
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
