extends CharacterBody3D
class_name EchoZombie

signal killed

@export var max_health := 100.0
@export var move_speed := 2.3
@export var attack_range := 1.65
@export var attack_damage := 10.0
@export var attack_cooldown := 1.15

var health := 100.0
var attack_timer := 0.0
var target: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    health = max_health
    target = get_tree().get_first_node_in_group("player") as Node3D
    add_to_group("zombies")

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as Node3D
        return
    var offset := target.global_position - global_position
    offset.y = 0
    var distance := offset.length()
    if distance > attack_range:
        var direction := offset.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        if direction.length() > 0.1:
            look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
        if attack_timer <= 0.0 and target.has_method("apply_damage"):
            target.apply_damage(attack_damage)
            attack_timer = attack_cooldown
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.4
    move_and_slide()

func take_damage(amount: float) -> void:
    health -= amount
    if health <= 0.0:
        killed.emit()
        queue_free()
