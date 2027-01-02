extends SceneTree

class ObjectiveTestHostile:
    extends Node
    var is_boss := false

const CHARACTER_SCENES := [
    "res://assets/characters/hero_rookie.glb",
    "res://assets/characters/hero_medic.glb",
    "res://assets/characters/hero_scout.glb",
    "res://assets/characters/hero_vanguard.glb",
    "res://assets/characters/hero_engineer.glb",
    "res://assets/characters/zombie_walker.glb",
    "res://assets/characters/boss_brute.glb",
]
const REQUIRED_CLIPS := ["Idle", "Walk", "Run", "Attack", "Hit", "Death", "Reload"]

func _initialize() -> void:
    call_deferred("_run_checks")

func _run_checks() -> void:
    var failures: Array[String] = []
    for scene_path in CHARACTER_SCENES:
        var packed := load(scene_path) as PackedScene
        if packed == null:
            failures.append("%s: could not load GLB scene" % scene_path)
            continue
        var instance := packed.instantiate()
        var player := _find_animation_player(instance)
        if player == null:
            failures.append("%s: no AnimationPlayer found" % scene_path)
        else:
            var names := player.get_animation_list()
            for required in REQUIRED_CLIPS:
                var found := false
                for animation_name in names:
                    if animation_name.to_lower().ends_with(required.to_lower()):
                        var clip := player.get_animation(animation_name)
                        if clip != null and clip.length > 0.0:
                            found = true
                            break
                if not found:
                    failures.append("%s: missing or empty %s animation (found: %s)" % [scene_path, required, ", ".join(names)])
        instance.free()
    _check_selected_hero_gameplay_models(failures)
    _check_zombie_gameplay_models(failures)
    _check_boss_objective_selection(failures)
    if failures.is_empty():
        print("ECHO EARTH character animation smoke test passed: 7 models x 7 clips; 5 heroes + zombie + boss gameplay integration.")
        quit(0)
        return
    for failure in failures:
        push_error(failure)
    quit(1)

func _find_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null

func _check_selected_hero_gameplay_models(failures: Array[String]) -> void:
    # Verify the actual player scene loads the selected rigged GLB, not just that
    # the files contain animation clips. This catches regressions where the game
    # silently falls back to the procedural capsule survivor.
    var player_scene := load("res://scenes/player.tscn") as PackedScene
    if player_scene == null:
        failures.append("player.tscn: could not load for hero integration test")
        return
    for hero_id in ["rookie", "medic", "scout", "vanguard", "engineer"]:
        var player := player_scene.instantiate()
        player.set("hero_id", hero_id)
        root.add_child(player)
        var model := player.get_node_or_null("AnimatedSurvivor")
        if model == null:
            failures.append("%s: selected hero did not load its imported GLB into gameplay" % hero_id)
        else:
            var animation_player := _find_animation_player(model)
            if animation_player == null:
                failures.append("%s: gameplay GLB has no AnimationPlayer" % hero_id)
            elif animation_player.current_animation.to_lower().find("idle") == -1:
                failures.append("%s: gameplay GLB did not start its Idle animation (current: %s)" % [hero_id, animation_player.current_animation])
            else:
                # Exercise the same action entry point used by the firing code.
                player.call("_trigger_model_action", "Attack")
                if animation_player.current_animation.to_lower().find("attack") == -1:
                    failures.append("%s: gameplay Attack action did not switch the imported animation" % hero_id)

                # Verify reload and locomotion state selection through the player update.
                player.set("model_action_name", "")
                player.set("model_action_timer", 0.0)
                player.set("magazine", 1)
                player.call("reload_weapon")
                player.call("_process", 0.016)
                if animation_player.current_animation.to_lower().find("reload") == -1:
                    failures.append("%s: gameplay reload state did not select the imported Reload animation" % hero_id)

                player.set("is_reloading", false)
                player.set("model_action_name", "")
                player.set("velocity", Vector3(0.0, 0.0, -player.get("walk_speed")))
                player.call("_process", 0.016)
                if animation_player.current_animation.to_lower().find("walk") == -1:
                    failures.append("%s: gameplay walking state did not select the imported Walk animation" % hero_id)

                player.set("velocity", Vector3(0.0, 0.0, -player.get("sprint_speed")))
                player.call("_process", 0.016)
                if animation_player.current_animation.to_lower().find("run") == -1:
                    failures.append("%s: gameplay sprint state did not select the imported Run animation" % hero_id)

                player.call("apply_damage", 1.0)
                if animation_player.current_animation.to_lower().find("hit") == -1:
                    failures.append("%s: taking damage did not trigger the imported Hit reaction" % hero_id)
        player.queue_free()


func _check_zombie_gameplay_models(failures: Array[String]) -> void:
    # Check the actual enemy scene selects the correct imported model and starts
    # its locomotion clip, rather than silently rendering the capsule fallback.
    var zombie_scene := load("res://scenes/zombie.tscn") as PackedScene
    if zombie_scene == null:
        failures.append("zombie.tscn: could not load for enemy model integration test")
        return
    for enemy_case in [
        {"label": "zombie", "is_boss": false, "expected_path": "res://assets/characters/zombie_walker.glb"},
        {"label": "boss", "is_boss": true, "expected_path": "res://assets/characters/boss_brute.glb"},
    ]:
        var enemy := zombie_scene.instantiate()
        enemy.set("is_boss", enemy_case.is_boss)
        root.add_child(enemy)
        var model := enemy.get_node_or_null("AnimatedInfected")
        if model == null:
            failures.append("%s: imported enemy GLB did not load into gameplay" % enemy_case.label)
        else:
            if model.scene_file_path != enemy_case.expected_path:
                failures.append("%s: wrong gameplay model selected (%s)" % [enemy_case.label, model.scene_file_path])
            var animation_player := _find_animation_player(model)
            if animation_player == null:
                failures.append("%s: gameplay GLB has no AnimationPlayer" % enemy_case.label)
            elif animation_player.current_animation.to_lower().find("run") == -1:
                failures.append("%s: gameplay GLB did not start its Run animation (current: %s)" % [enemy_case.label, animation_player.current_animation])
            else:
                # Verify the enemy controller can resolve its combat animation clips.
                for action_name in ["Attack", "Hit", "Death"]:
                    enemy.call("_play_model_animation", action_name)
                    if animation_player.current_animation.to_lower().find(action_name.to_lower()) == -1:
                        failures.append("%s: gameplay %s action did not switch the imported animation" % [enemy_case.label, action_name])
        enemy.queue_free()

func _check_boss_objective_selection(failures: Array[String]) -> void:
    var main_script := load("res://scripts/main.gd") as GDScript
    if main_script == null:
        failures.append("main.gd: could not load for boss objective test")
        return
    var controller: Node = main_script.new()
    var walker := ObjectiveTestHostile.new()
    var boss := ObjectiveTestHostile.new()
    boss.is_boss = true

    var normal_objective: String = controller.call("_get_hostile_objective", [walker])
    if normal_objective != "OBJECTIVE: ELIMINATE ALL HOSTILES — 1 REMAINING":
        failures.append("normal wave objective incorrect: %s" % normal_objective)

    var boss_objective: String = controller.call("_get_hostile_objective", [walker, boss])
    if boss_objective != "BOSS OBJECTIVE: DEFEAT THE MUTANT — 2 HOSTILES REMAIN":
        failures.append("boss wave objective incorrect: %s" % boss_objective)

    walker.free()
    boss.free()
    controller.free()

