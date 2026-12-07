/// What people without Pharmacology see instead of a reagent's name.
/// Simple elements are described by an obvious property, real compounds by their chemical formula.
/// Keyed by exact type, so subtypes (every alcoholic drink is a kind of ethanol) do not inherit a label.
GLOBAL_LIST_INIT(unskilled_reagent_labels, list(
	// Elements and simple substances: an obvious property
	/datum/reagent/aluminium = "Light silvery powder",
	/datum/reagent/bromine = "Fuming red-brown liquid",
	/datum/reagent/carbon = "Black sooty powder",
	/datum/reagent/chlorine = "Choking pale green gas",
	/datum/reagent/copper = "Reddish-orange metal flakes",
	/datum/reagent/fluorine = "Pale yellow corrosive gas",
	/datum/reagent/hydrogen = "Gas lighter than air",
	/datum/reagent/iodine = "Violet-black crystals",
	/datum/reagent/iron = "Magnetic grey filings",
	/datum/reagent/lithium = "Soft metal that fizzes in water",
	/datum/reagent/mercury = "Liquid silver metal",
	/datum/reagent/nitrogen = "Colorless, unreactive gas",
	/datum/reagent/oxygen = "Colorless gas that feeds fire",
	/datum/reagent/phosphorus = "Waxy solid that smokes in air",
	/datum/reagent/potassium = "Soft metal that burns violet in water",
	/datum/reagent/uranium/radium = "Glows green",
	/datum/reagent/uranium = "Heavy grey metal, warm to the touch",
	/datum/reagent/silicon = "Shiny grey crystal",
	/datum/reagent/sodium = "Soft metal that burns yellow in water",
	/datum/reagent/stable_plasma = "Shimmering purple liquid",
	/datum/reagent/sulfur = "Yellow powder that smells of rotten eggs",
	/datum/reagent/ash = "Fine grey ash",
	/datum/reagent/fuel/oil = "Thick black sludge",
	// Real compounds: their chemical formula
	/datum/reagent/water = "H2O",
	/datum/reagent/consumable/ethanol = "C2H6O",
	/datum/reagent/consumable/sugar = "C12H22O11",
	/datum/reagent/toxin/acid = "H2SO4",
	/datum/reagent/fuel = "C2H2",
	/datum/reagent/acetone = "C3H6O",
	/datum/reagent/ammonia = "NH3",
	/datum/reagent/diethylamine = "C4H11N",
	/datum/reagent/saltpetre = "KNO3",
	/datum/reagent/nitrous_oxide = "N2O",
	/datum/reagent/medicine/morphine = "C17H19NO3",
	/datum/reagent/medicine/epinephrine = "C9H13NO3",
	/datum/reagent/medicine/salbutamol = "C13H21NO3",
	/datum/reagent/medicine/potass_iodide = "KI",
	/datum/reagent/toxin/chloralhydrate = "C2H3Cl3O2",
))

/// Returns what someone without Pharmacology sees instead of this reagent's name.
/datum/reagent/proc/get_unskilled_label()
	var/label = GLOB.unskilled_reagent_labels[type]
	if(label)
		return label
	// Food and drink are recognisable without any training
	if(istype(src, /datum/reagent/consumable))
		return name
	return generate_unskilled_formula()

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
