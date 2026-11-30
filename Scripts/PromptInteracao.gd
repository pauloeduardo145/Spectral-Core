extends CanvasLayer

# Aviso fixo na tela, embaixo e no centro:   [ R ] Abrir   /   [ R ] Fechar
#
# Quem cria é o Player (veja _ready do Player.gd) e quem decide quando aparece
# é o Player também (veja atualizar_prompt). Não precisa de cena.
#
# A letra do ícone é lida do Input Map: se você mudar a tecla da ação
# "interagir" em Projeto > Configurações do Projeto > Mapa de Entrada,
# o ícone muda junto.

const ACAO = "interagir"
const FONTE = preload("res://Fonts/AldotheApache.ttf")

var tecla_label
var texto_label


func _ready():
	layer = 20          # por cima do HUD e das interfaces
	visible = false
	montar()


func montar():
	# Faixa na largura da tela, colada embaixo, com o conteúdo centralizado
	var linha = HBoxContainer.new()
	linha.anchor_left = 0.0
	linha.anchor_right = 1.0
	linha.anchor_top = 1.0
	linha.anchor_bottom = 1.0
	linha.margin_top = -120
	linha.margin_bottom = -70
	linha.alignment = BoxContainer.ALIGN_CENTER
	linha.add_constant_override("separation", 14)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(linha)

	# O "botão" de teclado
	var tecla = PanelContainer.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.08, 0.08, 0.1, 0.92)
	estilo.border_color = Color(1, 1, 1)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 16
	estilo.content_margin_right = 16
	estilo.content_margin_top = 6
	estilo.content_margin_bottom = 6
	tecla.add_stylebox_override("panel", estilo)
	tecla.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(tecla)

	tecla_label = criar_label(30, false)
	tecla.add_child(tecla_label)

	# O texto ao lado ("Abrir" / "Fechar")
	texto_label = criar_label(26, true)
	texto_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(texto_label)


func criar_label(tamanho, com_contorno):
	var fonte = DynamicFont.new()
	fonte.font_data = FONTE
	fonte.size = tamanho
	if com_contorno:
		fonte.outline_size = 3
		fonte.outline_color = Color(0, 0, 0)

	var label = Label.new()
	label.add_font_override("font", fonte)
	label.add_color_override("font_color", Color(1, 1, 1))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func mostrar(texto):
	if visible and texto_label.text == texto:
		return
	tecla_label.text = nome_da_tecla()
	texto_label.text = texto
	visible = true


func esconder():
	visible = false


func nome_da_tecla():
	if InputMap.has_action(ACAO):
		for evento in InputMap.get_action_list(ACAO):
			if evento is InputEventKey:
				var codigo = evento.scancode
				if codigo == 0:
					codigo = evento.physical_scancode
				return OS.get_scancode_string(codigo)
	return "R"
