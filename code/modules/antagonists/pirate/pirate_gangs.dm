///global lists of all pirate gangs that can show up today. they will be taken out of the global lists as spawned so dupes cannot spawn.
GLOBAL_LIST_INIT(light_pirate_gangs, init_pirate_gangs(is_heavy = FALSE))
GLOBAL_LIST_INIT(heavy_pirate_gangs, init_pirate_gangs(is_heavy = TRUE))

///initializes the pirate gangs glob list, adding all subtypes that can roll today.
/proc/init_pirate_gangs(is_heavy)
	var/list/pirate_gangs = list()

	for(var/type in subtypesof(/datum/pirate_gang))
		var/datum/pirate_gang/possible_gang = new type
		if(!possible_gang.can_roll())
			qdel(possible_gang)
		else if(possible_gang.is_heavy_threat == is_heavy)
			pirate_gangs += possible_gang
	return pirate_gangs

///datum for a pirate team that is spawning to attack the station.
/datum/pirate_gang
	///name of this gang, for spawning feedback
	var/name = "Space Bugs"

	///Whether or not this pirate crew is a heavy-level threat
	var/is_heavy_threat = FALSE
	///the random ship name chosen from pirates.json
	var/ship_name
	///the ship they load in on.
	var/ship_template_id = "ERROR"
	///the key to the json list of pirate names
	var/ship_name_pool = "some_json_key"
	///inbound message title the station receives
	var/threat_title = "Pay away the Space Bugs"
	///the contents of the message sent to the station.
	///%SHIPNAME in the content will be replaced with the pirate ship's name
	///%PAYOFF in the content will be replaced with the requested credits.
	var/threat_content = "This is the %SHIPNAME. Give us %PAYOFF credits or we bug out the universe trying to spawn!"
	///station receives this message upon the ship's spawn
	var/arrival_announcement = "Bungopuanlarınız için geldik!"
	///what the station can say in response, first item pays the pirates, second item rejects it.
	var/list/possible_answers = list("Please, go away! We'll pay!", "I accept oblivion.")

	///station responds to message and pays the pirates
	var/response_received = "İşte bu! Bungopuanlar!"
	///station responds to message and pays the pirates
	var/response_rejected = "Hadi ya! Demek Bungopuan yok!"
	///station pays the pirates, but after the ship spawned
	var/response_too_late = "Bungopuanlarınız çok geç geldi, dünya yeniden başlatılıyor..."
	///station pays the pirates... but doesn't have enough cash.
	var/response_not_enough = "Banka hesabıma yeterli Bungopuan eklenmedi, dünya yeniden başlatılıyor..."

	/// Have the pirates been paid off?
	var/paid_off = FALSE
	/// The colour of their announcements when sent to players
	var/announcement_color = "red"

/datum/pirate_gang/New()
	. = ..()
	ship_name = pick(strings(PIRATE_NAMES_FILE, ship_name_pool))

///whether this pirate gang can roll today. this is called when the global list initializes, so
///returning FALSE means it cannot show up at all for the entire round.
/datum/pirate_gang/proc/can_roll()
	return TRUE

///returns a new comm_message datum from this pirate gang
/datum/pirate_gang/proc/generate_message(payoff)
	var/built_threat_content = replacetext(threat_content, "%SHIPNAME", ship_name)
	built_threat_content = replacetext(built_threat_content, "%PAYOFF", payoff)
	return new /datum/comm_message(threat_title, built_threat_content, possible_answers)

///classic FTL-esque space pirates.
/datum/pirate_gang/rogues
	name = "Rogues"

	ship_template_id = "default"
	ship_name_pool = "rogue_names"

	threat_title = "Sector protection offer"
	threat_content = "Hey, pal, this is the %SHIPNAME. Can't help but notice you're rocking a wild \
		and crazy shuttle there with NO INSURANCE! Crazy. What if something happened to it, huh?! We've \
		done a quick evaluation of your rates in this sector, and we're offering %PAYOFF to cover your \
		shuttle in case of any disaster."
	arrival_announcement = "Teklifimizi yeniden düşünmek ister misiniz? Ne yazık ki pazarlık zamanı geçti. Kapıları açın; yakında gemiye çıkıyoruz."
	possible_answers = list("Purchase Insurance.","Reject Offer.")

	response_received = "Güzel, beleş para. Hadi gidelim buradan, çocuklar."
	response_rejected = "Ödeme yapmamak bir hataydı, şimdi bir ekonomi dersi almanız gerekiyor."
	response_too_late = "Ödeme yapılsın ya da yapılmasın, bizi görmezden gelmek bir onur meselesiydi. Şimdi biraz saygı öğretme zamanı."
	response_not_enough = "Eksik ödeme yaptığınızı fark etmeyeceğimizi mi sandınız? Çok komik. Yakında görüşeceğiz."

///aristocrat lizards looking to hunt the serfs
/datum/pirate_gang/silverscales
	name = "Silverscales"

	ship_template_id = "silverscale"
	ship_name_pool = "silverscale_names"

	threat_title = "Tribute request"
	threat_content = "This is the %SHIPNAME. The Silver Scales wish for some tribute \
		from your plebeian lizards. %PAYOFF credits should do the trick."
	arrival_announcement = "Elbette geminizde bunların hiçbirini hak etmiyorsunuz. Bizde çok daha iyi duracak."
	possible_answers = list("We'll pay.","Tribute? Really? Go away.")

	response_received = "Çok cömert bir bağış. Umarım Tizira'nın pençeleri kozmosun en uzak noktalarına kadar uzanır."
	response_rejected = "Demek öyle, avlanmanın ilk kuralı ganimet olmadan dönmemektir."
	response_too_late = "Ödeme yapmaya çalıştığınızı görüyorum, ama av çoktan başladı."
	response_not_enough = "Bizi aşağılayıcı bir \"bağış\" gönderdiniz. Sizin için av çoktan başladı."

///undead skeleton crew looking for booty
/datum/pirate_gang/skeletons
	name = "Skeleton Pirates"

	is_heavy_threat = TRUE
	ship_template_id = "dutchman"
	ship_name_pool = "skeleton_names" //just points to THE ONE AND ONLY

	threat_title = "Transfer of goods"
	threat_content = "Ahoy! This be the %SHIPNAME. Cough up %PAYOFF credits or you'll walk the plank."
	arrival_announcement = "Jolly Roger sonsuza dek beklemez, tayfalar; yanınıza yanaştık, size birkaç hediye göndermeye hazırız."
	possible_answers = list("We'll pay.","We will not be extorted.")

	response_received = "Krediler için teşekkürler, acemiler."
	response_rejected = "Hayret bir şey! Herkes güverteye, onların servetlerini ele geçireceğiz!"
	response_too_late = "Merhamet dilenmek için artık çok geç!"
	response_not_enough = "Bizi kandırmaya mı çalışıyorsunuz? Buna pişman olacaksınız!"

///Expirienced formed employes of Interdyne Pharmaceutics now in a path of thievery and reckoning
/datum/pirate_gang/interdyne
	name = "Restless Ex-Pharmacists"

	is_heavy_threat = TRUE
	ship_template_id = "ex_interdyne"
	ship_name_pool = "interdyne_names"

	threat_title = "Funding for Research"
	threat_content = "Greetings, this is the %SHIPNAME. We require some funding for our pharmaceutical operations. \
		%PAYOFF credits should suffice."
	arrival_announcement = "Davamızın gelecekteki araştırmaları için tevazuyla hatırı sayılır bir gelir talep ediyoruz. Hastalanmanız gerçekten yazık olurdu, ama bunu düzeltebiliriz."
	possible_answers = list("Very well.","Get a job!")

	response_received = "Cömertliğiniz için teşekkür ederiz. Paranız boşa gitmeyecek."
	response_rejected = "Siz bir istasyon değil, bir tümörsünüz. Pekala, sizi kesip atmak zorundayız."
	response_too_late = "Umarız cilt kanserini seversiniz!"
	response_not_enough = "Bu bizim operasyonlarımız için yeterli değil. Korkarım biraz daha ödünç almamız gerekecek."
	announcement_color = "purple"

///Previous Nanotrasen Assitant workers fired for many reasons now looking for revenge and your bank account.
/datum/pirate_gang/grey
	name = "The Grey Tide"

	ship_template_id = "grey"
	ship_name_pool = "grey_names"

	threat_title = "This is a Robbery"
	threat_content = "Hey it's %SHIPNAME. Give us money. \
		%PAYOFF might be enough."
	arrival_announcement = "Güzel eşyalarınız varmış, artık bizim."
	possible_answers = list("Please don't hurt me.","YOU WILL ANSWER TO THE LAW!!")

	response_received = "Bekle, bize gerçekten para mı verdiniz? Teşekkürler, ama her halükarda geri kalanı için geliyoruz!"
	response_rejected = "Kanun mu? Kanun biziz! Ve siz sorumlu tutulacaksınız!"
	response_too_late = "Hiçbir şey, ha? Görünüşe göre geminize geliyoruz!"
	response_not_enough = "Bizi kandırmaya mı çalışıyorsunuz? Sorun değil, istasyonunuzu teminat olarak alacağız."
	announcement_color = "yellow"

///Agents from the space I.R.S. heavily armed to stea- I mean, collect the station's tax dues
/datum/pirate_gang/irs
	name = "Space IRS Agents"

	is_heavy_threat = TRUE
	ship_template_id = "irs"
	ship_name_pool = "irs_names"

	threat_title = "Missing Tax Dues"
	threat_content = "%SHIPNAME Here, We noticed that your station hasn't been paying your taxes.. \
		Let's rectify that, Your missing tax dues amounts to %PAYOFF \
		We highly recommend paying your taxes stat, \
		we don't need to send a team to your station to resolve the situation do we?"
	arrival_announcement = "Burası vergi uyuşmazlığı çözüm ekibi; vergilerinizi zamanında ödemezseniz varlıklarınızın tasfiye edilmesine ve \
		vergi dolandırıcılığıyla suçlanmaya hazır olun."
	possible_answers = list("You know, I was just about to pay that. Thanks for the reminder!","I don't care WHO the IRS sends, I'm not paying for my taxes!")

	response_received = "Ödeme alındı, Yasalara saygılı vergi ödeyen vatandaşlar olduğunuz için sizi selamlıyoruz."
	response_rejected = "Anlıyoruz, sorunu çözmek için istasyonunuza bir ekip gönderiyorum."
	response_too_late = "Çok geç, bu konuyu doğrudan çözmek için bir ekip çoktan gönderildi."
	response_not_enough = "Vergilerinizi yanlış beyan ettiniz, Varlıkların tasfiyesine yardımcı olmak ve sizi vergi dolandırıcılığından tutuklamak için bir ekip gönderdik. \
		Kişisel bir şey değil, evlat."
	announcement_color = "yellow"

//Mutated Ethereals who have adopted bluespace technology in all the wrong ways.
/datum/pirate_gang/lustrous
	name = "Geode Scavengers"

	ship_template_id = "geode"
	ship_name_pool = "geode_names"

	threat_title = "Unusual transmission"
	threat_content = "The crystal of mother-void cracks, and forth comes the %SHIPNAME. We are the Lustrous, the hands of the crystal king.\
		Our coffers of bluespace dust are low, ergo, our synthesis ceases. %PAYOFF credits shall remedy this!"
	arrival_announcement = "Geldik, her zaman buradaydık ve çoktan ayrıldık."
	possible_answers = list("Uh, ok? Sure."," We don't have time for crazy-talk, go away.")


	response_received = "Mükemmel bir vurgun, sentez devam etmeli."
	response_rejected = "Konuşmanızdaki kabalığın giderilmesi gerekiyor. Bu konuda size hemen şimdi yardımcı olabiliriz."
	response_too_late = "O zaman hazır değildiniz ve artık her şey geride kaldı. Biz sadece ileri gideriz, asla geri dönmeyiz."
	response_not_enough = "Bize hakaret ettiniz, bu bir kan davası olmayacak, yalnızca adalet yerini bulacak!"
	announcement_color = "purple"

//medieval militia, from OUTER SPACE!
/datum/pirate_gang/medieval
	name = "Medieval Warmongers"

	is_heavy_threat = TRUE
	ship_template_id = "medieval"
	ship_name_pool = "medieval_names"

	threat_title = "HOMAGE PAYMENT REQUEST"
	threat_content = "SALUTATIONS, THIS IS %SHIPNAME AND WE ARE COLLECTING MONEY \
		FROM THE VASSALS IN OUR TERRITORY, YOU JUST SO HAPPEN TO BE IN IT TOO!! NORMALLY \
		WE SLAUGHTER WEAKLINGS LIKE YOU FOR TRESPASING ON OUR LAND, BUT WE ARE WILLING \
		TO WELCOME YOU INTO OUR SPACE IF YOU PAY %PAYOFF AS HOMAGE TO OUR LAW. BE WISE ON YOUR CHOICE!! \
		(send message. send message. why message not sent?)."
	arrival_announcement = "GEMİMİ NASIL UÇURACAĞIMI ÇÖZDÜM, BİR DAKİKA İÇİNDE YANINIZA YANAŞACAĞIZ!!"
	possible_answers = list("Alright, i like my skull intact.","You are dumb, go larp somewhere else.")

	response_received = "BU YETERLİ OLUR, SİZE KİMİN SAHİP OLDUĞUNU UNUTMAYIN!!"
	response_rejected = "AHMAKÇA BİR KARAR, LEŞİNİZİ ÖRNEK OLSUN DİYE ORTAYA KOYACAĞIM!! (gemiyi nasıl kullanacağımızı hatırlayan var mı?)"
	response_too_late = "ZATEN KUŞATMA ALTINDASINIZ SALAK, AKLINIZI MI YİTİRDİNİZ YOKSA CAHİL MİSİNİZ?!!"
	response_not_enough = "BENİ SOYTARI MI SANIYORSUNUZ? ÖLÜ ETSİNİZ!! (gemiyi nasıl uçuracağımı unuttum, lanet olsun.)"

//wicked assh*le ceruleans that pretend to be a different pirate team
/datum/pirate_gang/siren
	name = "Siren Shimai"
	ship_template_id = "siren"
	ship_name_pool = "siren_names"
	announcement_color = "purple"

/datum/pirate_gang/siren/generate_message(payoff)
	false_flag()
	. = ..()
	reveal_yourself()

/datum/pirate_gang/siren/proc/false_flag()
	var/static/list/pirate_gangs = (GLOB.light_pirate_gangs + GLOB.heavy_pirate_gangs)
	var/datum/pirate_gang/gang_to_imitate = pick(pirate_gangs - src)
	threat_title = gang_to_imitate.threat_title
	threat_content = gang_to_imitate.threat_content
	ship_name = pick(strings(PIRATE_NAMES_FILE, gang_to_imitate.ship_name_pool))
	possible_answers = gang_to_imitate.possible_answers

/datum/pirate_gang/siren/proc/reveal_yourself()
	ship_name = pick(strings(PIRATE_NAMES_FILE, ship_name_pool))
	var/static/list/note_symbols = list("\u266A", "\u2669", "\u266B")
	response_received = "[pick(note_symbols)] Fufu~ Tuzağa düştünüz. Biz hiç de [ship_name] değiliz! [pick(note_symbols)] \n\
		[pick(note_symbols)] Bir sonraki şovumuz finanse edildi. Sayōnara! [pick(note_symbols)]"
	response_rejected = "[pick(note_symbols)] Kendinizi çok zeki sanıyorsunuz herhalde. [pick(note_symbols)] \n\
		[pick(note_symbols)] [station_name()] zaten bizim için mükemmel bir mekan gibi görünüyor!~ [pick(note_symbols)]"
	response_too_late = "[pick(note_symbols)] Sürpriz!~ [pick(note_symbols)] \n\
		[pick(note_symbols)] ...Ah- merak etmeyin, imzalar bedava! [pick(note_symbols)]"
	response_not_enough = "[pick(note_symbols)]Sizi yakaladık!~ A-ama bu pek yeterli değil, baka! [pick(note_symbols)] \n\
		[pick(note_symbols)] Ödemeyi şovdan sonra konuşuruz. [pick(note_symbols)]"
	arrival_announcement = "[pick(note_symbols)] Hayatınızın en büyük performansında yer almaya hazır mısınız? [pick(note_symbols)]\n\
		[pick(note_symbols)] Ankōru suru hima wa nai! [pick(note_symbols)]"
