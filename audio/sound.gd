extends Node
var samples: Array[AudioStreamWAV] = []
var pool: Array[AudioStreamPlayer] = []
var cursor := 0
func _ready() -> void:
	if AudioServer.get_bus_index("Effects")<0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,"Effects")
	for i in 5:
		var player := AudioStreamPlayer.new()
		player.bus = "Effects"
		add_child(player)
		pool.append(player)
	var rng := RandomNumberGenerator.new()
	rng.seed = 251
	for n in 4:
		var sample := AudioStreamWAV.new()
		sample.mix_rate = 22050
		sample.format = AudioStreamWAV.FORMAT_16_BITS
		var bytes := PackedByteArray()
		bytes.resize(12000)
		var noise := 0.0
		for i in 6000:
			var t := i/22050.0
			noise = lerpf(noise,rng.randf_range(-1,1),.16)
			var value := 0.0
			match n:
				0: value = noise*sin(PI*i/6000.0)*exp(-4*t)
				1: value = (noise+sin(t*670)*.41)*exp(-23*t)
				2: value = (sin(13750*t)+sin(18260*t))*.21*exp(-16*t)+noise*exp(-70*t)
				3: value = sin(1430*t)*exp(-60*t)*.44
			bytes.encode_s16(i*2,int(value*14000))
		sample.data = bytes
		samples.append(sample)

func play(id: int) -> void:
	if DisplayServer.get_name()=="headless":
		return
	pool[cursor].stream = samples[id]
	pool[cursor].play()
	cursor = (cursor+1)%pool.size()
