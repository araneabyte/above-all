extends Node
# Original synthesized cue set and looping eight-note ambient pattern.
var sfx_enabled: bool = true
var music_enabled: bool = true
var cues: Dictionary = {}
var voice: AudioStreamPlayer
var coin_voice: AudioStreamPlayer
var impact_voice: AudioStreamPlayer
var coin_at: int=-1000
var impact_at: int=-1000
var music: AudioStreamPlayer
var music_fade: Tween
var current_scene: String="home"
var tracks: Dictionary={}
const THEMES := {
	"home":[[220.0,329.63,440.0,392.0,261.63,392.0,523.25,329.63],0.46],
	"flight":[[220.0,277.18,329.63,277.18,196.0,246.94,293.66,329.63],0.33],
	"boss":[[110.0,110.0,130.81,146.83,103.83,110.0,164.81,130.81],0.24],
	"rush":[[293.66,369.99,440.0,587.33,440.0,369.99,329.63,440.0],0.17]
}
const RATE: int = 22050
const MUSIC_BUS := &"Flight Music"
const EFFECTS_BUS := &"Flight Effects"

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for bus in [MUSIC_BUS,EFFECTS_BUS]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	voice = AudioStreamPlayer.new()
	voice.bus=EFFECTS_BUS
	voice.volume_db = -15
	add_child(voice)
	coin_voice=AudioStreamPlayer.new()
	coin_voice.bus=EFFECTS_BUS
	coin_voice.volume_db=-19
	add_child(coin_voice)
	impact_voice=AudioStreamPlayer.new()
	impact_voice.bus=EFFECTS_BUS
	impact_voice.volume_db=-22
	add_child(impact_voice)
	music = AudioStreamPlayer.new()
	music.bus=MUSIC_BUS
	music.volume_db = -25
	add_child(music)
	cues["coin"] = _tone(720.0,1100.0,0.09)
	cues["hit"] = _tone(220.0,100.0,0.055)
	cues["boss"] = _tone(155.0,70.0,0.5)
	cues["arrival"] = _tone(110.0,240.0,0.30)
	cues["phase"] = _tone(220.0,95.0,0.28)
	cues["victory"] = _tone(440.0,880.0,0.55)
	cues["rush"] = _tone(180.0,920.0,0.45)
	cues["blast"] = _tone(520.0,140.0,0.42)
	cues["boost"] = _tone(480.0,960.0,0.18)
	cues["boost_attack"]=_tone(523.25,784.0,0.17)
	cues["boost_multi"]=_tone(440.0,1046.5,0.21)
	cues["boost_magnet"]=_tone(660.0,330.0,0.32)
	cues["boost_slow"]=_tone(880.0,220.0,0.30)
	cues["boost_shield"]=_tone(349.2,698.4,0.28)
	cues["boost_energy"]=_tone(330.0,990.0,0.26)
	cues["defeat"] = _tone(300.0,75.0,0.42)
	cues["meteor"] = _tone(830.0,380.0,0.25)
	cues["companion"] = _tone(540.0, 810.0, 0.14)
	cues["fruit_open"] = _tone(250.0, 460.0, 0.28)
	cues["hatch"] = _tone(392.0,1046.5,0.48)
	cues["evolve"] = _tone(261.6,784.0,0.65)
	# Synthesize all four short tracks before entering flight, not on a boss/rush transition.
	for scene in THEMES:
		_track(str(scene))
	music.stream=_track(current_scene)
	if music_enabled:
		music.play()

func _track(scene: String) -> AudioStreamWAV:
	if tracks.has(scene):
		return tracks[scene]
	var data: Array=THEMES[scene]
	var buffer:=PackedByteArray()
	for note in data[0]:
		buffer.append_array(_samples(float(note),float(note)*1.002,float(data[1])))
	var song:=AudioStreamWAV.new()
	song.format=AudioStreamWAV.FORMAT_16_BITS
	song.mix_rate=RATE
	# Keep a copy of the first PCM frame at the loop boundary. Godot's WAV
	# mixer can decode the endpoint inclusively (godotengine/godot#119778).
	# The guard frame preserves the musical loop length and prevents a read
	# past the allocated buffer at the wrap point.
	@warning_ignore("integer_division")
	var loop_frames: int=buffer.size()/2
	buffer.append_array(buffer.slice(0,2))
	song.data=buffer
	song.loop_begin=0
	song.loop_end=loop_frames
	song.loop_mode=AudioStreamWAV.LOOP_FORWARD
	tracks[scene]=song
	return song

func set_scene(scene: String) -> void:
	if scene==current_scene:
		return
	current_scene=scene
	if not is_instance_valid(music) or not music_enabled:
		return
	if music_fade!=null and music_fade.is_valid():
		music_fade.kill()
	music_fade=create_tween()
	music_fade.tween_property(music,"volume_db",-50.0,0.20)
	music_fade.tween_callback(_switch_track)
	music_fade.tween_property(music,"volume_db",-25.0,0.28)

func _switch_track() -> void:
	music.stream=_track(current_scene)
	if music_enabled:
		music.play()

func _samples(from_hz: float, to_hz: float, length: float) -> PackedByteArray:
	var size := maxi(1,roundi(length*RATE))
	var bytes := PackedByteArray()
	bytes.resize(size*2)
	var phase := 0.0
	for i in range(size):
		var t := float(i)/float(size)
		phase += TAU*lerpf(from_hz,to_hz,t)/RATE
		var envelope := minf(t*20.0,1.0)*pow(1.0-t,2)
		var sample := roundi((sin(phase)+sin(phase*2.0)*0.18)*envelope*9000.0)
		bytes.encode_s16(i*2,sample)
	return bytes

func _tone(from_hz: float, to_hz: float, length: float) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = _samples(from_hz,to_hz,length)
	return wav

func cue(id: String,fallback: String="") -> void:
	if not sfx_enabled or not is_instance_valid(voice):
		return
	var clip: AudioStream=cues.get(id,cues.get(fallback))
	if clip==null:
		return
	var now:=Time.get_ticks_msec()
	var channel:=voice
	if id=="coin":
		if now-coin_at<85:
			return
		coin_at=now
		channel=coin_voice
	elif id=="hit":
		if now-impact_at<75:
			return
		impact_at=now
		channel=impact_voice
	channel.stream=clip
	channel.play()

func _exit_tree() -> void:
	if music_fade!=null and music_fade.is_valid():
		music_fade.kill()
	music_fade=null
	for channel in [voice,coin_voice,impact_voice,music]:
		if is_instance_valid(channel):
			channel.stop()
			channel.stream=null
	cues.clear()
	tracks.clear()

func settings(sfx: bool, play_music: bool) -> void:
	sfx_enabled = sfx
	music_enabled = play_music
	if not sfx:
		for channel in [voice,coin_voice,impact_voice]:
			if is_instance_valid(channel):
				channel.stop()
	if is_instance_valid(music):
		if play_music and not music.playing:
			music.volume_db=-25
			_switch_track()
		elif not play_music:
			if music_fade!=null and music_fade.is_valid():
				music_fade.kill()
			music.stop()

func volumes(master: int, songs: int, effects: int) -> void:
	if is_instance_valid(music):
		_set_volume(0,master)
		_set_volume(AudioServer.get_bus_index(MUSIC_BUS),songs)
		_set_volume(AudioServer.get_bus_index(EFFECTS_BUS),effects)

func _set_volume(index: int,value: int) -> void:
	AudioServer.set_bus_mute(index,value==0)
	AudioServer.set_bus_volume_db(index,linear_to_db(maxi(1,value)/100.0))
