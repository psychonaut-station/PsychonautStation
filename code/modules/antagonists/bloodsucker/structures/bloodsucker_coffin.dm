/obj/structure/closet/crate/coffin
	breakout_time = 20 SECONDS
	/// Mind of the bloodsucker that claimed this coffin as their lair. A mind, so it survives body swaps and Final Death.
	var/datum/mind/resident
	var/pry_lid_timer = 25 SECONDS

/obj/structure/closet/crate/coffin/Destroy()
	unclaim()
	return ..()

/obj/structure/closet/crate/coffin/examine(mob/user)
	. = ..()
	if(resident && user.mind == resident)
		. += span_cult("This is your Claimed Coffin. Rest in it while injured to enter Torpor. Awakening from it with unspent Ranks will allow you to spend one.")
		. += span_cult("Alt-Click while inside to lock or unlock it, or from outside to unclaim it, unbolting all your other structures with it.")

/// Makes this coffin, and the area it is in, our lair.
/obj/structure/closet/crate/coffin/proc/claim(mob/living/claimant)
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(claimant)
	var/area/lair = get_area(src)
	if(!(lair.type in GLOB.the_station_areas))
		balloon_alert(claimant, "not part of the station!")
		return
	resident = claimant.mind
	vamp.coffin = src
	vamp.bloodsucker_lair_area = lair
	set_anchored(TRUE)
	if(!claimant.mind.has_crafting_recipe(/datum/crafting_recipe/vassalrack))
		claimant.mind.teach_crafting_recipe(/datum/crafting_recipe/vassalrack)
		claimant.balloon_alert(claimant, "new recipe learned!")
	to_chat(claimant, span_userdanger("You have claimed [src] as your place of immortal rest! Your lair is now [lair]."))
	to_chat(claimant, span_announce("Bloodsucker Tip: Find the <i>Persuasion Rack</i> in the Structures tab of the Crafting Menu, to convert crew into Vassals."))

/obj/structure/closet/crate/coffin/proc/unclaim()
	if(!resident)
		return
	set_anchored(FALSE)
	var/datum/antagonist/bloodsucker/vamp = resident.has_antag_datum(/datum/antagonist/bloodsucker)
	if(vamp?.coffin == src)
		for(var/turf/lair_turf as anything in vamp.bloodsucker_lair_area.get_turfs_from_all_zlevels())
			for(var/obj/structure/bloodsucker/structure in lair_turf)
				if(structure.owner == resident)
					structure.unbolt()
		vamp.coffin = null
		vamp.bloodsucker_lair_area = null
	to_chat(resident, span_cult_italic("The link with your coffin and your sacred lair has been broken! You will need to seek another."))
	resident = null

/// Only the resident can open a locked coffin from the inside.
/obj/structure/closet/crate/coffin/can_open(mob/living/user, force = FALSE)
	if(locked && !force && ((resident && user?.mind == resident) || (!resident && (user in src))))
		locked = FALSE
	else if(locked && !force)
		playsound(src, 'sound/machines/airlock/doorclick.ogg', 20, TRUE)
		balloon_alert(user, "locked tight from the inside!")
	return ..()

/// Ranks are spent by waking up and climbing out of our claimed coffin.
/obj/structure/closet/crate/coffin/open(mob/living/user, force = FALSE, special_effects = TRUE)
	var/datum/antagonist/bloodsucker/waking_vamp
	if(resident && user?.mind == resident && (user in src) && user.stat != DEAD && !user.has_status_effect(/datum/status_effect/torpor))
		waking_vamp = IS_BLOODSUCKER(user)
		if(waking_vamp?.coffin != src)
			waking_vamp = null
	. = ..()
	if(. && waking_vamp?.bloodsucker_level_unspent > 0)
		INVOKE_ASYNC(waking_vamp, TYPE_PROC_REF(/datum/antagonist/bloodsucker, spend_rank))

/obj/structure/closet/crate/coffin/after_close(mob/living/user)
	. = ..()
	if((user in src) && IS_BLOODSUCKER(user))
		INVOKE_ASYNC(src, PROC_REF(settle_in), user)

/// Offers to claim the coffin, locks it and checks for Torpor.
/obj/structure/closet/crate/coffin/proc/settle_in(mob/living/user)
	var/datum/antagonist/bloodsucker/vamp = IS_BLOODSUCKER(user)
	if(!vamp.coffin && !resident && tgui_alert(user, "Do you wish to claim this as your coffin? [get_area(src)] will be your lair.", "Claim Lair", list("Yes", "No")) == "Yes")
		if(QDELETED(src) || opened || !(user in src))
			return
		claim(user)
	if(QDELETED(src) || opened || !(user in src) || (resident && user.mind != resident))
		return
	set_locked(user, TRUE)
	vamp.check_begin_torpor(user)

/obj/structure/closet/crate/coffin/proc/set_locked(mob/user, new_locked)
	if(broken)
		balloon_alert(user, "the latch is broken!")
		return
	locked = new_locked
	to_chat(user, span_notice("You flip a secret latch and [locked ? "lock" : "unlock"] [src]."))

/obj/structure/closet/crate/coffin/click_alt(mob/user)
	if((user in src) && (!resident || user.mind == resident))
		set_locked(user, !locked)
		return CLICK_ACTION_SUCCESS
	if(resident && user.mind == resident && tgui_alert(user, "Unclaim [src]? All your other structures will be unbolted.", "Unclaim Coffin", list("Yes", "No")) == "Yes")
		unclaim()
		return CLICK_ACTION_SUCCESS
	return ..()

/obj/structure/closet/crate/coffin/crowbar_act(mob/living/user, obj/item/tool)
	if(!locked || (user in src))
		return ..()
	user.visible_message(span_notice("[user] tries to pry the lid off of [src] with [tool]."), span_notice("You begin prying the lid off of [src] with [tool]."))
	if(!tool.use_tool(src, user, pry_lid_timer, volume = 50))
		return ITEM_INTERACT_BLOCKING
	bust_open()
	user.visible_message(span_notice("[user] snaps the door of [src] wide open."), span_notice("The door of [src] snaps open."))
	return ITEM_INTERACT_SUCCESS

/obj/structure/closet/crate/coffin/welder_act(mob/living/user, obj/item/tool)
	if(resident && user.mind != resident)
		balloon_alert(user, "too complex to cut apart!")
		return ITEM_INTERACT_BLOCKING
	return ..()

/obj/structure/closet/crate/coffin/wrench_act_secondary(mob/living/user, obj/item/tool)
	if(resident)
		balloon_alert(user, "bolted to the floor!")
		return ITEM_INTERACT_BLOCKING
	return ..()

/obj/structure/closet/crate/coffin/blackcoffin
	name = "black coffin"
	desc = "For those departed who are not so dear."
	icon = 'icons/bloodsuckers/vamp_obj.dmi'
	open_sound = 'sound/bloodsuckers/coffin_open.ogg'
	close_sound = 'sound/bloodsuckers/coffin_close.ogg'
	breakout_time = 30 SECONDS
	pry_lid_timer = 20 SECONDS
	resistance_flags = NONE
	material_drop = /obj/item/stack/sheet/iron
	material_drop_amount = 2
	armor_type = /datum/armor/blackcoffin

/datum/armor/blackcoffin
	melee = 50
	bullet = 20
	laser = 30
	bomb = 50
	fire = 70
	acid = 60

/obj/structure/closet/crate/coffin/metalcoffin
	name = "metal coffin"
	desc = "A big metal sardine can inside of another big metal sardine can, in space."
	icon = 'icons/bloodsuckers/vamp_obj.dmi'
	icon_state = "metalcoffin"
	base_icon_state = "metalcoffin"
	resistance_flags = FIRE_PROOF | LAVA_PROOF
	open_sound = 'sound/effects/pressureplate.ogg'
	close_sound = 'sound/effects/pressureplate.ogg'
	breakout_time = 25 SECONDS
	pry_lid_timer = 30 SECONDS
	material_drop = /obj/item/stack/sheet/iron
	material_drop_amount = 5
	armor_type = /datum/armor/metalcoffin

/datum/armor/metalcoffin
	melee = 40
	bullet = 15
	laser = 50
	bomb = 10
	fire = 70
	acid = 60

/datum/crafting_recipe/blackcoffin
	name = "Black Coffin"
	result = /obj/structure/closet/crate/coffin/blackcoffin
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)
	reqs = list(
		/obj/item/stack/sheet/cloth = 1,
		/obj/item/stack/sheet/mineral/wood = 5,
		/obj/item/stack/sheet/iron = 2,
	)
	time = 15 SECONDS
	category = CAT_STRUCTURE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_SKIP_MATERIALS_PARITY

/datum/crafting_recipe/metalcoffin
	name = "Metal Coffin"
	result = /obj/structure/closet/crate/coffin/metalcoffin
	reqs = list(
		/obj/item/stack/sheet/iron = 6,
		/obj/item/stack/rods = 2,
	)
	time = 10 SECONDS
	category = CAT_STRUCTURE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_SKIP_MATERIALS_PARITY
