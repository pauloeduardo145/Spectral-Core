extends CanvasLayer

# Qual gerador esta interface controla. Quem cria a interface (o script do
# gerador) preenche isto; é a chave usada no Global.geradores e na missão.
var id = "gerador_1_salacentro"

onready var label = $Label
onready var label2 = $Label2

func _ready():
	atualizar_texto()

# O texto sempre vem do estado guardado no Global (que é o que vai para o save)
func atualizar_texto():
	if Global.gerador_consertado(id):
		label.text = "O gerador foi consertado\n\nA energia voltou"
	else:
		label.text = "O gerador está estragado"

func _on_consertar_pressed():
	if Global.gerador_consertado(id):
		label2.text = ""
		return   # já está consertado

	if InventarioManager.slots[InventarioManager.slot_selecionado] == "Chave de fenda":
		Global.consertar_gerador(id)
		atualizar_texto()
		label2.text = ""
		MissoesManager.registrar("consertar", id)
		Global.salvar_jogo()   # grava já (igual à interface da sala oeste)
	else:
		label2.add_color_override("font_color", Color.red)
		label2.text = "Você precisa de uma chave de fenda"

# Chamadas pelo Player (ver permitir_interacao no Player.gd)
func abrir(_mensagem = ""):
	atualizar_texto()   # o save pode ter sido carregado depois que a cena nasceu
	label2.text = ""
	visible = true

func fechar():
	visible = false

func _on_fechar_pressed():
	fechar()