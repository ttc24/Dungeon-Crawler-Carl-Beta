extends Node
class_name Combat

## Enhanced combat system with items, abilities, and status effects
static func run(player: Dictionary, enemy: Dictionary) -> Dictionary:
    var log: Array[String] = []
    var player_turn := true
    var turn_count := 0
    
    # Initialize status effects if not present
    if not player.has("status_effects"):
        player["status_effects"] = {}
    if not enemy.has("status_effects"):
        enemy["status_effects"] = {}
    
    while player.get("hp", 0) > 0 and enemy.get("hp", 0) > 0 and turn_count < GameConstants.MAX_COMBAT_TURNS:
        turn_count += 1
        
        if player_turn:
            _process_turn(player, enemy, log, true)
        else:
            _process_turn(enemy, player, log, false)
            
        # Process status effects at end of each turn
        _process_status_effects(player, log, "Player")
        _process_status_effects(enemy, log, enemy.get("name", "Enemy"))
        
        player_turn = !player_turn

    var result: Dictionary = {
        "log": log,
        "player": player,
        "enemy": enemy,
        "player_alive": player.get("hp", 0) > 0,
        "enemy_alive": enemy.get("hp", 0) > 0,
        "turns": turn_count
    }

    if not result["enemy_alive"]:
        _handle_victory(player, enemy, result, log)
    
    # Check for level up
    _check_level_up(player, result, log)
    
    return result

static func _process_turn(attacker: Dictionary, defender: Dictionary, log: Array[String], is_player: bool) -> void:
    var base_attack := attacker.get("attack", 0)
    var base_defense := defender.get("defense", 0)
    
    # Apply equipment bonuses for player
    if is_player:
        base_attack += _get_equipment_attack_bonus(attacker)
        base_defense = defender.get("defense", 0) + _get_equipment_defense_bonus(defender)
    
    # Check for status effect modifications
    if attacker.get("status_effects", {}).has("frozen"):
        if attacker["status_effects"]["frozen"] > 0:
            log.append("%s is frozen and loses their turn!" % _get_name(attacker, is_player))
            return
    
    # Calculate damage with minimum threshold
    var damage := max(base_attack - base_defense, GameConstants.MINIMUM_DAMAGE)
    
    # Apply critical hit chance
    if Config.instance and Config.instance.rng and Config.instance.rng.randf() < GameConstants.CRITICAL_HIT_CHANCE:
        damage = int(damage * GameConstants.CRITICAL_HIT_MULTIPLIER)
        log.append("Critical hit!")
    elif not Config.instance:
        push_warning("Config instance not available for RNG, skipping critical hit calculation")
    
    # Apply special abilities
    var ability_log := _resolve_special_ability(attacker, defender, damage, is_player)
    log.append_array(ability_log)
    
    # Apply damage
    defender["hp"] = defender.get("hp", 0) - damage
    log.append("%s hits %s for %d damage" % [_get_name(attacker, is_player), _get_name(defender, !is_player), damage])

static func _resolve_special_ability(attacker: Dictionary, defender: Dictionary, damage: int, is_player: bool) -> Array[String]:
    var log: Array[String] = []
    var ability: String = attacker.get("ability", "")
    
    match ability:
        "lifesteal":
            var heal := int(damage * GameConstants.LIFESTEAL_MULTIPLIER)
            var max_hp = attacker.get("max_hp", 100)
            attacker["hp"] = min(attacker.get("hp", 0) + heal, max_hp)
            log.append("%s heals for %d HP!" % [_get_name(attacker, is_player), heal])
        
        "poison":
            if not defender.get("status_effects", {}).has("poison"):
                defender["status_effects"]["poison"] = GameConstants.POISON_DURATION
                log.append("%s is poisoned!" % _get_name(defender, !is_player))
        
        "freeze":
            if Config.instance and Config.instance.rng and Config.instance.rng.randf() < GameConstants.FREEZE_CHANCE:
                defender["status_effects"]["frozen"] = GameConstants.FREEZE_DURATION
                log.append("%s is frozen!" % _get_name(defender, !is_player))
        
        "burn":
            if not defender.get("status_effects", {}).has("burn"):
                defender["status_effects"]["burn"] = GameConstants.BURN_DURATION
                log.append("%s is burning!" % _get_name(defender, !is_player))
        
        "double_strike":
            if Config.instance and Config.instance.rng and Config.instance.rng.randf() < GameConstants.DOUBLE_STRIKE_CHANCE:
                var bonus_damage := int(damage * GameConstants.DOUBLE_STRIKE_DAMAGE_MULTIPLIER)
                defender["hp"] = defender.get("hp", 0) - bonus_damage
                log.append("%s strikes again for %d damage!" % [_get_name(attacker, is_player), bonus_damage])
    
    return log

static func _process_status_effects(target: Dictionary, log: Array[String], name: String) -> void:
    var effects := target.get("status_effects", {})
    var effects_to_remove := []
    
    for effect in effects:
        match effect:
            "poison":
                var damage := GameConstants.POISON_DAMAGE_PER_TURN
                target["hp"] = target.get("hp", 0) - damage
                log.append("%s takes %d poison damage" % [name, damage])
                effects[effect] -= 1
                if effects[effect] <= 0:
                    effects_to_remove.append(effect)
                    log.append("%s recovers from poison" % name)
            
            "burn":
                var damage := GameConstants.BURN_DAMAGE_PER_TURN
                target["hp"] = target.get("hp", 0) - damage
                log.append("%s takes %d burn damage" % [name, damage])
                effects[effect] -= 1
                if effects[effect] <= 0:
                    effects_to_remove.append(effect)
                    log.append("%s stops burning" % name)
            
            "frozen":
                effects[effect] -= 1
                if effects[effect] <= 0:
                    effects_to_remove.append(effect)
                    log.append("%s thaws out" % name)
    
    for effect in effects_to_remove:
        effects.erase(effect)

static func _get_equipment_attack_bonus(player: Dictionary) -> int:
    var bonus := 0
    var equipped := player.get("equipped", {})
    
    # Weapon bonus
    if equipped.has("weapon"):
        var weapon := equipped["weapon"]
        if weapon is Dictionary:
            var min_dmg := weapon.get("min_damage", 0)
            var max_dmg := weapon.get("max_damage", 0)
            if max_dmg > min_dmg and Config.instance and Config.instance.rng:
                bonus += Config.instance.rng.randi_range(min_dmg, max_dmg)
            else:
                bonus += min_dmg
    
    return bonus

static func _get_equipment_defense_bonus(player: Dictionary) -> int:
    var bonus := 0
    var equipped := player.get("equipped", {})
    
    # Armor bonus
    if equipped.has("armor"):
        var armor := equipped["armor"]
        if armor is Dictionary:
            bonus += armor.get("defense", 0)
    
    return bonus

static func _handle_victory(player: Dictionary, enemy: Dictionary, result: Dictionary, log: Array[String]) -> void:
    var xp := enemy.get("xp", 0)
    player["xp"] = player.get("xp", 0) + xp
    result["xp_gain"] = xp
    log.append("Player gains %d XP" % xp)
    
    # Handle loot
    var loot := enemy.get("loot", [])
    if not player.has("inventory"):
        player["inventory"] = []
    
    if loot is Array:
        for item in loot:
            player["inventory"].append(item)
        if loot.size() > 0:
            log.append("Loot: %s" % ", ".join(loot))
    elif loot != null and loot != "":
        player["inventory"].append(loot)
        log.append("Loot: %s" % loot)

static func _check_level_up(player: Dictionary, result: Dictionary, log: Array[String]) -> void:
    var level := player.get("level", 1)
    var xp := player.get("xp", 0)
    var xp_needed := _get_xp_for_level(level + 1)
    
    if xp >= xp_needed:
        level += 1
        player["level"] = level
        
        # Stat increases with validation
        var hp_increase := GameConstants.LEVEL_UP_HP_BASE
        var attack_increase := GameConstants.LEVEL_UP_ATTACK_BASE
        var defense_increase := GameConstants.LEVEL_UP_DEFENSE_BASE
        
        if Config.instance and Config.instance.rng:
            hp_increase += Config.instance.rng.randi_range(0, GameConstants.LEVEL_UP_HP_VARIANCE)
            attack_increase += Config.instance.rng.randi_range(0, GameConstants.LEVEL_UP_ATTACK_VARIANCE)
            defense_increase += Config.instance.rng.randi_range(0, GameConstants.LEVEL_UP_DEFENSE_VARIANCE)
        
        player["max_hp"] = player.get("max_hp", 20) + hp_increase
        player["hp"] = min(player.get("hp", 0) + hp_increase, player["max_hp"]) # Heal on level up
        player["attack"] = player.get("attack", 5) + attack_increase
        player["defense"] = player.get("defense", 2) + defense_increase
        
        log.append("LEVEL UP! Level %d reached!" % level)
        log.append("HP +%d, Attack +%d, Defense +%d" % [hp_increase, attack_increase, defense_increase])
        
        result["level_up"] = true

static func _get_xp_for_level(level: int) -> int:
    return GameConstants.get_xp_for_level(level)

static func _get_name(character: Dictionary, is_player: bool) -> String:
    if is_player:
        return "Player"
    return character.get("name", "Enemy")
