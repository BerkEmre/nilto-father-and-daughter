class_name PackagesData
extends RefCounted

const PACKS: Array[Dictionary] = [
	{
		"id": "pack_01",
		"order": 1,
		"title": "İlk Işığın İzinde",
		"subtitle": "Bilinmezliğe atılan ilk adımlar ve güven",
		"unlocked": true,
		"capacity": 20,
		"levels": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20],
		"themes": ["morning_mist", "afternoon_gold", "twilight", "winter_wave"],
		"accent": Color(0.95, 0.78, 0.42, 1.0),
		"badge": "Bölüm I",
		"intro_quote": "Yol uzun, rüzgar sert olabilir. Ama elimi bırakmadığın sürece hiçbir karanlık bize dokunamaz.",
		"outro_dialogue": [
			{"speaker": "daughter", "text": "Bak baba! Kış bitti, çiçekler açıyor..."},
			{"speaker": "father", "text": "Çünkü en soğuk fırtınayı bile sevginle ısıttın."},
		],
	},
	{
		"id": "pack_02",
		"order": 2,
		"title": "Unutulmuş Fenerler",
		"subtitle": "Gölgeler arasında birbirine yol gösterme",
		"unlocked": false,
		"capacity": 25,
		"levels": [21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45],
		"themes": ["firefly_grove", "shadow_temple", "echo_valley", "great_lighthouse"],
		"accent": Color(0.32, 0.92, 0.56, 1.0),
		"badge": "Bölüm II",
		"intro_quote": "Gece çöktüğünde yollar kaybolmaz kızım; sadece birbirimize daha sıkı tutunmamız gerekir.",
		"outro_dialogue": [
			{"speaker": "daughter", "text": "Başardık baba! Bütün orman yeniden uyandı!"},
			{"speaker": "father", "text": "En karanlık gece bile sabahı bekleyen iki yüreğe yenilir."},
		],
	},
	{
		"id": "pack_03",
		"order": 3,
		"title": "Rüzgarın Masalı",
		"subtitle": "Yüksek vadiler ve büyüme yolculuğu",
		"unlocked": false,
		"capacity": 30,
		"levels": [46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75],
		"themes": ["windy_terraces", "old_windmills", "hanging_valleys", "sky_temple"],
		"accent": Color(0.42, 0.88, 0.90, 1.0),
		"badge": "Bölüm III",
		"intro_quote": "Rüzgar artık seni korkutmak için değil, kanatlarının altına dolup seni gökyüzüne taşımak için esiyor.",
		"outro_dialogue": [
			{"speaker": "father", "text": "Bir zamanlar adımların küçüktü, şimdi rüzgarla yarışıyorsun."},
			{"speaker": "daughter", "text": "Nereye gidersem gideyim baba, ilk adımımı hep senin elini tutarak attım."},
		],
	},
]

const LEVEL_DIALOGUES: Dictionary = {
	1: [
		{"speaker": "daughter", "text": "Bu taş yolumuzu kapatmış baba, geçemeyiz..."},
		{"speaker": "father", "text": "Sen sadece ardımda dur küçük yıldızım; ağırlıklar benim işim."},
	],
	2: [
		{"speaker": "father", "text": "Burası bana göre fazla dar... Ben sığamam."},
		{"speaker": "daughter", "text": "Korkma baba, ben geçip kapıyı senin için açacağım."},
	],
	3: [
		{"speaker": "father", "text": "Yolun önündeki engeli çektim, sıra sende."},
		{"speaker": "daughter", "text": "Adımlarım küçük ama kalbim cesur!"},
	],
	4: [
		{"speaker": "daughter", "text": "Yukarısı çok yüksek baba, yetişemiyorum."},
		{"speaker": "father", "text": "Çık omuzlarıma; benim gücüm, senin gözlerin olsun."},
	],
	5: [
		{"speaker": "father", "text": "Ben aşağı basarken sen gökyüzüne yükseleceksin."},
		{"speaker": "daughter", "text": "Birbirimizi dengede tuttuğumuz sürece düşmeyiz, değil mi?"},
	],
	6: [
		{"speaker": "father", "text": "Bu taşlar benim yükümü taşımaz, kırılır..."},
		{"speaker": "daughter", "text": "Ben kuş kadar hafifim baba, yavaşça geçer köprüyü indiririm."},
	],
	7: [
		{"speaker": "daughter", "text": "Kapılar çok hızlı kapanıyor, yetişemiyorum!"},
		{"speaker": "father", "text": "Acele etme; kendi ritmini bul, sabır en hızlı adımdır."},
	],
	8: [
		{"speaker": "father", "text": "İki mühür aynı anda basılmadan bu kapı açılmayacak."},
		{"speaker": "daughter", "text": "Sen büyük olana bas baba, küçüğü benim!"},
	],
	9: [
		{"speaker": "daughter", "text": "Buradan aşağı atlamaya korkuyorum..."},
		{"speaker": "father", "text": "Bırak kendini; gözlerim hep sende, seni mutlaka yakalarım."},
	],
	10: [
		{"speaker": "daughter", "text": "Güneş batmaya başladı, her yer altın rengine büründü."},
		{"speaker": "father", "text": "Günün yarısını aştık bile; seninle her yol daha aydınlık."},
	],
	11: [
		{"speaker": "daughter", "text": "Rüzgar beni geri itiyor, yürüyemiyorum!"},
		{"speaker": "father", "text": "Gölgeye sığın; fırtına önce bana çarpacak, sana ulaşamayacak."},
	],
	12: [
		{"speaker": "father", "text": "Yükümü bıraktığımda sen yukarı çıkacaksın."},
		{"speaker": "daughter", "text": "Ayrı katlarda olsak da hep aynı yöne gidiyoruz baba."},
	],
	13: [
		{"speaker": "daughter", "text": "Gölgeler çok korkutucu... Adımlarım titriyor."},
		{"speaker": "father", "text": "Fenerimin ışığından ayrılma; ben yanındayken karanlık sadece bir gölgedir."},
	],
	14: [
		{"speaker": "father", "text": "Seni göremiyorum ama adım seslerini duyuyorum."},
		{"speaker": "daughter", "text": "Ben de senin ayak seslerini takip ediyorum baba, yolunu açtım!"},
	],
	15: [
		{"speaker": "father", "text": "Rüzgar dinene kadar siperin olacağım, zamanı gelince koş."},
		{"speaker": "daughter", "text": "Hazırım baba! Senin korumanla hiçbir rüzgar beni durduramaz."},
	],
	16: [
		{"speaker": "father", "text": "Buz çok kaygan, taşlar elimden kayıp gidiyor!"},
		{"speaker": "daughter", "text": "Ben durdurucu taşları ayarlarım baba, sen sadece it!"},
	],
	17: [
		{"speaker": "daughter", "text": "Burası çok karmaşık görünüyor, ya yanlış bir adım atarsak?"},
		{"speaker": "father", "text": "Hata yapmaktan korkma kızım; gerekirse zamanı geri sarar, yeniden deneriz."},
	],
	18: [
		{"speaker": "daughter", "text": "Kar taneleri gözlerimi yakıyor, çok üşüdüm..."},
		{"speaker": "father", "text": "Biraz daha dayan; taşlardan duvar öreceğim, seni rüzgara vermem."},
	],
	19: [
		{"speaker": "father", "text": "Senin her adımın buzları melodilerle birleştiriyor."},
		{"speaker": "daughter", "text": "Dinle baba, kış bile bizim şarkımızı söylüyor!"},
	],
	20: [
		{"speaker": "daughter", "text": "Zirveye çok az kaldı, ışığı görebiliyorum!"},
		{"speaker": "father", "text": "Son bir adım daha... Birlikte başardık."},
	],
	# Paket 2: Unutulmuş Fenerler (21–45)
	21: [
		{"speaker": "daughter", "text": "Karanlık duvar gibi önümüze dikilmiş baba..."},
		{"speaker": "father", "text": "Bak, ışığımız birleşince en kalın gölge bile eriyor."},
	],
	22: [
		{"speaker": "father", "text": "Bu koruda iki kristal uyuyor, sırayla uyandıralım."},
		{"speaker": "daughter", "text": "Ateşböcekleri bile yolumuzu izliyor baba!"},
	],
	23: [
		{"speaker": "father", "text": "Taşı biraz daha sola itersem ışık tam sana ulaşacak."},
		{"speaker": "daughter", "text": "Işığın sıcaklığını hissedebiliyorum, artık üşümüyorum!"},
	],
	24: [
		{"speaker": "daughter", "text": "Kovuğun içinde bir kol var baba, ben geçebilirim."},
		{"speaker": "father", "text": "Sen içeriyi aç, ben dışarıdan fenerimle yolu tutayım."},
	],
	25: [
		{"speaker": "daughter", "text": "Korunun sonuna geldik, yukarısı gölgelerle dolu."},
		{"speaker": "father", "text": "Omuzlarıma çık; birlikte karanlığın üstünden geçeriz."},
	],
	26: [
		{"speaker": "daughter", "text": "Işık gidince köprü belirdi ama şimdi seni göremiyorum baba..."},
		{"speaker": "father", "text": "Görmesen de sesimi duyuyorsun; adımını at, ben hep buradayım."},
	],
	27: [
		{"speaker": "father", "text": "Bu taşın ardına saklanırsam fenerim köprüye değmez."},
		{"speaker": "daughter", "text": "Gölgenin içinde yol açıldı baba, geçiyorum!"},
	],
	28: [
		{"speaker": "daughter", "text": "Bir yan ışık istiyor, diğer yan karanlık..."},
		{"speaker": "father", "text": "Adımlarımızı sırayla atarsak ikisine de yetişiriz."},
	],
	29: [
		{"speaker": "daughter", "text": "Gölge köprünün ucundayım ama aşağısı çok derin."},
		{"speaker": "father", "text": "Bırak kendini; kollarım senin güvenli limanın."},
	],
	30: [
		{"speaker": "daughter", "text": "Ya adımım boşa gelirse?"},
		{"speaker": "father", "text": "Benim kalbim senin pusulan; tam karşındayım, yürü."},
	],
	31: [
		{"speaker": "father", "text": "Tapınağın avlusu kat kat gölgelerle örülü."},
		{"speaker": "daughter", "text": "Sen ışığı yönet baba, ben gölgelerin içinden geçerim."},
	],
	32: [
		{"speaker": "daughter", "text": "İki köprü de aynı anda karanlıkta kalmalı!"},
		{"speaker": "father", "text": "Fenerimi geride tutuyorum; koş küçük yıldızım!"},
	],
	33: [
		{"speaker": "father", "text": "Adım atacak yer göremiyorum..."},
		{"speaker": "daughter", "text": "Çanı dinle baba! Her notada senin için bir basamak yakıyorum."},
	],
	34: [
		{"speaker": "daughter", "text": "Çanın sesi sadece birkaç saniye sürüyor!"},
		{"speaker": "father", "text": "Sen çanı çal, ben taşı tam zamanında karşıya geçiririm."},
	],
	35: [
		{"speaker": "father", "text": "Bir yankı dinerken diğeri başlamalı."},
		{"speaker": "daughter", "text": "Ritmimizi bulduk baba, melodiyi takip et!"},
	],
	36: [
		{"speaker": "daughter", "text": "Vadideki taşlar şarkıyla canlanıyor gibi!"},
		{"speaker": "father", "text": "Sesin karanlığa şekil veriyor kızım."},
	],
	37: [
		{"speaker": "daughter", "text": "Rüzgar feneri söndürmeye çalışıyor!"},
		{"speaker": "father", "text": "Alev sönse bile benim sevgim yolumuzu aydınlatmaya yeter."},
	],
	38: [
		{"speaker": "father", "text": "Tapınağın sessizliğinde tek bir çan yankılanıyor."},
		{"speaker": "daughter", "text": "Gölge köprüden geçip çanı senin için çalacağım."},
	],
	39: [
		{"speaker": "daughter", "text": "Bu son geçit çok dar ama ucu ışığa çıkıyor!"},
		{"speaker": "father", "text": "Korkma, büyük deniz feneri artık çok yakın."},
	],
	40: [
		{"speaker": "father", "text": "İşte unutulmuş deniz fenerinin eşiğindeyiz."},
		{"speaker": "daughter", "text": "Ne kadar yüksek! Ama zirvede bizi bekleyen ışık var."},
	],
	41: [
		{"speaker": "daughter", "text": "Sarmal basamaklar karanlıkta kaybolmuş..."},
		{"speaker": "father", "text": "Çanı çal, sonra omuzlarıma gel; birlikte tırmanırız."},
	],
	42: [
		{"speaker": "father", "text": "Taşları siper etmezsek gölge merdiven kaybolacak."},
		{"speaker": "daughter", "text": "Sen taşları yerleştir baba, ben yolu ezberledim."},
	],
	43: [
		{"speaker": "daughter", "text": "Kulenin kalbinde rüzgar çok sert esiyor!"},
		{"speaker": "father", "text": "Arkamda kal; fırtına bana çarpsın, sen sadece ilerle."},
	],
	44: [
		{"speaker": "father", "text": "Zirveden bir adım öncesindeyiz kızım."},
		{"speaker": "daughter", "text": "Elimi bırakma baba, son sınavı da birlikte geçeceğiz."},
	],
	45: [
		{"speaker": "daughter", "text": "Fenerin tepesindeyiz baba! Fitili ateşliyorum!"},
		{"speaker": "father", "text": "Çarkı çeviriyorum küçük yıldızım; gece bitiyor!"},
	],
	# Paket 3: Rüzgarın Masalı (46–75)
	46: [
		{"speaker": "daughter", "text": "Eskiden rüzgar beni geri iterdi baba, şimdi ise beni yukarı kaldırıyor!"},
		{"speaker": "father", "text": "Çünkü artık rüzgarla savaşmayı değil, onunla dans etmeyi öğrendin."},
	],
	47: [
		{"speaker": "father", "text": "Yukarıdaki kol sana çok yakın, bırak akım seni taşısın."},
		{"speaker": "daughter", "text": "Kuşlar gibi süzülüyorum baba!"},
	],
	48: [
		{"speaker": "daughter", "text": "Bulutların üstüne çıktım, köprünü indiriyorum baba!"},
		{"speaker": "father", "text": "Senin ellerin artık uzakları bile yakın ediyor."},
	],
	49: [
		{"speaker": "father", "text": "Her akım bir basamak gibi, sırayla yüksel."},
		{"speaker": "daughter", "text": "Rüzgarın merdiveninden çıkıyorum!"},
	],
	50: [
		{"speaker": "daughter", "text": "Bu taş terasın ucunda rüzgar çok tatlı esiyor."},
		{"speaker": "father", "text": "Sen uçarken ben aşağıdaki ağırlıkları hallederim."},
	],
	51: [
		{"speaker": "daughter", "text": "Yatay rüzgar beni akımdan uzağa itiyor!"},
		{"speaker": "father", "text": "Siperin oluyorum, arkamdan doğrudan akıma gir!"},
	],
	52: [
		{"speaker": "father", "text": "Kovuğun çıkışında seni yukarı taşıyacak bir rüzgar var."},
		{"speaker": "daughter", "text": "Süzülen bir tohum gibiyim baba!"},
	],
	53: [
		{"speaker": "daughter", "text": "Bak baba, buradan bulutlara dokunabiliyorum!"},
		{"speaker": "father", "text": "Sen yükseldikçe benim yüreğim de gökyüzüne değiyor."},
	],
	54: [
		{"speaker": "father", "text": "Bu taş kapıyı benim gücüm bile yerinden oynatamıyor."},
		{"speaker": "daughter", "text": "Bırak rüzgar yardım etsin baba, yukarıdaki yelkeni açacağım!"},
	],
	55: [
		{"speaker": "daughter", "text": "Yelken dönmeye başladı, sesi ne kadar huzurlu!"},
		{"speaker": "father", "text": "Eski değirmenler senin dokunuşunla yeniden uyandı."},
	],
	56: [
		{"speaker": "father", "text": "Türbin dönünce taş asansör de yükseliyor."},
		{"speaker": "daughter", "text": "Rüzgar ikimizi aynı anda taşıyor baba!"},
	],
	57: [
		{"speaker": "daughter", "text": "Rüzgar bazen duruyor, bazen hızlanıyor..."},
		{"speaker": "father", "text": "Nefesini dinle, doğru an geldiğinde süzül."},
	],
	58: [
		{"speaker": "father", "text": "İki yelken aynı rüzgarı bekliyor."},
		{"speaker": "daughter", "text": "Birini açtım, şimdi diğerine uçuyorum!"},
	],
	59: [
		{"speaker": "daughter", "text": "Kule rüzgarı çok sert ama yelkeni görebiliyorum."},
		{"speaker": "father", "text": "Ben fırtınayı tutuyorum, sen gökyüzüne uzan!"},
	],
	60: [
		{"speaker": "father", "text": "Üst katta kanatları sen çevir, altta ben yükü taşıyayım."},
		{"speaker": "daughter", "text": "Ayrı katlarda olsak da aynı masalın içindeyiz baba."},
	],
	61: [
		{"speaker": "daughter", "text": "Uçurum çok geniş baba, hava akımı buraya yetişmiyor."},
		{"speaker": "father", "text": "Çapa taşını geriyorum; halat titrese de benim ellerim seni bırakmaz, koş!"},
	],
	62: [
		{"speaker": "father", "text": "Taşı çektiğimde halat köprü gibi geriliyor."},
		{"speaker": "daughter", "text": "Adımlarım artık hiç titremiyor baba!"},
	],
	63: [
		{"speaker": "daughter", "text": "Halatın ucundan doğrudan hava akımına geçeceğim!"},
		{"speaker": "father", "text": "Vadi seni bekliyor küçük yıldızım."},
	],
	64: [
		{"speaker": "father", "text": "İki halat arasında rüzgar şarkı söylüyor."},
		{"speaker": "daughter", "text": "Senin gücünle bu vadiden geçmek çok kolay!"},
	],
	65: [
		{"speaker": "father", "text": "Hazır mısın? Çapa taşını bıraktığım an yükseleceksin!"},
		{"speaker": "daughter", "text": "Hazırım baba! Umutla uçuyorum!"},
	],
	66: [
		{"speaker": "daughter", "text": "Yaylanarak yukarı çıktım, şimdi türbini açıyorum!"},
		{"speaker": "father", "text": "Harikasın! Kapı da açılıyor."},
	],
	67: [
		{"speaker": "daughter", "text": "Rüzgar halatı sallıyor baba!"},
		{"speaker": "father", "text": "Gözlerin ufukta olsun, ben taşı sımsıkı tutuyorum."},
	],
	68: [
		{"speaker": "daughter", "text": "Artık korkmuyorum baba, nereye atlarsam atlayayım beni yakalayacağını biliyorum."},
		{"speaker": "father", "text": "Sen büyüdün küçük yıldızım; artık ben de senin cesaretine tutunuyorum."},
	],
	69: [
		{"speaker": "father", "text": "Gökyüzü tapınağının kapısındayız."},
		{"speaker": "daughter", "text": "Mercan bulutların üstünde parlıyor baba!"},
	],
	70: [
		{"speaker": "daughter", "text": "Bu sütunlar çok narin ama halat bizi taşıyacak."},
		{"speaker": "father", "text": "Birlikte her engeli aşarız."},
	],
	71: [
		{"speaker": "father", "text": "Gölge, ışık ve rüzgar bir arada..."},
		{"speaker": "daughter", "text": "Öğrendiğimiz her şey bu yolculuk içindi baba."},
	],
	72: [
		{"speaker": "daughter", "text": "Tapınağın kalbinde rüzgarlar dans ediyor!"},
		{"speaker": "father", "text": "Son birkaç adım kaldı, elimi bırakma."},
	],
	73: [
		{"speaker": "father", "text": "Sonsuz ufka bak kızım, ne kadar yol geldik."},
		{"speaker": "daughter", "text": "İlk adımı attığımız o sisli sabahı hâlâ hatırlıyorum."},
	],
	74: [
		{"speaker": "daughter", "text": "Zirve hemen önümüzde baba!"},
		{"speaker": "father", "text": "Son tırmanış... Rüzgar bizimle."},
	],
	75: [
		{"speaker": "father", "text": "İşte gökyüzü tapınağının zirvesi... Dev rüzgar çanını birlikte çalalım!"},
		{"speaker": "daughter", "text": "Altın şafak söküyor baba!"},
	],
}

const UNDO_COMFORT_DIALOGUE: Array[Dictionary] = [
	{"speaker": "daughter", "text": "Yanlış yola mı girdik?"},
	{"speaker": "father", "text": "Sorun değil, birlikte yeniden deneriz."},
]

const PACKS_EN: Dictionary = {
	"pack_01": {
		"title": "On the Trail of First Light",
		"subtitle": "First steps into the unknown and trust",
		"badge": "Chapter I",
		"intro_quote": "The road may be long, the wind fierce. But as long as you hold my hand, no darkness can touch us.",
		"outro_dialogue": [
			{"speaker": "daughter", "text": "Look, Dad! Winter is over, the flowers are blooming..."},
			{"speaker": "father", "text": "Because you warmed even the coldest storm with your love."},
		],
	},
	"pack_02": {
		"title": "Forgotten Lanterns",
		"subtitle": "Guiding each other through the shadows",
		"badge": "Chapter II",
		"intro_quote": "Paths aren't lost when night falls, my daughter; we just need to hold onto each other a little tighter.",
		"outro_dialogue": [
			{"speaker": "daughter", "text": "We did it, Dad! The whole forest has awakened again!"},
			{"speaker": "father", "text": "Even the darkest night yields to two hearts waiting for the morning."},
		],
	},
	"pack_03": {
		"title": "Tale of the Wind",
		"subtitle": "High valleys and a journey of growth",
		"badge": "Chapter III",
		"intro_quote": "The wind no longer blows to frighten you, but to fill your wings and carry you into the sky.",
		"outro_dialogue": [
			{"speaker": "father", "text": "Once your steps were small, and now you race the wind."},
			{"speaker": "daughter", "text": "Wherever I go, Dad, I took my very first step holding your hand."},
		],
	},
}

const LEVEL_DIALOGUES_EN: Dictionary = {
	1: ["This stone is blocking our way, Dad, we can't pass...", "Just stay behind me, little star; heavy lifting is my job."],
	2: ["This place is too narrow for me... I can't fit.", "Don't worry, Dad, I'll slip through and open the gate for you."],
	3: ["I pulled the obstacle out of the way, your turn.", "My steps are small, but my heart is brave!"],
	4: ["It's too high up there, Dad, I can't reach.", "Climb onto my shoulders; let my strength be your eyes."],
	5: ["When I step down, you'll rise toward the sky.", "As long as we keep each other balanced, we won't fall, right?"],
	6: ["These stones won't hold my weight, they'll break...", "I'm as light as a bird, Dad; I'll cross gently and lower the bridge."],
	7: ["The gates are closing too fast, I can't make it!", "Don't rush; find your own rhythm, patience is the fastest step."],
	8: ["This gate won't open unless both seals are pressed at once.", "You step on the big one, Dad, the small one is mine!"],
	9: ["I'm scared to jump down from here...", "Let go; my eyes are always on you, I will surely catch you."],
	10: ["The sun is starting to set, everything has turned to gold.", "We've already passed half the day; every road is brighter with you."],
	11: ["The wind is pushing me back, I can't walk!", "Shelter in my shadow; the storm will hit me first and never reach you."],
	12: ["When I drop my load, you'll go up.", "Even on separate floors, we're always heading the same way, Dad."],
	13: ["The shadows are so scary... My steps are trembling.", "Stay in the light of my lantern; as long as I'm with you, darkness is just a shadow."],
	14: ["I can't see you, but I can hear your footsteps.", "I'm following your footsteps too, Dad—I opened the way for you!"],
	15: ["I'll be your shield until the wind dies down; run when it's time.", "I'm ready, Dad! With your protection, no wind can stop me."],
	16: ["The ice is so slippery, the stones keep sliding out of my hands!", "I'll set the stopper wedges, Dad, you just push!"],
	17: ["This looks so complicated, what if we make a wrong move?", "Don't be afraid to make mistakes, my daughter; if needed, we'll rewind time and try again."],
	18: ["The snowflakes sting my eyes, I'm so cold...", "Hold on a little longer; I'll build a wall of stones and never leave you to the wind."],
	19: ["Every step you take weaves the ice together with melodies.", "Listen, Dad, even winter is singing our song!"],
	20: ["We're almost at the summit, I can see the light!", "One last step... Together we made it."],
	21: ["The darkness stands before us like a wall, Dad...", "Look, when our lights unite, even the thickest shadow melts away."],
	22: ["Two crystals sleep in this grove, let's wake them one by one.", "Even the fireflies are watching our path, Dad!"],
	23: ["If I push the stone a little further left, the light will reach you.", "I can feel the warmth of the light, I'm not cold anymore!"],
	24: ["There's a lever inside the hollow, Dad, I can slip through.", "You open it from the inside, I'll hold the path with my lantern outside."],
	25: ["We've reached the end of the grove, and it's full of shadows above.", "Climb onto my shoulders; together we'll cross above the darkness."],
	26: ["When the light left, the bridge appeared, but now I can't see you, Dad...", "Even if you can't see me, you hear my voice; take your step, I'm always here."],
	27: ["If I hide behind this stone, my lantern won't touch the bridge.", "A path opened in the shadow, Dad, I'm crossing!"],
	28: ["One side asks for light, the other for darkness...", "If we take our steps in turn, we'll reach both."],
	29: ["I'm at the edge of the shadow bridge, and it's so deep below.", "Let go; my arms are your safe harbor."],
	30: ["What if my step lands on nothing?", "My heart is your compass; I'm right across from you, walk."],
	31: ["The temple courtyard is woven with layers of shadow.", "You guide the light, Dad, I'll pass through the shadows."],
	32: ["Both bridges must stay in the dark at the same time!", "I'm keeping my lantern back; run, little star!"],
	33: ["I can't see anywhere to step...", "Listen to the chime, Dad! With every note, I light a step for you."],
	34: ["The chime's sound only lasts a few seconds!", "You ring the chime, I'll push the heavy stone across right on time."],
	35: ["As one echo fades, the next must begin.", "We've found our rhythm, Dad, follow the melody!"],
	36: ["The stones in the valley seem to come alive with song!", "Your voice gives shape to the darkness, my daughter."],
	37: ["The wind is trying to blow out the lantern!", "Even if the flame dies, my love is enough to light our way."],
	38: ["In the silence of the temple, a single chime echoes.", "I'll cross the shadow bridge and ring the chime for you."],
	39: ["This last passage is so narrow, yet it leads to the light!", "Don't be afraid, the great lighthouse is very close now."],
	40: ["Here we stand at the threshold of the forgotten lighthouse.", "How tall it is! Yet at the summit, light awaits us."],
	41: ["The spiral stairs have vanished into the dark...", "Ring the chime, then climb onto my shoulders; we'll ascend together."],
	42: ["If we don't shield with the stones, the shadow stairs will disappear.", "You place the stones, Dad, I've memorized the path."],
	43: ["The wind blows fiercely in the heart of the tower!", "Stay behind me; let the storm strike me while you just move forward."],
	44: ["We're one step away from the summit, my daughter.", "Don't let go of my hand, Dad, we'll pass the final test together."],
	45: ["We're at the top of the lighthouse, Dad! I'm lighting the wick!", "I'm turning the wheel, little star; the night is ending!"],
	46: ["The wind used to push me back, Dad, and now it lifts me up!", "Because now you've learned to dance with the wind instead of fighting it."],
	47: ["The lever above is so close to you, let the current carry you.", "I'm gliding like the birds, Dad!"],
	48: ["I've risen above the clouds, lowering your bridge now, Dad!", "Your hands bring even the farthest places near."],
	49: ["Each current is like a step, rise one by one.", "I'm climbing the staircase of the wind!"],
	50: ["At the edge of this stone terrace, the wind blows so sweetly.", "While you fly, I'll take care of the weights below."],
	51: ["The crosswind is pushing me away from the updraft!", "I'm shielding you—step straight into the current from behind me!"],
	52: ["At the exit of the hollow, there's a wind to lift you up.", "I'm like a drifting seed, Dad!"],
	53: ["Look, Dad, from here I can touch the clouds!", "As you rise higher, my heart touches the sky as well."],
	54: ["Not even my strength can budge this stone gate.", "Let the wind help, Dad, I'll open the sail up above!"],
	55: ["The sail has started turning, how peaceful it sounds!", "The old windmills have awakened again at your touch."],
	56: ["When the turbine turns, the stone elevator rises too.", "The wind is carrying both of us at once, Dad!"],
	57: ["Sometimes the wind pauses, sometimes it rushes...", "Listen to its breath, glide when the right moment comes."],
	58: ["Two sails are waiting for the same wind.", "I've opened one, now I'm flying to the other!"],
	59: ["The tower wind is fierce, but I can see the sail.", "I'm holding back the storm, reach for the sky!"],
	60: ["You turn the blades on the upper floor, I'll carry the load below.", "Even on separate floors, we're inside the same tale, Dad."],
	61: ["The chasm is too wide, Dad, the air current doesn't reach here.", "I'm pulling the anchor stone; even if the rope trembles, my hands won't let go—run!"],
	62: ["When I pull the stone, the rope stretches tight like a bridge.", "My steps don't tremble at all anymore, Dad!"],
	63: ["From the end of the rope, I'll glide straight into the updraft!", "The valley awaits you, little star."],
	64: ["Between two ropes, the wind sings a song.", "With your strength, crossing this valley is easy!"],
	65: ["Are you ready? The moment I release the anchor stone, you'll soar!", "I'm ready, Dad! Flying with hope!"],
	66: ["I bounced all the way up, now I'm opening the turbine!", "Wonderful! The gate is opening too."],
	67: ["The wind is swaying the rope, Dad!", "Keep your eyes on the horizon, I'm holding the stone tight."],
	68: ["I'm not afraid anymore, Dad; wherever I jump, I know you'll catch me.", "You've grown, little star; now I hold onto your courage too."],
	69: ["We're at the gate of the sky temple.", "It's shining above the coral clouds, Dad!"],
	70: ["These pillars are so delicate, yet the rope will carry us.", "Together we overcome every obstacle."],
	71: ["Shadow, light, and wind together...", "Everything we learned was for this journey, Dad."],
	72: ["The winds are dancing in the heart of the temple!", "Just a few steps left, don't let go of my hand."],
	73: ["Look at the endless horizon, my daughter, how far we've come.", "I still remember that misty morning when we took our first step."],
	74: ["The summit is right ahead of us, Dad!", "The final climb... The wind is with us."],
	75: ["Here is the summit of the sky temple... Let's ring the giant wind chime together!", "The golden dawn is breaking, Dad!"],
}

const UNDO_COMFORT_DIALOGUE_EN: Array[String] = [
	"Did we take the wrong path?",
	"It's okay, we'll try again together.",
]


static func _localize_pack(pack: Dictionary) -> Dictionary:
	if L10n.is_tr():
		return pack
	var pid: String = str(pack.get("id", ""))
	var en: Dictionary = PACKS_EN.get(pid, {})
	if en.is_empty():
		return pack
	var copy: Dictionary = pack.duplicate()
	copy["title"] = en.get("title", pack.get("title", ""))
	copy["subtitle"] = en.get("subtitle", pack.get("subtitle", ""))
	copy["badge"] = en.get("badge", pack.get("badge", ""))
	copy["intro_quote"] = en.get("intro_quote", pack.get("intro_quote", ""))
	copy["outro_dialogue"] = en.get("outro_dialogue", pack.get("outro_dialogue", []))
	return copy


static func get_all_packs() -> Array[Dictionary]:
	if L10n.is_tr():
		return PACKS
	var result: Array[Dictionary] = []
	for pack in PACKS:
		result.append(_localize_pack(pack))
	return result


static func get_pack(pack_id: String) -> Dictionary:
	for pack in PACKS:
		if str(pack["id"]) == pack_id:
			return _localize_pack(pack)
	return _localize_pack(PACKS[0])


static func get_pack_for_level(level_id: int) -> Dictionary:
	for pack in PACKS:
		var lvls: Array = pack.get("levels", [])
		if lvls.has(level_id):
			return _localize_pack(pack)
	return _localize_pack(PACKS[0])


static func get_pack_levels(pack_id: String) -> Array[int]:
	var pack := get_pack(pack_id)
	var result: Array[int] = []
	for item in pack.get("levels", []):
		result.append(int(item))
	return result


static func get_level_dialogue(level_id: int) -> Array[Dictionary]:
	var raw: Array = LEVEL_DIALOGUES.get(level_id, [])
	var en_texts: Array = LEVEL_DIALOGUES_EN.get(level_id, []) if not L10n.is_tr() else []
	var result: Array[Dictionary] = []
	for i in raw.size():
		var line: Dictionary = raw[i]
		if not L10n.is_tr() and i < en_texts.size():
			result.append({"speaker": line.get("speaker", "father"), "text": en_texts[i]})
		else:
			result.append(line)
	return result


static func get_undo_comfort_dialogue() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i in UNDO_COMFORT_DIALOGUE.size():
		var line: Dictionary = UNDO_COMFORT_DIALOGUE[i]
		if not L10n.is_tr() and i < UNDO_COMFORT_DIALOGUE_EN.size():
			result.append({"speaker": line.get("speaker", "father"), "text": UNDO_COMFORT_DIALOGUE_EN[i]})
		else:
			result.append(line)
	return result
