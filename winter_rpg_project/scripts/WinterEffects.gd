extends Node2D

# Winter effects variables
var snow_particles: GPUParticles2D
var wind_timer: Timer
var wind_direction := Vector2.RIGHT
var wind_strength := 0.0

func _ready():
	# Create snow particles
	snow_particles = GPUParticles2D.new()
	snow_particles.name = "SnowParticles"
	snow_particles.emitting = true
	snow_particles.amount = 200
	snow_particles.lifetime = 10.0
	snow_particles.speed_scale = 0.5
	snow_particles.scale = Vector2(0.5, 0.5)
	
	# Create particle material
	var material = ParticleProcessMaterial.new()
	material.direction = Vector3(0, 1, 0)  # Falling downward
	material.initial_velocity_min = 50.0
	material.initial_velocity_max = 100.0
	material.angular_velocity_min = -30.0
	material.angular_velocity_max = 30.0
	material.linear_acceleration_min = Vector3(10, 10, 0)
	material.linear_acceleration_max = Vector3(20, 20, 0)
	snow_particles.process_material = material
	
	# Create texture for snowflake
	var snow_texture = ImageTexture.new()
	var image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	for x in range(4):
		for y in range(4):
			image.set_pixel(x, y, Color.WHITE)
	snow_texture.create_from_image(image)
	snow_particles.texture = snow_texture
	
	add_child(snow_particles)
	
	# Set up wind timer
	wind_timer = Timer.new()
	wind_timer.wait_time = randf_range(5.0, 15.0)
	wind_timer.timeout.connect(_on_wind_timeout)
	add_child(wind_timer)
	wind_timer.start()

func _on_wind_timeout():
	# Change wind direction and strength periodically
	wind_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-0.2, 0.2)).normalized()
	wind_strength = randf_range(0.0, 50.0)
	
	# Update particle material to reflect wind
	var material = snow_particles.process_material as ParticleProcessMaterial
	if material:
		material.linear_acceleration_min = Vector3(wind_direction.x * wind_strength, 10, 0)
		material.linear_acceleration_max = Vector3(wind_direction.x * wind_strength, 20, 0)
	
	# Reset timer with new random time
	wind_timer.wait_time = randf_range(5.0, 15.0)
	wind_timer.start()

func _process(delta):
	# Add subtle movement to simulate wind gusts
	if snow_particles:
		var material = snow_particles.process_material as ParticleProcessMaterial
		if material:
			# Add small variations to wind
			var gust_x = sin(Time.get_ticks_msec() / 1000.0) * 10.0
			material.linear_acceleration_min.x = wind_direction.x * wind_strength + gust_x
			material.linear_acceleration_max.x = wind_direction.x * wind_strength + gust_x