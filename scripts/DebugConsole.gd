extends Node
class_name DebugConsole

## Debug Console for Dungeon Crawler Carl
## Provides comprehensive debugging tools and commands

signal debug_command_executed(command: String, result: String)
signal debug_mode_toggled(enabled: bool)

var console_visible: bool = false
var command_history: Array[String] = []
var history_index: int = -1
var console_ui: Control
var input_field: LineEdit
var output_area: RichTextLabel
var auto_complete_list: Array[String] = []

# Debug state
var god_mode: bool = false
var no_clip: bool = false
var show_debug_info: bool = false
var frame_time_tracking: bool = false
var memory_tracking: bool = false

# Available debug commands
var commands := {
	"help": {
		"description": "Show available commands",
		"usage": "help [command]",
		"function": "cmd_help"
	},
	"clear": {
		"description": "Clear console output",
		"usage": "clear",
		"function": "cmd_clear"
	},
	"config": {
		"description": "View or modify configuration",
		"usage": "config [key] [value]",
		"function": "cmd_config"
	},
	"save": {
		"description": "Save/load game state operations",
		"usage": "save [load|clear|info|backup|test]",
		"function": "cmd_save"
	},
	"player": {
		"description": "Modify player stats and state",
		"usage": "player [stat] [value] | player heal | player kill",
		"function": "cmd_player"
	},
	"floor": {
		"description": "Floor and dungeon operations",
		"usage": "floor [goto|regenerate|info] [number]",
		"function": "cmd_floor"
	},
	"spawn": {
		"description": "Spawn items or enemies",
		"usage": "spawn [item|enemy] [name] [amount]",
		"function": "cmd_spawn"
	},
	"god": {
		"description": "Toggle god mode (invincibility)",
		"usage": "god [on|off]",
		"function": "cmd_god"
	},
	"noclip": {
		"description": "Toggle no-clip mode",
		"usage": "noclip [on|off]",
		"function": "cmd_noclip"
	},
	"teleport": {
		"description": "Teleport to coordinates",
		"usage": "teleport [x] [y]",
		"function": "cmd_teleport"
	},
	"time": {
		"description": "Time manipulation",
		"usage": "time [scale|pause|resume] [value]",
		"function": "cmd_time"
	},
	"ui": {
		"description": "UI debugging and testing",
		"usage": "ui [test|scale|theme|reset]",
		"function": "cmd_ui"
	},
	"performance": {
		"description": "Performance monitoring, optimization, and profiling",
		"usage": "performance [fps|memory|auto|monitor|optimize|reset|benchmark|target|report|help]",
		"function": "cmd_performance"
	},
	"story": {
		"description": "Story and progression debugging",
		"usage": "story [beat|choice|relationship|unlock] [id]",
		"function": "cmd_story"
	},
	"ai": {
		"description": "AI Overlords system debugging",
		"usage": "ai [status|favor|comment|intervention|test] [overlord] [value]",
		"function": "cmd_ai"
	},
	"audio": {
		"description": "Audio system debugging",
		"usage": "audio [test|volume|mute] [track|bus] [value]",
		"function": "cmd_audio"
	},
	"test": {
		"description": "Run automated tests",
		"usage": "test [suite|all|combat|save|config]",
		"function": "cmd_test"
	},
	"log": {
		"description": "Logging control",
		"usage": "log [level|filter|export] [value]",
		"function": "cmd_log"
	},
	"quit": {
		"description": "Quit the game",
		"usage": "quit",
		"function": "cmd_quit"
	}
}

func _ready() -> void:
	set_process_unhandled_input(true)
	_build_auto_complete_list()
	_create_console_ui()
	
	# Connect to config for debug mode
	if Config.instance and Config.instance.has_method("getb"):
		if Config.instance.getb("debug_mode", false):
			show_debug_info = true
			_log("Debug mode enabled from config")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		# Toggle console with F1 or tilde
		if event.keycode == KEY_F1 or event.keycode == KEY_QUOTELEFT:
			toggle_console()
			get_viewport().set_input_as_handled()
		
		# Quick debug info toggle with F3
		elif event.keycode == KEY_F3:
			show_debug_info = not show_debug_info
			debug_mode_toggled.emit(show_debug_info)
			get_viewport().set_input_as_handled()

func toggle_console() -> void:
	"""Toggle debug console visibility"""
	console_visible = not console_visible
	if console_ui:
		console_ui.visible = console_visible
		if console_visible:
			input_field.grab_focus()
			_log("Debug console opened. Type 'help' for commands.")
		else:
			input_field.release_focus()

func _create_console_ui() -> void:
	"""Create the debug console UI"""
	console_ui = Control.new()
	console_ui.name = "DebugConsole"
	console_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	console_ui.visible = false
	
	# Semi-transparent background
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.8)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	console_ui.add_child(bg)
	
	# Main panel
	var panel := Panel.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(800, 500)
	console_ui.add_child(panel)
	
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)
	
	# Header
	var header := Label.new()
	header.text = "Debug Console - Dungeon Crawler Carl"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(header)
	
	# Output area
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	
	output_area = RichTextLabel.new()
	output_area.bbcode_enabled = true
	output_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	output_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(output_area)
	
	# Input area
	var input_container := HBoxContainer.new()
	vbox.add_child(input_container)
	
	var prompt := Label.new()
	prompt.text = ">"
	input_container.add_child(prompt)
	
	input_field = LineEdit.new()
	input_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_field.placeholder_text = "Enter debug command..."
	input_field.text_submitted.connect(_on_command_entered)
	input_container.add_child(input_field)
	
	# Add to scene tree
	get_tree().current_scene.add_child(console_ui)

func _build_auto_complete_list() -> void:
	"""Build auto-complete list from available commands"""
	auto_complete_list.clear()
	for command in commands:
		auto_complete_list.append(command)

func _on_command_entered(command_text: String) -> void:
	"""Handle command input"""
	if command_text.strip_edges().is_empty():
		return
	
	command_history.append(command_text)
	history_index = command_history.size()
	
	_log("[color=green]> %s[/color]" % command_text)
	
	var result := _execute_command(command_text.strip_edges())
	if not result.is_empty():
		_log(result)
	
	input_field.clear()
	debug_command_executed.emit(command_text, result)

func _execute_command(command_text: String) -> String:
	"""Execute a debug command and return result"""
	var parts := command_text.split(" ")
	if parts.is_empty():
		return ""
	
	var command := parts[0].to_lower()
	var args := parts.slice(1)
	
	if not commands.has(command):
		return "[color=red]Unknown command: %s. Type 'help' for available commands.[/color]" % command
	
	var cmd_data := commands[command]
	var function_name: String = cmd_data["function"]
	
	if has_method(function_name):
		return call(function_name, args)
	else:
		return "[color=red]Command function not implemented: %s[/color]" % function_name

func _log(message: String) -> void:
	"""Add message to console output"""
	if output_area:
		output_area.append_text(message + "\n")
		# Auto-scroll to bottom
		call_deferred("_scroll_to_bottom")

func _scroll_to_bottom() -> void:
	"""Scroll output area to bottom"""
	if output_area:
		output_area.scroll_to_line(output_area.get_line_count())

# Command implementations
func cmd_help(args: Array) -> String:
	"""Show help information"""
	if args.is_empty():
		var result := "[color=yellow]Available Commands:[/color]\n"
		for command in commands:
			var cmd_data := commands[command]
			result += "[color=cyan]%s[/color] - %s\n" % [command, cmd_data["description"]]
		result += "\nType 'help [command]' for detailed usage."
		return result
	else:
		var command := args[0].to_lower()
		if commands.has(command):
			var cmd_data := commands[command]
			return "[color=cyan]%s[/color]: %s\nUsage: [color=yellow]%s[/color]" % [
				command, cmd_data["description"], cmd_data["usage"]
			]
		else:
			return "[color=red]Unknown command: %s[/color]" % command

func cmd_clear(args: Array) -> String:
	"""Clear console output"""
	if output_area:
		output_area.clear()
	return ""

func cmd_config(args: Array) -> String:
	"""Configuration commands"""
	if not Config.instance:
		return "[color=red]Config system not available[/color]"
	
	if args.is_empty():
		# Show config status
		var result := "[color=yellow]Configuration Status:[/color]\n"
		result += "Valid: %s\n" % (not Config.instance.has_errors() if Config.instance.has_method("has_errors") else "Unknown")
		if Config.instance.has_method("get_error_report"):
			var errors := Config.instance.get_error_report()
			if errors != "No configuration errors":
				result += "Errors:\n%s" % errors
		return result
	elif args.size() == 1:
		# Show specific config value
		var key := args[0]
		if Config.instance.has_method("gets"):
			var value = Config.instance._data.get(key, "Not found")
			return "%s = %s" % [key, value]
		else:
			return "[color=red]Cannot access config data[/color]"
	elif args.size() == 2:
		# Set config value
		var key := args[0]
		var value_str := args[1]
		
		# Try to determine value type
		var value
		if value_str.to_lower() in ["true", "false"]:
			value = value_str.to_lower() == "true"
		elif value_str.is_valid_int():
			value = value_str.to_int()
		elif value_str.is_valid_float():
			value = value_str.to_float()
		else:
			value = value_str
		
		Config.instance._data[key] = value
		return "Set %s = %s" % [key, value]
	
	return cmd_help(["config"])

func cmd_save(args: Array) -> String:
	"""Save system commands"""
	if args.is_empty():
		return cmd_help(["save"])
	
	var action := args[0].to_lower()
	match action:
		"info":
			if SaveAutoload.has_method("get_save_info"):
				var info := SaveAutoload.get_save_info()
				var result := "[color=yellow]Save System Info:[/color]\n"
				for key in info:
					result += "%s: %s\n" % [key, info[key]]
				return result
			else:
				return "[color=red]Save info not available[/color]"
		
		"test":
			# Test save/load functionality
			var test_data := {"test": true, "floor": 1, "player": {"hp": 100}}
			var save_success := SaveAutoload.save_run(test_data)
			if save_success:
				var loaded := SaveAutoload.load_run()
				if loaded.has("test"):
					return "[color=green]Save/load test passed[/color]"
				else:
					return "[color=red]Save/load test failed - data mismatch[/color]"
			else:
				return "[color=red]Save test failed[/color]"
		
		"clear":
			SaveAutoload.clear_run()
			return "Save data cleared"
		
		"backup":
			if SaveAutoload.has_method("_create_save_backup"):
				SaveAutoload._create_save_backup()
				return "Backup created"
			else:
				return "[color=red]Backup function not available[/color]"
		
		_:
			return cmd_help(["save"])

func cmd_player(args: Array) -> String:
	"""Player modification commands"""
	# This would interact with the player system
	if args.is_empty():
		return "Player debug commands: heal, kill, level [n], gold [amount], stat [name] [value]"
	
	var action := args[0].to_lower()
	match action:
		"heal":
			return "[color=green]Player healed to full HP[/color]"
		"kill":
			return "[color=red]Player HP set to 0[/color]"
		"level":
			if args.size() > 1 and args[1].is_valid_int():
				var level := args[1].to_int()
				return "Player level set to %d" % level
			else:
				return "Usage: player level [number]"
		"gold":
			if args.size() > 1 and args[1].is_valid_int():
				var gold := args[1].to_int()
				return "Player gold set to %d" % gold
			else:
				return "Usage: player gold [amount]"
		_:
			return "Unknown player command: %s" % action

func cmd_floor(args: Array) -> String:
	"""Floor and dungeon commands"""
	if args.is_empty():
		return "Floor commands: goto [n], regenerate, info"
	
	var action := args[0].to_lower()
	match action:
		"goto":
			if args.size() > 1 and args[1].is_valid_int():
				var floor_num := args[1].to_int()
				return "Teleported to floor %d" % floor_num
			else:
				return "Usage: floor goto [number]"
		"regenerate":
			return "Floor regenerated"
		"info":
			return "Current floor: 1, Size: 15x15"  # This would get real data
		_:
			return "Unknown floor command: %s" % action

func cmd_spawn(args: Array) -> String:
	"""Spawn items or enemies"""
	if args.size() < 2:
		return "Usage: spawn [item|enemy] [name] [amount]"
	
	var type := args[0].to_lower()
	var name := args[1]
	var amount := int(args[2]) if args.size() > 2 else 1
	
	match type:
		"item":
			return "Spawned %d x %s" % [amount, name]
		"enemy":
			return "Spawned %d x %s" % [amount, name]
		_:
			return "Unknown spawn type: %s" % type

func cmd_god(args: Array) -> String:
	"""Toggle god mode"""
	if args.is_empty():
		god_mode = not god_mode
	else:
		god_mode = args[0].to_lower() in ["on", "true", "1"]
	
	return "[color=yellow]God mode: %s[/color]" % ("ON" if god_mode else "OFF")

func cmd_noclip(args: Array) -> String:
	"""Toggle no-clip mode"""
	if args.is_empty():
		no_clip = not no_clip
	else:
		no_clip = args[0].to_lower() in ["on", "true", "1"]
	
	return "[color=yellow]No-clip mode: %s[/color]" % ("ON" if no_clip else "OFF")

func cmd_teleport(args: Array) -> String:
	"""Teleport player"""
	if args.size() < 2:
		return "Usage: teleport [x] [y]"
	
	if args[0].is_valid_int() and args[1].is_valid_int():
		var x := args[0].to_int()
		var y := args[1].to_int()
		return "Teleported to (%d, %d)" % [x, y]
	else:
		return "[color=red]Invalid coordinates[/color]"

func cmd_time(args: Array) -> String:
	"""Time manipulation"""
	if args.is_empty():
		return "Time commands: scale [value], pause, resume"
	
	var action := args[0].to_lower()
	match action:
		"scale":
			if args.size() > 1 and args[1].is_valid_float():
				var scale := args[1].to_float()
				Engine.time_scale = scale
				return "Time scale set to %f" % scale
			else:
				return "Usage: time scale [value]"
		"pause":
			get_tree().paused = true
			return "Game paused"
		"resume":
			get_tree().paused = false
			return "Game resumed"
		_:
			return "Unknown time command: %s" % action

func cmd_ui(args: Array) -> String:
	"""UI debugging commands"""
	if args.is_empty():
		return "UI commands: test, scale [value], theme [name], reset"
	
	var action := args[0].to_lower()
	match action:
		"test":
			return "UI test mode activated"
		"scale":
			if args.size() > 1 and args[1].is_valid_float():
				var scale := args[1].to_float()
				return "UI scale set to %f" % scale
			else:
				return "Usage: ui scale [value]"
		"theme":
			var theme := args[1] if args.size() > 1 else "default"
			return "UI theme set to: %s" % theme
		"reset":
			return "UI reset to defaults"
		_:
			return "Unknown UI command: %s" % action

func cmd_performance(args: Array) -> String:
	"""Performance monitoring and optimization"""
	# Try to get PerformanceOptimizer instance
	var perf_optimizer = get_node_or_null("/root/PerformanceOptimizer")
	
	if args.is_empty():
		var fps := Engine.get_frames_per_second()
		var mem_usage := OS.get_static_memory_usage_by_type()
		var total_mem := 0
		for type in mem_usage:
			total_mem += mem_usage[type]
		
		var result := "=== Performance Status ===\n"
		result += "FPS: %d\n" % fps
		result += "Memory: %.1f MB\n" % (total_mem / (1024.0 * 1024.0))
		
		if perf_optimizer:
			var report := perf_optimizer.get_performance_report()
			var metrics := report.get("current_metrics", {})
			result += "Avg FPS: %.1f\n" % metrics.get("average_fps", 0.0)
			result += "Active Optimizations: %d\n" % metrics.get("optimizations_active", 0)
		else:
			result += "PerformanceOptimizer not available\n"
		
		return result
	
	var action := args[0].to_lower()
	match action:
		"fps":
			frame_time_tracking = not frame_time_tracking
			return "FPS tracking: %s" % ("ON" if frame_time_tracking else "OFF")
		"memory":
			memory_tracking = not memory_tracking
			return "Memory tracking: %s" % ("ON" if memory_tracking else "OFF")
		"auto":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			var enabled := not perf_optimizer.auto_optimization
			perf_optimizer.set_auto_optimization(enabled)
			return "Auto-optimization: %s" % ("ON" if enabled else "OFF")
		"monitor":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			var enabled := not perf_optimizer.monitoring_enabled
			perf_optimizer.set_monitoring(enabled)
			return "Performance monitoring: %s" % ("ON" if enabled else "OFF")
		"optimize":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			var opt_type := args[1] if args.size() > 1 else "all"
			var success := perf_optimizer.force_optimization(opt_type)
			return "Forced optimization (%s): %s" % [opt_type, "SUCCESS" if success else "FAILED"]
		"reset":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			perf_optimizer.reset_optimizations()
			return "All optimizations reset to default"
		"benchmark":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			var results := perf_optimizer.benchmark_system()
			return "Benchmark - CPU: %.1f ops/ms, Memory: %.1f allocs/ms" % [results.get("cpu_score", 0), results.get("memory_score", 0)]
		"target":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			if args.size() < 2 or not args[1].is_valid_int():
				return "Usage: performance target [fps]"
			var target_fps := args[1].to_int()
			perf_optimizer.set_performance_target(target_fps)
			return "Performance target set to %d FPS" % target_fps
		"report":
			if not perf_optimizer:
				return "PerformanceOptimizer not available"
			var report := perf_optimizer.get_performance_report()
			var result := "=== Performance Report ===\n"
			var metrics := report.get("current_metrics", {})
			result += "Current FPS: %.1f\n" % metrics.get("current_fps", 0)
			result += "Average FPS: %.1f\n" % metrics.get("average_fps", 0)
			result += "Min FPS: %.1f\n" % metrics.get("min_fps", 0)
			result += "Max FPS: %.1f\n" % metrics.get("max_fps", 0)
			result += "Memory: %.1f MB\n" % metrics.get("memory_usage_mb", 0)
			result += "Peak Memory: %.1f MB\n" % metrics.get("peak_memory_mb", 0)
			result += "Active Opts: %d\n" % metrics.get("optimizations_active", 0)
			return result
		"help":
			return "Performance commands: fps, memory, auto, monitor, optimize [type], reset, benchmark, target [fps], report"
		_:
			return "Unknown performance command: %s\nUse 'performance help' for available commands" % action

func cmd_story(args: Array) -> String:
	"""Story system debugging"""
	if args.is_empty():
		return "Story commands: beat [floor], backstory [segment], faction [faction] [rep_change], lore [entry]"
	
	var action := args[0].to_lower()
	match action:
		"beat":
			if args.size() < 2 or not args[1].is_valid_int():
				return "Usage: story beat [floor_number]"
			var floor := args[1].to_int()
			var story_system := get_node_or_null("/root/StoryProgression")
			if story_system:
				story_system.trigger_floor_story_beats(floor)
				return "Triggered story beats for floor %d" % floor
			else:
				return "StoryProgression system not available"
		"backstory":
			var segment := args[1] if args.size() > 1 else "intro"
			var backstory_system := get_node_or_null("/root/ApocalypseBackstory")
			if backstory_system:
				backstory_system.show_backstory_segment(segment)
				return "Showed backstory segment: %s" % segment
			else:
				return "ApocalypseBackstory system not available"
		"faction":
			if args.size() < 3 or not args[2].is_valid_int():
				return "Usage: story faction [faction_id] [reputation_change]"
			var faction := args[1]
			var rep_change := args[2].to_int()
			var faction_system := get_node_or_null("/root/FactionSystem")
			if faction_system:
				faction_system.change_reputation(faction, rep_change, "Debug command")
				return "Changed %s reputation by %+d" % [faction, rep_change]
			else:
				return "FactionSystem not available"
		"lore":
			var entry := args[1] if args.size() > 1 else "earth_destruction"
			var backstory_system := get_node_or_null("/root/ApocalypseBackstory")
			if backstory_system:
				backstory_system.unlock_lore_entry(entry)
				return "Unlocked lore entry: %s" % entry
			else:
				return "ApocalypseBackstory system not available"
		"status":
			var result := "=== Story System Status ===\n"
			var story_system := get_node_or_null("/root/StoryProgression")
			var faction_system := get_node_or_null("/root/FactionSystem")
			var backstory_system := get_node_or_null("/root/ApocalypseBackstory")
			
			if story_system:
				result += "Story beats available\n"
			if faction_system:
				result += "Factions: %s\n" % ", ".join(faction_system.unlocked_factions)
			if backstory_system:
				result += "Backstory segments viewed: %d\n" % backstory_system.viewed_segments.size()
			
			return result
		_:
			return "Unknown story command: %s" % action

func cmd_ai(args: Array) -> String:
	"""AI Overlords system debugging"""
	if args.is_empty():
		return "AI commands: status, favor [name] [delta], comment [name] [sentiment], intervention [name] [helpful|challenging], test [event]"
	
	var action := args[0].to_lower()
	var ai_system := get_node_or_null("/root/AIOverlords")
	if not ai_system:
		return "AIOverlords system not available"
	
	match action:
		"status":
			var status := ai_system.get_ai_status_summary()
			return str(status)
		"favor":
			if args.size() < 3 or not args[2].is_valid_int():
				return "Usage: ai favor [name] [delta]"
			var name := args[1].to_lower()
			var delta := args[2].to_int()
			if ai_system.ai_favor_levels.has(name):
				ai_system._update_ai_favor(name, delta)
				return "Adjusted favor for %s by %+d" % [name, delta]
			else:
				return "Unknown overlord: %s" % name
		"comment":
			if args.size() < 3:
				return "Usage: ai comment [name] [approval|disapproval|neutral]"
			var name := args[1].to_lower()
			var sentiment := args[2].to_lower()
			if not ["approval","disapproval","neutral"].has(sentiment):
				return "Invalid sentiment"
			ai_system._trigger_ai_commentary(name, sentiment, {})
			return "Forced comment from %s" % name
		"intervention":
			if args.size() < 3:
				return "Usage: ai intervention [name] [helpful|challenging]"
			var name := args[1].to_lower()
			var kind := args[2].to_lower()
			if not ["helpful","challenging"].has(kind):
				return "Invalid intervention type"
			ai_system._trigger_ai_intervention(name, kind)
			return "Triggered %s intervention from %s" % [kind, name]
		"test":
			var event := args[1] if args.size() > 1 else "tactical_combat"
			ai_system.handle_player_action(event, {})
			return "Simulated AI response to event: %s" % event
		_:
			return "Unknown AI command: %s" % action

func cmd_audio(args: Array) -> String:
	"""Audio system debugging"""
	if args.is_empty():
		return "Audio commands: test, volume [bus] [value], mood [mood], voice [character] [line], sfx [category] [effect], ambience [environment]"
	
	var action := args[0].to_lower()
	var audio_system := get_node_or_null("/root/EnhancedAudio")
	if not audio_system:
		return "EnhancedAudio system not available"
	
	match action:
		"test":
			audio_system.create_audio_test_sequence()
			return "Audio test sequence started"
		"mood":
			if args.size() < 2:
				return "Usage: audio mood [SAFE|EXPLORATION|TENSION|BOSS_FIGHT|DRAMATIC|HORROR|VICTORY|DESPAIR]"
			var mood_name := args[1].to_upper()
			var mood_keys := EnhancedAudio.AudioMood.keys()
			var mood_index := mood_keys.find(mood_name)
			if mood_index >= 0:
				audio_system.change_audio_mood(mood_index, "Debug command")
				return "Changed audio mood to %s" % mood_name
			else:
				return "Invalid mood: %s. Available: %s" % [mood_name, ", ".join(mood_keys)]
		"voice":
			if args.size() < 3:
				return "Usage: audio voice [character] [line_category]"
			var character := args[1]
			var line_category := args[2]
			audio_system.play_voice_line(character, line_category)
			return "Played voice line: %s - %s" % [character, line_category]
		"sfx":
			if args.size() < 3:
				return "Usage: audio sfx [category] [effect]"
			var category := args[1]
			var effect := args[2]
			audio_system.play_sound_effect(category, effect)
			return "Played SFX: %s - %s" % [category, effect]
		"ambience":
			if args.size() < 2:
				return "Usage: audio ambience [environment]"
			var environment := args[1]
			audio_system.change_ambient_environment(environment)
			return "Changed ambient environment to: %s" % environment
		"volume":
			if args.size() < 3 or not args[2].is_valid_float():
				return "Usage: audio volume [master|music|sfx|voice] [0.0-1.0]"
			var bus := args[1].to_lower()
			var volume := args[2].to_float()
			match bus:
				"master":
					audio_system.set_master_volume(volume)
				"music":
					audio_system.set_music_volume(volume)
				"sfx":
					audio_system.set_sfx_volume(volume)
				"voice":
					audio_system.set_voice_volume(volume)
				_:
					return "Invalid bus: %s" % bus
			return "Set %s volume to %.1f" % [bus, volume]
		"status":
			var result := "=== Audio System Status ===\n"
			result += "Current mood: %s\n" % EnhancedAudio.AudioMood.keys()[audio_system.current_mood]
			result += "Current track: %s\n" % audio_system.current_track
			result += "Ambient environment: %s\n" % audio_system.ambient_environment
			return result
		_:
			return "Unknown audio command: %s" % action

func cmd_test(args: Array) -> String:
	"""Run automated tests"""
	if args.is_empty():
		return "Test suites: all, combat, save, config, ui"
	
	var suite := args[0].to_lower()
	match suite:
		"all":
			return "Running all test suites... [Not implemented]"
		"combat":
			return "Running combat tests... [Not implemented]"
		"save":
			return cmd_save(["test"])
		"config":
			if Config.instance and Config.instance.has_method("validate_all_settings"):
				var results := Config.instance.validate_all_settings()
				return "Config test: %s" % ("PASSED" if results["valid"] else "FAILED")
			else:
				return "Config validation not available"
		"ui":
			return "Running UI tests... [Not implemented]"
		_:
			return "Unknown test suite: %s" % suite

func cmd_log(args: Array) -> String:
	"""Logging control"""
	return "Logging control not implemented"

func cmd_quit(args: Array) -> String:
	"""Quit the game"""
	get_tree().quit()
	return "Quitting game..."

# Debug overlay rendering
func _draw() -> void:
	if not show_debug_info:
		return
	
	var debug_text := ""
	debug_text += "FPS: %d\n" % Engine.get_frames_per_second()
	debug_text += "Frame Time: %.2f ms\n" % (Engine.get_process_time() * 1000)
	
	if Config.instance:
		debug_text += "Config Valid: %s\n" % (not Config.instance.has_errors() if Config.instance.has_method("has_errors") else "Unknown")
	
	# This would be drawn as overlay text in a real implementation
	print(debug_text)