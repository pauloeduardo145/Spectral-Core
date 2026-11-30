extends Area2D

# Nome deste gerador. Para criar outro (gerador_2_...), instancie a mesma cena
# e mude este valor no Inspetor; missão e save usam este nome.
export var id = "gerador_1_salacentro"

var cena = load("res://Scenes/Interface_gerador_1_salacentro.tscn")
var interface = cena.instance()

func _ready():
	interface.id = id
	get_tree().current_scene.call_deferred("add_child",interface)
	interface.visible = false

# Luz verde = consertado, vermelha = estragado. Lê do Global todo frame, então
# acompanha o save carregado (que chega depois do _ready) e o "novo jogo".
func _process(_delta):
	var consertado = Global.gerador_consertado(id)
	$Node2D/ligado.visible = consertado
	$Node2D/desligado.visible = not consertado

func _on_gerador_1_salacentro_body_entered(body:Node):
	if body.name == "Player":
		body.permitir_interacao(interface)   # só mostra o ícone; abre ao apertar a tecla

func _on_gerador_1_salacentro_body_exited(body:Node):
	if body.name == "Player":
		body.remover_interacao(interface)