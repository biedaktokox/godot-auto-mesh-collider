@tool
class_name MeshCollision3D
extends CollisionShape3D

enum _Shape_Type {TRIMESH, CONVEX, SIMPLIFIED_CONVEX, BOUNDING_BOX, CAPSULE, CYLINDER, SPHERE}
enum _Axis {LONGEST, X, Y, Z}


@export var auto_sync: bool = true:
	set(value):
		auto_sync = value
		if auto_sync: update_collision()


@export var mesh: Mesh:
	set(value):
		mesh = value
		if mesh and not mesh.changed.is_connected(update_collision):
			mesh.changed.connect(update_collision)
		update_collision()


@export var type: _Shape_Type = _Shape_Type.TRIMESH:
	set(value):
		type = value
		update_collision()


@export var axis: _Axis = _Axis.LONGEST:
	set(value):
		axis = value
		update_collision()


@export_custom(PROPERTY_HINT_NONE, "suffix:m") var position_offset: Vector3 = Vector3.ZERO:
	set(value):
		position_offset = value
		update_transform()


@export var rotation_offset: Vector3 = Vector3.ZERO:
	set(value):
		rotation_offset.x = value.x if abs(value.x) < 360 else 360 * sign(value.x)
		rotation_offset.y = value.y if abs(value.y) < 360 else 360 * sign(value.y)
		rotation_offset.z = value.z if abs(value.z) < 360 else 360 * sign(value.z)
		update_transform()


var mesh_position: Vector3 = Vector3.ZERO
var mesh_rotation: Vector3 = Vector3.ZERO


func update_collision() -> void:
	if not auto_sync: return
	if not mesh:
		shape = null
		return
	
	mesh_rotation = Vector3.ZERO
	mesh_position = Vector3.ZERO
	match type:
		_Shape_Type.TRIMESH:
			shape = mesh.create_trimesh_shape()
		
		_Shape_Type.CONVEX:
			shape = mesh.create_convex_shape()
		
		_Shape_Type.SIMPLIFIED_CONVEX:
			shape = mesh.create_convex_shape(true, true)
		
		_Shape_Type.BOUNDING_BOX:
			var aabb: AABB = mesh.get_aabb()
			var box: BoxShape3D = BoxShape3D.new()
			box.size = aabb.size
			shape = box
			mesh_position = aabb.position + aabb.size * 0.5
		
		_Shape_Type.CAPSULE:
			var aabb: AABB = mesh.get_aabb()
			var capsule: CapsuleShape3D = CapsuleShape3D.new()
			var params: Vector3 = get_shape_params(aabb) # x-heigh, y-radius, z-axis
			capsule.height = params.x
			capsule.radius = params.y
			shape = capsule
			mesh_position = aabb.position + aabb.size * 0.5
			if params.z == 0: mesh_rotation.z = 90
			if params.z == 2: mesh_rotation.x = 90
		
		_Shape_Type.CYLINDER:
			var aabb: AABB = mesh.get_aabb()
			var cylinder: CylinderShape3D = CylinderShape3D.new()
			var params: Vector3 = get_shape_params(aabb) # x->heigh, y->radius, z->axis
			cylinder.height = params.x
			cylinder.radius = params.y
			shape = cylinder
			mesh_position = aabb.position + aabb.size * 0.5
			if params.z == 0: mesh_rotation.z = 90
			if params.z == 2: mesh_rotation.x = 90
		
		_Shape_Type.SPHERE:
			var aabb: AABB = mesh.get_aabb()
			var sphere: SphereShape3D = SphereShape3D.new()
			var params: Vector3 = get_shape_params(aabb) # x->heigh, y->radius, z->axis
			sphere.radius = params.x * 0.5
			shape = sphere
			mesh_position = aabb.position + aabb.size * 0.5
	
	update_transform()


func update_transform() -> void:
	position = position_offset + mesh_position
	rotation_degrees = rotation_offset + mesh_rotation


func get_shape_params(aabb: AABB) -> Vector3:
	var height: float
	var radius: float
	var main_axis: int = 0 # 0->x, 1->, 2->z;
	if axis == _Axis.LONGEST:
		if aabb.size.x >= aabb.size.y and aabb.size.x >= aabb.size.z:
			radius = max(aabb.size.y, aabb.size.z) * 0.5
			height = aabb.size.x
			main_axis = 0
		elif aabb.size.y >= aabb.size.z:
			radius = max(aabb.size.x, aabb.size.z) * 0.5
			height = aabb.size.y
			main_axis = 1
		else:
			radius = max(aabb.size.x, aabb.size.y) * 0.5
			height = aabb.size.z
			main_axis = 2
	elif axis == _Axis.X: 
		radius = max(aabb.size.y, aabb.size.z) * 0.5
		height = aabb.size.x
		main_axis = 0
	elif axis == _Axis.Y: 
		radius = max(aabb.size.x, aabb.size.z) * 0.5
		height = aabb.size.y
		main_axis = 1
	elif axis == _Axis.Z: 
		radius = max(aabb.size.x, aabb.size.y) * 0.5
		height = aabb.size.z
		main_axis = 2
	return Vector3(height, radius, main_axis)
