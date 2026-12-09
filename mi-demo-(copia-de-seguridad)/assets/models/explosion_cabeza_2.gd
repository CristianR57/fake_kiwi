extends Node3D


func _ready() -> void:
	await get_tree().create_timer(1.0).timeout

	crear_destello()
	crear_fragmentos()
	crear_chispas()

	await get_tree().create_timer(1.5).timeout
	queue_free()


# DESTELLO INICIAL
func crear_destello() -> void:
	var flash := MeshInstance3D.new()

	var malla := SphereMesh.new()
	malla.radius = 0.2
	malla.height = 0.4
	flash.mesh = malla

	var material_flash := StandardMaterial3D.new()
	material_flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_flash.albedo_color = Color(1.0, 0.8, 0.3, 1.0)
	material_flash.emission_enabled = true
	material_flash.emission = Color(1.0, 0.35, 0.03)
	material_flash.emission_energy_multiplier = 4.0

	flash.material_override = material_flash
	add_child(flash)

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		flash, "scale", Vector3.ONE * 3.0, 0.15
	)
	tween.tween_property(
		material_flash, "albedo_color",
		Color(1.0, 0.3, 0.0, 0.0), 0.15
	)

	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.4, 0.05)
	luz.light_energy = 5.0
	luz.omni_range = 4.0
	add_child(luz)

	var tween_luz := create_tween()
	tween_luz.tween_property(
		luz, "light_energy", 0.0, 0.18
	)


# FRAGMENTOS DE LA EXPLOSION
func crear_fragmentos() -> void:
	var particulas := GPUParticles3D.new()

	particulas.amount = 28
	particulas.lifetime = 0.8
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.emitting = false

	var proceso := ParticleProcessMaterial.new()
	proceso.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	proceso.emission_sphere_radius = 0.12
	proceso.direction = Vector3.UP
	proceso.spread = 180.0
	proceso.initial_velocity_min = 2.5
	proceso.initial_velocity_max = 6.0
	proceso.gravity = Vector3(0, -9.8, 0)
	proceso.scale_min = 0.06
	proceso.scale_max = 0.16
	proceso.angular_velocity_min = -360.0
	proceso.angular_velocity_max = 360.0

	particulas.process_material = proceso

	var cubo := BoxMesh.new()
	cubo.size = Vector3.ONE

	var material_fragmento := StandardMaterial3D.new()
	material_fragmento.albedo_color = Color(0.95, 0.12, 0.025)
	material_fragmento.metallic = 0.0
	material_fragmento.roughness = 0.8
	cubo.material = material_fragmento

	particulas.draw_pass_1 = cubo

	add_child(particulas)
	particulas.emitting = true


# CHISPAS BRILLANTES
func crear_chispas() -> void:
	var particulas := GPUParticles3D.new()

	particulas.amount = 45
	particulas.lifetime = 0.45
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.emitting = false

	var proceso := ParticleProcessMaterial.new()
	proceso.direction = Vector3.UP
	proceso.spread = 180.0
	proceso.initial_velocity_min = 3.0
	proceso.initial_velocity_max = 8.0
	proceso.gravity = Vector3(0, -3.0, 0)
	proceso.scale_min = 0.025
	proceso.scale_max = 0.06

	particulas.process_material = proceso

	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 6
	esfera.rings = 3

	var material_chispa := StandardMaterial3D.new()
	material_chispa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_chispa.albedo_color = Color(1.0, 0.75, 0.15)
	material_chispa.emission_enabled = true
	material_chispa.emission = Color(1.0, 0.35, 0.03)
	material_chispa.emission_energy_multiplier = 3.0
	esfera.material = material_chispa

	particulas.draw_pass_1 = esfera

	add_child(particulas)
	particulas.emitting = true
