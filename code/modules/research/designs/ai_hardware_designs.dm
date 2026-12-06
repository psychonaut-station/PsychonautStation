/datum/design/ram
	abstract_type = /datum/design/ram
	name = "RAM design"
	desc = "A hidden RAM design used by decentralized AI hardware."
	category = list(
		RND_CATEGORY_AI + RND_SUBCATEGORY_AI_MISC,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE
	research_icon = 'icons/psychonaut/obj/module.dmi'
	research_icon_state = "server_rack"
	var/capacity = 0
	materials = list(/datum/material/glass = 1000)
	build_path = /obj/item/ai_ram

/datum/design/ram/ram1
	name = "standard memory"
	desc = "A basic memory module suitable for decentralized AI racks."
	capacity = 1
	materials = list(/datum/material/glass = 1000, /datum/material/iron = 1000)
	build_path = /obj/item/ai_ram/ram1

/datum/design/ram/ram2
	name = "high-capacity memory"
	desc = "A denser memory module with improved capacity at standard performance."
	capacity = 2
	materials = list(/datum/material/glass = 2000, /datum/material/iron = 2000, /datum/material/silver = 1000)
	build_path = /obj/item/ai_ram/ram2

/datum/design/ram/ram3
	name = "hyper-capacity memory"
	desc = "A tightly packed memory module built for heavier AI workloads."
	capacity = 3
	materials = list(/datum/material/glass = 4000, /datum/material/iron = 4000, /datum/material/silver = 2000, /datum/material/gold = 1000)
	build_path = /obj/item/ai_ram/ram3

/datum/design/ram/ram4
	name = "bluespace memory"
	desc = "A bleeding-edge memory module that leverages bluespace compression."
	capacity = 4
	materials = list(/datum/material/glass = 8000, /datum/material/iron = 8000, /datum/material/silver = 4000, /datum/material/gold = 2000, /datum/material/bluespace = 1000)
	build_path = /obj/item/ai_ram/ram4

/obj/item/ai_ram
	name = "RAM module"
	desc = "A modular memory stick used by decentralized AI hardware."
	icon = 'icons/psychonaut/obj/module.dmi'
	icon_state = "server_rack"
	inhand_icon_state = "electronic"
	lefthand_file = 'icons/mob/inhands/items/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items/devices_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/capacity = 0

/obj/item/ai_ram/ram1
	name = "standard memory"
	desc = "A basic memory module suitable for decentralized AI racks."
	capacity = 1
	custom_materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT * 10, /datum/material/glass = SHEET_MATERIAL_AMOUNT * 10)

/obj/item/ai_ram/ram2
	name = "high-capacity memory"
	desc = "A denser memory module with improved capacity at standard performance."
	capacity = 2
	custom_materials = list(/datum/material/glass = SHEET_MATERIAL_AMOUNT * 20, /datum/material/iron = SHEET_MATERIAL_AMOUNT * 20, /datum/material/silver = SHEET_MATERIAL_AMOUNT * 10)

/obj/item/ai_ram/ram3
	name = "hyper-capacity memory"
	desc = "A tightly packed memory module built for heavier AI workloads."
	capacity = 3
	custom_materials = list(/datum/material/glass = SHEET_MATERIAL_AMOUNT * 40, /datum/material/iron = SHEET_MATERIAL_AMOUNT * 40, /datum/material/silver = SHEET_MATERIAL_AMOUNT * 20, /datum/material/gold = SHEET_MATERIAL_AMOUNT * 10)

/obj/item/ai_ram/ram4
	name = "bluespace memory"
	desc = "A bleeding-edge memory module that leverages bluespace compression."
	capacity = 4
	custom_materials = list(/datum/material/glass = SHEET_MATERIAL_AMOUNT * 80, /datum/material/iron = SHEET_MATERIAL_AMOUNT * 80, /datum/material/silver = SHEET_MATERIAL_AMOUNT * 40, /datum/material/gold = SHEET_MATERIAL_AMOUNT * 20, /datum/material/bluespace = SHEET_MATERIAL_AMOUNT * 10)

/datum/design/cpu_basic
	name = "neural processing unit"
	desc = "A processor specialized for decentralized AI workloads."
	build_type = IMPRINTER
	materials = list(/datum/material/glass = 2000, /datum/material/iron = 2000)
	build_path = /obj/item/ai_cpu
	construction_time = 5 SECONDS
	category = list(
		RND_CATEGORY_AI + RND_SUBCATEGORY_AI_MISC,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE

/datum/design/cpu_advanced
	name = "advanced neural processing unit"
	desc = "A higher-throughput processor for heavier decentralized AI loads."
	build_type = IMPRINTER
	materials = list(/datum/material/glass = 4000, /datum/material/iron = 4000, /datum/material/gold = 2000)
	build_path = /obj/item/ai_cpu/advanced
	construction_time = 7.5 SECONDS
	category = list(
		RND_CATEGORY_AI + RND_SUBCATEGORY_AI_MISC,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE

/datum/design/cpu_bluespace
	name = "bluespace neural processing unit"
	desc = "A miniaturized processor that trades efficiency for raw decentralized AI throughput."
	build_type = IMPRINTER
	materials = list(/datum/material/glass = 8000, /datum/material/iron = 4000, /datum/material/gold = 4000, /datum/material/bluespace = 2000)
	build_path = /obj/item/ai_cpu/bluespace
	construction_time = 10 SECONDS
	category = list(
		RND_CATEGORY_AI + RND_SUBCATEGORY_AI_MISC,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE

/datum/design/cpu_experimental
	name = "experimental neural processing unit"
	desc = "A volatile processor variant with unstable but promising overclocking potential."
	build_type = IMPRINTER
	materials = list(/datum/material/glass = 6000, /datum/material/iron = 4000, /datum/material/gold = 6000)
	build_path = /obj/item/ai_cpu/experimental
	construction_time = 7.5 SECONDS
	category = list(
		RND_CATEGORY_AI + RND_SUBCATEGORY_AI_MISC,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE
