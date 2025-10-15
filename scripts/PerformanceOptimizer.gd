extends Node
class_name PerformanceOptimizer

## Performance Optimization System for Dungeon Crawler Carl
## Monitors performance and applies optimizations automatically

signal performance_warning(category: String, message: String)
signal optimization_applied(optimization: String, improvement: Dictionary)
signal frame_rate_changed(old_fps: float, new_fps: float)

enum PerformanceCategory {
	RENDERING,
	MEMORY,
	PROCESSING,
	AUDIO,
	IO,
	UI
}

var monitoring_enabled := true
var auto_optimization := true
var performance_data: Dictionary = {}
var optimization_history: Array[Dictionary] = []
var frame_rate_samples: Array[float] = []
var memory_samples: Array[int] = []

# Performance thresholds
var thresholds := {
	"min_fps": 30,
	"warning_fps": 45,
	"max_memory_mb": 512,
	"warning_memory_mb": 400,
	"max_frame_time_ms": 33.33,  # 30 FPS
	"warning_frame_time_ms": 22.22  # 45 FPS
}

# Optimization settings
var optimizations := {
	"reduce_particle_count": false,
	"lower_texture_quality": false,
	"disable_vsync": false,
	"reduce_audio_quality": false,
	"simplify_ui_effects": false,
	"limit_concurrent_sounds": false,
	"optimize_floor_generation": false,
	"cache_combat_calculations": false
}

# Performance monitoring
var monitoring_timer: Timer
var sample_interval := 1.0
var max_samples := 60

func _ready() -> void:
	_setup_monitoring()
	_initialize_performance_data()
	print("Performance Optimizer initialized")

func _setup_monitoring() -> void:
	"""Set up performance monitoring timer"""
	monitoring_timer = Timer.new()
	monitoring_timer.wait_time = sample_interval
	monitoring_timer.timeout.connect(_collect_performance_sample)
	add_child(monitoring_timer)
	
	if monitoring_enabled:
		monitoring_timer.start()

func _initialize_performance_data() -> void:
	"""Initialize performance tracking data"""
	performance_data = {
		"current_fps": 0.0,
		"average_fps": 0.0,
		"min_fps": 999.0,
		"max_fps": 0.0,
		"frame_time_ms": 0.0,
		"memory_usage_mb": 0.0,
		"peak_memory_mb": 0.0,
		"draw_calls": 0,
		"nodes_count": 0,
		"audio_sources": 0,
		"optimizations_active": 0
	}

func _collect_performance_sample() -> void:
	"""Collect performance metrics"""
	if not monitoring_enabled:
		return
	
	# Frame rate metrics
	var current_fps := Engine.get_frames_per_second()
	frame_rate_samples.append(current_fps)
	if frame_rate_samples.size() > max_samples:
		frame_rate_samples.pop_front()
	
	# Memory metrics  
	var memory_usage := OS.get_static_memory_usage_by_type()
	var total_memory := 0
	for type in memory_usage:
		total_memory += memory_usage[type]
	
	var memory_mb := total_memory / (1024 * 1024)
	memory_samples.append(memory_mb)
	if memory_samples.size() > max_samples:
		memory_samples.pop_front()
	
	# Update performance data
	_update_performance_data(current_fps, memory_mb)
	
	# Check for performance issues
	_check_performance_thresholds()
	
	# Apply automatic optimizations if needed
	if auto_optimization:
		_evaluate_auto_optimizations()

func _update_performance_data(fps: float, memory_mb: float) -> void:
	"""Update current performance metrics"""
	var old_fps := performance_data.get("current_fps", 0.0)
	performance_data["current_fps"] = fps
	
	# Calculate average FPS
	if frame_rate_samples.size() > 0:
		var fps_sum := 0.0
		for sample in frame_rate_samples:
			fps_sum += sample
		performance_data["average_fps"] = fps_sum / frame_rate_samples.size()
	
	# Track FPS extremes
	performance_data["min_fps"] = min(performance_data.get("min_fps", 999.0), fps)
	performance_data["max_fps"] = max(performance_data.get("max_fps", 0.0), fps)
	
	# Frame time
	performance_data["frame_time_ms"] = (1.0 / fps) * 1000.0 if fps > 0 else 999.0
	
	# Memory metrics
	performance_data["memory_usage_mb"] = memory_mb
	performance_data["peak_memory_mb"] = max(performance_data.get("peak_memory_mb", 0.0), memory_mb)
	
	# Scene complexity metrics
	performance_data["nodes_count"] = get_tree().get_node_count()
	
	# Count active optimizations
	var active_optimizations := 0
	for opt in optimizations:
		if optimizations[opt]:
			active_optimizations += 1
	performance_data["optimizations_active"] = active_optimizations
	
	# Emit FPS change signal if significant change
	if abs(fps - old_fps) > 5.0:
		frame_rate_changed.emit(old_fps, fps)

func _check_performance_thresholds() -> void:
	"""Check performance against thresholds and emit warnings"""
	var current_fps := performance_data.get("current_fps", 0.0)
	var memory_mb := performance_data.get("memory_usage_mb", 0.0)
	var frame_time := performance_data.get("frame_time_ms", 0.0)
	
	# FPS warnings
	if current_fps < thresholds["min_fps"]:
		performance_warning.emit("FPS", "Frame rate critically low: %.1f FPS" % current_fps)
	elif current_fps < thresholds["warning_fps"]:
		performance_warning.emit("FPS", "Frame rate warning: %.1f FPS" % current_fps)
	
	# Memory warnings
	if memory_mb > thresholds["max_memory_mb"]:
		performance_warning.emit("MEMORY", "Memory usage critical: %.1f MB" % memory_mb)
	elif memory_mb > thresholds["warning_memory_mb"]:
		performance_warning.emit("MEMORY", "Memory usage warning: %.1f MB" % memory_mb)
	
	# Frame time warnings
	if frame_time > thresholds["max_frame_time_ms"]:
		performance_warning.emit("FRAME_TIME", "Frame time critical: %.2f ms" % frame_time)

func _evaluate_auto_optimizations() -> void:
	"""Evaluate and apply automatic optimizations"""
	var current_fps := performance_data.get("current_fps", 60.0)
	var memory_mb := performance_data.get("memory_usage_mb", 0.0)
	
	# Apply optimizations based on performance issues
	if current_fps < thresholds["min_fps"]:
		_apply_aggressive_optimizations()
	elif current_fps < thresholds["warning_fps"]:
		_apply_moderate_optimizations()
	
	if memory_mb > thresholds["max_memory_mb"]:
		_apply_memory_optimizations()

func _apply_moderate_optimizations() -> void:
	"""Apply moderate performance optimizations"""
	var applied := []
	
	# Reduce particle effects
	if not optimizations["reduce_particle_count"]:
		optimizations["reduce_particle_count"] = true
		_optimize_particle_systems(0.7)  # Reduce to 70%
		applied.append("Reduced particle count")
	
	# Optimize UI effects
	if not optimizations["simplify_ui_effects"]:
		optimizations["simplify_ui_effects"] = true
		_optimize_ui_effects(false)  # Disable fancy effects
		applied.append("Simplified UI effects")
	
	# Limit concurrent audio
	if not optimizations["limit_concurrent_sounds"]:
		optimizations["limit_concurrent_sounds"] = true
		_limit_audio_sources(8)
		applied.append("Limited concurrent audio sources")
	
	if not applied.is_empty():
		var improvement := _measure_improvement_after_delay()
		optimization_applied.emit("Moderate optimization", {
			"applied": applied,
			"improvement": improvement
		})

func _apply_aggressive_optimizations() -> void:
	"""Apply aggressive performance optimizations"""
	var applied := []
	
	# All moderate optimizations first
	_apply_moderate_optimizations()
	
	# Disable VSync if enabled
	if not optimizations["disable_vsync"]:
		optimizations["disable_vsync"] = true
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		applied.append("Disabled VSync")
	
	# Lower texture quality
	if not optimizations["lower_texture_quality"]:
		optimizations["lower_texture_quality"] = true
		_reduce_texture_quality()
		applied.append("Reduced texture quality")
	
	# Optimize floor generation
	if not optimizations["optimize_floor_generation"]:
		optimizations["optimize_floor_generation"] = true
		_optimize_floor_generation()
		applied.append("Optimized floor generation")
	
	# Cache combat calculations
	if not optimizations["cache_combat_calculations"]:
		optimizations["cache_combat_calculations"] = true
		_enable_combat_caching()
		applied.append("Enabled combat calculation caching")
	
	if not applied.is_empty():
		var improvement := _measure_improvement_after_delay()
		optimization_applied.emit("Aggressive optimization", {
			"applied": applied,
			"improvement": improvement
		})

func _apply_memory_optimizations() -> void:
	"""Apply memory-focused optimizations"""
	var applied := []
	
	# Force garbage collection
	for i in range(3):  # Multiple passes
		GC.collect()
	applied.append("Forced garbage collection")
	
	# Clear sprite cache if available
	if has_method("clear_sprite_cache"):
		call("clear_sprite_cache")
		applied.append("Cleared sprite cache")
	
	# Reduce audio quality
	if not optimizations["reduce_audio_quality"]:
		optimizations["reduce_audio_quality"] = true
		_reduce_audio_quality()
		applied.append("Reduced audio quality")
	
	if not applied.is_empty():
		var improvement := _measure_improvement_after_delay()
		optimization_applied.emit("Memory optimization", {
			"applied": applied,
			"improvement": improvement
		})

func _optimize_particle_systems(scale_factor: float) -> void:
	"""Optimize particle systems by reducing particle counts"""
	# This would iterate through active particle systems and reduce their emission
	pass

func _optimize_ui_effects(enable_effects: bool) -> void:
	"""Enable or disable UI visual effects"""
	# This would communicate with the UI system to toggle effects
	pass

func _limit_audio_sources(max_sources: int) -> void:
	"""Limit the number of concurrent audio sources"""
	# This would communicate with the audio system
	pass

func _reduce_texture_quality() -> void:
	"""Reduce texture quality settings"""
	# This would adjust texture import settings or use lower-res versions
	pass

func _optimize_floor_generation() -> void:
	"""Optimize floor generation algorithms"""
	# Enable fast mode and reduce complexity in FloorGenerator
	FloorGenerator.enable_fast_mode()
	FloorGenerator.set_complexity_reduction(0.6)
	FloorGenerator.set_max_generation_time(25)  # Reduce max time

func _enable_combat_caching() -> void:
	"""Enable combat calculation caching"""
	# This would communicate with the Combat system
	pass

func _reduce_audio_quality() -> void:
	"""Reduce audio quality to save memory"""
	# Lower audio sample rates, reduce bit depth, etc.
	pass

func _measure_improvement_after_delay() -> Dictionary:
	"""Measure performance improvement after a short delay"""
	# This would be called asynchronously to measure improvement
	await get_tree().create_timer(2.0).timeout
	
	var current_fps := Engine.get_frames_per_second()
	var memory_mb := OS.get_static_memory_usage_by_type().get("Node", 0) / (1024 * 1024)
	
	return {
		"fps": current_fps,
		"memory_mb": memory_mb,
		"timestamp": Time.get_unix_time_from_system()
	}

# Public interface methods
func get_performance_report() -> Dictionary:
	"""Get comprehensive performance report"""
	return {
		"current_metrics": performance_data.duplicate(),
		"samples": {
			"fps_samples": frame_rate_samples.duplicate(),
			"memory_samples": memory_samples.duplicate()
		},
		"active_optimizations": _get_active_optimizations(),
		"optimization_history": optimization_history.duplicate(),
		"thresholds": thresholds.duplicate()
	}

func _get_active_optimizations() -> Array:
	"""Get list of currently active optimizations"""
	var active := []
	for opt_name in optimizations:
		if optimizations[opt_name]:
			active.append(opt_name)
	return active

func force_optimization(optimization_name: String) -> bool:
	"""Manually force a specific optimization"""
	match optimization_name:
		"particles":
			if not optimizations["reduce_particle_count"]:
				optimizations["reduce_particle_count"] = true
				_optimize_particle_systems(0.5)
				return true
		"vsync":
			if not optimizations["disable_vsync"]:
				optimizations["disable_vsync"] = true
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				return true
		"textures":
			if not optimizations["lower_texture_quality"]:
				optimizations["lower_texture_quality"] = true
				_reduce_texture_quality()
				return true
		"audio":
			if not optimizations["reduce_audio_quality"]:
				optimizations["reduce_audio_quality"] = true
				_reduce_audio_quality()
				return true
		"ui_effects":
			if not optimizations["simplify_ui_effects"]:
				optimizations["simplify_ui_effects"] = true
				_optimize_ui_effects(false)
				return true
		"memory":
			_apply_memory_optimizations()
			return true
		"all":
			_apply_aggressive_optimizations()
			return true
	
	return false

func disable_optimization(optimization_name: String) -> bool:
	"""Disable a specific optimization"""
	if not optimizations.has(optimization_name):
		return false
	
	if optimizations[optimization_name]:
		optimizations[optimization_name] = false
		_revert_optimization(optimization_name)
		return true
	
	return false

func _revert_optimization(optimization_name: String) -> void:
	"""Revert a specific optimization"""
	match optimization_name:
		"disable_vsync":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		"reduce_particle_count":
			_optimize_particle_systems(1.0)  # Restore to 100%
		"simplify_ui_effects":
			_optimize_ui_effects(true)  # Re-enable effects
		"optimize_floor_generation":
			FloorGenerator.disable_fast_mode()
			FloorGenerator.set_complexity_reduction(0.0)
			FloorGenerator.set_max_generation_time(50)
		# Add other reversions as needed

func set_auto_optimization(enabled: bool) -> void:
	"""Enable or disable automatic optimizations"""
	auto_optimization = enabled
	print("Auto-optimization %s" % ("enabled" if enabled else "disabled"))

func set_monitoring(enabled: bool) -> void:
	"""Enable or disable performance monitoring"""
	monitoring_enabled = enabled
	if enabled and monitoring_timer:
		monitoring_timer.start()
	elif monitoring_timer:
		monitoring_timer.stop()
	
	print("Performance monitoring %s" % ("enabled" if enabled else "disabled"))

func reset_optimizations() -> void:
	"""Reset all optimizations to default state"""
	for opt in optimizations:
		if optimizations[opt]:
			_revert_optimization(opt)
		optimizations[opt] = false
	
	optimization_history.clear()
	print("All optimizations reset")

func set_performance_target(target_fps: int) -> void:
	"""Set target performance level"""
	thresholds["min_fps"] = target_fps * 0.8  # 80% of target
	thresholds["warning_fps"] = target_fps * 0.9  # 90% of target
	thresholds["max_frame_time_ms"] = (1.0 / target_fps) * 1000.0
	thresholds["warning_frame_time_ms"] = (1.0 / (target_fps * 1.1)) * 1000.0
	
	print("Performance target set to %d FPS" % target_fps)

func benchmark_system() -> Dictionary:
	"""Run a quick system benchmark"""
	print("Running system benchmark...")
	
	var start_time := Time.get_time_dict_from_system()
	var benchmark_results := {}
	
	# CPU test - mathematical operations
	var cpu_start := Time.get_ticks_msec()
	var result := 0.0
	for i in range(100000):
		result += sin(i) * cos(i)
	var cpu_time := Time.get_ticks_msec() - cpu_start
	benchmark_results["cpu_score"] = 100000.0 / cpu_time  # Operations per ms
	
	# Memory allocation test
	var mem_start := Time.get_ticks_msec()
	var arrays := []
	for i in range(1000):
		arrays.append(range(100))
	arrays.clear()
	var mem_time := Time.get_ticks_msec() - mem_start
	benchmark_results["memory_score"] = 1000.0 / mem_time  # Allocations per ms
	
	# Current system info
	benchmark_results["current_fps"] = Engine.get_frames_per_second()
	benchmark_results["memory_usage"] = OS.get_static_memory_usage_by_type()
	benchmark_results["processor_count"] = OS.get_processor_count()
	benchmark_results["max_fps"] = Engine.max_fps
	
	var end_time := Time.get_time_dict_from_system()
	benchmark_results["benchmark_duration"] = (end_time.hour * 3600 + end_time.minute * 60 + end_time.second) - (start_time.hour * 3600 + start_time.minute * 60 + start_time.second)
	
	print("Benchmark completed - CPU: %.1f ops/ms, Memory: %.1f allocs/ms" % [
		benchmark_results["cpu_score"], benchmark_results["memory_score"]
	])
	
	return benchmark_results

# Performance analysis helpers
func analyze_performance_trend() -> Dictionary:
	"""Analyze performance trends over time"""
	if frame_rate_samples.size() < 10:
		return {"error": "Insufficient data for trend analysis"}
	
	var recent_fps := frame_rate_samples.slice(-10)  # Last 10 samples
	var early_fps := frame_rate_samples.slice(0, 10)  # First 10 samples
	
	var recent_avg := 0.0
	var early_avg := 0.0
	
	for fps in recent_fps:
		recent_avg += fps
	recent_avg /= recent_fps.size()
	
	for fps in early_fps:
		early_avg += fps
	early_avg /= early_fps.size()
	
	var trend := "stable"
	var change := recent_avg - early_avg
	
	if change > 5.0:
		trend = "improving"
	elif change < -5.0:
		trend = "degrading"
	
	return {
		"trend": trend,
		"change": change,
		"recent_average": recent_avg,
		"early_average": early_avg,
		"sample_count": frame_rate_samples.size()
	}

func get_optimization_recommendations() -> Array:
	"""Get recommendations for performance optimizations"""
	var recommendations := []
	var current_fps := performance_data.get("current_fps", 60.0)
	var memory_mb := performance_data.get("memory_usage_mb", 0.0)
	
	if current_fps < thresholds["warning_fps"]:
		if not optimizations["reduce_particle_count"]:
			recommendations.append({
				"type": "FPS",
				"action": "reduce_particle_count",
				"description": "Reduce particle system intensity to improve frame rate",
				"priority": "high" if current_fps < thresholds["min_fps"] else "medium"
			})
		
		if not optimizations["simplify_ui_effects"]:
			recommendations.append({
				"type": "FPS",
				"action": "simplify_ui_effects",
				"description": "Disable UI animations and effects",
				"priority": "medium"
			})
	
	if memory_mb > thresholds["warning_memory_mb"]:
		recommendations.append({
			"type": "MEMORY",
			"action": "garbage_collect",
			"description": "Force garbage collection to free memory",
			"priority": "high" if memory_mb > thresholds["max_memory_mb"] else "medium"
		})
		
		if not optimizations["reduce_audio_quality"]:
			recommendations.append({
				"type": "MEMORY",
				"action": "reduce_audio_quality",
				"description": "Reduce audio quality to save memory",
				"priority": "low"
			})
	
	return recommendations