extends CharacterBody2D

signal personaje_muerto

@export var animacion: AnimatedSprite2D
@export var area_2d: Area2D
@export var material_personaje_rojo: ShaderMaterial

var _velocidad: float = 100.0
var _velocidad_salto: float = -300.0
var _muerto: bool # by default is false

func _ready():
	add_to_group("personajes")
	area_2d.body_entered.connect(_on_area_2d_body_entered)

func _physics_process(delta):
	if _muerto:
		return
		
	# gravedad
	velocity += get_gravity() * delta
	
	# salto
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = _velocidad_salto
	
	# movimiento lateral
	if Input.is_action_pressed("derecha"):
		velocity.x = _velocidad
		animacion.flip_h = true
	elif Input.is_action_pressed("izquierda"):
		velocity.x = -_velocidad
		animacion.flip_h = false
	else:
		velocity.x = 0
	move_and_slide()
	
	# animación
	if !is_on_floor():
		animacion.play("saltar")
	elif velocity.x != 0:
		animacion.play("correr")
	else:
		animacion.play("idle")


@warning_ignore("unused_parameter")
func _on_area_2d_body_entered(body: Node2D) -> void:
	# animacion.modulate = Color(18.892, 0.0, 0.0, 1.0) # 2 maneres de fer-ho
	animacion.material = material_personaje_rojo
	_muerto = true
	animacion.stop()
	
	# Timer per a vore el shader de mort (firma llarga)
	#var timer: Timer = Timer.new()
	#add_child(timer)
	#timer.start(0.5)
	#await timer.timeout
	
	# Timer forma curta
	await get_tree().create_timer(0.5).timeout
	personaje_muerto.emit()
	
	ControladorGlobal.sumar_muerte()
