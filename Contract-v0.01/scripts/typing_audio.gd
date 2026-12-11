extends RefCounted

static func create_stream() -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	var data = PackedByteArray()
	data.resize(44100)
	var rng = RandomNumberGenerator.new()
	rng.seed = 17
	for i in range(22050):
		var t = float(i) / 22050.0
		var phase = fmod(t, 0.083)
		var envelope = exp(-phase * 150.0) if phase < 0.045 else 0.0
		var sample = (rng.randf_range(-1, 1) * 0.6 + sin(t * 4200) * 0.4) * envelope * 0.22
		data.encode_s16(i * 2, int(sample * 32767))
	stream.data = data
	return stream
