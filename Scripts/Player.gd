extends KinematicBody2D

const SPEED = 300
const RAIO_BEIJO = 70.0

var aspirador = false
var motion = Vector2()
var fantasma_perto = null
var ultima_direcao = "down"
var chance_drop = 25
var cena_essencia = preload("res://Scenes/Essencia.tscn")

# Interação com painéis (gerador, craftador, painéis das salas...)
var interface_perto = null       # interface que dá para abrir agora (null = nenhuma)
var mensagem_interface = ""
var prompt = null                # ícone "[R] Abrir" na tela

func _ready():
	garantir_acao_interagir()
	prompt = preload("res://Scripts/PromptInteracao.gd").new()
	add_child(prompt)
	$anim.play("idle_down")
	yield(get_tree(), "idle_frame")

# Se a ação "interagir" não existir no Mapa de Entrada, cria com a tecla R.
# Para trocar a tecla, crie a ação "interagir" em Projeto > Configurações do
# Projeto > Mapa de Entrada e escolha a tecla que quiser.
func garantir_acao_interagir():
	if InputMap.has_action("interagir"):
		return
	InputMap.add_action("interagir")
	var tecla = InputEventKey.new()
	tecla.scancode = KEY_R
	InputMap.action_add_event("interagir", tecla)

func salvar():
	Global.player_pos = global_position
	Global.salvar_jogo()

# Andar
func _physics_process(_delta):
	limpar_slot()
	slot()
	motion = Vector2.ZERO
	
	if Input.is_action_just_pressed("f"):
		usar()
	
	if Input.is_action_just_pressed("Bejar"):
		bejar()

	if Input.is_action_just_pressed("interagir"):
		interagir()
	atualizar_prompt()

	# Movimento
	if Input.is_action_pressed("ui_up"):
		motion.y = -1
		ultima_direcao = "up"
	elif Input.is_action_pressed("ui_down"):
		motion.y = 1
		ultima_direcao = "down"

	if Input.is_action_pressed("ui_left"):
		motion.x = -1
		ultima_direcao = "left"
	elif Input.is_action_pressed("ui_right"):
		motion.x = 1
		ultima_direcao = "right"

	motion = motion.normalized() * SPEED
	
	if motion == Vector2.ZERO:
		# Só usa idle se existir
		if ultima_direcao == "up":
			$anim.play("idle_up")
		elif ultima_direcao == "down":
			$anim.play("idle_down")
	else:
		if abs(motion.x) > abs(motion.y):
			if motion.x > 0:
				$anim.play("walk_right")
			else:
				$anim.play("walk_left")
		else:
			if motion.y > 0:
				$anim.play("walk_down")
			else:
				$anim.play("walk_up")

	move_and_slide(motion)
# PAULO DO FUTURO NAO IMPOTA O QUE ACONTEÇAR
#NAO MEXA NO CODIGO DO JOGO

# ---------- INTERAÇÃO COM PAINÉIS ----------
# Quem tem uma interface chama permitir_interacao(interface) quando o jogador
# ENTRA na Area2D e remover_interacao(interface) quando SAI. Entrar na área não
# abre nada: a interface só abre quando o jogador aperta a tecla "interagir".
# A interface precisa ter abrir(mensagem), fechar() e a propriedade visible.
func permitir_interacao(interface, mensagem = ""):
	# Passou direto de um painel para outro: fecha o anterior
	if interface_perto != null and interface_perto != interface and is_instance_valid(interface_perto):
		interface_perto.fechar()
	interface_perto = interface
	mensagem_interface = mensagem
	atualizar_prompt()

func remover_interacao(interface):
	if interface_perto != interface:
		return   # já estamos perto de outro painel; não mexe nele
	if is_instance_valid(interface):
		interface.fechar()
	interface_perto = null
	atualizar_prompt()

func interagir():
	if interface_perto == null or not is_instance_valid(interface_perto):
		return
	if interface_perto.visible:
		interface_perto.fechar()
	else:
		interface_perto.abrir(mensagem_interface)

func atualizar_prompt():
	if interface_perto != null and not is_instance_valid(interface_perto):
		interface_perto = null
	if interface_perto == null:
		prompt.esconder()
	elif interface_perto.visible:
		prompt.mostrar("Fechar")
	else:
		prompt.mostrar("Abrir")

func limpar_slot():
	if Input.is_action_just_pressed("limpar_slot"):
		InventarioManager.slots[InventarioManager.slot_selecionado] = null

func slot():
	if Input.is_action_just_pressed("slot_1"):
		InventarioManager.slot_selecionado = 0
	if Input.is_action_just_pressed("slot_2"):
		InventarioManager.slot_selecionado = 1 
	if Input.is_action_just_pressed("slot_3"):
		InventarioManager.slot_selecionado = 2
	if Input.is_action_just_pressed("slot_4"):
		InventarioManager.slot_selecionado = 3
	if Input.is_action_just_pressed("slot_5"):
		InventarioManager.slot_selecionado = 4

func usar():
	var item = InventarioManager.slots[InventarioManager.slot_selecionado]
	
	if item == null:
		return
	
	if item == "Aspirador":
		usar_aspirador()

func usar_aspirador():
	var area = $Aspirador
	var corpos = area.get_overlapping_bodies()
	
	for body in corpos:
		var alvo = body
		while alvo != null:
			if alvo.is_in_group("fantasma"):
				var posicao_fantasma = alvo.global_position
				alvo.queue_free()
				Global.fantasmas_eliminados += 1
				MissoesManager.registrar("aspirar","fantasmas")
				ao_aspirar(posicao_fantasma)
				return
			alvo = alvo.get_parent()

func bejar():
	# Pega o fantasma hostil mais próximo dentro do alcance
	var alvo = null
	var menor_distancia = RAIO_BEIJO
	
	for fantasma in get_tree().get_nodes_in_group("fantasma"):
		var d = global_position.distance_to(fantasma.global_position)
		if d <= menor_distancia:
			menor_distancia = d
			alvo = fantasma
	
	if alvo == null:
		return
	
	if alvo.limite_aliados_atingido():
		return
	
	if alvo.tentar_aliar():
		print("O fantasma virou aliado!")
		MissoesManager.registrar("beijar","fantasmas")
	else:
		print("O fantasma não aceitou (ou ainda está em cooldown)")
		MissoesManager.registrar("beijar","fantasmas")

func dropar_item(posicao_fantasma):
	var essencia = cena_essencia.instance()
	get_parent().add_child(essencia)
	essencia.global_position = posicao_fantasma
	

func ao_aspirar(posicao_fantasma):
	if randf() * 100 < chance_drop:
		dropar_item(posicao_fantasma)