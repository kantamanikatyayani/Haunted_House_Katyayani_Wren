extends ColorRect

@onready var material_override: ShaderMaterial = material as ShaderMaterial

func _process(delta: float) -> void:
	if material_override and GlobalInventory:
		var time_left = 999.0
		if "time_remaining" in GlobalInventory:
			time_left = GlobalInventory.time_remaining
		
		# Default state (no panic when above 10 seconds)
		var panic_factor = 0.0
		
		# When timer reaches 10 seconds or less, scale up the panic gradually
		if time_left <= 10.0:
			# Goes from 0.0 at 10s down to 1.0 when time hits 0s
			panic_factor = clamp(1.0 - (time_left / 10.0), 0.0, 1.0)
		
		# Smoothly intensify vignette intensity and opacity
		var target_intensity = 0.6 + (panic_factor * 1.5)
		var target_opacity = 0.7 + (panic_factor * 0.3)
		
		material_override.set_shader_parameter("vignette_intensity", target_intensity)
		material_override.set_shader_parameter("vignette_opacity", target_opacity)
