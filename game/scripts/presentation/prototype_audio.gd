extends Node
# Original synthesized cue set and looping eight-note ambient pattern.
var sfx_enabled: bool = true
var music_enabled: bool = true
var cues: Dictionary = {}
var voice: AudioStreamPlayer
var music: AudioStreamPlayer
const RATE: int = 22050

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	voice = AudioStreamPlayer.new()
	voice.volume_db = -15
	add_child(voice)
	music = AudioStreamPlayer.new()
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
	cues["defeat"] = _tone(300.0,75.0,0.42)
	var notes := [220.0,329.63,440.0,392.0,261.63,392.0,523.25,329.63]
	var buffer := PackedByteArray()
	for f in notes:
		buffer.append_array(_samples(float(f),float(f),0.4))
	var song := AudioStreamWAV.new()
	song.format = AudioStreamWAV.FORMAT_16_BITS
	song.mix_rate = RATE
	song.data = buffer
	song.loop_mode = AudioStreamWAV.LOOP_FORWARD
	song.loop_begin = 0
	song.loop_end = buffer.size()/2
	music.stream = song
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

func cue(id: String) -> void:
	if sfx_enabled and is_instance_valid(voice) and cues.has(id):
		voice.stream = cues[id]
		voice.play()

func settings(sfx: bool, play_music: bool) -> void:
	sfx_enabled = sfx
	music_enabled = play_music
	if is_instance_valid(music):
		if play_music and not music.playing:
			music.play()
		elif not play_music:
			music.stop()
