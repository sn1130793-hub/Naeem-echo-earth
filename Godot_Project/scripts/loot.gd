extends Area3D
class_name EchoLoot

enum LootType { AMMO, MEDKIT }

@export var loot_type: LootType = LootType.AMMO
@export var amount := 30
var bob_time := 0.0
var visual: MeshInstance3D

func _ready() -> void:
    add_to_group("loot")
    collision_layer = 0
    collision_mask = 1
    var shape_node := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.2
    shape_node.shape = shape
    add_child(shape_node)
    visual = MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.65, 0.65, 0.65)
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.95, 0.65, 0.12) if loot_type == LootType.AMMO else Color(0.15, 0.85, 0.42)
    mat.metallic = 0.25
    mat.roughness = 0.35
    mat.emission_enabled = true
    mat.emission = mat.albedo_color * 0.35
    visual.material_override = mat
    add_child(visual)
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    bob_time += delta
    visual.position.y = 0.18 + sin(bob_time * 2.4) * 0.12
    visual.rotate_y(delta * 0.9)

func _on_body_entered(body: Node3D) -> void:
    if not body.is_in_group("player"):
        return
    if loot_type == LootType.AMMO:
        body.add_ammo(amount)
    else:
        # Keep medkits in the world when the survivor is already at full health.
        # This prevents wasting a healing pickup before it can provide any value.
        if body.health >= body.max_health:
            return
        body.heal(float(amount))
    queue_free()
