/**
 * Faulty wiring left behind by someone who assembled a machine without Machine Construction.
 *
 * Touching or using the machine while it is powered may shock the user.
 * Only people with Machine Construction can spot the fault on examine and repair it
 * with wirecutters through the open maintenance panel. Advanced Machinery makes you immune to the shocks.
 */
/datum/component/faulty_wiring

/datum/component/faulty_wiring/Initialize()
	if(!ismachinery(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/faulty_wiring/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_attack_hand))
	RegisterSignal(parent, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_interaction))
	RegisterSignal(parent, COMSIG_ATOM_TOOL_ACT(TOOL_WIRECUTTER), PROC_REF(on_wirecutter_act))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/faulty_wiring/UnregisterFromParent()
	UnregisterSignal(parent, list(
		COMSIG_ATOM_ATTACK_HAND,
		COMSIG_ATOM_ITEM_INTERACTION,
		COMSIG_ATOM_TOOL_ACT(TOOL_WIRECUTTER),
		COMSIG_ATOM_EXAMINE,
	))

/// Returns TRUE if `user` can be shocked by this faulty wiring right now.
/datum/component/faulty_wiring/proc/can_shock(mob/living/user)
	var/obj/machinery/machine = parent
	if(!isliving(user) || (machine.machine_stat & NOPOWER))
		return FALSE
	return !user.has_competency(/datum/competency/engineering/advanced)

/// Rolls a shock against `user`. Returns TRUE if the shock went off.
/datum/component/faulty_wiring/proc/try_shock(mob/living/user, chance = FAULTY_WIRING_SHOCK_CHANCE)
	if(!can_shock(user) || !prob(chance))
		return FALSE
	var/obj/machinery/machine = parent
	INVOKE_ASYNC(machine, TYPE_PROC_REF(/obj, shock), user, 100)
	return TRUE

/datum/component/faulty_wiring/proc/on_attack_hand(obj/machinery/source, mob/user, list/modifiers)
	SIGNAL_HANDLER
	if(try_shock(user))
		return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/faulty_wiring/proc/on_item_interaction(obj/machinery/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	// Skilled engineers reaching for the fault with wirecutters are handled in on_wirecutter_act
	if(tool.tool_behaviour == TOOL_WIRECUTTER && source.panel_open && user.has_competency(/datum/competency/engineering/machinery))
		return NONE
	if(try_shock(user))
		return ITEM_INTERACT_BLOCKING
	return NONE

/datum/component/faulty_wiring/proc/on_wirecutter_act(obj/machinery/source, mob/living/user, obj/item/tool)
	SIGNAL_HANDLER
	if(!source.panel_open || !user.has_competency(/datum/competency/engineering/machinery))
		return NONE
	INVOKE_ASYNC(src, PROC_REF(repair), user, tool)
	return ITEM_INTERACT_SUCCESS

/// Lets a skilled user fix the wiring. Returns TRUE if the component was removed.
/datum/component/faulty_wiring/proc/repair(mob/living/user, obj/item/tool)
	var/obj/machinery/machine = parent
	machine.balloon_alert(user, "fixing wiring...")
	if(!tool.use_tool(machine, user, FAULTY_WIRING_REPAIR_TIME, volume = 50) || QDELETED(src) || !machine.panel_open)
		return FALSE
	machine.balloon_alert(user, "wiring fixed")
	qdel(src)
	return TRUE

/datum/component/faulty_wiring/proc/on_examine(obj/machinery/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!user.has_competency(/datum/competency/engineering/machinery))
		return
	examine_list += span_warning("Its wiring looks sloppy and dangerous. You could fix it with <b>wirecutters</b> through the open maintenance panel.")
