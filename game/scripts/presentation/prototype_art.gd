extends RefCounted
# Original vector sprites built locally, with no external art or copied characters.
const BOSS_SILHOUETTES := {
	"spread":"M4 44L28 31 38 9 53 26 64 3 75 26 90 9 100 31 124 44 114 83 96 86 83 114 64 125 45 114 32 86 14 83Z",
	"arc":"M3 82L23 48 6 19 40 32 49 20 64 39 79 20 88 32 122 19 105 48 125 82 101 73 112 115 80 104 64 91 48 104 16 115 27 73Z",
	"split":"M8 54L21 29 39 34 49 10 64 19 79 10 89 34 107 29 120 54 115 93 96 118 74 110 64 125 54 110 32 118 13 93Z",
	"summon":"M6 97L16 61 6 37 33 41 39 18 64 4 89 18 95 41 122 37 112 61 122 97 98 83 92 111 64 123 36 111 30 83Z",
	"ice":"M5 71L26 53 19 20 48 33 64 4 80 33 109 20 102 53 123 71 103 97 94 120 64 105 34 120 25 97Z",
	"freeze":"M5 30L29 41 43 26 45 9 64 22 83 9 85 26 99 41 123 30 113 81 91 113 64 122 37 113 15 81Z",
	"mechanical":"M4 61L4 31 29 31 40 15 88 15 99 31 124 31 124 61 110 68 110 96 93 96 81 117 47 117 35 96 18 96 18 68Z",
	"labyrinth":"M64 3L78 25 101 12 101 38 124 44 111 65 124 86 101 92 101 117 78 105 64 126 50 105 27 117 27 92 4 86 17 65 4 44 27 38 27 12 50 25Z"
}
const BOSS_MARKS := ["M23 53L45 47M83 47L105 53M64 24V42","M22 69Q24 88 41 89M106 69Q104 88 87 89","M64 25L56 48 68 66 60 91","M43 38Q64 16 85 38M43 91Q64 111 85 91","M64 31V96M43 54L85 76M85 54L43 76","M36 60Q64 40 92 60M39 79Q64 97 89 79","M17 45H42V76H21M111 45H86V76H107","M64 36L88 65 64 94 40 65Z"]

static func boss_shape(pattern: String,color: String) -> String:
	var shape:=str(BOSS_SILHOUETTES.get(pattern,BOSS_SILHOUETTES["spread"]))
	var mark:=str(BOSS_MARKS[maxi(0,BOSS_SILHOUETTES.keys().find(pattern))])
	return '<path d="'+shape+'" fill="'+color+'" stroke="#f5dcba" stroke-width="3" stroke-linejoin="round"/><path d="M20 60L40 43 64 52 88 43 108 60 98 86 64 112 30 86Z" fill="#21273e" stroke="'+color+'" stroke-width="3"/><path d="M34 64L57 68 50 80 36 75M94 64L71 68 78 80 92 75" fill="#fff1b0"/><path d="'+mark+'" fill="none" stroke="#fff3d4" stroke-width="3" stroke-linecap="round"/><path d="M56 93L64 86 72 93 64 102Z" fill="'+color+'"/>'

static func enemy_shape(kind: String,color: String,frame: int) -> String:
	var silhouettes := {
		"ice":"M10 58L34 40 32 15 56 32 64 6 73 32 96 15 94 40 118 58 94 107 64 121 34 107Z",
		"toxic":"M8 73Q17 38 38 39Q38 8 67 19Q92 16 95 42Q121 50 119 94L95 116 72 107 51 120 22 103Z",
		"shadow":"M8 26L42 43 64 20 86 43 120 26 104 88 83 99 64 123 45 99 24 88Z",
		"fire":"M10 87L28 50 20 27 49 40 65 7 75 40 108 24 98 54 119 88 88 117 43 117Z",
		"bomb":"M4 34L32 43 59 27 67 9 79 26 97 43 124 34 110 81 91 75 84 105 64 120 44 105 37 75 18 81Z",
		"armored":"M10 50L22 22 45 26 64 13 83 26 106 22 118 50 113 92 87 120 41 120 15 92Z",
		"fragment":"M8 57L37 22 64 35 91 22 120 57 110 90 64 122 18 90Z",
		"lantern":"M12 43L45 35 64 8 83 35 116 43 103 83 83 98 64 122 45 98 25 83Z"
	}
	if kind=="chest":
		return '<path d="M13 48Q14 25 35 22H93Q114 25 115 48V96L99 109H29L13 96Z" fill="#56353b" stroke="#eec47a" stroke-width="6"/><path d="M14 55H114M36 26V105M91 26V105" stroke="#eec47a" stroke-width="7"/><rect x="53" y="48" width="22" height="29" rx="4" fill="#fff0b4"/>'
	var shape:=str(silhouettes.get(kind,"M11 60L28 20 47 35 64 12 81 35 100 20 117 60 100 108 64 119 28 108Z"))
	var lift: int = [0, 8, 14, 6][posmod(frame, 4)]
	var fins := '<path d="M34 68Q9 %d 4 %dQ6 80 32 84M94 68Q119 %d 124 %dQ122 80 96 84" fill="#7e558d" stroke="#392c52" stroke-width="4"/>' % [38-lift,48-lift,38-lift,48-lift]
	return fins + '<path d="'+shape+'" fill="url(#shade)" stroke="#302740" stroke-width="3"/><path d="M28 52L55 60 49 75 31 71M100 52L73 60 79 75 97 71" fill="#fff0b1"/><circle cx="44" cy="64" r="5" fill="#282134"/><circle cx="85" cy="64" r="5" fill="#282134"/><path d="M44 94Q64 74 84 94Q64 107 44 94Z" fill="#32203b"/><path d="M47 91L55 87 57 94M72 94L74 87 81 91" fill="#fff1cf"/>'

static func animal_shape(kind: String, color: String, frame: int) -> String:
	var ears := {
		"mouse":'<circle cx="35" cy="37" r="19"/><circle cx="93" cy="37" r="19"/>',
		"cat":'<path d="M28 49L28 17 53 37M100 49L100 17 75 37"/>',
		"dog":'<path d="M40 29Q8 22 12 76Q31 87 42 55M88 29Q120 22 116 76Q97 87 86 55"/>',
		"bird":'<path d="M38 53L7 42 20 75 46 84M90 53L121 42 108 75 82 84"/>',
		"capybara":'<circle cx="37" cy="32" r="10"/><circle cx="91" cy="32" r="10"/>',
		"capybara_sleep":'<circle cx="37" cy="32" r="10"/><circle cx="91" cy="32" r="10"/>'
	}
	var lift: int = [0, 9, 17, 9][posmod(frame, 4)]
	var shapes := '<path d="M78 90Q111 106 105 %d" fill="none" stroke="%s" stroke-width="7" stroke-linecap="round"/>' % [102 + lift, color]
	shapes += '<path d="M48 76L12 %d 26 %d 53 99M80 76L116 %d 102 %d 75 99" fill="#D6F1E9" stroke="#377380" stroke-width="3"/>' % [57-lift,95-lift,57-lift,95-lift]
	shapes += '<g fill="'+color+'" stroke="#293D52" stroke-width="4">'+str(ears[kind])
	shapes += '<ellipse cx="64" cy="81" rx="30" ry="34"/><rect x="32" y="35" width="64" height="60" rx="26"/></g>'
	shapes += '<ellipse cx="64" cy="90" rx="20" ry="19" fill="#F5DCB0"/>'
	if kind=="capybara_sleep":
		shapes += '<path d="M43 61Q49 66 55 61M73 61Q79 66 85 61" fill="none" stroke="#293D52" stroke-width="4" stroke-linecap="round"/>'
	else:
		shapes += '<circle cx="49" cy="61" r="4" fill="#293D52"/><circle cx="79" cy="61" r="4" fill="#293D52"/>'
	shapes += '<path d="M58 70H70L64 77Z" fill="#293D52"/>' if kind!="bird" else '<path d="M56 70H72L64 81Z" fill="#FFC95C"/>'
	return shapes

static func texture(kind: String, tint: Color, frame: int = 0, raster_scale: int = 1) -> Texture2D:
	var c := "#"+tint.to_html(false)
	var body := ""
	match kind:
		"fairy","mentor","treasurer","scout","echo":
			body = '<path d="M47 56 Q6 5 4 38 Q0 67 42 78 M81 56 Q122 5 124 38 Q128 67 86 78" fill="'+c+'" fill-opacity=".6" stroke="#d4fff5" stroke-width="3"/><path d="M47 74 Q4 76 23 105 L57 90 M81 74 Q124 76 105 105 L71 90" fill="'+c+'" stroke="#c9e6ff" stroke-width="2"/>'
		"mech","steampunk","spectrum":
			body = '<path d="M52 46 L10 30 L3 70 L42 83 L50 69 M76 46 L118 30 L125 70 L86 83 L78 69" fill="#243b57" stroke="'+c+'" stroke-width="4"/><path d="M12 56 L12 87 M116 56 L116 87" stroke="#fff2bd" stroke-width="7" stroke-linecap="round"/>'
		_:
			body = '<path d="M50 58 L7 24 L18 82 L49 94 M78 58 L121 24 L110 82 L79 94" fill="'+c+'" stroke="#e9c7ff" stroke-width="3"/><path d="M19 48 L40 75 M109 48 L88 75" stroke="#fff" stroke-opacity=".5" stroke-width="3"/>'
	if kind == "pet":
		body = '<path d="M50 60 L8 22 L19 81 L53 91 M78 60 L120 22 L109 81 L75 91" fill="'+c+'" stroke="#f9f5e9" stroke-width="3"/><ellipse cx="64" cy="65" rx="29" ry="35" fill="'+c+'" stroke="#172946" stroke-width="4"/><path d="M48 35 L38 12 L60 30 M80 35 L90 12 L68 30" fill="#f2daaa"/><circle cx="54" cy="61" r="5" fill="#152136"/><circle cx="74" cy="61" r="5" fill="#152136"/>'
	elif kind in ["mouse","cat","dog","bird","capybara","capybara_sleep"]:
		body = animal_shape(kind,c,frame)
	elif kind == "boss":
		body = '<path d="M7 58 L5 36 L26 42 L32 15 L50 29 L64 5 L78 29 L96 15 L102 42 L123 36 L121 58 L113 90 L92 110 L64 122 L36 110 L15 90 Z" fill="'+c+'" stroke="#f2d9b5" stroke-width="3"/><path d="M15 58 L43 40 L64 54 L85 40 L113 58 L100 91 L64 114 L28 91 Z" fill="#283047" stroke="'+c+'" stroke-width="2"/><path d="M23 62 L49 68 L43 82 L24 77 M105 62 L79 68 L85 82 L104 77" fill="#fff1a6"/><path d="M47 94 L64 83 L81 94 L64 109 Z" fill="#ffcf80"/><path d="M10 48 L32 51 M118 48 L96 51 M64 11 L64 37" stroke="#fff2c9" stroke-width="3" stroke-linecap="round"/>'
	elif kind == "enemy":
		body = '<path d="M11 60 L28 20 L47 35 L64 12 L81 35 L100 20 L117 60 L100 108 L64 119 L28 108 Z" fill="'+c+'" stroke="#f4d6ed" stroke-width="3"/><path d="M32 58 L53 64 L49 76 L31 71 M96 58 L75 64 L79 76 L97 71" fill="#192437"/><circle cx="64" cy="90" r="11" fill="#ffdb9a"/><path d="M22 46 L64 29 L106 46" fill="none" stroke="#ffffff" stroke-opacity=".45" stroke-width="5"/>'
	else:
		var wing: float = [1.0, 0.89, 0.76, 0.89][posmod(frame, 4)]
		body = '<g transform="translate(64 0) scale(%s 1) translate(-64 0)">%s</g>' % [wing, body]
		body += '<path d="M48 69 Q37 86 35 102 L64 111 L93 102 Q91 85 80 69 Z" fill="'+c+'" stroke="#223b58" stroke-width="3"/><path d="M45 42 Q45 18 64 18 Q83 18 83 42 L78 69 L50 69 Z" fill="#19283f" stroke="'+c+'" stroke-width="3"/><ellipse cx="64" cy="45" rx="18" ry="20" fill="#f4d2bd"/><path d="M44 42 Q42 15 66 15 Q91 20 84 47 L73 31 L55 45 Z" fill="'+c+'"/><path d="M53 46 L59 46 M69 46 L75 46" stroke="#273347" stroke-width="3" stroke-linecap="round"/><path d="M58 77 L70 77 L64 88 Z" fill="#fff4c9"/>'
	if kind.begins_with("boss_"):
		body=boss_shape(kind.trim_prefix("boss_"),c)
	elif kind.begins_with("enemy_"):
		body=enemy_shape(kind.trim_prefix("enemy_"),c,frame)
	elif kind=="coin":
		body='<circle cx="64" cy="64" r="60" fill="'+c+'" fill-opacity=".18"/><ellipse cx="64" cy="64" rx="54" ry="52" fill="'+c+'"/><ellipse cx="64" cy="64" rx="45" ry="43" fill="none" stroke="#fff0ae" stroke-width="5"/><path d="M64 34V94" stroke="#fff0ae" stroke-width="10" stroke-linecap="round"/>'
	elif kind=="egg":
		body='<path d="M64 10C87 10 108 51 108 80C108 105 90 119 64 119C38 119 20 105 20 80C20 51 43 10 64 10Z" fill="'+c+'" stroke="#fff1ba" stroke-width="4"/><path d="M51 47L69 53 59 66 76 75 69 92" fill="none" stroke="#765d81" stroke-width="4"/><circle cx="44" cy="76" r="7" fill="#fff2c9"/><circle cx="80" cy="36" r="5" fill="#fff2c9"/>'
	var shade := '<linearGradient id="shade" x2=".18" y2="1"><stop stop-color="#%s"/><stop offset=".48" stop-color="%s"/><stop offset="1" stop-color="#%s"/></linearGradient>' % [tint.lightened(0.43).to_html(false), c, tint.darkened(0.39).to_html(false)]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><defs>'+shade+'</defs>'+body+'</svg>'
	var im := Image.new()
	if im.load_svg_from_string(svg, float(raster_scale)) != OK:
		return null
	return ImageTexture.create_from_image(im)
