/datum/techweb_node/robotics
	display_name = "Robotics"
	description = "Programmable machines that make our lives lazier."
	node_flags = parent_type::node_flags | TECHWEB_NODE_STARTER
	unlocked_designs = list(
		/datum/design/board/navbeacon,
		/datum/design/board/mechfab,
		/datum/design/paicard,
	)

/datum/techweb_node/exodrone
	display_name = "Exploration Drones"
	description = "Adapted arcade machines to covertly harness gamers' skills in controlling real drones for practical purposes."
	prerequisite_nodes = list(/datum/techweb_node/robotics)
	unlocked_designs = list(
		/datum/design/board/exodrone_console,
		/datum/design/board/exodrone_launcher,
		/datum/design/board/exoscanner,
		/datum/design/board/exoscanner_console,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_1_POINTS)

// AI root node
/datum/techweb_node/ai
	display_name = "Artificial Intelligence"
	description = "Exploration of AI systems, more intelligent than the entire crew put together."
	prerequisite_nodes = list(/datum/techweb_node/robotics)
	unlocked_designs = list(
		/datum/design/board/aicore,
		/datum/design/board/aifixer,
		/datum/design/board/ai_core_display,
		/datum/design/board/ai_data_core,
		/datum/design/board/ai_law_rack/broadcaster,
		/datum/design/board/ai_law_rack,
		/datum/design/board/ai_law_rack/portable,
		/datum/design/board/ai_overclocking,
		/datum/design/board/ai_server_overview,
		/datum/design/board/asimov,
		/datum/design/boris_ai_controller,
		/datum/design/cpu_basic,
		/datum/design/board/corporate_module,
		/datum/design/board/default_module,
		/datum/design/board/drone_module,
		/datum/design/board/freeform_module,
		/datum/design/intellicard,
		/datum/design/mecha_tracking_ai_control,
		/datum/design/board/networking_machine,
		/datum/design/board/nutimov_module,
		/datum/design/board/oxygen_module,
		/datum/design/board/paladin_module,
		/datum/design/board/protectstation_module,
		/datum/design/board/quarantine_module,
		/datum/design/board/rack_creator,
		/datum/design/ram/ram1,
		/datum/design/board/robocop_module,
		/datum/design/board/safeguard_module,
		/datum/design/board/server_cabinet,
		/datum/design/board/subcontroller,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_1_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai/New()
	. = ..()
	if(HAS_TRAIT(SSstation, STATION_TRAIT_HUMAN_AI))
		unlocked_designs -= list(
			/datum/design/board/aicore,
			/datum/design/board/aifixer,
			/datum/design/boris_ai_controller,
			/datum/design/intellicard,
			/datum/design/mecha_tracking_ai_control,
		)
	else if(HAS_TRAIT(SSstation, STATION_TRAIT_UNIQUE_AI))
		research_costs[TECHWEB_POINT_TYPE_GENERIC] *= 3

/datum/techweb_node/ai_laws
	display_name = "Advanced AI Upgrades"
	description = "Delving into sophisticated AI directives, with hopes that they won't lead to humanity's extinction."
	prerequisite_nodes = list(/datum/techweb_node/ai)
	unlocked_designs = list(
		/datum/design/ai_power_transfer,
		/datum/design/board/antimov_module,
		/datum/design/board/asimovpp_module,
		/datum/design/board/balance_module,
		/datum/design/board/damaged,
		/datum/design/board/dungeon_master_module,
		/datum/design/board/freeformcore_module,
		/datum/design/board/hippocratic_module,
		/datum/design/board/hulkamania_module,
		/datum/design/board/liveandletlive_module,
		/datum/design/board/maintain_module,
		/datum/design/board/onehuman_module,
		/datum/design/board/overlord_module,
		/datum/design/board/painter_module,
		/datum/design/board/paladin_devotion_module,
		/datum/design/board/peacekeeper_module,
		/datum/design/board/reporter_module,
		/datum/design/board/ten_commandments_module,
		/datum/design/board/thermurderdynamic_module,
		/datum/design/board/thinkermov_module,
		/datum/design/board/tyrant_module,
		/datum/design/board/yesman_module,
		/datum/design/board/spotless_module,
		/datum/design/board/educator_module,
		/datum/design/board/fitnesscoach_module,
		/datum/design/board/friendbot_module,
		/datum/design/board/plantfriend_module,
		/datum/design/board/partybot_module,
		/datum/design/board/mother_module,
		/datum/design/board/chapai_module,
		/datum/design/board/thinkermov_module,
		/datum/design/board/clown_module,
		/datum/design/board/cowboy_module,
		/datum/design/board/siliconcouncil_module,
		/datum/design/board/researcher_module,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_COMMAND)

/datum/techweb_node/ai_cpu_advanced
	display_name = "Advanced Neural Processing"
	description = "Higher throughput neural processors with improved but less efficient operation."
	unlocked_designs = list(
		/datum/design/cpu_advanced,
	)
	prerequisite_nodes = list(/datum/techweb_node/ai, /datum/techweb_node/parts_adv)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_cpu_experimental
	display_name = "Experimental Neural Processing"
	description = "Repurposed neural processors with unstable but promising characteristics."
	unlocked_designs = list(
		/datum/design/cpu_experimental,
	)
	prerequisite_nodes = list(/datum/techweb_node/ai_cpu_advanced)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_cpu_bluespace
	display_name = "Bluespace Neural Processing"
	description = "Bluespace miniaturization pushes decentralized AI processors to their extreme."
	unlocked_designs = list(
		/datum/design/cpu_bluespace,
	)
	prerequisite_nodes = list(/datum/techweb_node/ai_cpu_advanced, /datum/techweb_node/applied_bluespace)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_ram_high_cap
	display_name = "High Capacity Memory"
	description = "Denser memory modules for larger decentralized AI server racks."
	unlocked_designs = list(
		/datum/design/ram/ram2,
	)
	prerequisite_nodes = list(/datum/techweb_node/ai, /datum/techweb_node/parts_adv)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_ram_hyper
	display_name = "Hyper Capacity Memory"
	description = "Tighter memory fabrication for heavier decentralized AI workloads."
	unlocked_designs = list(
		/datum/design/ram/ram3,
	)
	prerequisite_nodes = list(/datum/techweb_node/ai_ram_high_cap)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_ram_bluespace
	display_name = "Bluespace Memory"
	description = "Bluespace-assisted memory storage for top-end decentralized AI hardware."
	unlocked_designs = list(
		/datum/design/ram/ram4,
	)
	prerequisite_nodes = list(/datum/techweb_node/ai_ram_hyper, /datum/techweb_node/applied_bluespace)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_cpu_1
	display_name = "Improved CPU Sockets"
	description = "Allows an extra CPU core to be mounted in each AI server rack."
	prerequisite_nodes = list(/datum/techweb_node/ai)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_ram_1
	display_name = "Improved Memory Bus"
	description = "Allows an additional memory stick to be mounted in each AI server rack."
	prerequisite_nodes = list(/datum/techweb_node/ai)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_architecture_256
	display_name = "256-bit Computing"
	description = "Broader rack data paths unlock the next tier of decentralized AI hardware."
	prerequisite_nodes = list(/datum/techweb_node/ai_ram_1, /datum/techweb_node/ai_cpu_1)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_architecture_bluespace
	display_name = "Bluespace Computing"
	description = "Bluespace data transport removes the final bottlenecks from AI server racks."
	prerequisite_nodes = list(/datum/techweb_node/ai_architecture_256, /datum/techweb_node/applied_bluespace)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_cpu_2
	display_name = "Advanced CPU Sockets"
	description = "Allows a third CPU core to be installed in decentralized AI server racks."
	prerequisite_nodes = list(/datum/techweb_node/ai_architecture_256, /datum/techweb_node/ai_cpu_1)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_cpu_3
	display_name = "Bluespace CPU Sockets"
	description = "Allows a fourth CPU core to be installed in decentralized AI server racks."
	prerequisite_nodes = list(/datum/techweb_node/ai_architecture_bluespace, /datum/techweb_node/ai_cpu_2)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_5_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_ram_2
	display_name = "Advanced Memory Bus"
	description = "Allows a third memory module to be installed in decentralized AI server racks."
	prerequisite_nodes = list(/datum/techweb_node/ai_architecture_256, /datum/techweb_node/ai_ram_1)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ai_ram_3
	display_name = "Bluespace Memory Bus"
	description = "Allows a fourth memory module to be installed in decentralized AI server racks."
	prerequisite_nodes = list(/datum/techweb_node/ai_ram_2, /datum/techweb_node/ai_architecture_bluespace)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_5_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)

/datum/techweb_node/ipc
	display_name = "IPC Construction"
	description = "Humanoid robotic creatures with monitors in their heads."
	prerequisite_nodes = list(/datum/techweb_node/robotics)
	unlocked_designs = list(
		/datum/design/ipc_chest,
		/datum/design/ipc_head,
		/datum/design/ipc_l_arm,
		/datum/design/ipc_r_arm,
		/datum/design/ipc_l_leg,
		/datum/design/ipc_r_leg,
		/datum/design/ipc_stomach,
		/datum/design/ipc_voltprotector,
		/datum/design/ipc_power_cord,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)
