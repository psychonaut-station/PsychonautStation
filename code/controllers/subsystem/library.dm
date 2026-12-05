/// Manages library data, loading bookselves, etc
SUBSYSTEM_DEF(library)
	name = "Library Loading"
	dependencies = list(
		/datum/controller/subsystem/atoms,
		/datum/controller/subsystem/mapping,
		/datum/controller/subsystem/skills,
	)
	ss_flags = SS_NO_FIRE

	/// List of bookselves to prefill with books
	var/list/shelves_to_load = list()
	/// List of book datums that we consider to be "in" any one area.
	var/list/books_by_area = list()

	/// List of acceptable search categories for book consoles
	var/list/search_categories = list("Any", "Fiction", "Non-Fiction", "Adult", "Reference", "Religion")
	/// List of acceptable categories for a book to be
	var/list/upload_categories = list("Fiction", "Non-Fiction", "Adult", "Reference", "Religion")

	/// List of poster typepaths we're ok with being printable
	var/list/printable_posters = list()
	/// Assoc list of competency id -> [/obj/item/book/competency] typepath printable at library consoles.
	var/list/printable_skill_books = list()
	/// List of areas that count as "a library", modified by map config
	var/list/library_areas = list()

/datum/controller/subsystem/library/Initialize()
	prepare_official_posters()
	prepare_skill_books()
	prepare_library_areas()
	load_shelves()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/library/proc/load_shelves()
	var/list/datum/callback/load_callbacks = list()
	var/obj/structure/bookcase/stock_shelf

	for(var/obj/structure/bookcase/case_to_load as anything in shelves_to_load)
		if(!case_to_load)
			stack_trace("A null bookcase somehow ended up in SSlibrary's shelves_to_load list. Did something harddel?")
			continue
		if(!stock_shelf)
			var/area/case_area = get_area(case_to_load)
			if(case_area && (case_area.type in library_areas))
				stock_shelf = case_to_load
		load_callbacks += CALLBACK(case_to_load, TYPE_PROC_REF(/obj/structure/bookcase, load_shelf))
	shelves_to_load = null

	//Load all of the shelves asyncronously at the same time, blocking until the last one is finished.
	callback_select(load_callbacks, savereturns = FALSE)

	if(!QDELETED(stock_shelf) && !CONFIG_GET(flag/disable_skill_competencies))
		var/area/shelf_area = get_area(stock_shelf)
		var/area_type = shelf_area?.type
		if(area_type && !books_by_area[area_type])
			books_by_area[area_type] = list()
		var/list/starter_books = list(
			/obj/item/book/competency/laser,
			/obj/item/book/competency/basic_medicine,
			/obj/item/book/competency/basic_construction,
		)
		for(var/book_type in starter_books)
			var/obj/item/book/competency/manual = new book_type(stock_shelf)
			if(area_type && manual.book_data)
				books_by_area[area_type] += manual.book_data.return_copy()
		stock_shelf.update_appearance()

/// Returns a list of copied book datums that we consider to be "in" the passed in area at roundstart
/datum/controller/subsystem/library/proc/get_area_books(area/book_parent)
	var/list/areas = list(book_parent.type)
	// If we have an area that's in the global libraries list, we want all the others too
	if(length(areas & library_areas))
		areas |= library_areas

	var/list/books = list()
	for(var/area_type in areas)
		for(var/datum/book_info/info in books_by_area[area_type])
			books += info.return_copy()

	return books

/datum/controller/subsystem/library/proc/prepare_official_posters()
	printable_posters = list()
	for(var/obj/structure/sign/poster/official/poster_type as anything in subtypesof(/obj/structure/sign/poster/official))
		if (initial(poster_type.pixel_x) == 0 && initial(poster_type.pixel_y) == 0) //Anything with an initial pixel offset is a directional subtype, keep it out the list
			printable_posters[initial(poster_type.name)] = poster_type

/datum/controller/subsystem/library/proc/prepare_skill_books()
	printable_skill_books = list()
	for(var/obj/item/book/competency/book_type as anything in subtypesof(/obj/item/book/competency))
		var/comp_type = initial(book_type.competency_type)
		if(!comp_type)
			continue
		var/datum/competency/comp = GetCompetencyRef(comp_type)
		if(!comp?.id)
			continue
		printable_skill_books[comp.id] = book_type

/datum/controller/subsystem/library/proc/prepare_library_areas()
	library_areas = typesof(/area/station/service/library) - /area/station/service/library/abandoned
	var/list/additional_areas = SSmapping.current_map.library_areas
	if(additional_areas)
		library_areas += additional_areas
