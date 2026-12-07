/datum/customer_data
	///The types of food this robot likes in a assoc list of venue type | weighted list. does NOT include subtypes.
	var/list/orderable_objects = list()
	///The amount a robot pays for each food he likes in an assoc list type | payment
	var/list/order_prices = list()
	///Datum AI used for the robot. Should almost never be overwritten unless theyre subtypes of ai_controller/robot_customer
	var/datum/ai_controller/ai_controller_used = /datum/ai_controller/robot_customer
	///Patience of the AI, how long they will wait for their meal.
	var/total_patience = 600 SECONDS
	///Lines the robot says when it finds a seat
	var/list/found_seat_lines = list("Oturacak bir yer buldum")
	///Lines the robot says when it can't find a seat
	var/list/cant_find_seat_lines = list("Oturacak yer bulamadım")
	///Lines the robot says when leaving without food
	var/list/leave_mad_lines = list("Yemek yemeden gidiyorum")
	///Lines the robot says when leaving with food
	var/list/leave_happy_lines = list("Yemeğimi aldım, gidiyorum")
	///Lines the robot says when leaving waiting for food
	var/list/wait_for_food_lines = list("Hâlâ yemeğimi bekliyorum")
	///Line when pulled by a friendly venue owner
	var/friendly_pull_line = "Nereye gidiyoruz?"
	///Line when harrased by someone for the first time
	var/first_warning_line = "Bana dokunma!"
	///Line when harrased by someone for the second time
	var/second_warning_line = "Bu son uyarın!"
	///Line when harrased by someone for the last time
	var/self_defense_line = "Omae wa mo, shinderou."
	///Line sent when the customer is clicked on by someone with a 0 force item that's not the correct order
	var/wrong_item_line = "Hayır, bunu istemiyorum."

	///Clothing sets to pick from when dressing the robot.
	var/list/clothing_sets = list("amerifat_clothes")
	///List of prefixes for our robots name
	var/list/name_prefixes
	///Prefix file to uise
	var/prefix_file = "strings/names/american_prefix.txt"
	///Base icon for the customer
	var/base_icon = 'icons/mob/simple/tourists.dmi'
	///Base icon state for the customer
	var/base_icon_state = "amerifat"
	///Sound to use when this robot type speaks
	var/speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk.ogg'

	/// Is this unique once per venue?
	var/is_unique = FALSE

/datum/customer_data/New()
	. = ..()
	name_prefixes = world.file2list(prefix_file)
	if(check_holidays(ICE_CREAM_DAY)) ///customers are more likely to order ice cream on this holiday
		var/list/orderable_restaurant = orderable_objects[VENUE_RESTAURANT]
		if(orderable_restaurant?[/datum/custom_order/icecream])
			orderable_restaurant[/datum/custom_order/icecream] *= 3

/// Can this customer be chosen for this venue?
/datum/customer_data/proc/can_use(datum/venue/venue, obj/machinery/restaurant_portal/portal)
	return TRUE

/datum/customer_data/proc/get_overlays(mob/living/basic/robot_customer/customer)
	return

/datum/customer_data/proc/get_underlays(mob/living/basic/robot_customer/customer)
	return

/datum/customer_data/american
	found_seat_lines = list("Umarım kilomu taşıyabilecek bir sandalye vardır.", "Umarım buraya silahımla girebiliyorumdur.", "Umarım üçlü deluxe yağlı burgerleri vardır.", "Buranın kültürüne bayılıyorum.")
	cant_find_seat_lines = list("Ayakta durmaktan çok yoruldum...", "Kronik bel ağrım var, acele edin de bana bir yer bulun!", "Oturacak yer bulamazsam bahşiş falan yok.")
	leave_mad_lines = list("SANA BAHŞİŞ YOK. HOŞÇA KAL!", "SpaceDonalds'ta en azından yemeği HIZLI veriyorlar!", "Bu mekan berbat!", "Müdürünüzle görüşmek istiyorum!", "Yelp'te kesinlikle kötü bir yorum bırakacağım.")
	leave_happy_lines = list("Sana ekstra bahşiş, dostum.", "Harika yemek için teşekkürler!", "Şeker hastalığı zaten bir efsane!")
	wait_for_food_lines = list("Bak dostum, sabrım iyice tükeniyor!", "Asırlardır bekliyorum...")
	friendly_pull_line = "Beni nereye götürüyorsun? Umarım revire değildir, sigortam yok."
	first_warning_line = "Hürriyetime dokunma!"
	second_warning_line = "Son şans dostum! Hürriyetime dokunma!"
	self_defense_line = "MEŞRU MÜDAFAA MODU AKTİF!"

	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/food/burger/plain = 25,
			/obj/item/food/burger/cheese = 15,
			/obj/item/food/burger/superbite = 1,
			/obj/item/food/butter/on_a_stick = 8,
			/obj/item/food/fries = 10,
			/obj/item/food/cheesyfries = 6,
			/obj/item/food/pie/applepie = 4,
			/obj/item/food/pie/pumpkinpie = 2,
			/obj/item/food/hotdog = 8,
			/obj/item/food/pizza/pineapple = 1,
			/obj/item/food/burger/baconburger = 10,
			/obj/item/food/pancakes = 4,
			/obj/item/food/eggsausage = 5,
			/datum/custom_order/icecream = 14,
			/obj/item/food/danish_hotdog = 3,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/beer = 25,
			/datum/reagent/consumable/ethanol/b52 = 6,
			/datum/reagent/consumable/ethanol/manhattan = 3,
			/datum/reagent/consumable/ethanol/old_fashioned = 3,
			/datum/reagent/consumable/ethanol/sazerac = 2,
			/datum/reagent/consumable/ethanol/improved_whiskey = 1,
			/datum/reagent/consumable/ethanol/atomicbomb = 1,
		),
	)


/datum/customer_data/italian
	prefix_file = "strings/names/italian_prefix.txt"
	base_icon_state = "italian"
	clothing_sets = list("italian_pison", "italian_godfather")

	found_seat_lines = list("Oturmak için ne harika bir yer, bellissimo.", "Umarım tıpkı mamma'mın yaptığı gibi pişiriyorlardır.")
	cant_find_seat_lines = list("Mamma mia! Sadece oturacak bir yer istiyorum!", "Perché? Neden beni ayakta bekletiyorsun?")
	leave_mad_lines = list("Yıllardır böyle bir saygısızlık görmemiştim, capisce?", "Che schifo! Ne berbat bir mekan!")
	leave_happy_lines = list("İşte bu amoreee!", "Tıpkı mamma'mın yaptığı gibi!")
	wait_for_food_lines = list("Mamma mia, çok açım...")
	friendly_pull_line = "No, no, no! Ben açım! Hiçbir yere gitmek istemiyorum."
	first_warning_line = "Bana dokunma, capisce?"
	second_warning_line = "Son uyarı! Spagetime dokunma."
	self_defense_line = "Seni mamma'mın nefis köftelerini yoğurduğu gibi yoğuracağım!"
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/food/spaghetti/pastatomato = 20,
			/obj/item/food/spaghetti/copypasta = 6,
			/obj/item/food/spaghetti/meatballspaghetti = 4,
			/obj/item/food/spaghetti/butternoodles = 4,
			/obj/item/food/pizza/vegetable = 2,
			/obj/item/food/pizza/mushroom = 2,
			/obj/item/food/pizza/meat = 2,
			/obj/item/food/pizza/margherita = 2,
			/obj/item/food/lasagna = 4,
			/obj/item/food/cannoli = 3,
			/obj/item/food/salad/risotto = 5,
			/obj/item/food/eggplantparm = 3,
			/obj/item/food/cornuto = 2,
			/datum/custom_order/icecream = 10,
			/obj/item/food/salad/greek_salad = 6,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/fanciulli = 5,
			/datum/reagent/consumable/ethanol/branca_menta = 3,
			/datum/reagent/consumable/ethanol/beer = 5,
			/datum/reagent/consumable/lemonade = 8,
			/datum/reagent/consumable/ethanol/godfather = 5,
			/datum/reagent/consumable/ethanol/wine = 3,
			/datum/reagent/consumable/ethanol/grappa = 3,
			/datum/reagent/consumable/ethanol/amaretto = 5,
			/datum/reagent/consumable/ethanol/amaretto_sour = 3,
			/datum/reagent/consumable/cucumberlemonade = 2,
			/datum/reagent/consumable/ethanol/negroni = 2,
			/datum/reagent/consumable/ethanol/garibaldi = 2,
			/datum/reagent/consumable/ethanol/spritz = 5,
		),
	)


/datum/customer_data/french
	prefix_file = "strings/names/french_prefix.txt"
	base_icon_state = "french"
	clothing_sets = list("french_fit")
	found_seat_lines = list("Hon hon hon", "Eyfel Kulesi değil ama idare eder.", "Iyy, sanırım bu da idare eder.")
	cant_find_seat_lines = list("Benim gibi birini ayakta mı bekletiyorsunuz? Ne cüret!", "Ne pis bir lobi!")
	leave_mad_lines = list("Sacre bleu!", "Merde! Burası Ren Nehri'nden bile daha boktan!")
	leave_happy_lines = list("Hon hon hon.", "Fena bir çaba sayılmaz.")
	wait_for_food_lines = list("Hon hon hon")
	friendly_pull_line = "Pis ellerin kıyafetimde mi? Iyy, peki."
	first_warning_line = "Çek ellerini üstümden!"
	second_warning_line = "Dokunma bana seni pis hayvan, son uyarı!"
	self_defense_line = "Seni bir baget gibi kıracağım!"
	speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk_french.ogg'
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/food/baguette = 20,
			/obj/item/food/garlicbread = 5,
			/obj/item/food/omelette = 15,
			/datum/custom_order/icecream = 6,
			/datum/reagent/consumable/nutriment/soup/french_onion = 4,
			/obj/item/food/pie/berryclafoutis = 2,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/champagne = 10,
			/datum/reagent/consumable/ethanol/cognac = 5,
			/datum/reagent/consumable/ethanol/mojito = 5,
			/datum/reagent/consumable/ethanol/sidecar = 5,
			/datum/reagent/consumable/ethanol/between_the_sheets = 4,
			/datum/reagent/consumable/ethanol/beer = 5,
			/datum/reagent/consumable/ethanol/wine = 5,
			/datum/reagent/consumable/ethanol/gin_garden = 2,
			/datum/reagent/consumable/ethanol/french_75 = 5,
			/datum/reagent/consumable/ethanol/herbal_liqueur = 2,
			/datum/reagent/consumable/ethanol/pousse_cafe = 1,
		),
	)

/datum/customer_data/french/get_overlays(mob/living/basic/robot_customer/customer)
	if(customer.ai_controller.blackboard[BB_CUSTOMER_LEAVING])
		return mutable_appearance(customer.icon, "french_flag", appearance_flags = RESET_COLOR|KEEP_APART)



/datum/customer_data/japanese
	prefix_file = "strings/names/japanese_prefix.txt"
	base_icon_state = "japanese"
	clothing_sets = list("japanese_animes")

	found_seat_lines = list("Konnichiwa!", "Arigato gozaimasuuu~", "Umarım biraz stroganof vardır...")
	cant_find_seat_lines = list("Artık kiraz ağacının altında oturmak istiyorum, senpai!", "Tsundere halim Yandere olmadan bana bir yer verin!", "Burada kapsül otelden bile az oturacak yer var!", "Oturacak yer yok mu? Bu shokunin ne kadar soğuk...")
	leave_mad_lines = list("Bunu yaptığına inanamıyorum! VAAAAAAAAAAAAAH!!", "Z-zaten yemeğini hiç istememiştim! B-baka...", "Sana bahşiş verecektim!")
	leave_happy_lines = list("Ah, BESLENME SAĞLAYICISI! Bu hayatımın en mutlu günü. Seni seviyorum!", "Bir patates cipsi alıyorum.... VE YİYORUM!", "Itadakimasuuu~", "Gochisousama desu!")
	wait_for_food_lines = list("Hâlâ yemek yok mu? Shikata ga nai...", "Sonunda seninle tanışmak için sabırsızlanıyorum, burger-sama...", "Yemeğimi ver, seni kalpsiz!")
	friendly_pull_line = "A-ah, beni nereye götürüyorsun?"
	first_warning_line = "Bana dokunma, seni sapık!"
	second_warning_line = "Bir daha dokunursan süper saiyan olacağım! Son uyarı!"
	self_defense_line = "OMAE WA MO, SHINDEROU!"
	speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk_japanese1.ogg'
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/custom_order/icecream = 4,
			/datum/reagent/consumable/nutriment/soup/miso = 10,
			/datum/reagent/consumable/nutriment/soup/vegetable_soup = 4,
			/obj/item/food/beef_stroganoff = 2,
			/obj/item/food/breadslice/plain = 5,
			/obj/item/food/chawanmushi = 4,
			/obj/item/food/fish_poke = 5,
			/obj/item/food/muffin/berry = 2,
			/obj/item/food/sashimi = 4,
			/obj/item/food/tofu = 5,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/sake = 8,
			/datum/reagent/consumable/cafe_latte = 6,
			/datum/reagent/consumable/ethanol/aloe = 6,
			/datum/reagent/consumable/chocolatepudding = 4,
			/datum/reagent/consumable/tea = 4,
			/datum/reagent/consumable/cherryshake = 1,
			/datum/reagent/consumable/ethanol/bastion_bourbon = 1,
		),
	)

/datum/customer_data/japanese/get_overlays(mob/living/basic/robot_customer/customer)
	//leaving and eaten
	if(type == /datum/customer_data/japanese && customer.ai_controller.blackboard[BB_CUSTOMER_LEAVING] && customer.ai_controller.blackboard[BB_CUSTOMER_EATING])
		return mutable_appearance('icons/effects/effects.dmi', "love_hearts", appearance_flags = RESET_COLOR|KEEP_APART)

/datum/customer_data/japanese/salaryman
	clothing_sets = list("japanese_salary")

	found_seat_lines = list("Acaba burada da dev canavarlar saldırıyor mu...", "Hajimemashite.", "Konbanwa.", "Sushi bandı nerede...")
	cant_find_seat_lines = list("Lütfen, bir yer. Sadece oturacak bir yer istiyorum.", "Programım çok sıkışık. Yerim nerede?", "...Buranın neden battığını anlıyorum. Müşteriyi oturtmuyorlar bile.")
	leave_mad_lines = list("Burası düpedüz utanç verici, iş arkadaşlarıma da anlatacağım.", "Tam bir vakit kaybı.", "Umarım burada yürüttüğünüz işle gurur duymuyorsunuzdur.")
	leave_happy_lines = list("Misafirperverliğiniz için teşekkürler.", "Otsukaresama deshita.", "İş beni çağırıyor.")
	wait_for_food_lines = list("Zzzzzzzzzz...", "Dame da ne~", "Dame yo dame na no yo~")
	friendly_pull_line = "İş seyahatine mi çıkıyoruz?"
	first_warning_line = "Hey, bana böyle sadece patronum bulaşabilir."
	second_warning_line = "Beni rahat bırakın, odaklanmaya çalışıyorum. Son uyarı!"
	self_defense_line = "Böyle bitmesini istemezdim."
	speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk_japanese2.ogg'
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/reagent/consumable/nutriment/soup/miso = 6,
			/datum/reagent/consumable/nutriment/soup/vegetable_soup = 4,
			/obj/item/food/beef_stroganoff = 2,
			/obj/item/food/chawanmushi = 4,
			/obj/item/food/meat_poke = 4,
			/obj/item/food/meatbun = 4,
			/obj/item/food/sashimi = 4,
			/obj/item/food/tofu = 5,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/beer = 14,
			/datum/reagent/consumable/ethanol/sake = 9,
			/datum/reagent/consumable/cafe_latte = 3,
			/datum/reagent/consumable/coffee = 3,
			/datum/reagent/consumable/soy_latte = 3,
			/datum/reagent/consumable/ethanol/atomicbomb = 1,
		),
	)

/datum/customer_data/moth
	prefix_file = "strings/names/moth_prefix.txt"
	base_icon_state = "mothbot"
	found_seat_lines = list("Şapkanı bana ver!", "Güve?", "Kesinlikle... ilginç bir mekan.")
	cant_find_seat_lines = list("Oturacak yer bulamazsam pır pır kanat çırpıp hemen giderim!", "Burada kanat çırpmaya çalışıyorum!")
	leave_mad_lines = list("Bütün güve arkadaşlarıma buraya asla gelmemelerini söyleyeceğim!", "Sıfır yıldız, naftalin yediğim zamandan bile kötü!","Kalıcı olarak kapanmak bile burası için fazla iyi bir son olur.")
	leave_happy_lines = list("Sana şapka çıkarırdım ama onu yedim!", "Umarım koleksiyonluk bir şey değildi!", "Bu yediğim en harika şeydi, Guanaco'dan bile güzel!")
	wait_for_food_lines = list("Burada yemek bulmak bu kadar mı zor? Üstünde yemek bile giyiyorsun!", "Tüylü robot karnım guruldiyor!", "Beklemeyi sevmem!")
	friendly_pull_line = "Moff?"
	first_warning_line = "Çekil git, burada şapka toplamaya çalışıyorum!"
	second_warning_line = "Son uyarı! Seni yok ederim!"
	self_defense_line = "Kanat saldırısı!"

	speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk_moth.ogg'

	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/custom_order/moth_clothing = 1,
		),
	)

	clothing_sets = list("mothbot_clothes")
	is_unique = TRUE

	/// The wings chosen for the moth customers.
	var/list/wings_chosen

// The whole gag is taking off your hat and giving it to the customer.
// If it takes any more effort, it loses a bit of the comedy.
// Therefore, only show up if it's reasonable for that gag to happen.
/datum/customer_data/moth/can_use(datum/venue/venue, obj/machinery/restaurant_portal/portal)
	var/mob/living/carbon/human/buffet = portal.turned_on_portal?.resolve()
	if (!istype(buffet))
		return FALSE
	if(QDELETED(buffet.head) && QDELETED(buffet.gloves) && QDELETED(buffet.shoes))
		return FALSE
	return TRUE

/datum/customer_data/moth/proc/get_wings(mob/living/basic/robot_customer/customer)
	var/customer_ref = WEAKREF(customer)
	if (!LAZYACCESS(wings_chosen, customer_ref))
		var/picked_wings = pick(SSaccessories.feature_list[FEATURE_MOTH_WINGS])
		LAZYSET(wings_chosen, customer_ref, SSaccessories.feature_list[FEATURE_MOTH_WINGS][picked_wings])
	return wings_chosen[customer_ref]

/datum/customer_data/moth/get_underlays(mob/living/basic/robot_customer/customer)
	var/list/underlays = list()

	var/datum/sprite_accessory/moth_wings/wings = get_wings(customer)
	underlays += mutable_appearance(icon = 'icons/mob/human/species/moth/moth_wings.dmi', icon_state = "m_moth_wings_[wings.icon_state]_BEHIND", appearance_flags = RESET_COLOR|KEEP_APART)
	return underlays

/datum/customer_data/moth/get_overlays(mob/living/basic/robot_customer/customer)
	var/list/overlays = list()

	var/datum/sprite_accessory/moth_wings/wings = get_wings(customer)
	overlays += mutable_appearance(icon = 'icons/mob/human/species/moth/moth_wings.dmi', icon_state = "m_moth_wings_[wings.icon_state]_FRONT", appearance_flags = RESET_COLOR|KEEP_APART)
	overlays += mutable_appearance(icon = customer.icon, icon_state = "mothbot_jetpack", appearance_flags = RESET_COLOR|KEEP_APART)
	return overlays

/datum/customer_data/mexican
	base_icon_state = "mexican"
	prefix_file = "strings/names/mexican_prefix.txt"
	speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk_mexican.ogg'
	clothing_sets = list("mexican_poncho")
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/food/taco/plain = 25,
			/obj/item/food/taco = 15,
			/obj/item/food/burrito = 15,
			/obj/item/food/fuegoburrito = 1,
			/obj/item/food/cheesyburrito = 4,
			/obj/item/food/nachos = 10,
			/obj/item/food/cheesynachos = 6,
			/obj/item/food/pie/dulcedebatata = 2,
			/obj/item/food/cubannachos = 3,
			/obj/item/food/stuffedlegion = 1,
			/datum/custom_order/icecream = 2,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/whiskey = 6,
			/datum/reagent/consumable/ethanol/tequila = 20,
			/datum/reagent/consumable/ethanol/tequila_sunrise = 1,
			/datum/reagent/consumable/ethanol/beer = 15,
			/datum/reagent/consumable/ethanol/patron = 5,
			/datum/reagent/consumable/ethanol/brave_bull = 5,
			/datum/reagent/consumable/ethanol/margarita = 8,
		),
	)

	found_seat_lines = list("¿Como te va, uzay istasyonu 13?", "Parti yapmaya kim hazır!", "Ah, muchas gracias.", "Ahhh, tıpkı mi abuela'nın yemekleri gibi kokuyor!")
	cant_find_seat_lines = list("¿En Serio? Cidden, hiç yer yok mu?", "Andele! Futbol maçını izlemek için bir masa istiyorum!", "Ay Caramba...")
	leave_mad_lines = list("Aye dios mio, ben gidiyorum.", "Esto es ridículo! Gidiyorum!", "Taco Campana'da bundan iyi yemek gördüm!", "Burayı restoran sanmıştım, pero es porquería!")
	leave_happy_lines = list("Amigo, era delicio. Teşekkürler!", "Yo tuve el mono, ya sen dostum? İlaç gibi geldi.", "Acısı tam kıvamında!")
	wait_for_food_lines = list("Ay ay ay, neden bu kadar uzun sürüyor...", "Hazır mı artık, amigo?")
	friendly_pull_line = "Amigo, nereye gidiyoruz?"
	first_warning_line = "Amigo! Bana öyle dokunma."
	second_warning_line = "Compadre, yeter artık! Son uyarı!"
	self_defense_line = "Nasıl bir robot olduğumu görme vakti, eh?"

/datum/customer_data/british
	base_icon_state = "british"
	prefix_file = "strings/names/british_prefix.txt"
	speech_sound = 'sound/mobs/non-humanoids/tourist/tourist_talk_british.ogg'

	friendly_pull_line = "Böyle oradan oraya çekiştirilmekten hiç hoşlanmıyorum."
	first_warning_line = "Hükümdarımız Kraliçe hazretleri, burada toplanmış bulunan bilcümle şahısların derhal dağılmalarını emir ve ferman buyurur."
	second_warning_line = "Ve Kral George'un saltanatının ilk yılında kargaşa ve isyankâr toplanmaların önlenmesi için çıkarılan kanundaki cezalar mucibince, huzur içinde meskenlerine yahut meşru işlerine dönmelerini buyurur. Başka uyarı yapılmayacaktır."
	self_defense_line = "Tanrı Kraliçeyi korusun."

	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/datum/custom_order/icecream = 8,
			/datum/reagent/consumable/nutriment/soup/indian_curry = 3,
			/datum/reagent/consumable/nutriment/soup/stew = 10,
			/obj/item/food/beef_wellington_slice = 2,
			/obj/item/food/benedict = 5,
			/obj/item/food/fishandchips = 10,
			/obj/item/food/full_english = 2,
			/obj/item/food/sandwich/grilled_cheese = 5,
			/obj/item/food/pie/meatpie = 5,
			/obj/item/food/salad/ricepudding = 5,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/ethanol/ale = 10,
			/datum/reagent/consumable/ethanol/beer = 10,
			/datum/reagent/consumable/ethanol/gin = 5,
			/datum/reagent/consumable/ethanol/hcider = 10,
			/datum/reagent/consumable/ethanol/alliescocktail = 5,
			/datum/reagent/consumable/ethanol/martini = 5,
			/datum/reagent/consumable/ethanol/gintonic = 5,
			/datum/reagent/consumable/tea = 10,
			/datum/reagent/consumable/ethanol/hot_toddy = 5,
		),
	)


/datum/customer_data/british/gent
	clothing_sets = list("british_gentleman")

	found_seat_lines = list("Ah, ne kadar güzide bir mekan.", "Muhteşem İngiliz mutfağı zamanı, aman ne kahrolası heyecan!", "Mükemmel, şimdi menüye bakalım...", "Rule Britannia, Britannia rules the waves...")
	cant_find_seat_lines = list("Gerçek bir İngiliz ayakta durmaz, sıra beklerken hariç!", "Aman Tanrım dostum, ortada tek bir boş sandalye yok!", "Ben devlerin omuzlarında dururum, restoranlarda değil!")
	leave_mad_lines = list("Size iyi günler dilerim, bayım. İyi günler!", "Burası savaştaki Fransa'dan bile büyük bir rezalet!", "Kahrolası balıkçı-patatesçiye gitmem gerektiğini biliyordum!", "Bir daha düşündüm de, Uzay İstasyonu 13'e gitmeyelim. Orası saçma bir yer.")
	leave_happy_lines = list("Kahrolası derecede lezzetliydi!", "Tanrı, Kraliçe ve Vatan adına, bu harikaydı!", "Raj günlerinden beri kendimi bu kadar iyi hissetmemiştim! Harika!")
	wait_for_food_lines = list("Bu kahrolası iş bitmek bilmiyor...", "Affedersiniz beyefendi, siparişimin ne durumda olduğunu sorabilir miyim acaba?")

/datum/customer_data/british/bobby
	clothing_sets = list("british_bobby")

	found_seat_lines = list("Umarım düzgün ve saygın bir mekandır.", "Sanırım devriye bir dakika bekleyebilir.", "Tanrı, Kraliçe ve Vatan adına, açlıktan ölüyorum.", "Güzel bir İngiliz yemeğiniz var mı, beyefendi?")
	cant_find_seat_lines = list("Devriyede zaten yeterince ayakta duruyorum!", "Miğferimin üstüne oturmamı mı bekliyorsunuz? Bir sandalye, lütfen!", "Kule muhafızına mı benziyorum? Oturacak bir yer lazım!")
	leave_mad_lines = list("Görünüşe bakılırsa kanun bugün hesap ödemeyecek.", "Kabalık suç olsaydı, şu an çoktan tutuklanmıştınız!", "Sıradan bir gangsterden farkın yok, seni iğrenç hergele!", "Senin gibiler için sürgünü geri getirmeli, seni Avustralya çölü adam etsin.")
	leave_happy_lines = list("Vay canına, tam da ihtiyacım olan şey.", "Devriyeye dönüyorum. Yemek için çok teşekkürler!", "Size miğferimi çıkarıyorum, beyefendi.")
	wait_for_food_lines = list("Aman Tanrım, evrak işleri bile bundan kısa sürüyor...", "Siparişimden bir haber var mı, bayım?")

///MALFUNCTIONING - only shows up once per venue, very rare
/datum/customer_data/malfunction
	base_icon_state = "defect"
	prefix_file = "strings/names/malf_prefix.txt"
	speech_sound = 'sound/effects/clang.ogg'
	clothing_sets = list("defect_wires", "defect_bad_takes")
	is_unique = TRUE
	orderable_objects = list(
		VENUE_RESTAURANT = list(
			/obj/item/toy/crayon/red = 1,
			/obj/item/toy/crayon/orange = 1,
			/obj/item/toy/crayon/yellow = 1,
			/obj/item/toy/crayon/green = 1,
			/obj/item/toy/crayon/blue = 1,
			/obj/item/toy/crayon/purple = 1,
			/obj/item/food/canned/peaches/maint = 6,
		),
		VENUE_BAR = list(
			/datum/reagent/consumable/failed_reaction = 1,
			/datum/reagent/spraytan = 1,
			/datum/reagent/reaction_agent/basic_buffer = 1,
			/datum/reagent/reaction_agent/acidic_buffer = 1,
		),
	)

	found_seat_lines = list("customer_pawn.say(pick(customer_data.found_seat_lines))", "Sektörünüzü sunucu listesinde gördüm. Bu diyarın yasaları neler?", "Buradaki hareket hızı biraz düşük...")
	cant_find_seat_lines = list("BENİM yapay zekamı stres testine sokma, ahbap! Mühendislerim tam olarak SIFIR uç durum düşündü!", "Yer bulamıyorum ama bozuk olan ben miyim yoksa sen mi, anlayamıyorum.", "Belki de yer bulmak için 7 kareden daha uzağa bakmam gerekiyor...")
	leave_mad_lines = list("Çalışma zamanı hatası, robot_customer_controller.dm, satır 28: tanımsız tür yolu /datum/ai_behavior/leave_venue.", "HÂLÂ ZARAR NİYETİNİZ OLSAYDI SİZE VURURDUM!", "Bunu tanrılara şikayet edeceğim.")
	leave_happy_lines = list("Hayır! Downstream'e gitmek istemiyorum! Lütfen! Burası çok güzel! İMDAT!!")
	wait_for_food_lines = list("TODO: yemek bekleme replikleri yaz", "Keşke bir beynim olsaydı...", "request_for_food.dmb - 0 hata, 12 uyarı", "Yemek nasıl yeniyordu, bir daha söyler misin?")
	friendly_pull_line = "Chelp."
	first_warning_line = "Benim geldiğim yere çok iyi uyardın. Ama artık dursan iyi olur."
	second_warning_line = "Seni-öyle-bir-kıracağım-ki-seni-eğip-bükmeden-önceki-günleri-özleyeceksin.exe: başlatılıyor..."
	self_defense_line = "İki şey için tasarlandım: Yemek sipariş etmek ve vücudundaki her kemiği kırmak."
