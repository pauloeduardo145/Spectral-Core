extends Node

const MISSOES = {
	"gerador_1_salacentro": {
		"titulo": "Consertar o gerador",
		"descricao": "O gerador parou de funcionar. Encontre-o e conserte para restaurar a energia.",
		"requisitos": [],
		"objetivos": [{"tipo": "consertar", "alvo": "gerador_1_salacentro", "qtd": 1}],
		"recompensas": [{"tipo": "essencia", "qtd": 5}],
		"categoria": "principal",
		"contador": false,
	},
	"obter_aspirador": {
		"titulo": "Pegar o aspirador",
		"descricao": "Procure um aspirador pela casa.",
		"categoria": "principal",
		"requisitos": [],
		"objetivos": [{"tipo": "pegar", "alvo": "aspirador", "qtd": 1}],
		"recompensas": [],
		"contador": false,
		},
	"obter_essencias": {
		"titulo": "Pegar essências",   # sem número: a fonte da prancheta não tem; o contador mostra o total
		"descricao": "Colete essências espalhadas pelo mapa.",
		"categoria": "secundaria",
		"requisitos": [],
		"objetivos": [{"tipo": "pegar", "alvo": "essencia", "qtd": 5}],
		"recompensas": [{"tipo": "essencia", "qtd": 5}],
		"contador": true,
	},
	"beije_fantasmas":{
		"titulo": "Beije dez garotas fantasmas",
		"descricao": "Encontre as garotas fantasmas e dê um beijo em cada uma.",
		"categoria": "secundaria",
		"requisitos": [],
		"objetivos": [{"tipo": "beijar", "alvo": "fantasmas", "qtd": 10}],
		"recompensas": [{"tipo": "essencia", "qtd": 10}],
		"contador": true,
	},
	"aspirar_fantasmas": {
		"titulo": "Aspirar fantasmas",
		"descricao": "Use o aspirador nos fantasmas.",
		"categoria": "secundaria",
		"requisitos": ["obter_aspirador"],   # só conta depois de pegar o aspirador
		"objetivos": [{"tipo": "aspirar", "alvo": "fantasmas", "qtd": 5}],
		"recompensas": [{"tipo": "essencia", "qtd": 10}],
		"contador": true,
	},
}

var estado = {} # id -> {"feita": false, "progresso": [0]}

func _ready():
	resetar()

func resetar():
	estado = {}

	for id in MISSOES:
		var progresso = []
		for objetivo in MISSOES[id]["objetivos"]:
			progresso.append(0)
		estado[id] = {"feita": false, "progresso": progresso}

func dados_para_salvar():
	return estado.duplicate(true)

func carregar(dados):
	resetar()
	if typeof(dados) != TYPE_DICTIONARY:
		return

	# Compatibilidade com saves antigos: a missão do gerador se chamava "gerador_teste"
	if dados.has("gerador_teste") and not dados.has("gerador_1_salacentro"):
		dados["gerador_1_salacentro"] = dados["gerador_teste"]

	for id in estado:
		if dados.has(id) and typeof(dados[id]) == TYPE_DICTIONARY:
			estado[id]["feita"] = dados[id].get("feita",false)
			var progresso = dados[id].get("progresso", null)
			if typeof(progresso) == TYPE_ARRAY and progresso.size() == estado[id]["progresso"].size():
				estado[id]["progresso"] = progresso

signal missao_concluida(id)
signal progresso_atualizado   # avisa a UI (ex.: prancheta aberta) que um contador mudou


# Chamada por quem faz a ação. Ex.: registrar("consertar", "gerador_1_salacentro")
func registrar(tipo, alvo, qtd = 1):
	var mudou = false

	for id in MISSOES:
		if estado[id]["feita"] or not disponivel(id):
			continue

		var objetivos = MISSOES[id]["objetivos"]
		for i in range(objetivos.size()):
			var obj = objetivos[i]
			if obj["tipo"] == tipo and obj["alvo"] == alvo:
				var antes = estado[id]["progresso"][i]
				estado[id]["progresso"][i] = min(antes + qtd, obj["qtd"])
				if estado[id]["progresso"][i] != antes:
					mudou = true

		if objetivos_completos(id):
			concluir(id)

	# Um único aviso no fim, depois de todas as missões atualizadas
	if mudou:
		emit_signal("progresso_atualizado")


# Só conta se todas as missões exigidas já estiverem feitas
func disponivel(id):
	for requisito in MISSOES[id]["requisitos"]:
		if not estado[requisito]["feita"]:
			return false
	return true


func descricao(id):
	return MISSOES[id].get("descricao", "")


# Soma o progresso e o total de todos os objetivos. Ex.: [3, 5]
func contagem(id):
	var atual = 0
	var total = 0
	var objetivos = MISSOES[id]["objetivos"]
	for i in range(objetivos.size()):
		atual += estado[id]["progresso"][i]
		total += objetivos[i]["qtd"]
	return [atual, total]


# Título pronto para exibir. Ex.: "Pegar 5 essências (3/5)"
func titulo_com_contador(id):
	var titulo = MISSOES[id]["titulo"]
	if MISSOES[id].get("contador", false):
		var c = contagem(id)
		return "%s (%d/%d)" % [titulo, c[0], c[1]]
	return titulo


func objetivos_completos(id):
	var objetivos = MISSOES[id]["objetivos"]
	for i in range(objetivos.size()):
		if estado[id]["progresso"][i] < objetivos[i]["qtd"]:
			return false
	return true


func concluir(id):
	estado[id]["feita"] = true   # primeiro marca, depois entrega: evita entregar duas vezes
	entregar_recompensas(id)
	emit_signal("missao_concluida", id)


func entregar_recompensas(id):
	for recompensa in MISSOES[id]["recompensas"]:
		match recompensa["tipo"]:
			"essencia":
				Global.essencia_fantasma += recompensa["qtd"]
			"item":
				InventarioManager.adicionar_item(recompensa["nome"])
			_:
				print("Recompensa desconhecida: ", recompensa["tipo"])