extends CanvasLayer

# Largura útil da lista no papel. Tem que bater com a largura do
# nó Control/VBoxContainer na cena (margin_left/right = ∓LARGURA/2).
const LARGURA = 330
const RECUO_DESCRICAO = 22   # alinha a descrição com o texto, depois do "[ ] "
const FONTE_NUMEROS = preload("res://Fonts/AldotheApache.ttf")   # tem números

onready var lista_principal = $Control/VBoxContainer/VBoxContainer_TarefasPrincipais
onready var lista_secundaria = $Control/VBoxContainer/VBoxContainer_TarefasSecundarias
onready var fonte = $Control/VBoxContainer/Label_Titulo_Principal.get_font("font")
onready var fonte_2 = $Control/VBoxContainer/Label_Titulo_Secundario.get_font("font")
onready var fonte_descricao = criar_fonte_descricao()


func _ready():
	# Atualiza ao vivo enquanto a prancheta está aberta
	MissoesManager.connect("progresso_atualizado", self, "_ao_mudar_missao")
	MissoesManager.connect("missao_concluida", self, "_ao_mudar_missao")


func _ao_mudar_missao(_id = null):
	if visible:
		atualizar_missoes()


func criar_fonte_descricao():
	var f = fonte_2.duplicate()
	f.size = 16
	return f


func _process(_delta):
	if Global.tem_prancheta:
		usar_prancheta()


func usar_prancheta():
	if Input.is_action_just_pressed("Abrir_prancheta"):
		visible = not visible
		# Prancheta aberta = jogo pausado. Este nó (e o HUD, onde fica o
		# cronômetro) usam pause_mode = Process, por isso continuam rodando.
		get_tree().paused = visible
		if visible:
			atualizar_missoes()


# Segurança: se a prancheta sair da árvore aberta, não deixa o jogo travado
func _exit_tree():
	if visible and get_tree() != null:
		get_tree().paused = false


func limpar(lista):
	for filho in lista.get_children():
		lista.remove_child(filho)
		filho.queue_free()


func atualizar_missoes():
	limpar(lista_principal)
	limpar(lista_secundaria)

	for id in MissoesManager.MISSOES:
		if not MissoesManager.disponivel(id):
			continue

		var missao = MissoesManager.MISSOES[id]
		if missao.get("categoria", "principal") == "principal":
			adicionar_linha(id, lista_principal, fonte)
		else:
			adicionar_linha(id, lista_secundaria, fonte_2)



# A fonte "Inlanders Demo" não tem números (os glifos 0-9 são vazios) nem
# letras acentuadas. Então os acentos são removidos só na hora de exibir, e o
# contador usa outra fonte, que tem números.
func sem_acento(texto):
	var de = "áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ"
	var para = "aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC"
	for i in range(de.length()):
		texto = texto.replace(de[i], para[i])
	return texto


func criar_fonte_numeros(tamanho):
	var f = DynamicFont.new()
	f.font_data = FONTE_NUMEROS
	f.size = tamanho
	return f


func adicionar_linha(id, destino, fonte_da_linha):
	var feita = MissoesManager.estado[id]["feita"]
	var missao = MissoesManager.MISSOES[id]

	var linha = HBoxContainer.new()
	linha.rect_min_size = Vector2(LARGURA, 0)
	destino.add_child(linha)

	# Título
	var label = Label.new()
	label.text = ("[x] " if feita else "[ ] ") + sem_acento(missao["titulo"])
	label.autowrap = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_font_override("font", fonte_da_linha)
	label.add_color_override("font_color", Color(0, 0, 0))
	linha.add_child(label)

	# Contador "(3/5)", só nas missões com "contador": true
	if missao.get("contador", false):
		var c = MissoesManager.contagem(id)
		var contador = Label.new()
		contador.text = " (%d/%d)" % [c[0], c[1]]
		contador.add_font_override("font", criar_fonte_numeros(fonte_da_linha.size))
		contador.add_color_override("font_color", Color(0, 0, 0))
		linha.add_child(contador)

	# Descrição só aparece enquanto a missão não foi concluída
	var texto = MissoesManager.descricao(id)
	if texto != "" and not feita:
		var recuo = MarginContainer.new()
		recuo.add_constant_override("margin_left", RECUO_DESCRICAO)
		destino.add_child(recuo)

		var desc = Label.new()
		desc.text = sem_acento(texto)
		desc.autowrap = true
		desc.rect_min_size = Vector2(LARGURA - RECUO_DESCRICAO, 0)
		desc.add_font_override("font", fonte_descricao)
		desc.add_color_override("font_color", Color(0.25, 0.25, 0.25))
		recuo.add_child(desc)