extends Node2D

@export var multiplayerScene  : PackedScene
#@onready var multiplayer_scene: Node2D = $MultiplayerScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$UI.onStartGame.connect(onStartGame)
	pass # Replace with function body.

func onStartGame():
	#multiplayerScene.instantiate()
	$MultiplayerScene.add_child(multiplayerScene.instantiate())
	#add_child(multiplayerScene)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
