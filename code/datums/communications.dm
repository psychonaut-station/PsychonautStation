#define COMMUNICATION_COOLDOWN (30 SECONDS)
#define COMMUNICATION_COOLDOWN_AI (30 SECONDS)
#define COMMUNICATION_COOLDOWN_MEETING (5 MINUTES)

GLOBAL_DATUM_INIT(communications_controller, /datum/communciations_controller, new)

/datum/communciations_controller
	COOLDOWN_DECLARE(silicon_message_cooldown)
	COOLDOWN_DECLARE(nonsilicon_message_cooldown)

	/// Are we trying to send a cross-station message that contains soft-filtered words? If so, flip to TRUE to extend the time admins have to cancel the message.
	var/soft_filtering = FALSE

	/// The main content of the roundstart report
	/// If nothing is set, it will pick a random flavor report
	var/command_report_main_content = ""
	/// A list of footnote datums, to be added to the bottom of the roundstart command report.
	var/list/command_report_footnotes = list()
	/// A counter of conditions that are blocking the command report from printing. Counter incremements up for every blocking condition, and de-incrememnts when it is complete.
	var/block_command_report = 0
	/// Has a special xenomorph egg been delivered?
	var/xenomorph_egg_delivered = FALSE
	/// The location where the special xenomorph egg was planted
	var/area/captivity_area

	/// What is the lower bound of when the roundstart announcement is sent out?
	var/waittime_l = 60 SECONDS
	/// What is the higher bound of when the roundstart announcement is sent out?
	var/waittime_h = 180 SECONDS

	/// Tracks if we have announced greenshift at the start of the round or not
	var/announced_greenshift = FALSE

/datum/communciations_controller/proc/can_announce(mob/living/user, is_silicon)
	if(is_silicon && COOLDOWN_FINISHED(src, silicon_message_cooldown))
		return TRUE
	else if(!is_silicon && COOLDOWN_FINISHED(src, nonsilicon_message_cooldown))
		return TRUE
	else
		return FALSE

/datum/communciations_controller/proc/make_announcement(mob/living/user, is_silicon, input, syndicate, list/players)
	if(!can_announce(user, is_silicon))
		return FALSE
	if(is_silicon)
		minor_announce(html_decode(input),"[user.name] duyuruyor:", players = players)
		announce_tts(user, html_decode(input), 'sound/announcer/notice/notice2.ogg', players)
		COOLDOWN_START(src, silicon_message_cooldown, COMMUNICATION_COOLDOWN_AI)
	else
		var/list/message_data = user.treat_message(input)
		if(syndicate)
			priority_announce(html_decode(message_data["message"]), null, 'sound/announcer/announcement/announce_syndi.ogg', ANNOUNCEMENT_TYPE_SYNDICATE, has_important_message = TRUE, players = players, color_override = "red")
			announce_tts(user, html_decode(message_data["message"]), 'sound/announcer/announcement/announce_syndi.ogg', players)
		else
			priority_announce(html_decode(message_data["message"]), null, 'sound/announcer/announcement/announce.ogg', ANNOUNCEMENT_TYPE_CAPTAIN, has_important_message = TRUE, players = players)
			announce_tts(user, html_decode(message_data["message"]), 'sound/announcer/announcement/announce.ogg', players)
		COOLDOWN_START(src, nonsilicon_message_cooldown, COMMUNICATION_COOLDOWN)
	user.log_talk(input, LOG_SAY, tag="priority announcement")
	message_admins("[ADMIN_LOOKUPFLW(user)] has made a priority announcement.")

/datum/communciations_controller/proc/announce_tts(mob/living/user, message, announcement_sound, list/players)
	if(!SStts.tts_enabled || !user.voice)
		return

	var/list/listeners = list()
	for(var/mob/player as anything in players)
		if(isnewplayer(player) || HAS_TRAIT(player, TRAIT_DEAF))
			continue

		listeners += player

	var/list/filter = list()
	if(length(user.voice_filter) > 0)
		filter += user.voice_filter

	filter += TTS_FILTER_ANNOUNCEMENT
	var/list/special_filter = list()
	var/voice = user.get_tts_voice(filter, special_filter)
	var/identifier = "[sha1(voice + filter.Join(",") + message)].[world.time]"
	INVOKE_ASYNC(SStts, TYPE_PROC_REF(/datum/controller/subsystem/tts, queue_tts_message), src, message, user.get_selected_language(), voice, filter.Join(","), listeners, pitch = user.pitch, special_filters = special_filter.Join("|"), blip_base = user.blip_base, blip_number = user.blip_number, identifier = identifier, play_after = rustg_sound_length(announcement_sound))

/datum/communciations_controller/proc/send_message(datum/comm_message/sending,print = TRUE,unique = FALSE, contains_advanced_html = FALSE)
	for(var/obj/machinery/computer/communications/C in GLOB.shuttle_caller_list)
		if(!(C.machine_stat & (BROKEN|NOPOWER)) && is_station_level(C.z))
			if(unique)
				C.add_message(sending)
			else //We copy the message for each console, answers and deletions won't be shared
				var/datum/comm_message/M = new(sending.title,sending.content,sending.possible_answers.Copy())
				C.add_message(M)
			if(print)
				var/obj/item/paper/printed_paper = new /obj/item/paper(C.loc)
				printed_paper.name = "paper - '[sending.title]'"
				printed_paper.add_raw_text("</center>[sending.content]", advanced_html = contains_advanced_html)
				printed_paper.color = "#deebff"
				printed_paper.update_appearance()

#define NO_ANTAGS_PREDICTED(...) (SSdynamic.current_tier.tier == 0 && !length(SSdynamic.executed_rulesets))

// Called AFTER everyone is equipped with their job
/datum/communciations_controller/proc/queue_roundstart_report()
	addtimer(CALLBACK(src, PROC_REF(send_roundstart_report)), rand(waittime_l, waittime_h))

/datum/communciations_controller/proc/send_roundstart_report(greenshift)
	if(block_command_report) //If we don't want the report to be printed just yet, we put it off until it's ready
		addtimer(CALLBACK(src, PROC_REF(send_roundstart_report), greenshift), 10 SECONDS)
		return

	. = ""
	. += "<center><img src='[SSassets.transport.get_asset_url("nanotrasen-logo")]' width='50%'></center><hr>"
	. += "<center><h2>[command_name()], TCD [time2text(world.realtime, "DDD, MMM DD")], [CURRENT_STATION_YEAR]</h2></center><hr>"
	. += command_report_main_content || get_main_report_content()
	if(CONFIG_GET(flag/no_dynamic_report))
		if(isnull(greenshift))
			greenshift = NO_ANTAGS_PREDICTED()
	else
		var/dynamic_report = SSdynamic.get_advisory_report()
		if(isnull(greenshift)) // if we're not forced to be greenshift or not - check if we are an actual greenshift
			greenshift = NO_ANTAGS_PREDICTED() && dynamic_report == /datum/dynamic_tier/greenshift::advisory_report

		. += "<hr><h3>Nanotrasen Department of Intelligence Threat Advisory, Spinward Sector:</h3>"
		. += dynamic_report

	SSstation.generate_station_goals(greenshift ? INFINITY : CONFIG_GET(number/station_goal_budget))

	var/list/station_goal_strings = list()
	if(greenshift)
		station_goal_strings += "All special orders have been authorized for the shift. \
			Feel free to pick one your crew wishes to specialize in - you are not expected to complete them all."
		announced_greenshift = TRUE

	for(var/datum/station_goal/station_goal as anything in SSstation.get_station_goals())
		station_goal.on_report()
		if(!greenshift)
			station_goal_strings += station_goal.get_report()

	if(length(station_goal_strings) > 0) // if we have any special orders to report, add them in
		. += "<hr><h4>Special Orders for [station_name()]:</h4>"
		. += station_goal_strings.Join("<hr>")

	var/list/trait_list_strings = list()
	for(var/datum/station_trait/station_trait as anything in SSstation.station_traits)
		if(!station_trait.show_in_report)
			continue
		trait_list_strings += "[station_trait.get_report()]<BR>"
	if(trait_list_strings.len > 0)
		. += "<hr><h4>Identified shift divergencies:</h4>" + trait_list_strings.Join()

	if(length(command_report_footnotes))
		var/footnote_pile = ""

		for(var/datum/command_footnote/footnote as anything in command_report_footnotes)
			footnote_pile += "[footnote.message]<BR>"
			footnote_pile += "~ <i>[footnote.signature]</i><BR>"
			footnote_pile += "<BR>"

		. += "<hr><h4>Additional Notes: </h4>" + footnote_pile

#ifndef MAP_TEST
	print_command_report(., "[command_name()] Status Summary", announce = FALSE, contains_advanced_html = TRUE)
	if(greenshift)
		priority_announce(
			"Güvenlik ve istihbarat birimlerimizin yorulmak bilmez çabaları sayesinde, \
				şu anda [station_name()] istasyonuna yönelik güvenilir bir tehdit bulunmamaktadır. \
				Tüm istasyon inşaat projelerine izin verilmiştir. Güvenli bir vardiya geçirin!",
			"Güvenlik Raporu",
			SSstation.announcer.get_rand_report_sound(),
			color_override = "green",
		)
	else if(CONFIG_GET(flag/roundstart_blue_alert))
		if(SSsecurity_level.get_current_level_as_number() < SEC_LEVEL_BLUE)
			SSsecurity_level.set_level(SEC_LEVEL_BLUE, announce = FALSE)
		priority_announce(
			"[SSsecurity_level.current_security_level.elevating_to_announcement]\n\n\
				Bir özet kopyalanmış ve tüm iletişim konsollarından yazdırılmıştır.",
			"Güvenlik seviyesi yükseltildi.",
			ANNOUNCER_INTERCEPT,
			color_override = SSsecurity_level.current_security_level.announcement_color,
		)
	else
		priority_announce(
			"İstasyonun durumuna dair bir özet kopyalanmış ve tüm iletişim konsollarından yazdırılmıştır.",
			"Güvenlik Raporu",
			SSstation.announcer.get_rand_report_sound(),
		)

#endif

	return .

/// Return a random flavor/meme report to use in the command report
/datum/communciations_controller/proc/get_main_report_content()
	if(istype(SSstation.announcer, /datum/centcom_announcer/intern))
		return pick_list_replacements("flavor_reports.json", "intern_reports")
	return pick_list_replacements("flavor_reports.json", "reports")

#undef NO_ANTAGS_PREDICTED

#undef COMMUNICATION_COOLDOWN
#undef COMMUNICATION_COOLDOWN_AI
#undef COMMUNICATION_COOLDOWN_MEETING
