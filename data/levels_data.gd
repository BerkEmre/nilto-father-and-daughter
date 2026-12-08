class_name LevelsData
extends RefCounted

const THEMES := {
	"morning_mist": {
		"name": "Sabah Sisi",
		"range_label": "Bölüm 1–5",
		"accent": Color(0.64, 0.78, 0.88, 1.0),
		"theme_path": "res://resources/themes/MorningMist.tres",
	},
	"afternoon_gold": {
		"name": "Öğleden Sonra Altını",
		"range_label": "Bölüm 6–10",
		"accent": Color(0.95, 0.76, 0.42, 1.0),
		"theme_path": "res://resources/themes/AfternoonGold.tres",
	},
	"twilight": {
		"name": "Alacakaranlık",
		"range_label": "Bölüm 11–15",
		"accent": Color(0.68, 0.62, 0.9, 1.0),
		"theme_path": "res://resources/themes/Twilight.tres",
	},
	"winter_wave": {
		"name": "Kış Dalgası",
		"range_label": "Bölüm 16–20",
		"accent": Color(0.76, 0.9, 0.98, 1.0),
		"theme_path": "res://resources/themes/WinterWave.tres",
	},
	"firefly_grove": {
		"name": "Ateşböceği Korusu",
		"range_label": "Bölüm 1–5",
		"accent": Color(0.32, 0.92, 0.56, 1.0),
		"theme_path": "res://resources/themes/FireflyGrove.tres",
	},
	"shadow_temple": {
		"name": "Gölge Tapınağı",
		"range_label": "Bölüm 6–12",
		"accent": Color(0.68, 0.62, 0.94, 1.0),
		"theme_path": "res://resources/themes/ShadowTemple.tres",
	},
	"echo_valley": {
		"name": "Yankı Vadisi",
		"range_label": "Bölüm 13–19",
		"accent": Color(0.46, 0.88, 0.92, 1.0),
		"theme_path": "res://resources/themes/EchoValley.tres",
	},
	"great_lighthouse": {
		"name": "Büyük Deniz Feneri",
		"range_label": "Bölüm 20–25",
		"accent": Color(1.0, 0.70, 0.34, 1.0),
		"theme_path": "res://resources/themes/GreatLighthouse.tres",
	},
	"windy_terraces": {
		"name": "Rüzgarlı Teraslar",
		"range_label": "Bölüm 1–8",
		"accent": Color(0.42, 0.88, 0.90, 1.0),
		"theme_path": "res://resources/themes/WindyTerraces.tres",
	},
	"old_windmills": {
		"name": "Eski Yel Değirmenleri",
		"range_label": "Bölüm 9–15",
		"accent": Color(0.98, 0.72, 0.54, 1.0),
		"theme_path": "res://resources/themes/OldWindmills.tres",
	},
	"hanging_valleys": {
		"name": "Asma Vadiler",
		"range_label": "Bölüm 16–23",
		"accent": Color(1.0, 0.58, 0.48, 1.0),
		"theme_path": "res://resources/themes/HangingValleys.tres",
	},
	"sky_temple": {
		"name": "Gökyüzü Tapınağı",
		"range_label": "Bölüm 24–30",
		"accent": Color(1.0, 0.86, 0.52, 1.0),
		"theme_path": "res://resources/themes/SkyTemple.tres",
	},
}

const LEVELS: Array[Dictionary] = [
	# Bölüm 1–5: Sabah Sisi (Temel Mekanikler)
	{
		"id": 1,
		"title": "İlk Adımlar",
		"mechanic": "Karakter geçişi ve ağır taş itme",
		"theme": "morning_mist",
		"scene": "res://scenes/levels/Level_01.tscn",
	},
	{
		"id": 2,
		"title": "Küçük Geçit",
		"mechanic": "Alçak kovuk ve baskı plakası",
		"theme": "morning_mist",
		"scene": "res://scenes/levels/Level_02.tscn",
	},
	{
		"id": 3,
		"title": "Yolu Açmak",
		"mechanic": "Ağır taş çekme, alçak geçit ve mekanizma",
		"theme": "morning_mist",
		"scene": "res://scenes/levels/Level_03.tscn",
	},
	{
		"id": 4,
		"title": "Omuzlarımda",
		"mechanic": "Kızı omuza alıp yüksekteki kolu çektirme",
		"theme": "morning_mist",
		"scene": "res://scenes/levels/Level_04.tscn",
	},
	{
		"id": 5,
		"title": "Ağırlık Dengesi",
		"mechanic": "Tahterevalli ve kaldıraç ağırlık dengesi",
		"theme": "morning_mist",
		"scene": "res://scenes/levels/Level_05.tscn",
	},
	# Bölüm 6–10: Öğleden Sonra Altını (Ritim ve Kırılgan Zemin)
	{
		"id": 6,
		"title": "İnce Buz",
		"mechanic": "Baba basınca kırılan zemin; kız köprü açar",
		"theme": "afternoon_gold",
		"scene": "res://scenes/levels/Level_06.tscn",
	},
	{
		"id": 7,
		"title": "Sabırlı Adımlar",
		"mechanic": "Kızın yavaş yürüyüşüyle zamanlamalı kapılar",
		"theme": "afternoon_gold",
		"scene": "res://scenes/levels/Level_07.tscn",
	},
	{
		"id": 8,
		"title": "Çifte Baskı",
		"mechanic": "Ağır plaka için baba/taş, hafif plaka için kız",
		"theme": "afternoon_gold",
		"scene": "res://scenes/levels/Level_08.tscn",
	},
	{
		"id": 9,
		"title": "Yüksekten İniş",
		"mechanic": "Babanın yüksekten inen kızı omuzlarıyla yakalaması",
		"theme": "afternoon_gold",
		"scene": "res://scenes/levels/Level_09.tscn",
	},
	{
		"id": 10,
		"title": "Altın Saat Geçidi",
		"mechanic": "Kırılgan zemin, taş itme ve omuza alma sentezi",
		"theme": "afternoon_gold",
		"scene": "res://scenes/levels/Level_10.tscn",
	},
	# Bölüm 11–15: Alacakaranlık (Rüzgar, Siper ve İş Birliği)
	{
		"id": 11,
		"title": "Rüzgara Karşı",
		"mechanic": "Babanın kızı savuran rüzgara siper olması",
		"theme": "twilight",
		"scene": "res://scenes/levels/Level_11.tscn",
	},
	{
		"id": 12,
		"title": "Hareketli Asansör",
		"mechanic": "Baba ve taş ağırlık dengeli makara sistemi",
		"theme": "twilight",
		"scene": "res://scenes/levels/Level_12.tscn",
	},
	{
		"id": 13,
		"title": "Karanlıkta Işık",
		"mechanic": "Babanın fener ışığıyla kıza yol açması",
		"theme": "twilight",
		"scene": "res://scenes/levels/Level_13.tscn",
	},
	{
		"id": 14,
		"title": "İki Katlı Labirent",
		"mechanic": "Alt katta baba, üst katta kız eşzamanlı yol açma",
		"theme": "twilight",
		"scene": "res://scenes/levels/Level_14.tscn",
	},
	{
		"id": 15,
		"title": "Gölge ve Rüzgar",
		"mechanic": "Rüzgar siperi ve zamanlamalı kapı koordinasyonu",
		"theme": "twilight",
		"scene": "res://scenes/levels/Level_15.tscn",
	},
	# Bölüm 16–20: Kış Dalgası (Ustalık ve Tam Sentez)
	{
		"id": 16,
		"title": "Kaygan Zemin",
		"mechanic": "Buzda kayan bloklar ve durdurucu takoz kontrolü",
		"theme": "winter_wave",
		"scene": "res://scenes/levels/Level_16.tscn",
	},
	{
		"id": 17,
		"title": "Zincirleme Denge",
		"mechanic": "3 aşamalı kaldıraç ve kırılgan zemin sınavı",
		"theme": "winter_wave",
		"scene": "res://scenes/levels/Level_17.tscn",
	},
	{
		"id": 18,
		"title": "Fırtına Sığınağı",
		"mechanic": "Blokları siper dizme ve vücut siperiyle ilerleme",
		"theme": "winter_wave",
		"scene": "res://scenes/levels/Level_18.tscn",
	},
	{
		"id": 19,
		"title": "Sessiz Yankı",
		"mechanic": "Kristal taşlara basıp buz köprü dondurma",
		"theme": "winter_wave",
		"scene": "res://scenes/levels/Level_19.tscn",
	},
	{
		"id": 20,
		"title": "Zirvedeki Işık",
		"mechanic": "Tüm mekaniklerin birleştiği çok odalı final",
		"theme": "winter_wave",
		"scene": "res://scenes/levels/Level_20.tscn",
	},
	# Paket 2: Unutulmuş Fenerler (21–45 -> Paket içi 1–25)
	# Bölüm 1–5: Ateşböceği Korusu (Odak Kristalleri)
	{"id": 21, "pack_id": "pack_02", "pack_index": 1, "title": "İlk Kıvılcım", "mechanic": "Fener ışığıyla odak kristalini aydınlatma", "theme": "firefly_grove", "scene": "res://scenes/levels/pack_02/Level_01.tscn"},
	{"id": 22, "pack_id": "pack_02", "pack_index": 2, "title": "Kırılan Işık", "mechanic": "İki odak kristalini sırayla aydınlatma", "theme": "firefly_grove", "scene": "res://scenes/levels/pack_02/Level_02.tscn"},
	{"id": 23, "pack_id": "pack_02", "pack_index": 3, "title": "Işığın Yansıması", "mechanic": "Taş itme ve odak kristaliyle gölge eritme", "theme": "firefly_grove", "scene": "res://scenes/levels/pack_02/Level_03.tscn"},
	{"id": 24, "pack_id": "pack_02", "pack_index": 4, "title": "Alçak Kristal", "mechanic": "Dar kovuktan mekanizma açıp dışarıdan fener tutma", "theme": "firefly_grove", "scene": "res://scenes/levels/pack_02/Level_04.tscn"},
	{"id": 25, "pack_id": "pack_02", "pack_index": 5, "title": "Koru Geçidi", "mechanic": "Odak kristali ve omuza alma sentezi", "theme": "firefly_grove", "scene": "res://scenes/levels/pack_02/Level_05.tscn"},
	# Bölüm 6–12: Gölge Tapınağı (Gölge Köprüleri & Kör Güven)
	{"id": 26, "pack_id": "pack_02", "pack_index": 6, "title": "Karanlığın Köprüsü", "mechanic": "Işık uzaklaşınca katılaşan gölge köprüsü", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_06.tscn"},
	{"id": 27, "pack_id": "pack_02", "pack_index": 7, "title": "Işığı Saklamak", "mechanic": "Taş siperiyle fener ışığını kesip köprü açma", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_07.tscn"},
	{"id": 28, "pack_id": "pack_02", "pack_index": 8, "title": "İki Yönlü Gölge", "mechanic": "Odak kristali ve gölge köprüsü dengesi", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_08.tscn"},
	{"id": 29, "pack_id": "pack_02", "pack_index": 9, "title": "Yüksekten Gölgeye", "mechanic": "Gölge köprüsünden babanın omuzlarına iniş", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_09.tscn"},
	{"id": 30, "pack_id": "pack_02", "pack_index": 10, "title": "Kör Güven", "mechanic": "Karanlıkta gölge köprüsü ve karşıda bekleyen baba", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_10.tscn"},
	{"id": 31, "pack_id": "pack_02", "pack_index": 11, "title": "Tapınak Avlusu I", "mechanic": "Çok katlı kristal ve gölge köprüsü bulmacası", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_11.tscn"},
	{"id": 32, "pack_id": "pack_02", "pack_index": 12, "title": "Tapınak Avlusu II", "mechanic": "Çifte gölge köprüsü ve kapı zamanlaması", "theme": "shadow_temple", "scene": "res://scenes/levels/pack_02/Level_12.tscn"},
	# Bölüm 13–19: Yankı Vadisi (Yankı Çanları & Ritim)
	{"id": 33, "pack_id": "pack_02", "pack_index": 13, "title": "Gece Şarkısı", "mechanic": "Kızın yankı çanıyla gizli basamakları yakması", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_13.tscn"},
	{"id": 34, "pack_id": "pack_02", "pack_index": 14, "title": "Zamanlı Yankılar I", "mechanic": "Çan süresi dolmadan ağır taşı karşıya itme", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_14.tscn"},
	{"id": 35, "pack_id": "pack_02", "pack_index": 15, "title": "Zamanlı Yankılar II", "mechanic": "İki yankı çanı arasında ritmik geçiş", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_15.tscn"},
	{"id": 36, "pack_id": "pack_02", "pack_index": 16, "title": "Yankı Köprüsü", "mechanic": "Gizli platform ve odak kristali uyumu", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_16.tscn"},
	{"id": 37, "pack_id": "pack_02", "pack_index": 17, "title": "Fırtına ve Fener", "mechanic": "Rüzgar siperi ve yankı çanı kombinasyonu", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_17.tscn"},
	{"id": 38, "pack_id": "pack_02", "pack_index": 18, "title": "Sessiz Tapınak I", "mechanic": "Yankı çanı ve gölge köprüsü koordinasyonu", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_18.tscn"},
	{"id": 39, "pack_id": "pack_02", "pack_index": 19, "title": "Sessiz Tapınak II", "mechanic": "Çoklu yankı çanı, gölge köprüsü ve dar kovuk", "theme": "echo_valley", "scene": "res://scenes/levels/pack_02/Level_19.tscn"},
	# Bölüm 20–25: Büyük Deniz Feneri (Ustalık ve Final)
	{"id": 40, "pack_id": "pack_02", "pack_index": 20, "title": "Kule Eşiği", "mechanic": "Fener kulesi ilk tırmanış ve kristal kilidi", "theme": "great_lighthouse", "scene": "res://scenes/levels/pack_02/Level_20.tscn"},
	{"id": 41, "pack_id": "pack_02", "pack_index": 21, "title": "Sarmal Basamaklar", "mechanic": "Yankı çanı ve omuza alma ile kule çıkışı", "theme": "great_lighthouse", "scene": "res://scenes/levels/pack_02/Level_21.tscn"},
	{"id": 42, "pack_id": "pack_02", "pack_index": 22, "title": "Gölge Merdiveni", "mechanic": "Siper taşları ve gölge köprüsü sentezi", "theme": "great_lighthouse", "scene": "res://scenes/levels/pack_02/Level_22.tscn"},
	{"id": 43, "pack_id": "pack_02", "pack_index": 23, "title": "Fenerin Kalbi", "mechanic": "Odak kristali, yankı çanı ve rüzgar siperi", "theme": "great_lighthouse", "scene": "res://scenes/levels/pack_02/Level_23.tscn"},
	{"id": 44, "pack_id": "pack_02", "pack_index": 24, "title": "Son Nöbet", "mechanic": "Tüm Paket 1 ve Paket 2 mekaniklerinin sınavı", "theme": "great_lighthouse", "scene": "res://scenes/levels/pack_02/Level_24.tscn"},
	{"id": 45, "pack_id": "pack_02", "pack_index": 25, "title": "Unutulmuş Fener", "mechanic": "Kız fitili ateşler, baba çarkı çevirir — Gün Doğumu Finali", "theme": "great_lighthouse", "scene": "res://scenes/levels/pack_02/Level_25.tscn"},
	# Paket 3: Rüzgarın Masalı (46–75 -> Paket içi 1–30)
	# Bölüm 1–8: Rüzgarlı Teraslar (Yükselen Hava Akımları)
	{"id": 46, "pack_id": "pack_03", "pack_index": 1, "title": "Gökyüzüne İlk Adım", "mechanic": "Dikey hava akımında kızın yukarı süzülmesi", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_01.tscn"},
	{"id": 47, "pack_id": "pack_03", "pack_index": 2, "title": "Hafif Kanatlar", "mechanic": "Çift hava akımı ve yüksek mekanizma", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_02.tscn"},
	{"id": 48, "pack_id": "pack_03", "pack_index": 3, "title": "Bulutların Üstünde", "mechanic": "Üst kata süzülüp babanın köprüsünü indirme", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_03.tscn"},
	{"id": 49, "pack_id": "pack_03", "pack_index": 4, "title": "Rüzgar Merdiveni", "mechanic": "Kademeli hava akımları ve baskı plakası", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_04.tscn"},
	{"id": 50, "pack_id": "pack_03", "pack_index": 5, "title": "Teras Geçidi", "mechanic": "Ağır taş ve dikey hava akımı uyumu", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_05.tscn"},
	{"id": 51, "pack_id": "pack_03", "pack_index": 6, "title": "Rüzgar Siperi ve Akım", "mechanic": "Baba yatay rüzgarı keserken kız dikey akıma girer", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_06.tscn"},
	{"id": 52, "pack_id": "pack_03", "pack_index": 7, "title": "Süzülen Tohum", "mechanic": "Dar kovuktan çıkıp hava akımına atlama", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_07.tscn"},
	{"id": 53, "pack_id": "pack_03", "pack_index": 8, "title": "Yüksek Uçuş", "mechanic": "Bulut teraslarına çoklu hava akımı tırmanışı", "theme": "windy_terraces", "scene": "res://scenes/levels/pack_03/Level_08.tscn"},
	# Bölüm 9–15: Eski Yel Değirmenleri (Rüzgar Türbinleri)
	{"id": 54, "pack_id": "pack_03", "pack_index": 9, "title": "Dönen Kanatlar", "mechanic": "Hava akımıyla çıkıp rüzgar türbinini çalıştırma", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_09.tscn"},
	{"id": 55, "pack_id": "pack_03", "pack_index": 10, "title": "Yelken Kilidi", "mechanic": "Türbin ve ağır taş kapı açılışı", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_10.tscn"},
	{"id": 56, "pack_id": "pack_03", "pack_index": 11, "title": "Değirmen Çarkı", "mechanic": "Türbinin hareketli platformu kaldırması", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_11.tscn"},
	{"id": 57, "pack_id": "pack_03", "pack_index": 12, "title": "Rüzgarın Ritimleri", "mechanic": "Periyodik hava akımı ve türbin zamanlaması", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_12.tscn"},
	{"id": 58, "pack_id": "pack_03", "pack_index": 13, "title": "Çifte Yelken", "mechanic": "İki türbini sırayla harekete geçirme", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_13.tscn"},
	{"id": 59, "pack_id": "pack_03", "pack_index": 14, "title": "Yüksek Kule", "mechanic": "Yatay rüzgar siperi ve türbin koordinasyonu", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_14.tscn"},
	{"id": 60, "pack_id": "pack_03", "pack_index": 15, "title": "İki Katlı Değirmen", "mechanic": "Üstte kız türbini açar, altta baba yük taşır", "theme": "old_windmills", "scene": "res://scenes/levels/pack_03/Level_15.tscn"},
	# Bölüm 16–23: Asma Vadiler (Çapa Taşlı Halat Köprüler)
	{"id": 61, "pack_id": "pack_03", "pack_index": 16, "title": "Gergin Halat", "mechanic": "Çapa taşıyla halat köprüyü gerip karşıya geçiş", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_16.tscn"},
	{"id": 62, "pack_id": "pack_03", "pack_index": 17, "title": "Çapa Dengesi", "mechanic": "Halat gerginliği ve mekanizma açılışı", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_17.tscn"},
	{"id": 63, "pack_id": "pack_03", "pack_index": 18, "title": "Vadi Geçidi", "mechanic": "Halat köprü ve hava akımı birleşimi", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_18.tscn"},
	{"id": 64, "pack_id": "pack_03", "pack_index": 19, "title": "Sallanan Ufuk", "mechanic": "İki halat köprü arası zamanlı geçiş", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_19.tscn"},
	{"id": 65, "pack_id": "pack_03", "pack_index": 20, "title": "Yaylanan Umut", "mechanic": "Çapa taşını bırakıp kızı yüksek çıkıntıya fırlatma", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_20.tscn"},
	{"id": 66, "pack_id": "pack_03", "pack_index": 21, "title": "Asma Köprüler", "mechanic": "Halat fırlatma ve rüzgar türbini açılışı", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_21.tscn"},
	{"id": 67, "pack_id": "pack_03", "pack_index": 22, "title": "Uçurum Rüzgarı", "mechanic": "Yatay rüzgar altında halat köprü koordinasyonu", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_22.tscn"},
	{"id": 68, "pack_id": "pack_03", "pack_index": 23, "title": "Güven Atlayışı", "mechanic": "Yaylanan halattan babanın omuzlarına iniş", "theme": "hanging_valleys", "scene": "res://scenes/levels/pack_03/Level_23.tscn"},
	# Bölüm 24–30: Gökyüzü Tapınağı (Büyük Ustalık ve Final)
	{"id": 69, "pack_id": "pack_03", "pack_index": 24, "title": "Tapınak Kapısı", "mechanic": "Hava akımı, türbin ve odak kristali sentezi", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_24.tscn"},
	{"id": 70, "pack_id": "pack_03", "pack_index": 25, "title": "Mercan Sütunlar", "mechanic": "Halat köprü ve kırılgan zemin sınavı", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_25.tscn"},
	{"id": 71, "pack_id": "pack_03", "pack_index": 26, "title": "Bulut Köprüsü", "mechanic": "Yükselen akım, gölge köprüsü ve türbin", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_26.tscn"},
	{"id": 72, "pack_id": "pack_03", "pack_index": 27, "title": "Rüzgarın Kalbi", "mechanic": "Çift türbin, halat fırlatma ve rüzgar siperi", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_27.tscn"},
	{"id": 73, "pack_id": "pack_03", "pack_index": 28, "title": "Sonsuz Ufuk", "mechanic": "Yankı çanı, hava akımı ve ağır taş dengesi", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_28.tscn"},
	{"id": 74, "pack_id": "pack_03", "pack_index": 29, "title": "Son Tırmanış", "mechanic": "Zirve öncesi tüm mekaniklerin büyük sınavı", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_29.tscn"},
	{"id": 75, "pack_id": "pack_03", "pack_index": 30, "title": "Rüzgarın Masalı", "mechanic": "Dev rüzgar çanı ve altın şafak — Yolculuk Finali", "theme": "sky_temple", "scene": "res://scenes/levels/pack_03/Level_30.tscn"},
]


const THEMES_EN := {
	"morning_mist": {"name": "Morning Mist", "range_label": "Levels 1–5"},
	"afternoon_gold": {"name": "Afternoon Gold", "range_label": "Levels 6–10"},
	"twilight": {"name": "Twilight", "range_label": "Levels 11–15"},
	"winter_wave": {"name": "Winter Wave", "range_label": "Levels 16–20"},
	"firefly_grove": {"name": "Firefly Grove", "range_label": "Levels 1–5"},
	"shadow_temple": {"name": "Shadow Temple", "range_label": "Levels 6–12"},
	"echo_valley": {"name": "Echo Valley", "range_label": "Levels 13–19"},
	"great_lighthouse": {"name": "Great Lighthouse", "range_label": "Levels 20–25"},
	"windy_terraces": {"name": "Windy Terraces", "range_label": "Levels 1–8"},
	"old_windmills": {"name": "Old Windmills", "range_label": "Levels 9–15"},
	"hanging_valleys": {"name": "Hanging Valleys", "range_label": "Levels 16–23"},
	"sky_temple": {"name": "Sky Temple", "range_label": "Levels 24–30"},
}

const LEVELS_EN := {
	1: {"title": "First Steps", "mechanic": "Character switching and pushing heavy stones"},
	2: {"title": "Small Passage", "mechanic": "Low hollow and pressure plate"},
	3: {"title": "Clearing the Way", "mechanic": "Pulling heavy stone, low passage, and mechanism"},
	4: {"title": "On My Shoulders", "mechanic": "Carrying daughter on shoulders to pull a high lever"},
	5: {"title": "Weight Balance", "mechanic": "Seesaw and lever weight balance"},
	6: {"title": "Thin Ice", "mechanic": "Floor breaks under Father; Daughter lowers bridge"},
	7: {"title": "Patient Steps", "mechanic": "Timed gates with Daughter's gentle walk"},
	8: {"title": "Double Pressure", "mechanic": "Father/stone for heavy plate, Daughter for light plate"},
	9: {"title": "Descent from Above", "mechanic": "Father catching Daughter from above onto his shoulders"},
	10: {"title": "Golden Hour Gate", "mechanic": "Synthesis of fragile floor, stone pushing, and shoulder carry"},
	11: {"title": "Against the Wind", "mechanic": "Father shielding Daughter from strong wind"},
	12: {"title": "Moving Elevator", "mechanic": "Pulley system balanced by Father and stone weight"},
	13: {"title": "Light in the Dark", "mechanic": "Father lighting the path for Daughter with his lantern"},
	14: {"title": "Two-Story Maze", "mechanic": "Father below, Daughter above opening the path together"},
	15: {"title": "Shadow and Wind", "mechanic": "Wind shielding and timed gate coordination"},
	16: {"title": "Slippery Ground", "mechanic": "Ice-sliding blocks and stopper wedge control"},
	17: {"title": "Chained Balance", "mechanic": "3-stage lever and fragile floor trial"},
	18: {"title": "Storm Shelter", "mechanic": "Stacking blocks as windbreakers and body shielding"},
	19: {"title": "Silent Echo", "mechanic": "Stepping on crystal pads to freeze ice bridges"},
	20: {"title": "Light at the Summit", "mechanic": "Multi-room finale combining all mechanics"},
	21: {"title": "First Spark", "mechanic": "Lighting the focus crystal with lantern light"},
	22: {"title": "Refracted Light", "mechanic": "Lighting two focus crystals in sequence"},
	23: {"title": "Reflection of Light", "mechanic": "Pushing stones and melting shadows with focus crystal"},
	24: {"title": "Low Crystal", "mechanic": "Opening a mechanism via hollow and shining lantern from outside"},
	25: {"title": "Grove Passage", "mechanic": "Synthesis of focus crystal and shoulder carry"},
	26: {"title": "Bridge of Darkness", "mechanic": "Shadow bridge that solidifies when light moves away"},
	27: {"title": "Hiding the Light", "mechanic": "Blocking lantern light with a stone to open the bridge"},
	28: {"title": "Two-Way Shadow", "mechanic": "Balance of focus crystal and shadow bridge"},
	29: {"title": "From Height to Shadow", "mechanic": "Landing from a shadow bridge onto Father's shoulders"},
	30: {"title": "Blind Trust", "mechanic": "Shadow bridge in the dark with Father waiting across"},
	31: {"title": "Temple Courtyard I", "mechanic": "Multi-tiered crystal and shadow bridge puzzle"},
	32: {"title": "Temple Courtyard II", "mechanic": "Dual shadow bridges and gate timing"},
	33: {"title": "Night Song", "mechanic": "Daughter lighting hidden steps with the echo chime"},
	34: {"title": "Timed Echoes I", "mechanic": "Pushing heavy stone across before the chime fades"},
	35: {"title": "Timed Echoes II", "mechanic": "Rhythmic transition between two echo chimes"},
	36: {"title": "Echo Bridge", "mechanic": "Harmony of hidden platforms and focus crystal"},
	37: {"title": "Storm and Lantern", "mechanic": "Wind shield and echo chime combination"},
	38: {"title": "Silent Temple I", "mechanic": "Echo chime and shadow bridge coordination"},
	39: {"title": "Silent Temple II", "mechanic": "Multiple echo chimes, shadow bridge, and low hollow"},
	40: {"title": "Tower Threshold", "mechanic": "First lighthouse climb and crystal lock"},
	41: {"title": "Spiral Steps", "mechanic": "Tower ascent with echo chime and shoulder carry"},
	42: {"title": "Shadow Stairs", "mechanic": "Synthesis of shield stones and shadow bridge"},
	43: {"title": "Heart of the Lighthouse", "mechanic": "Focus crystal, echo chime, and wind shield"},
	44: {"title": "Final Watch", "mechanic": "Trial of all Pack 1 and Pack 2 mechanics"},
	45: {"title": "Forgotten Lighthouse", "mechanic": "Daughter lights the wick, Father turns the wheel — Sunrise Finale"},
	46: {"title": "First Step to the Sky", "mechanic": "Daughter gliding upward in a vertical updraft"},
	47: {"title": "Light Wings", "mechanic": "Dual updrafts and high mechanism"},
	48: {"title": "Above the Clouds", "mechanic": "Gliding to the upper floor to lower Father's bridge"},
	49: {"title": "Wind Staircase", "mechanic": "Stepped updrafts and pressure plate"},
	50: {"title": "Terrace Passage", "mechanic": "Harmony of heavy stone and vertical updraft"},
	51: {"title": "Wind Shield & Current", "mechanic": "Father blocks crosswind while Daughter enters updraft"},
	52: {"title": "Drifting Seed", "mechanic": "Exiting a narrow hollow and leaping into an updraft"},
	53: {"title": "High Flight", "mechanic": "Multi-updraft climb to cloud terraces"},
	54: {"title": "Turning Blades", "mechanic": "Riding an updraft to activate a wind turbine"},
	55: {"title": "Sail Lock", "mechanic": "Opening a heavy stone gate with a wind turbine"},
	56: {"title": "Mill Wheel", "mechanic": "Turbine lifting a movable platform"},
	57: {"title": "Rhythms of the Wind", "mechanic": "Periodic updraft and turbine timing"},
	58: {"title": "Twin Sails", "mechanic": "Activating two turbines in sequence"},
	59: {"title": "High Tower", "mechanic": "Crosswind shield and turbine coordination"},
	60: {"title": "Two-Story Mill", "mechanic": "Daughter opens turbine above, Father carries load below"},
	61: {"title": "Taut Rope", "mechanic": "Pulling anchor stone to stretch tether bridge across"},
	62: {"title": "Anchor Balance", "mechanic": "Rope tension and mechanism activation"},
	63: {"title": "Valley Passage", "mechanic": "Combination of tether bridge and updraft"},
	64: {"title": "Swaying Horizon", "mechanic": "Timed crossing between two tether bridges"},
	65: {"title": "Springing Hope", "mechanic": "Releasing anchor stone to launch Daughter to high ledge"},
	66: {"title": "Hanging Bridges", "mechanic": "Rope launch and wind turbine activation"},
	67: {"title": "Chasm Wind", "mechanic": "Tether bridge coordination under crosswind"},
	68: {"title": "Leap of Trust", "mechanic": "Landing from a springing rope onto Father's shoulders"},
	69: {"title": "Temple Gate", "mechanic": "Synthesis of updraft, turbine, and focus crystal"},
	70: {"title": "Coral Pillars", "mechanic": "Trial of tether bridge and fragile floor"},
	71: {"title": "Cloud Bridge", "mechanic": "Updraft, shadow bridge, and turbine"},
	72: {"title": "Heart of the Wind", "mechanic": "Twin turbines, rope launch, and wind shield"},
	73: {"title": "Endless Horizon", "mechanic": "Echo chime, updraft, and heavy stone balance"},
	74: {"title": "Final Climb", "mechanic": "Grand trial of all mechanics before the summit"},
	75: {"title": "Tale of the Wind", "mechanic": "Giant wind chime and golden dawn — Journey Finale"},
}


static func get_level(level_id: int) -> Dictionary:
	for item in LEVELS:
		if int(item["id"]) == level_id:
			if L10n.is_tr():
				return item
			var en: Dictionary = LEVELS_EN.get(level_id, {})
			if en.is_empty():
				return item
			var copy: Dictionary = item.duplicate()
			copy["title"] = en.get("title", item.get("title", ""))
			copy["mechanic"] = en.get("mechanic", item.get("mechanic", ""))
			return copy
	return {}


static func get_total_levels() -> int:
	return LEVELS.size()


static func get_theme_info(theme_key: String) -> Dictionary:
	var base: Dictionary = THEMES.get(theme_key, THEMES["morning_mist"])
	if L10n.is_tr():
		return base
	var en: Dictionary = THEMES_EN.get(theme_key, {})
	if en.is_empty():
		return base
	var copy: Dictionary = base.duplicate()
	copy["name"] = en.get("name", base.get("name", ""))
	copy["range_label"] = en.get("range_label", base.get("range_label", ""))
	return copy
