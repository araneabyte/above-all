extends RefCounted
# Original vector sprites built locally, with no external art or copied characters.
static func texture(kind: String, tint: Color, frame: int = 0) -> Texture2D:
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
	elif kind == "boss":
		body = '<path d="M7 58 L5 36 L26 42 L32 15 L50 29 L64 5 L78 29 L96 15 L102 42 L123 36 L121 58 L113 90 L92 110 L64 122 L36 110 L15 90 Z" fill="'+c+'" stroke="#f2d9b5" stroke-width="3"/><path d="M15 58 L43 40 L64 54 L85 40 L113 58 L100 91 L64 114 L28 91 Z" fill="#283047" stroke="'+c+'" stroke-width="2"/><path d="M23 62 L49 68 L43 82 L24 77 M105 62 L79 68 L85 82 L104 77" fill="#fff1a6"/><path d="M47 94 L64 83 L81 94 L64 109 Z" fill="#ffcf80"/><path d="M10 48 L32 51 M118 48 L96 51 M64 11 L64 37" stroke="#fff2c9" stroke-width="3" stroke-linecap="round"/>'
	elif kind == "enemy":
		body = '<path d="M11 60 L28 20 L47 35 L64 12 L81 35 L100 20 L117 60 L100 108 L64 119 L28 108 Z" fill="'+c+'" stroke="#f4d6ed" stroke-width="3"/><path d="M32 58 L53 64 L49 76 L31 71 M96 58 L75 64 L79 76 L97 71" fill="#192437"/><circle cx="64" cy="90" r="11" fill="#ffdb9a"/><path d="M22 46 L64 29 L106 46" fill="none" stroke="#ffffff" stroke-opacity=".45" stroke-width="5"/>'
	else:
		body += '<path d="M48 69 Q37 86 35 102 L64 111 L93 102 Q91 85 80 69 Z" fill="'+c+'" stroke="#223b58" stroke-width="3"/><path d="M45 42 Q45 18 64 18 Q83 18 83 42 L78 69 L50 69 Z" fill="#19283f" stroke="'+c+'" stroke-width="3"/><ellipse cx="64" cy="45" rx="18" ry="20" fill="#f4d2bd"/><path d="M44 42 Q42 15 66 15 Q91 20 84 47 L73 31 L55 45 Z" fill="'+c+'"/><path d="M53 46 L59 46 M69 46 L75 46" stroke="#273347" stroke-width="3" stroke-linecap="round"/><path d="M58 77 L70 77 L64 88 Z" fill="#fff4c9"/>'
	var squash := [1.0,0.90,0.81,0.90]
	var scale_x: float=1.0 if kind=="boss" else lerpf(1.0,float(squash[posmod(frame,4)]),0.45)
	var transform := "translate(64 0) scale(%.2f 1) translate(-64 0)" % scale_x
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><g transform="'+transform+'">'+body+'</g></svg>'
	var im := Image.new()
	if im.load_svg_from_string(svg) != OK:
		return null
	return ImageTexture.create_from_image(im)
