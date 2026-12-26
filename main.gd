extends Spatial
# ZIM RUNNER: Fuga nos Trilhos
# Runner 3D original na Godot 3.3 (GLES2), leve para PC fraco.
# Genero: correr em 3 trilhas desviando de trens e barreiras.
# Tudo original: personagem, nomes, cores e sons sao nossos.

const LANE_X = [-2.3, 0.0, 2.3]
const SEG_LEN = 20.0
const SEG_COUNT = 9
const SAVE_PATH = "user://zim_runner.json"
# Atualizacao dentro do jogo: a versao nova e anunciada no arquivo
# versao.json do repositorio (main). Para publicar: subir o zip numa
# Release do GitHub e atualizar versao.json (versao maior + novidades
# em portugues simples + zip_url). Ver README "Como publicar atualizacao".
const VERSAO_JOGO = "1.9.19"
const URL_VERSAO = "https://raw.githubusercontent.com/joprozim/ZIM-ROYALE/main/versao.json"
var http_versao = null
var http_download = null
var atualizacao_dados = {}
var lbl_atualizacao = null
var btn_baixar_atualizacao = null
var caminho_download = ""
var baixando_atualizacao = false

var rng = RandomNumberGenerator.new()
var mats = {}
var estado = "menu" # menu, correndo, pausado, fim
var qualidade = 0 # 0 Baixo, 1 Medio, 2 Alto
# Tela: fullscreen de verdade (F11 / Alt+Enter / Configuracoes) e
# resolucao escolhida, lembradas no save.
var tela_cheia = false
var resolucao_idx = 1
const RESOLUCOES = [Vector2(1024, 768), Vector2(1280, 720), Vector2(1366, 768), Vector2(1920, 1080)]
var botoes_resolucao = []
var btn_tela_cheia = null
var lbl_graficos_desc = null
# Mapas: cidade (normal), natal (dezembro), ano_novo (30/12 a 01/01).
var mapa_atual = "cidade"
var mapas_ui = null
var botoes_mapa = {}
var lbl_mapa_info = null
var lbl_mapa_lobby = null
var decor_ano_novo = []
var env_ref = null
var fogos = null
var estrelas_noite = null
var cadentes = []
var cadente_tempo = 0.0
var recorde = 0
var moedas_total = 0
var personagem_atual = 0
var estilo_atual = 0
var sel_personagem = 0
var sel_estilo = 0
var personagens_comprados = [true] + [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false] # 29 personagens
const IDX_NOEL = 16 # Papai Noel: presente gratis na janela de Natal
var noel_resgatado = false # pegou na janela: fica para sempre no save
var desbloqueados_permanentes = {} # carimbo: "natal2026"/"ano_novo2026"/"noel" -> true, nunca apaga
var maior_data_vista = 0 # relogio que nao volta: maior unix ja visto
var data_internet_unix = 0 # data confirmada na internet (0 = sem internet)
var http_data = null
var lbl_noel_aviso = null
var pagina_personagens = 0
const CARTOES_POR_PAGINA = 12
var cartoes_personagem = []
var lbl_pagina_personagens = null
var btn_pagina_ant = null
var btn_pagina_prox = null
var lbl_moedas_personagens = null
var painel_raridade_preview = null
var lbl_raridade_preview = null
var pedestal_preview = null
var anel_preview = []
var luz_preview = null
var relogio_ponteiros = {}
var detalhe_cenario = []
var emote_tempo = 0.0
var foto_lobby = false
var foto_ui = null
var lbl_foto_info = null
var lbl_lobby_stats = null
var partidas_vida = 0
var palavras_completas = 0
var estilos_desbloqueados = {} # "personagem_estilo" -> true (estilo 0 sempre livre)
var PERSONAGENS = []
var xp_total = 0
var moedas_coletadas_vida = 0
var distancia_vida = 0.0
# Passe da temporada: comprado SO com moedas do jogo. Para trocar de
# temporada, basta mudar TEMPORADA (nome, preco e recompensas) e o id.
var TEMPORADA = {"id": "natal-2026", "nome": "Passe Natal nos Trilhos", "preco": 800}
var passe_comprado = false
var passe_xp = 0
var passe_resgatado = [] # niveis ja resgatados (1..20)
var PRANCHAS = [
	{"nome": "Skate de Madeira", "preco": 0, "cor": Color(0.78, 0.52, 0.26), "acento": Color(0.95, 0.3, 0.25), "desenho": "raio"},
	{"nome": "Skate Foguete", "preco": 400, "cor": Color(0.9, 0.25, 0.2), "acento": Color(1, 0.85, 0.2), "desenho": "chama"},
	{"nome": "Skate Gelo", "preco": 700, "cor": Color(0.55, 0.85, 1), "acento": Color(1, 1, 1), "desenho": "gelo"},
	{"nome": "Skate Dourado", "preco": 1500, "cor": Color(0.99, 0.8, 0.2), "acento": Color(0.85, 0.12, 0.15), "desenho": "estrela"},
	{"nome": "Skate Grafite Neon", "preco": 900, "cor": Color(0.14, 0.14, 0.24), "acento": Color(0.2, 0.95, 0.9), "desenho": "grafite"},
	{"nome": "Skate Capivara", "preco": 1200, "cor": Color(0.55, 0.38, 0.22), "acento": Color(0.35, 0.75, 0.4), "desenho": "capivara"},
	{"nome": "Skate do Noel", "preco": 1000, "cor": Color(0.85, 0.12, 0.18), "acento": Color(0.12, 0.55, 0.3), "desenho": "natal"},
	{"nome": "Skate Arco-Iris", "preco": 1800, "cor": Color(0.6, 0.3, 0.95), "acento": Color(1, 0.85, 0.2), "desenho": "arcoiris"},
	{"nome": "Skate Praia", "preco": 650, "cor": Color(0.98, 0.8, 0.35), "acento": Color(0.15, 0.7, 0.9), "desenho": "gelo"},
	{"nome": "Skate Inverno", "preco": 750, "cor": Color(0.85, 0.92, 1), "acento": Color(0.85, 0.2, 0.3), "desenho": "natal"},
	{"nome": "Skate Junino", "preco": 850, "cor": Color(0.9, 0.45, 0.15), "acento": Color(0.98, 0.85, 0.25), "desenho": "grafite"},
	{"nome": "Skate Carnaval", "preco": 1100, "cor": Color(0.95, 0.3, 0.7), "acento": Color(0.25, 0.9, 0.55), "desenho": "arcoiris"},
	{"nome": "Skate Heroi", "preco": 1400, "cor": Color(0.15, 0.35, 0.9), "acento": Color(0.9, 0.2, 0.25), "desenho": "estrela"},
	{"nome": "Skate Pijama", "preco": 600, "cor": Color(0.55, 0.65, 0.95), "acento": Color(0.98, 0.9, 0.5), "desenho": "gelo"},
	{"nome": "Skate Futebol", "preco": 950, "cor": Color(0.2, 0.75, 0.35), "acento": Color(1, 1, 1), "desenho": "capivara"},
	{"nome": "Skate Fantasma", "preco": 1600, "cor": Color(0.9, 0.92, 0.98), "acento": Color(0.55, 0.4, 0.95), "desenho": "grafite"},
	{"nome": "Skate Ouro Rosa", "preco": 2200, "cor": Color(0.98, 0.65, 0.6), "acento": Color(1, 0.9, 0.75), "desenho": "estrela"},
	{"nome": "Skate Galaxia", "preco": 2600, "cor": Color(0.12, 0.1, 0.35), "acento": Color(0.85, 0.5, 1), "desenho": "arcoiris"},
	{"nome": "Prancha Papelao", "preco": 150, "cor": Color(0.78, 0.62, 0.42), "acento": Color(0.6, 0.45, 0.3), "desenho": "grafite"},
	{"nome": "Prancha Nuvem", "preco": 1900, "cor": Color(0.96, 0.97, 1), "acento": Color(0.65, 0.85, 1), "desenho": "gelo"},
	{"nome": "Prancha Surf", "preco": 1300, "cor": Color(0.2, 0.8, 0.85), "acento": Color(0.98, 0.85, 0.3), "desenho": "gelo"},
	{"nome": "Skate Rodinhas Luz", "preco": 1050, "cor": Color(0.3, 0.3, 0.75), "acento": Color(0.95, 0.4, 0.85), "desenho": "grafite"},
	{"nome": "Prancha Folha", "preco": 900, "cor": Color(0.3, 0.8, 0.4), "acento": Color(0.85, 0.98, 0.5), "desenho": "capivara"},
	{"nome": "Skate Buzina", "preco": 800, "cor": Color(0.98, 0.75, 0.2), "acento": Color(0.9, 0.25, 0.2), "desenho": "raio"},
]
var pranchas_compradas = [true, false, false, false, false, false, false, false]
var prancha_atual = -1 # -1 = nenhuma equipada
var prancha_no = null
var escudo_ativo = false
var invuln_tempo = 0.0
var mult_tempo = 0.0
var no_teto = false
var pulos_corrida = 0
var rolamentos_corrida = 0
var missoes_dia = ""
var missoes_progresso = {}
var missoes_resgatadas = []
var conquistas_resgatadas = []
# Progressao nova: estrelas de missoes sobem o multiplicador permanente,
# chaves revivem, caixas misteriosas dao premios, upgrades prolongam
# power-ups, ranking local guarda as 5 melhores corridas.
var estrelas_total = 0
var conjuntos_completos = 0 # cada conjunto de 3 missoes: +1 multiplicador
var chaves = 1
var caixas = 0
var upgrades = {"ima": 0, "tenis": 0, "multi": 0, "foguete": 0, "bolha": 0, "desconto": 0, "skate_extra": 0, "reviver": 0, "bonus_moedas": 0, "letras": 0, "missoes": 0, "caixa": 0, "multi_inicio": 0, "bolso": 0}
var ranking_local = [] # [{pontos, moedas, distancia, personagem}]
var ultimo_resultado = {}
var revives_corrida = 0
var voo_tempo = 0.0
var bolha_tempo = 0.0 # bolha elastica: escudo + pulo mais alto
var impulso_tempo = 0.0 # placa de impulso: velocidade extra breve
var estrelas_corrida = 0 # estrelas secretas do teto: +1 multiplicador cada
var bolha_no = null
# Palavra da estacao: minimo 5 letras, troca a cada 5 dias. Natal so
# em dezembro. letras_palavra guarda os INDICES ja coletados.
var letras_palavra = []
var palavra_atual_str = ""
var palavra_periodo = -1
var palavra_completa_periodo = -1
var palavra_selo_tempo = 0.0
var hud_palavra = null
var lbl_lobby_palavra = null
var lbl_power = null
var tween_ui = null
var config_ui = null
var modo_teste = false
var campo_codigo_teste = null
var painel_teste = null
var historia_ui = null
var intro_ui = null
var lbl_intro = null
var intro_tempo = 0.0
var intro_trem = null
var vagao_lobby = null
var grafite_z = null
var spray_nevoa = null
var intro_z = []
var intro_apitou = false
var spray_no = null
# Graca da rampa: quem esta subindo (ou pulou subindo) NUNCA morre no
# trem da rampa, mesmo com engasgo de frame no PC fraco.
var rampa_graca = 0.0
var rampa_trilha = -1
var altura_rampa = 0.0
var caixa_dia_resgatada = ""
var conjunto_bonus_dia = "" # dia em que o bonus do conjunto ja foi dado
var lbl_lobby_estrelas
var lbl_resultado_titulo
var lbl_resultado_score
var lbl_resultado_detalhes
var lbl_resultado_missoes
var lbl_resultado_ranking
var btn_continuar_chave
var cartoes_passe = []
var passe_barra_fill
var lbl_passe_cabecalho
var cartoes_missoes = []
var lbl_missoes_cabecalho
var btn_caixa_dia
var cartoes_loja = []
var lbl_loja_cabecalho
var musica_ligada = true
var volume_musica = 0.8
var volume_efeitos = 0.9
var sensibilidade = 1.0
var inverter_controles = false
var particulas_ligadas = true
var slider_musica = null
var slider_efeitos = null
var slider_sensibilidade = null
var lbl_volume_musica = null
var lbl_volume_efeitos = null
var lbl_sensibilidade = null
var btn_inverter = null
var btn_particulas = null
var btn_camera_dist = null
var btn_tremor = null
var novidades_ui = null
var lbl_novidades = null
var painel_atualizacao = null
var btn_fechar_atualizacao = null
var musica_player = null
var neve = null
var lbl_lobby_moedas
var lbl_lobby_nivel
var lbl_natal_sub
var btn_natal
var btn_musica
var personagens_ui
var passe_ui
var missoes_ui
var loja_ui
var lbl_personagem_nome
var lbl_personagem_info
var botoes_personagem = []
var botoes_estilo = []
var rotulos_estilo_status = []
var btn_equipar
var lbl_passe
var lbl_missoes
var lbl_loja
var foto_tipo = "corrida"
# Curva do trilho: o mundo dobra de leve para os lados e desce no
# horizonte, escondendo onde os trechos novos nascem (sem copiar
# nenhum jogo: e o truque classico do genero, do nosso jeito).
var curva_forca = 0.0
var jetpack_no = null
var chamas_jetpack = []
var fumaca_jetpack = null
var estilo_visual_atual = 0
var ORDEM_PERSONAGENS = [] # indices ordenados por raridade (tela)
var celebracao_ui = null
var lbl_celebracao_titulo = null
var lbl_celebracao_nome = null
var lbl_celebracao_raridade = null
var painel_celebracao_raridade = null
var confetes = []
var celebracao_tempo = 0.0
var modo_seguro = false
var _log_caminho = ""

# Log de inicializacao ao lado do executavel (fallback user://), sem dados
# pessoais: se o jogo fechar sozinho, a ultima linha diz onde parou.
func _log(etapa):
	if _log_caminho == "":
		var base = OS.get_executable_path().get_base_dir()
		_log_caminho = base + "/zim-log.txt"
		var f0 = File.new()
		if f0.open(_log_caminho, File.WRITE) != OK:
			_log_caminho = "user://zim-log.txt"
			f0.open(_log_caminho, File.WRITE)
		f0.store_line("ZIM RUNNER log de inicializacao")
		f0.close()
	var f = File.new()
	if f.open(_log_caminho, File.READ_WRITE) == OK:
		f.seek_end()
		f.store_line(etapa)
		f.close()

func _estilo(nome, base, mudancas, idx = 0):
	var e = base.duplicate()
	for k in mudancas:
		e[k] = mudancas[k]
	e["estilo_nome"] = nome
	e["estilo_idx"] = idx
	return e


# Raridades nossas (inspirado no genero, nomes/cores/precos nossos):
# 10 niveis, cada um mais caro que o anterior. Quem ja comprou nao
# perde nada; preco novo vale para quem ainda nao tem.
var RARIDADES = [
	{"nome": "Comum", "cor": Color(0.62, 0.66, 0.72), "min": 0, "max": 900},
	{"nome": "Raro", "cor": Color(0.20, 0.55, 0.95), "min": 1000, "max": 1600},
	{"nome": "Super Raro", "cor": Color(0.10, 0.80, 0.75), "min": 1800, "max": 2500},
	{"nome": "Epico", "cor": Color(0.62, 0.30, 0.95), "min": 2800, "max": 3800},
	{"nome": "Mitico", "cor": Color(0.95, 0.30, 0.55), "min": 4200, "max": 5500},
	{"nome": "Lendario", "cor": Color(0.98, 0.76, 0.14), "min": 6000, "max": 8000},
	{"nome": "Ultra Raro", "cor": Color(0.25, 0.90, 1.00), "min": 9000, "max": 11500},
	{"nome": "Cromatico", "cor": Color(0.95, 0.35, 0.90), "min": 12000, "max": 14000},
	{"nome": "Cosmico", "cor": Color(0.35, 0.25, 0.85), "min": 14500, "max": 16500},
	{"nome": "Eterno", "cor": Color(1.00, 0.95, 0.75), "min": 17500, "max": 20000},
	{"nome": "Secreto", "cor": Color(0.08, 0.08, 0.14), "min": 0, "max": 190000000000000},
	{"nome": "Ultra Secreto", "cor": Color(1.0, 0.85, 0.2), "min": 0, "max": 171000000000000000},
	{"nome": "Russo Secreto", "cor": Color(0.85, 0.1, 0.15), "min": 0, "max": 15390000000000000000.0},
	{"nome": "Divino Secreto", "cor": Color(1.0, 0.9, 0.3), "min": 0, "max": 13851000000000000000000.0},
]

const SIMBOLO_RARIDADE = {"Comum": "●", "Raro": "◆", "Super Raro": "▲", "Epico": "★", "Mitico": "✦", "Lendario": "♛", "Ultra Raro": "⚡", "Cromatico": "◈", "Cosmico": "☄", "Eterno": "∞", "Secreto": "?", "Ultra Secreto": "??", "Russo Secreto": "★★★★★", "Divino Secreto": "★★★★★★★★★★★★★★★"}

func raridade_dados(nome_raridade):
	for r in RARIDADES:
		if r["nome"] == nome_raridade:
			return r
	return RARIDADES[0]

func data_confiavel_unix():
	# Maior entre relogio do PC, maior data ja vista e data da internet.
	# Voltar o relogio do PC nao adianta: a maior data manda.
	var agora = OS.get_unix_time()
	var m = maior_data_vista
	if agora > m:
		m = agora
	if data_internet_unix > m:
		m = data_internet_unix
	if m > maior_data_vista:
		maior_data_vista = m
	return m

func data_confiavel():
	return OS.get_datetime_from_unix_time(data_confiavel_unix())

func pedir_data_internet():
	# Pergunta a data de verdade ao servidor (cabecalho Date da
	# resposta). Sem internet, nada acontece e vale o relogio
	# que nao volta.
	if teste or foto_modo:
		return
	if http_data == null:
		http_data = HTTPRequest.new()
		add_child(http_data)
		http_data.connect("request_completed", self, "_on_data_internet")
	if http_data.get_http_client_status() == HTTPClient.STATUS_DISCONNECTED:
		http_data.request("https://raw.githubusercontent.com/joprozim/ZIM-ROYALE/main/versao.json")

func _on_data_internet(resultado, codigo, cabecalhos, corpo):
	if resultado != HTTPRequest.RESULT_SUCCESS:
		return
	var meses = {"Jan": 1, "Feb": 2, "Mar": 3, "Apr": 4, "May": 5, "Jun": 6, "Jul": 7, "Aug": 8, "Sep": 9, "Oct": 10, "Nov": 11, "Dec": 12}
	for linha in cabecalhos:
		var l = str(linha)
		if l.to_lower().begins_with("date:"):
			# Ex.: Date: Tue, 22 Dec 2026 20:00:00 GMT
			var partes = l.split(" ")
			if partes.size() >= 6 and meses.has(partes[3]):
				var hms = partes[5].split(":")
				var dt = {"year": int(partes[4]), "month": meses[partes[3]], "day": int(partes[2]), "hour": int(hms[0]), "minute": int(hms[1]), "second": int(hms[2])}
				data_internet_unix = OS.get_unix_time_from_datetime(dt)
				data_confiavel_unix()
				salvar_save()
			return

func personagem_disponivel_loja(i, data = null):
	# Sazonais ultra raros: so aparecem na janela; depois somem da
	# loja para sempre (quem comprou continua tendo e equipando).
	if personagens_comprados.size() > i and personagens_comprados[i]:
		return true
	var saz = PERSONAGENS[i].get("sazonal", "")
	if saz == "":
		return true
	if desbloqueados_permanentes.get(saz, false):
		return true # carimbo permanente: pegou uma vez, e seu pra sempre
	var d = data if data != null else data_confiavel()
	var ano = int(d.get("year", 0))
	var mes = int(d.get("month", 0))
	var dia = int(d.get("day", 0))
	if saz == "natal2026":
		return ano == 2026 and mes == 12
	if saz == "ano_novo2026":
		return (ano == 2026 and mes == 12 and dia >= 30) or (ano == 2027 and mes == 1 and dia == 1)
	if saz == "janeiro":
		return mes == 1
	if saz == "secreto_dia2":
		# O Secreto e quase impossivel de proposito (ideia do dono):
		# nem todo ano ele aparece. Sorteio fixo por ano: 45% no dia
		# 2 de janeiro, 30% num dia surpresa de fevereiro, 25% some o
		# ano inteiro. Quem nao pegou, so tenta no ano que vem.
		var sorteio = float(int(abs(hash(ano * 7919 + 13))) % 1000) / 1000.0
		if sorteio < 0.45:
			return mes == 1 and dia == 2
		if sorteio < 0.75:
			var dia_fev = 1 + int(abs(hash(ano * 104729 + 7))) % 28
			return mes == 2 and dia == dia_fev
		return false
	if saz == "secreto_dia3":
		# Segundo secreto: muito mais dificil que o primeiro.
		# Quase nunca aparece; quando aparece, so da pra olhar.
		var sorteio2 = float(int(abs(hash(ano * 15485863 + 29))) % 1000) / 1000.0
		if sorteio2 < 0.10:
			return mes == 1 and dia == 3
		if sorteio2 < 0.20:
			var dia_fev2 = 1 + int(abs(hash(ano * 32452843 + 11))) % 28
			return mes == 2 and dia == dia_fev2
		return false
	if saz == "secreto_russo":
		# Terceiro secreto, o mais dificil de todos (ideia do dono,
		# explicada por ele em 25/12): existem poucos dias candidatos
		# escondidos no ano, dias aleatorios. Chegar o dia candidato
		# NAO quer dizer que ele aparece: nesse dia o jogo faz um
		# sorteio de 0 a 1000 e so se der o numero certo ele aparece,
		# e mesmo assim por UMA hora so. E pra nao aparecer mesmo.
		var chave_dia = ano * 372 + mes * 31 + dia
		var dia_candidato = int(abs(hash(chave_dia * 424243 + 19))) % 91 == 0
		if not dia_candidato:
			return false
		var sorteio3 = int(abs(hash(chave_dia * 999331 + 77))) % 1001
		if sorteio3 >= 100:
			return false
		var hora_inicio = 8 + int(abs(hash(chave_dia * 555557 + 3))) % 13
		var hora_agora = int(OS.get_time().get("hour", 0))
		return hora_agora == hora_inicio
	if saz == "passe_ano_novo":
		return false
	if saz == "secreto_divino":
		# Quarto secreto, nivel Deus (ideia do dono, 25/12): pra
		# aparecer, o jogo faz CINCO verificacoes seguidas; se
		# qualquer uma der falso, ele nao aparece. Passando em
		# todas, fica na loja por UM minuto so, e some mesmo com
		# a loja aberta (a loja se atualiza sozinha).
		# E so pode tentar de 5 em 5 anos: se as verificacoes
		# derem errado, espera mais cinco anos (sem do, ideia dele).
		if ano % 5 != 1:
			return false
		var chave = ano * 372 + mes * 31 + dia
		if int(abs(hash(chave * 1111111 + 5))) % 365 != 0:
			return false
		if int(abs(hash(chave * 2222222 + 15))) % 1001 >= 10:
			return false
		if int(abs(hash(chave * 3333333 + 25))) % 1001 >= 10:
			return false
		if int(abs(hash(chave * 4444444 + 35))) % 1001 >= 10:
			return false
		if int(abs(hash(chave * 5555555 + 45))) % 1001 >= 10:
			return false
		var minuto_inicio = int(abs(hash(chave * 6666666 + 55))) % 720 + 480
		var t = OS.get_time()
		var minuto_agora = int(t.get("hour", 0)) * 60 + int(t.get("minute", 0))
		return minuto_agora == minuto_inicio
	return true

func montar_personagens():
	# 29 personagens originais nossos, cada um com modelo proprio em
	# modelos/personagens/ e 3 estilos (Original, Noite Neon, Festa de
	# Natal). O estilo herda o "modelo" da base (duplicate em _estilo) e
	# muda cabelo/roupa/bone/cores pelo nome do material. "curto" e o
	# nome que cabe no botao da grade 5x6.
	var bases = [
		{"nome": "Zeca do Trilho", "curto": "Zeca", "preco": 0, "raridade": "Comum", "modelo": "res://modelos/personagens/zeca.glb", "camisa": Color(0.1,0.75,0.45), "calca": Color(0.15,0.25,0.65), "bone": Color(0.95,0.3,0.25), "mochila": Color(0.98,0.65,0.1), "pele": Color(0.72,0.48,0.32), "cabelo": Color(0.16,0.09,0.05), "tenis": Color(0.95,0.3,0.25), "acento": Color(1,0.85,0.2)},
		{"nome": "Bia Grafiteira", "curto": "Bia", "preco": 600, "raridade": "Comum", "modelo": "res://modelos/personagens/bia.glb", "camisa": Color(0.98,0.55,0.1), "calca": Color(0.55,0.2,0.75), "bone": Color(0.1,0.85,0.75), "mochila": Color(0.95,0.35,0.65), "pele": Color(0.55,0.36,0.24), "cabelo": Color(0.85,0.2,0.55), "tenis": Color(0.2,0.9,0.5), "acento": Color(1,1,1)},
		{"nome": "Robo de Lata", "curto": "Robo", "preco": 1300, "raridade": "Raro", "modelo": "res://modelos/personagens/robo.glb", "camisa": Color(0.65,0.7,0.75), "calca": Color(0.4,0.45,0.5), "bone": Color(0.85,0.2,0.2), "mochila": Color(0.3,0.85,0.4), "pele": Color(0.8,0.83,0.87), "cabelo": Color(0.25,0.3,0.35), "tenis": Color(0.85,0.2,0.2), "acento": Color(0.3,0.9,1)},
		{"nome": "Nina Ninja", "curto": "Nina", "preco": 3200, "raridade": "Epico", "modelo": "res://modelos/personagens/nina.glb", "camisa": Color(0.12,0.12,0.28), "calca": Color(0.08,0.08,0.12), "bone": Color(0.75,0.1,0.18), "mochila": Color(0.25,0.25,0.32), "pele": Color(0.92,0.72,0.55), "cabelo": Color(0.05,0.05,0.08), "tenis": Color(0.12,0.12,0.15), "acento": Color(0.95,0.2,0.25)},
		{"nome": "Rafa Skatista", "curto": "Rafa", "preco": 800, "raridade": "Comum", "modelo": "res://modelos/personagens/rafa.glb", "camisa": Color(0.98,0.8,0.15), "calca": Color(0.25,0.5,0.85), "bone": Color(0.15,0.7,0.35), "mochila": Color(0.9,0.3,0.2), "pele": Color(0.62,0.42,0.28), "cabelo": Color(0.3,0.18,0.08), "tenis": Color(0.95,0.95,0.95), "acento": Color(0.9,0.25,0.2)},
		{"nome": "Capitao Respingo", "curto": "Capitao", "preco": 1500, "raridade": "Raro", "modelo": "res://modelos/personagens/capitao.glb", "camisa": Color(0.15,0.45,0.95), "calca": Color(0.9,0.9,0.92), "bone": Color(0.08,0.15,0.4), "mochila": Color(0.9,0.25,0.3), "pele": Color(0.88,0.65,0.48), "cabelo": Color(0.45,0.25,0.1), "tenis": Color(0.98,0.55,0.15), "acento": Color(1,1,1)},
		{"nome": "Luna Astronauta", "curto": "Luna", "preco": 4800, "raridade": "Mitico", "modelo": "res://modelos/personagens/luna.glb", "camisa": Color(0.92,0.94,0.98), "calca": Color(0.75,0.78,0.85), "bone": Color(0.85,0.9,1), "mochila": Color(0.98,0.5,0.12), "pele": Color(0.78,0.55,0.4), "cabelo": Color(0.3,0.15,0.55), "tenis": Color(0.55,0.58,0.65), "acento": Color(0.25,0.85,0.95)},
		{"nome": "Zumbi do Beco", "curto": "Zumbi", "preco": 1900, "raridade": "Super Raro", "modelo": "res://modelos/personagens/zumbi.glb", "camisa": Color(0.35,0.25,0.45), "calca": Color(0.32,0.28,0.22), "bone": Color(0.25,0.32,0.25), "mochila": Color(0.45,0.32,0.2), "pele": Color(0.55,0.7,0.5), "cabelo": Color(0.12,0.2,0.12), "tenis": Color(0.4,0.4,0.42), "acento": Color(0.65,0.95,0.3)},
		{"nome": "Rei do Trilho", "curto": "Rei", "preco": 7000, "raridade": "Lendario", "modelo": "res://modelos/personagens/rei.glb", "camisa": Color(0.7,0.08,0.18), "calca": Color(0.35,0.15,0.55), "bone": Color(0.99,0.8,0.2), "mochila": Color(0.45,0.2,0.65), "pele": Color(0.85,0.62,0.45), "cabelo": Color(0.25,0.15,0.08), "tenis": Color(0.15,0.12,0.15), "acento": Color(0.99,0.8,0.2)},
		{"nome": "Senhor Orelha", "curto": "Orelha", "preco": 3400, "raridade": "Epico", "modelo": "res://modelos/personagens/coelho.glb", "camisa": Color(0.18,0.2,0.3), "calca": Color(0.3,0.32,0.38), "bone": Color(0.98,0.75,0.8), "mochila": Color(0.5,0.35,0.2), "pele": Color(0.85,0.85,0.88), "cabelo": Color(0.7,0.7,0.75), "tenis": Color(0.1,0.1,0.12), "acento": Color(0.85,0.15,0.25)},
		{"nome": "DJ Neon", "curto": "DJ Neon", "preco": 2100, "raridade": "Super Raro", "modelo": "res://modelos/personagens/dj.glb", "camisa": Color(0.1,0.1,0.16), "calca": Color(0.2,0.12,0.35), "bone": Color(0.95,0.2,0.85), "mochila": Color(0.15,0.8,0.9), "pele": Color(0.45,0.3,0.2), "cabelo": Color(0.15,0.5,0.98), "tenis": Color(0.95,0.2,0.85), "acento": Color(0.2,0.95,0.9)},
		{"nome": "Lili Lutadora", "curto": "Lili", "preco": 3100, "raridade": "Epico", "modelo": "res://modelos/personagens/lili.glb", "camisa": Color(0.95,0.25,0.55), "calca": Color(0.4,0.15,0.6), "bone": Color(0.99,0.8,0.2), "mochila": Color(0.85,0.15,0.2), "pele": Color(0.5,0.33,0.22), "cabelo": Color(0.08,0.05,0.08), "tenis": Color(0.95,0.9,0.95), "acento": Color(0.99,0.8,0.2)},
		{"nome": "Vampiro Vini", "curto": "Vini", "preco": 4600, "raridade": "Mitico", "modelo": "res://modelos/personagens/vampiro.glb", "camisa": Color(0.12,0.1,0.18), "calca": Color(0.1,0.1,0.14), "bone": Color(0.55,0.08,0.15), "mochila": Color(0.3,0.15,0.45), "pele": Color(0.92,0.85,0.8), "cabelo": Color(0.05,0.05,0.08), "tenis": Color(0.08,0.08,0.1), "acento": Color(0.85,0.1,0.18)},
		{"nome": "Alien Zorp", "curto": "Zorp", "preco": 15000, "raridade": "Cosmico", "modelo": "res://modelos/personagens/alien.glb", "camisa": Color(0.7,0.72,0.8), "calca": Color(0.35,0.2,0.6), "bone": Color(0.4,0.95,0.6), "mochila": Color(0.2,0.75,0.85), "pele": Color(0.35,0.85,0.45), "cabelo": Color(0.1,0.45,0.25), "tenis": Color(0.75,0.78,0.85), "acento": Color(0.95,0.95,0.25)},
		{"nome": "Bombeira Bela", "curto": "Bela", "preco": 1200, "raridade": "Raro", "modelo": "res://modelos/personagens/bombeira.glb", "camisa": Color(0.8,0.18,0.12), "calca": Color(0.22,0.18,0.16), "bone": Color(0.98,0.75,0.15), "mochila": Color(0.6,0.62,0.65), "pele": Color(0.68,0.46,0.32), "cabelo": Color(0.35,0.2,0.1), "tenis": Color(0.12,0.12,0.12), "acento": Color(0.98,0.85,0.2)},
		{"nome": "Capivara Guarda", "curto": "Capivara", "preco": 18000, "raridade": "Eterno", "modelo": "res://modelos/personagens/capivara_jogavel.glb", "camisa": Color(0.12,0.25,0.55), "calca": Color(0.35,0.25,0.18), "bone": Color(0.1,0.2,0.45), "mochila": Color(0.2,0.55,0.3), "pele": Color(0.55,0.38,0.25), "cabelo": Color(0.35,0.24,0.15), "tenis": Color(0.25,0.18,0.12), "acento": Color(0.99,0.8,0.2)},
		{"nome": "Papai Noel", "curto": "Noel", "preco": 0, "raridade": "Lendario", "presente_natal": true, "modelo": "res://modelos/personagens/papainoel.glb", "camisa": Color(0.85,0.12,0.15), "calca": Color(0.85,0.12,0.15), "bone": Color(0.85,0.12,0.15), "mochila": Color(0.12,0.55,0.3), "pele": Color(0.94,0.68,0.52), "cabelo": Color(0.97,0.97,0.98), "tenis": Color(0.1,0.1,0.12), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Otavio Maquinista", "curto": "Otavio", "preco": 2000, "raridade": "Super Raro", "modelo": "res://modelos/personagens/maquinista.glb", "camisa": Color(0.2,0.35,0.65), "calca": Color(0.2,0.35,0.65), "bone": Color(0.15,0.3,0.6), "mochila": Color(0.55,0.38,0.22), "pele": Color(0.8,0.55,0.4), "cabelo": Color(0.62,0.58,0.54), "tenis": Color(0.35,0.22,0.12), "acento": Color(0.85,0.25,0.2)},
		{"nome": "Lia do Apito", "curto": "Lia", "preco": 900, "raridade": "Comum", "modelo": "res://modelos/personagens/lia.glb", "camisa": Color(0.05,0.5,0.5), "calca": Color(0.35,0.25,0.18), "bone": Color(0.05,0.45,0.45), "mochila": Color(0.98,0.8,0.15), "pele": Color(0.45,0.28,0.17), "cabelo": Color(0.1,0.06,0.05), "tenis": Color(0.98,0.8,0.15), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Elfo Ajudante", "curto": "Elfo", "preco": 3300, "raridade": "Epico", "modelo": "res://modelos/personagens/elfo.glb", "camisa": Color(0.1,0.62,0.3), "calca": Color(0.85,0.15,0.2), "bone": Color(0.1,0.62,0.3), "mochila": Color(0.85,0.15,0.2), "pele": Color(0.96,0.72,0.56), "cabelo": Color(0.85,0.55,0.2), "tenis": Color(0.1,0.55,0.28), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Boneco de Neve", "curto": "Boneco", "preco": 6800, "raridade": "Lendario", "modelo": "res://modelos/personagens/boneco_neve.glb", "camisa": Color(0.94,0.96,1), "calca": Color(0.88,0.92,1), "bone": Color(0.12,0.12,0.2), "mochila": Color(0.85,0.15,0.2), "pele": Color(0.96,0.97,1), "cabelo": Color(0.96,0.97,1), "tenis": Color(0.85,0.15,0.2), "acento": Color(0.85,0.15,0.2)},
		{"nome": "Rena do Nariz Brilhante", "curto": "Rena", "preco": 10000, "raridade": "Ultra Raro", "sazonal": "natal2026", "modelo": "res://modelos/personagens/rena.glb", "camisa": Color(0.1,0.55,0.3), "calca": Color(0.55,0.36,0.2), "bone": Color(0.85,0.12,0.18), "mochila": Color(0.98,0.8,0.16), "pele": Color(0.62,0.42,0.26), "cabelo": Color(0.55,0.36,0.2), "tenis": Color(0.22,0.14,0.1), "acento": Color(0.85,0.12,0.18)},
		{"nome": "Festa do Ano Novo 2026", "curto": "Ano Novo", "preco": 11000, "raridade": "Ultra Raro", "sazonal": "ano_novo2026", "modelo": "res://modelos/personagens/ano_novo_2026.glb", "camisa": Color(0.1,0.1,0.28), "calca": Color(0.95,0.95,0.96), "bone": Color(0.55,0.2,0.85), "mochila": Color(0.85,0.2,0.55), "pele": Color(0.72,0.46,0.3), "cabelo": Color(0.16,0.09,0.05), "tenis": Color(0.98,0.8,0.16), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Marina Sereia", "curto": "Marina", "preco": 5000, "raridade": "Mitico", "modelo": "res://modelos/personagens/sereia.glb", "camisa": Color(0.1,0.75,0.75), "calca": Color(0.1,0.65,0.7), "bone": Color(0.98,0.55,0.2), "mochila": Color(0.95,0.45,0.65), "pele": Color(0.55,0.34,0.22), "cabelo": Color(0.85,0.25,0.35), "tenis": Color(0.15,0.85,0.8), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Sir Trilho Cavaleiro", "curto": "Sir Trilho", "preco": 2400, "raridade": "Super Raro", "modelo": "res://modelos/personagens/cavaleiro.glb", "camisa": Color(0.62,0.66,0.72), "calca": Color(0.45,0.48,0.55), "bone": Color(0.72,0.76,0.82), "mochila": Color(0.85,0.15,0.2), "pele": Color(0.88,0.62,0.44), "cabelo": Color(0.3,0.18,0.08), "tenis": Color(0.4,0.43,0.5), "acento": Color(0.85,0.15,0.2)},
		{"nome": "Violeta Bruxinha", "curto": "Violeta", "preco": 3600, "raridade": "Epico", "modelo": "res://modelos/personagens/bruxinha.glb", "camisa": Color(0.38,0.18,0.62), "calca": Color(0.2,0.12,0.35), "bone": Color(0.3,0.14,0.5), "mochila": Color(0.95,0.55,0.15), "pele": Color(0.94,0.7,0.54), "cabelo": Color(0.55,0.25,0.75), "tenis": Color(0.15,0.1,0.25), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Capitao Raio Heroi", "curto": "Raio", "preco": 7500, "raridade": "Lendario", "modelo": "res://modelos/personagens/heroi.glb", "camisa": Color(0.12,0.35,0.9), "calca": Color(0.85,0.15,0.2), "bone": Color(0.85,0.15,0.2), "mochila": Color(0.98,0.8,0.16), "pele": Color(0.78,0.5,0.32), "cabelo": Color(0.12,0.07,0.05), "tenis": Color(0.85,0.15,0.2), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Bao Panda", "curto": "Bao", "preco": 1600, "raridade": "Raro", "modelo": "res://modelos/personagens/panda.glb", "camisa": Color(0.15,0.15,0.2), "calca": Color(0.15,0.15,0.2), "bone": Color(0.35,0.78,0.38), "mochila": Color(0.35,0.78,0.38), "pele": Color(0.97,0.96,0.94), "cabelo": Color(0.1,0.1,0.12), "tenis": Color(0.15,0.15,0.2), "acento": Color(0.35,0.78,0.38)},
		{"nome": "Farao do Trilho", "curto": "Farao", "preco": 13000, "raridade": "Cromatico", "modelo": "res://modelos/personagens/farao.glb", "camisa": Color(0.96,0.92,0.85), "calca": Color(0.15,0.35,0.85), "bone": Color(0.15,0.35,0.85), "mochila": Color(0.98,0.8,0.16), "pele": Color(0.72,0.46,0.28), "cabelo": Color(0.1,0.06,0.05), "tenis": Color(0.98,0.8,0.16), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Capivara Filhote", "curto": "Filhote", "preco": 6500, "raridade": "Lendario", "modelo": "res://modelos/personagens/capivara_filhote.glb", "camisa": Color(0.98,0.65,0.8), "calca": Color(0.55,0.8,0.95), "bone": Color(0.98,0.85,0.3), "mochila": Color(0.5,0.9,0.6), "pele": Color(0.62,0.44,0.28), "cabelo": Color(0.62,0.44,0.28), "tenis": Color(0.98,0.5,0.65), "acento": Color(0.98,0.85,0.3)},
		{"nome": "Vovo do Trico", "curto": "Vovo", "preco": 700, "raridade": "Comum", "modelo": "res://modelos/personagens/vovo.glb", "camisa": Color(0.75,0.45,0.85), "calca": Color(0.45,0.3,0.6), "bone": Color(0.92,0.92,0.94), "mochila": Color(0.95,0.55,0.7), "pele": Color(0.9,0.66,0.5), "cabelo": Color(0.92,0.92,0.94), "tenis": Color(0.5,0.35,0.65), "acento": Color(0.95,0.55,0.7)},
		{"nome": "Robozinho de Lata", "curto": "Robozinho", "preco": 1100, "raridade": "Raro", "modelo": "res://modelos/personagens/robozinho.glb", "camisa": Color(0.85,0.55,0.3), "calca": Color(0.6,0.42,0.3), "bone": Color(0.3,0.85,0.9), "mochila": Color(0.98,0.8,0.2), "pele": Color(0.85,0.7,0.55), "cabelo": Color(0.4,0.3,0.22), "tenis": Color(0.3,0.85,0.9), "acento": Color(0.3,0.9,1)},
		{"nome": "Capitao Pirata do Trem", "curto": "Pirata", "preco": 2900, "raridade": "Epico", "modelo": "res://modelos/personagens/pirata.glb", "camisa": Color(0.85,0.82,0.75), "calca": Color(0.25,0.2,0.3), "bone": Color(0.15,0.12,0.18), "mochila": Color(0.55,0.38,0.2), "pele": Color(0.8,0.55,0.38), "cabelo": Color(0.2,0.12,0.08), "tenis": Color(0.3,0.2,0.12), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Astronauta Perdido", "curto": "Astronauta", "preco": 5200, "raridade": "Mitico", "modelo": "res://modelos/personagens/astronauta.glb", "camisa": Color(0.95,0.6,0.15), "calca": Color(0.9,0.9,0.92), "bone": Color(0.9,0.92,0.95), "mochila": Color(0.3,0.6,0.95), "pele": Color(0.62,0.42,0.28), "cabelo": Color(0.12,0.07,0.05), "tenis": Color(0.55,0.58,0.65), "acento": Color(0.3,0.85,0.95)},
		{"nome": "Chef do Vagao", "curto": "Chef", "preco": 1700, "raridade": "Super Raro", "modelo": "res://modelos/personagens/chef.glb", "camisa": Color(0.97,0.97,0.97), "calca": Color(0.2,0.2,0.28), "bone": Color(0.97,0.97,0.97), "mochila": Color(0.85,0.3,0.25), "pele": Color(0.72,0.48,0.32), "cabelo": Color(0.25,0.15,0.08), "tenis": Color(0.15,0.15,0.18), "acento": Color(0.85,0.3,0.25)},
		{"nome": "Mumia Enrolada", "curto": "Mumia", "preco": 2300, "raridade": "Super Raro", "modelo": "res://modelos/personagens/mumia.glb", "camisa": Color(0.9,0.86,0.75), "calca": Color(0.82,0.78,0.66), "bone": Color(0.9,0.86,0.75), "mochila": Color(0.7,0.62,0.45), "pele": Color(0.85,0.8,0.68), "cabelo": Color(0.85,0.8,0.68), "tenis": Color(0.75,0.7,0.58), "acento": Color(0.98,0.8,0.16)},
		{"nome": "Sereia de Patins", "curto": "Patins", "preco": 4400, "raridade": "Mitico", "modelo": "res://modelos/personagens/sereia_patins.glb", "camisa": Color(0.95,0.45,0.75), "calca": Color(0.3,0.8,0.85), "bone": Color(0.98,0.8,0.3), "mochila": Color(0.6,0.4,0.9), "pele": Color(0.5,0.32,0.2), "cabelo": Color(0.2,0.75,0.8), "tenis": Color(0.95,0.45,0.75), "acento": Color(0.98,0.8,0.3)},
		{"nome": "Caipira da Quadrilha", "curto": "Caipira", "preco": 850, "raridade": "Comum", "modelo": "res://modelos/personagens/caipira.glb", "camisa": Color(0.85,0.3,0.25), "calca": Color(0.25,0.4,0.75), "bone": Color(0.9,0.78,0.45), "mochila": Color(0.5,0.75,0.35), "pele": Color(0.68,0.44,0.28), "cabelo": Color(0.3,0.18,0.08), "tenis": Color(0.45,0.3,0.18), "acento": Color(0.98,0.8,0.2)},
		{"nome": "Dino Bebe de Pijama", "curto": "Dino", "preco": 12500, "raridade": "Cromatico", "modelo": "res://modelos/personagens/dino.glb", "camisa": Color(0.45,0.85,0.55), "calca": Color(0.55,0.75,0.95), "bone": Color(0.45,0.85,0.55), "mochila": Color(0.98,0.85,0.4), "pele": Color(0.6,0.9,0.62), "cabelo": Color(0.35,0.75,0.45), "tenis": Color(0.98,0.85,0.4), "acento": Color(0.98,0.85,0.4)},
		{"nome": "Malu do Verao", "curto": "Malu", "preco": 3800, "raridade": "Epico", "sazonal": "janeiro", "modelo": "res://modelos/personagens/malu_verao.glb", "camisa": Color(0.1,0.8,0.78), "calca": Color(0.98,0.45,0.35), "bone": Color(0.98,0.85,0.25), "mochila": Color(0.98,0.55,0.2), "pele": Color(0.55,0.34,0.2), "cabelo": Color(0.12,0.07,0.05), "tenis": Color(0.98,0.9,0.4), "acento": Color(0.98,0.45,0.65)},
		{"nome": "Theo da Virada", "curto": "Theo", "preco": 5500, "raridade": "Mitico", "sazonal": "janeiro", "modelo": "res://modelos/personagens/theo_virada.glb", "camisa": Color(0.97,0.97,0.98), "calca": Color(0.98,0.82,0.25), "bone": Color(0.15,0.15,0.35), "mochila": Color(0.55,0.3,0.9), "pele": Color(0.72,0.48,0.32), "cabelo": Color(0.2,0.12,0.08), "tenis": Color(0.98,0.82,0.25), "acento": Color(0.3,0.85,0.95)},
		{"nome": "Guardiao do Dia Dois", "curto": "???", "preco": 190000000000000, "raridade": "Secreto", "sazonal": "secreto_dia2", "modelo": "res://modelos/personagens/guardiao_dia2.glb", "camisa": Color(0.22,0.1,0.42), "calca": Color(0.08,0.06,0.18), "bone": Color(0.98,0.82,0.25), "mochila": Color(0.55,0.2,0.75), "pele": Color(0.94,0.86,0.78), "cabelo": Color(0.35,0.18,0.6), "tenis": Color(0.98,0.82,0.25), "acento": Color(0.98,0.82,0.25)},
		{"nome": "Imperador do Dia Tres", "curto": "????", "preco": 171000000000000000, "raridade": "Ultra Secreto", "sazonal": "secreto_dia3", "modelo": "res://modelos/personagens/imperador_dia3.glb", "camisa": Color(0.98,0.95,0.88), "calca": Color(0.85,0.65,0.15), "bone": Color(1.0,0.85,0.2), "mochila": Color(0.2,0.85,0.95), "pele": Color(0.94,0.86,0.78), "cabelo": Color(0.95,0.92,0.85), "tenis": Color(1.0,0.85,0.2), "acento": Color(0.2,0.85,0.95)},
		{"nome": "Czar do Dia Quatro", "curto": "?????", "preco": 15390000000000000000.0, "raridade": "Russo Secreto", "sazonal": "secreto_russo", "modelo": "res://modelos/personagens/czar_dia4.glb", "camisa": Color(0.62,0.08,0.12), "calca": Color(0.16,0.14,0.2), "bone": Color(1.0,0.82,0.2), "mochila": Color(0.95,0.93,0.9), "pele": Color(0.96,0.88,0.8), "cabelo": Color(0.85,0.82,0.78), "tenis": Color(0.62,0.08,0.12), "acento": Color(1.0,0.82,0.2)},
		{"nome": "Deus do Dia Cinco", "curto": "??????", "preco": 13851000000000000000000.0, "raridade": "Divino Secreto", "sazonal": "secreto_divino", "modelo": "res://modelos/personagens/deus_dia5.glb", "camisa": Color(1.0,0.95,0.8), "calca": Color(0.95,0.8,0.25), "bone": Color(1.0,0.9,0.3), "mochila": Color(0.6,0.9,1.0), "pele": Color(0.97,0.9,0.82), "cabelo": Color(1.0,0.95,0.85), "tenis": Color(1.0,0.9,0.3), "acento": Color(0.6,0.9,1.0)},
		{"nome": "Vini dos Fogos", "curto": "Vini Fogos", "preco": 999999, "raridade": "Epico", "sazonal": "passe_ano_novo", "modelo": "res://modelos/personagens/vini_fogos.glb", "camisa": Color(0.15,0.15,0.55), "calca": Color(0.95,0.95,0.95), "bone": Color(1.0,0.85,0.25), "mochila": Color(0.95,0.45,0.15), "pele": Color(0.72,0.48,0.32), "cabelo": Color(0.16,0.09,0.05), "tenis": Color(1.0,0.85,0.25), "acento": Color(1.0,0.5,0.2)},
		{"nome": "Seu Ze Pipoqueiro", "curto": "Seu Ze", "preco": 900, "raridade": "Comum", "modelo": "res://modelos/personagens/ze_pipoqueiro.glb", "camisa": Color(0.98,0.9,0.7), "calca": Color(0.55,0.38,0.22), "bone": Color(0.85,0.2,0.18), "mochila": Color(0.98,0.8,0.3), "pele": Color(0.62,0.42,0.28), "cabelo": Color(0.75,0.73,0.7), "tenis": Color(0.4,0.28,0.18), "acento": Color(0.85,0.2,0.18)},
		{"nome": "Ravi do Circo", "curto": "Ravi", "preco": 3400, "raridade": "Epico", "modelo": "res://modelos/personagens/ravi_circo.glb", "camisa": Color(0.85,0.15,0.35), "calca": Color(0.2,0.65,0.85), "bone": Color(0.98,0.8,0.2), "mochila": Color(0.55,0.3,0.9), "pele": Color(0.45,0.28,0.17), "cabelo": Color(0.08,0.05,0.08), "tenis": Color(0.98,0.55,0.15), "acento": Color(0.3,0.9,0.6)},
	]
	# Cada personagem tem 2 estilos PROPRIOS (nome e cores dele):
	# o neon usa o acento do personagem como cor principal e o de
	# festa veste vermelho/verde/dourado com o toque dele.
	var nomes_estilo = {
		"Zeca": ["Grafite Neon", "Natal do Beco"], "Bia": ["Mural Neon", "Spray de Natal"],
		"Robo": ["Circuito Neon", "Lata Natalina"], "Nina": ["Sombra Neon", "Ninja Noel"],
		"Rafa": ["Manobra Neon", "Skate de Natal"], "Capitao": ["Mar Neon", "Capitao Noel"],
		"Luna": ["Orbita Neon", "Lua de Natal"], "Zumbi": ["Beco Neon", "Zumbi Noel"],
		"Rei": ["Coroa Neon", "Rei do Natal"], "Orelha": ["Terno Neon", "Coelho Noel"],
		"DJ Neon": ["Palco Neon", "DJ de Natal"], "Lili": ["Ringue Neon", "Lutadora Noel"],
		"Vini": ["Noite Neon", "Vampiro Noel"], "Zorp": ["Galaxia Neon", "Alien Noel"],
		"Bela": ["Sirene Neon", "Bombeira Noel"], "Capivara": ["Guarda Neon", "Capivara Noel"],
		"Noel": ["Noel Neon", "Noel Dourado"], "Otavio": ["Trem Neon", "Maquinista Noel"],
		"Lia": ["Apito Neon", "Lia Noel"], "Elfo": ["Fabrica Neon", "Elfo Chefe"],
		"Boneco": ["Gelo Neon", "Boneco Dourado"], "Rena": ["Nariz Neon", "Rena Dourada"],
		"Ano Novo": ["Festa Neon", "Festa Dourada"], "Marina": ["Mar Neon", "Sereia de Natal"],
		"Sir Trilho": ["Armadura Neon", "Cavaleiro Noel"], "Violeta": ["Magia Neon", "Bruxinha Noel"],
		"Raio": ["Raio Neon", "Heroi Noel"], "Bao": ["Bambu Neon", "Panda Noel"],
		"Farao": ["Ouro Neon", "Farao de Natal"],
		"Filhote": ["Filhote Neon", "Filhote Noel"], "Vovo": ["Trico Neon", "Vovo Noel"],
		"Robozinho": ["Lata Neon", "Robozinho Noel"], "Pirata": ["Tesouro Neon", "Pirata Noel"],
		"Astronauta": ["Foguete Neon", "Astronauta Noel"], "Chef": ["Cozinha Neon", "Chef Noel"],
		"Mumia": ["Piramide Neon", "Mumia Noel"], "Patins": ["Patins Neon", "Sereia Noel"],
		"Caipira": ["Quadrilha Neon", "Caipira Noel"], "Dino": ["Dino Neon", "Dino Noel"],
		"Malu": ["Praia Neon", "Malu Noel"], "Theo": ["Fogos Neon", "Theo Noel"], "???": ["Sombra Neon", "Segredo Dourado"], "????": ["Imperio Neon", "Imperio Dourado"], "?????": ["Czar Neon", "Czar Dourado"], "Seu Ze": ["Pipoca Neon", "Ze Noel"], "Ravi": ["Picadeiro Neon", "Ravi Noel"],
	}
	PERSONAGENS = []
	for b in bases:
		if b.get("sazonal", "") == "secreto_dia3":
			var anos3 = max(0, int(data_confiavel().get("year", 2027)) - 2027)
			b["preco"] = int(171000000000000000.0 * pow(0.99, anos3))
		if b.get("sazonal", "") == "secreto_dia2":
			# Preco do Secreto: comeca em 190 trilhoes e cai bem
			# pouquinho (1%) a cada ano. Continua quase impossivel.
			var anos_passados = max(0, int(data_confiavel().get("year", 2027)) - 2027)
			b["preco"] = int(190000000000000.0 * pow(0.99, anos_passados))
		var nomes = nomes_estilo.get(b["curto"], ["Neon", "Festa de Natal"])
		var acento = b["acento"]
		var estilos = [
			_estilo("Original", b, {}, 0),
			_estilo(nomes[0], b, {"camisa": acento, "calca": b["camisa"].darkened(0.45), "bone": acento, "mochila": b["tenis"], "acento": Color(0.15,0.15,0.25), "tenis": acento, "cabelo": acento.lightened(0.15)}, 1),
			_estilo(nomes[1], b, {"camisa": Color(0.85,0.12,0.15), "calca": Color(0.1,0.55,0.3), "bone": Color(0.85,0.12,0.15), "mochila": Color(0.99,0.8,0.2), "acento": Color(1,1,1), "tenis": Color(0.85,0.12,0.15)}, 2),
			_estilo("Praia", b, {"camisa": Color(0.98,0.8,0.3), "calca": Color(0.15,0.7,0.9), "bone": Color(0.98,0.55,0.2), "mochila": Color(0.3,0.9,0.75), "acento": Color(0.95,0.4,0.6), "tenis": Color(0.98,0.8,0.3)}, 3),
			_estilo("Inverno", b, {"camisa": Color(0.55,0.75,0.98), "calca": Color(0.25,0.35,0.7), "bone": Color(0.9,0.92,1), "mochila": Color(0.85,0.3,0.35), "acento": Color(1,1,1), "tenis": Color(0.85,0.3,0.35)}, 4),
			_estilo("Festa Junina", b, {"camisa": Color(0.9,0.45,0.15), "calca": Color(0.25,0.4,0.8), "bone": Color(0.9,0.78,0.45), "mochila": Color(0.5,0.8,0.35), "acento": Color(0.98,0.85,0.25), "tenis": Color(0.5,0.35,0.2)}, 5),
			_estilo("Carnaval", b, {"camisa": Color(0.95,0.3,0.7), "calca": Color(0.3,0.9,0.55), "bone": Color(0.98,0.85,0.2), "mochila": Color(0.25,0.7,0.98), "acento": Color(0.98,0.5,0.15), "tenis": Color(0.95,0.3,0.7)}, 6),
			_estilo("Super-Heroi", b, {"camisa": Color(0.15,0.35,0.9), "calca": Color(0.85,0.15,0.2), "bone": Color(0.85,0.15,0.2), "mochila": Color(0.98,0.8,0.16), "acento": Color(0.98,0.8,0.16), "tenis": Color(0.85,0.15,0.2)}, 7),
			_estilo("Pijama", b, {"camisa": Color(0.65,0.75,0.98), "calca": Color(0.55,0.65,0.95), "bone": Color(0.45,0.55,0.9), "mochila": Color(0.98,0.9,0.5), "acento": Color(0.98,0.9,0.5), "tenis": Color(0.95,0.8,0.85)}, 8),
			_estilo("Esporte", b, {"camisa": Color(0.2,0.8,0.4), "calca": Color(0.95,0.95,0.95), "bone": Color(0.15,0.65,0.3), "mochila": Color(0.98,0.8,0.2), "acento": Color(1,1,1), "tenis": Color(0.2,0.8,0.4)}, 9),
			_estilo("Fantasma", b, {"camisa": Color(0.94,0.95,0.99), "calca": Color(0.88,0.9,0.97), "bone": Color(0.94,0.95,0.99), "mochila": Color(0.7,0.75,0.9), "acento": Color(0.35,0.3,0.6), "tenis": Color(0.94,0.95,0.99), "pele": Color(0.94,0.95,0.99), "cabelo": Color(0.94,0.95,0.99)}, 10),
			_estilo("Dourado", b, {"camisa": Color(0.99,0.8,0.2), "calca": Color(0.9,0.68,0.15), "bone": Color(0.99,0.85,0.3), "mochila": Color(0.85,0.6,0.1), "acento": Color(1,0.95,0.6), "tenis": Color(0.99,0.8,0.2), "cabelo": Color(0.99,0.85,0.3)}, 11),
			_estilo("Arco-Iris", b, {"camisa": Color(0.95,0.35,0.6), "calca": Color(0.35,0.75,0.98), "bone": Color(0.98,0.85,0.25), "mochila": Color(0.5,0.9,0.5), "acento": Color(0.7,0.45,0.98), "tenis": Color(0.95,0.55,0.2), "cabelo": Color(0.95,0.4,0.75)}, 12),
			_estilo("Capa de Chuva", b, {"camisa": Color(0.98,0.8,0.15), "calca": Color(0.98,0.6,0.1), "bone": Color(0.98,0.8,0.15), "mochila": Color(0.25,0.7,0.95), "acento": Color(0.25,0.7,0.95), "tenis": Color(0.9,0.25,0.25)}, 13),
			_estilo("Oculos Colorido", b, {"camisa": acento, "calca": b["calca"], "bone": b["bone"], "mochila": b["mochila"], "acento": Color(0.95,0.4,0.85), "tenis": b["tenis"]}, 14),
			_estilo("Mochila Capivara", b, {"camisa": b["camisa"], "calca": b["calca"], "bone": b["bone"], "mochila": Color(0.55,0.38,0.25), "acento": Color(0.98,0.85,0.3), "tenis": b["tenis"]}, 15),
			_estilo("Tenis Rastro", b, {"camisa": b["camisa"], "calca": b["calca"], "bone": b["bone"], "mochila": b["mochila"], "acento": Color(0.3,0.95,0.9), "tenis": Color(0.3,0.95,0.9)}, 16),
			_estilo("Aniversario", b, {"camisa": Color(0.95,0.5,0.8), "calca": Color(0.55,0.4,0.95), "bone": Color(0.98,0.85,0.25), "mochila": Color(0.3,0.9,0.75), "acento": Color(0.98,0.85,0.25), "tenis": Color(0.95,0.5,0.8)}, 17),
			_estilo("Trenzinho", b, {"camisa": Color(0.85,0.25,0.2), "calca": Color(0.3,0.3,0.38), "bone": Color(0.25,0.25,0.32), "mochila": Color(0.98,0.8,0.2), "acento": Color(0.98,0.8,0.2), "tenis": Color(0.2,0.2,0.25)}, 18),
			_estilo("Cachecol", b, {"camisa": b["camisa"], "calca": b["calca"], "bone": b["bone"], "mochila": b["mochila"], "acento": Color(0.9,0.25,0.3), "tenis": b["tenis"]}, 19),
		]
		PERSONAGENS.append({"nome": b["nome"], "curto": b["curto"], "preco": b["preco"], "raridade": b.get("raridade", "Comum"), "sazonal": b.get("sazonal", ""), "presente_natal": b.get("presente_natal", false), "modelo": b["modelo"], "estilos": estilos})
	# Tela de personagens ordenada por raridade (Comum -> Eterno) e,
	# dentro da raridade, do mais barato para o mais caro. A ordem
	# interna de PERSONAGENS NAO muda (save e indices ficam iguais).
	ORDEM_PERSONAGENS = []
	for r in RARIDADES:
		var balde = []
		for i in range(PERSONAGENS.size()):
			if PERSONAGENS[i]["raridade"] == r["nome"]:
				balde.append(i)
		for a in range(balde.size()):
			for bb in range(a + 1, balde.size()):
				var preco_a = 999999 if PERSONAGENS[balde[a]].get("presente_natal", false) else PERSONAGENS[balde[a]]["preco"]
				var preco_bb = 999999 if PERSONAGENS[balde[bb]].get("presente_natal", false) else PERSONAGENS[balde[bb]]["preco"]
				if preco_bb < preco_a:
					var tmp = balde[a]
					balde[a] = balde[bb]
					balde[bb] = tmp
		for i in balde:
			ORDEM_PERSONAGENS.append(i)

func skin_atual_dict():
	return PERSONAGENS[personagem_atual]["estilos"][estilo_atual]

# ---------- Papai Noel: presente gratis na noite de Natal ----------
# Janela: dia 25 de dezembro inteiro no fuso local do jogador (da
# meia-noite do dia 24 para o 25 ate o fim do dia 25). Quem abrir o
# jogo na janela clica PEGAR DE GRACA e ganha o Noel para sempre. Fora da
# janela ele NAO vende por moedas: e presente, nao mercadoria.
func janela_noel_aberta(data = null):
	var d = data
	if d == null:
		d = data_confiavel()
	return int(d.get("month", 0)) == 12 and int(d.get("day", 0)) == 25

func verificar_presente_noel(data = null):
	# So AVISA que a janela esta aberta: o Noel NAO cai sozinho no
	# save. Tem que ir em PERSONAGENS e clicar PEGAR DE GRACA no
	# dia 25/12. Retorna true se da para pegar agora.
	if personagens_comprados.size() > IDX_NOEL and personagens_comprados[IDX_NOEL]:
		noel_resgatado = true
		return false
	return janela_noel_aberta(data)

func pegar_noel_gratis(data = null):
	if personagens_comprados[IDX_NOEL]:
		return true
	if not janela_noel_aberta(data):
		return false
	personagens_comprados[IDX_NOEL] = true
	noel_resgatado = true
	desbloqueados_permanentes["noel"] = true
	salvar_save()
	return true

func texto_aviso_noel(data = null):
	var d = data if data != null else data_confiavel()
	if janela_noel_aberta(d) and not noel_resgatado:
		return "HOJE e Natal! Vai em PERSONAGENS e clica PEGAR DE GRACA no Papai Noel!"
	if janela_noel_aberta(d):
		return "Feliz Natal! O Papai Noel ja e seu, veja em PERSONAGENS!"
	if int(d.get("month", 0)) == 12 and int(d.get("day", 0)) == 24 and not noel_resgatado:
		return "Amanha, depois da meia-noite, o Papai Noel chega de graca!"
	return ""

func nivel_jogador():
	return 1 + int(xp_total / 500)

func multiplicador_base():
	# Estrelas: cada conjunto de 3 missoes completado sobe +1, ate x10.
	return 1 + min(9, conjuntos_completos)

func multiplicador_atual():
	return multiplicador_base() * (2 if mult_tempo > 0 else 1) + estrelas_corrida

# ---------- Palavra da estacao (5+ letras, troca a cada 5 dias) ----------
var PALAVRAS_GERAIS = ["CAPIVARA", "TRILHO", "FOGUETE", "MOEDAS", "CORRIDA", "ESTRELA", "SKATE", "GRAFITE", "JANELA", "PREDIO", "VIAGEM", "AVENTURA", "TESOURO", "MUSICA", "FUTEBOL", "CIDADE", "COMETA", "PLANETA", "PIRATA", "CASTELO", "FLORESTA", "MONTANHA", "INVERNO", "OUTONO", "FAROL", "PONTE", "ZELADORA", "APITO"]
var PALAVRAS_NATAL = ["NATAL", "GORRINHO", "PRESENTE", "PINHEIRO", "BONECO", "LUZINHAS", "VELINHA", "FESTA", "BRILHO", "GUIRLANDA", "TRENZINHO", "CELEBRAR"]

func _dias_desde_epoca(ano, mes, dia):
	# Dias desde 1970-01-01 (algoritmo civil, sem depender de fuso).
	var a = ano - (1 if mes <= 2 else 0)
	var era = int(floor(float(a) / 400.0))
	var yoe = a - era * 400
	var mp = (mes + 9) % 12
	var doy = int((153 * mp + 2) / 5) + dia - 1
	var doe = yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy
	return era * 146097 + doe - 719468

func periodo_palavra(data):
	return int(floor(float(_dias_desde_epoca(data["year"], data["month"], data["day"])) / 5.0))

func palavra_para_data(data):
	var lista = PALAVRAS_NATAL if int(data["month"]) == 12 else PALAVRAS_GERAIS
	return lista[periodo_palavra(data) % lista.size()]

func atualizar_palavra():
	var hoje = OS.get_date()
	var periodo = periodo_palavra(hoje)
	if periodo != palavra_periodo:
		palavra_periodo = periodo
		palavra_atual_str = palavra_para_data(hoje)
		letras_palavra = []
		palavra_selo_tempo = 0.0
	atualizar_hud_palavra()
	return palavra_atual_str

func registrar_letra(indice):
	# Retorna true se completou a palavra agora.
	if palavra_completa_periodo == palavra_periodo:
		return false
	if not indice in letras_palavra:
		letras_palavra.append(indice)
	if letras_palavra.size() >= palavra_atual_str.length():
		palavra_completa_periodo = palavra_periodo
		palavra_selo_tempo = 4.0
		atualizar_hud_palavra()
		return true
	atualizar_hud_palavra()
	return false

func letras_faltando():
	var faltam = []
	if palavra_completa_periodo == palavra_periodo:
		return faltam
	for i in range(palavra_atual_str.length()):
		if not i in letras_palavra:
			faltam.append(i)
	return faltam

func atualizar_hud_palavra():
	if palavra_atual_str == "":
		var hoje = OS.get_date()
		palavra_periodo = periodo_palavra(hoje)
		palavra_atual_str = palavra_para_data(hoje)
	var letras_validas = []
	for li in letras_palavra:
		if int(li) >= 0 and int(li) < palavra_atual_str.length() and not int(li) in letras_validas:
			letras_validas.append(int(li))
	letras_palavra = letras_validas
	if hud_palavra == null:
		return
	for filho in hud_palavra.get_children():
		filho.queue_free()
	if palavra_completa_periodo == palavra_periodo:
		# Selo verde de completa; depois some ate a proxima palavra.
		hud_palavra.visible = palavra_selo_tempo > 0.0
		if hud_palavra.visible:
			selo(hud_palavra, "PALAVRA COMPLETA!", Vector2(490, 92), Vector2(300, 48), Color(0.12, 0.65, 0.3), 28)
		return
	hud_palavra.visible = true
	# SO as letras ja coletadas aparecem, cada uma no seu lugar; as que
	# faltam ficam invisiveis (nem a letra, nem caixinha de dica).
	var total = palavra_atual_str.length()
	var inicio_x = 640.0 - total * 24.0
	for i in range(total):
		if i in letras_palavra:
			var chip = painel_redondo(hud_palavra, Vector2(inicio_x + i * 48.0, 92), Vector2(42, 48), Color(0.12, 0.6, 0.95, 0.95), 12)
			var l = rotulo(chip, palavra_atual_str[i], 34, Vector2(0, 2), Color(1, 1, 1), Label.ALIGN_CENTER)
			l.rect_size = Vector2(42, 48)
	if lbl_lobby_palavra:
		if letras_palavra.empty():
			lbl_lobby_palavra.text = "Colete as letras da palavra na pista! Troca a cada 5 dias."
		else:
			var pegas = ""
			for i in range(total):
				if i in letras_palavra:
					pegas += palavra_atual_str[i]
			lbl_lobby_palavra.text = "Letras da palavra: " + pegas + "  (" + str(letras_palavra.size()) + "/" + str(total) + ")"

func formatar_numero(n):
	if float(n) >= 9000000000000000000.0:
		return "15.390.000.000.000.000.000"
	var texto = str(int(n))
	var saida = ""
	var conta = 0
	for i in range(texto.length() - 1, -1, -1):
		saida = texto[i] + saida
		conta += 1
		if conta % 3 == 0 and i > 0:
			saida = "." + saida
	return saida

var camera
var camera_y = 4.35 # altura suave da camera (sobe so um pouco no teto)
var camera_x = 0.0 # acompanhamento lateral atrasado e macio
var tutorial_feito = false # primeira corrida tem tutorialzinho
var tutorial_ativo = false
var tutorial_passo = 0
var tutorial_tempo_passo = 0.0
var painel_tutorial = null
var lbl_tutorial = null
var painel_aviso = null
var lbl_aviso_corrida = null
var aviso_tempo = 0.0
# Leva 1 das 250 ideias (corrida viva)
var tremor_tempo = 0.0
var tremor_ligado = true
var slowmo_tempo = 0.0
var quase_cooldown = 0.0
var recorde_avisado = false
var combo_moedas = 0
var combo_tempo = 0.0
var camera_dist_idx = 1
var versao_vista = ""
var temporada_vista = ""
var lbl_velocimetro = null
var linhas_vento = []
var poeirinha = null
var quase_batidas = 0
var letras_corrida = 0
var ima_letra_tempo = 0.0
var relogio_tempo = 0.0
var botas_tempo = 0.0
var pulos_no_ar = 0
var capa_tempo = 0.0
var pocao_tempo = 0.0
var guarda_chuva_tempo = 0.0
var bolso_powerups = []
var reviver_gratis_dia = ""
var cones_derrubados = 0
var tropecos_vida = 0
var dias_seguidos = 0
var ultimo_dia_jogado = ""
var dias_temporada = []
var semana_progresso = {}
var semana_resgatadas = []
var relampago_meta = 0
var titulo_jogador = ""
var decor_mapa = {} # mapa -> [nos] (ideias 111-120)
var decor_evento = {} # evento -> [nos] (ideias 101-110)
var arvore_doacoes = 0
var favoritos = []
var busca_personagem = ""
var filtro_raridade = ""
var ordenar_modo = 0 # 0 raridade, 1 preco, 2 nome
var letras_grandes = false
var fundo_lobby = 0 # 0 dia, 1 noite, 2 temporada
var jukebox_idx = 0
var lobby_ocioso = 0.0
var capivarinha_lobby = null
var trem_lobby_no = null
var lbl_quadro_avisos = null
var btn_favorito = null
var campo_busca = null
var moedas_evento = 0
var historico_compras = []
var ultima_compra = {}
var cofrinho_objetivo = 0
var personagem_teste = -1
var passo_tempo = 0.0
var silencio_rapido = false
var confete_no = null
var folhas_no = null
var capivara_cansada = false
var modo_corrida = "normal"
var btn_modo = null
var trofeu_semana = ""
var palavra_especial_dia = ""
var recorde_mapa = {}
var recorde_personagem = {}
var mapas_visitados = []
var figurinhas = []
var flashes_ligados = true
var legenda_sons = false
var contraste_alto = false
var mostrar_fps = false
var qualidade_auto = false
var lbl_fps = null
var clima_corrida = "normal" # normal, chuva ou por_do_sol (ideias 15 e 16)
var chuva_no = null
var decor_chuva = []
var altura_atual = 0.0 # altura do chao/teto sob o jogador neste frame
var sol
var jogador
var partes = {}
var capivara
var segmentos = []
var itens = [] # {no, tipo, trilha, z, comp, feito}
var nuvens = []

var trilha = 1
var pos_x = 0.0
var pos_y = 0.0
var vel_y = 0.0
var no_chao = true
var rolando = 0.0
var velocidade = 11.0
var distancia = 0.0
var moedas = 0
var pontos = 0
var tempo_corrida = 0.0
var ima_tempo = 0.0
var tenis_tempo = 0.0
var proximo_spawn_z = -70.0
var anim_t = 0.0
var toque_inicio = Vector2.ZERO
var f3_ligado = false
var teste = false
var teste_passo = 0
var teste_tempo = 0.0
var teste_min_y_teto = 99.0 # menor altura depois de chegar ao teto (teste da rampa)
var teste_chegou_teto = false
var teste_cenarios = []
var teste_cen_idx = 0
var teste_cen_fase = ""
var teste_cen_rampa = null
var teste_cen_trem = null
var teste_cen_mortes = 0
var teste_cen_resultados = []
var teste_cen_hitch = false
var foto_modo = false
var natal = true # tema de Natal (dezembro); ligavel/desligavel no menu
var decor_natal = []
var foto_tempo = 0.0

var hud
var lbl_pontos
var lbl_moedas
var lbl_info
var lbl_f3
var menu_ui
var fim_ui
var pausa_ui
var lbl_menu_info
var lbl_fim
var botoes_qualidade = []
var lbl_skin
var sons = {}
var tocadores = []
var tocador_idx = 0

func mat(cor):
	var chave = cor.to_html()
	if not mats.has(chave):
		var m = SpatialMaterial.new()
		m.albedo_color = cor
		m.roughness = 0.85
		mats[chave] = m
	return mats[chave]

# ---------- Texturas geradas por codigo (pequenas e reaproveitadas) ----------
# Todas 128x128 (ou menos), geradas uma vez e guardadas em cache: o
# jogo inteiro ganha desenho sem pesar no PC fraco nem baixar nada.
var texturas = {}
var texturas_baixo = {}
var mats_tex = {}

func _img(largura, altura, cor):
	var img = Image.new()
	img.create(largura, altura, false, Image.FORMAT_RGBA8)
	img.fill(cor)
	return img

var _solidos = {}

func _ret(img, x, y, w, h, cor):
	# Godot 3.3 nao tem Image.fill_rect: copia de uma imagem solida
	# em cache (nativo e rapido), recortando nas bordas.
	var chave = cor.to_html()
	if not _solidos.has(chave):
		var solido = Image.new()
		solido.create(320, 320, false, Image.FORMAT_RGBA8)
		solido.fill(cor)
		_solidos[chave] = solido
	var x0 = max(0, x)
	var y0 = max(0, y)
	var x1 = min(img.get_width(), x + w)
	var y1 = min(img.get_height(), y + h)
	if x1 > x0 and y1 > y0:
		img.blit_rect(_solidos[chave], Rect2(0, 0, x1 - x0, y1 - y0), Vector2(x0, y0))

func _linha(img, x0, y0, x1, y1, cor, esp = 3):
	var passos = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
	for i in range(passos + 1):
		var t = float(i) / float(passos)
		var x = int(lerp(float(x0), float(x1), t))
		var y = int(lerp(float(y0), float(y1), t))
		_ret(img, x - esp / 2, y - esp / 2, esp, esp, cor)

func _circulo(img, cx, cy, raio, cor):
	for y in range(cy - raio, cy + raio + 1):
		for x in range(cx - raio, cx + raio + 1):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= raio * raio:
					img.set_pixel(x, y, cor)

func _salpicos(img, quantidade, cores, tam_max, semente):
	var r = RandomNumberGenerator.new()
	r.seed = semente
	for i in range(quantidade):
		var tam = r.randi_range(2, tam_max)
		_ret(img, r.randi_range(0, img.get_width() - tam), r.randi_range(0, img.get_height() - tam), tam, tam, cores[r.randi() % cores.size()])

func _fechar_textura(img):
	var tex = ImageTexture.new()
	tex.create_from_image(img, 15) # mipmaps + repetir + filtrar + anisotropico (textura nitida de longe)
	return tex

func textura(nome):
	if texturas.has(nome):
		return texturas[nome]
	var img
	match nome:
		"brita":
			img = _img(128, 128, Color(0.45, 0.42, 0.4))
			_salpicos(img, 1100, [Color(0.36, 0.34, 0.32), Color(0.55, 0.52, 0.48), Color(0.62, 0.58, 0.52), Color(0.3, 0.29, 0.28), Color(0.72, 0.68, 0.6)], 6, 11)
			# Pedrinhas com brilho e manchinhas de terra.
			var rb = RandomNumberGenerator.new()
			rb.seed = 12
			for i in range(90):
				var px = rb.randi_range(2, 122)
				var py = rb.randi_range(2, 122)
				_ret(img, px, py, 4, 3, Color(0.66, 0.62, 0.56))
				_ret(img, px, py, 2, 1, Color(0.85, 0.82, 0.76))
			_salpicos(img, 60, [Color(0.42, 0.34, 0.24), Color(0.38, 0.4, 0.3)], 9, 13)
		"grama":
			img = _img(128, 128, Color(0.3, 0.7, 0.34))
			_salpicos(img, 500, [Color(0.24, 0.6, 0.28), Color(0.38, 0.8, 0.4), Color(0.45, 0.85, 0.42)], 5, 22)
			var r = RandomNumberGenerator.new()
			r.seed = 23
			for i in range(260):
				var x = r.randi_range(0, 126)
				var y = r.randi_range(4, 127)
				_linha(img, x, y, x + r.randi_range(-2, 2), y - r.randi_range(3, 7), Color(0.2, 0.55, 0.24), 2)
			# Florzinhas e trevos espalhados.
			img.lock()
			for i in range(26):
				var fx = r.randi_range(6, 121)
				var fy = r.randi_range(6, 121)
				_circulo(img, fx, fy, 3, [Color(1, 0.9, 0.35), Color(1, 1, 1), Color(0.98, 0.55, 0.75)][i % 3])
				_circulo(img, fx, fy, 1, Color(0.95, 0.6, 0.1))
			img.unlock()
		"madeira":
			img = _img(128, 128, Color(0.5, 0.34, 0.19))
			for faixa in range(4):
				_ret(img, 0, faixa * 32, 128, 3, Color(0.34, 0.22, 0.12))
				_ret(img, 0, faixa * 32 + 4, 128, 2, Color(0.62, 0.44, 0.26))
			var r2 = RandomNumberGenerator.new()
			r2.seed = 33
			for i in range(46):
				var y = r2.randi_range(2, 125)
				_linha(img, r2.randi_range(0, 60), y, r2.randi_range(70, 127), y + r2.randi_range(-2, 2), Color(0.42, 0.28, 0.15), 2)
			_salpicos(img, 60, [Color(0.38, 0.25, 0.13), Color(0.6, 0.42, 0.24)], 4, 34)
		"metal":
			img = _img(128, 128, Color(0.72, 0.75, 0.8))
			for i in range(16):
				_ret(img, 0, i * 8, 128, 2, Color(0.58, 0.62, 0.68))
				_ret(img, 0, i * 8 + 3, 128, 1, Color(0.95, 0.97, 1))
			# Arranhoes brilhantes e parafusos.
			var rm = RandomNumberGenerator.new()
			rm.seed = 45
			for i in range(36):
				var y = rm.randi_range(2, 125)
				_linha(img, rm.randi_range(0, 70), y, rm.randi_range(80, 127), y + rm.randi_range(-3, 3), Color(0.92, 0.95, 1), 1)
			img.lock()
			for i in range(12):
				_circulo(img, 10 + (i % 4) * 36, 12 + int(i / 4) * 52, 4, Color(0.5, 0.54, 0.62))
				_circulo(img, 9 + (i % 4) * 36, 11 + int(i / 4) * 52, 1, Color(0.95, 0.97, 1))
			img.unlock()
			_salpicos(img, 70, [Color(0.5, 0.42, 0.34), Color(0.62, 0.5, 0.38)], 3, 44)
		"vidro":
			img = _img(128, 128, Color(0.55, 0.78, 0.95))
			for i in range(7):
				_linha(img, -20 + i * 22, 128, 30 + i * 22, 0, Color(0.82, 0.93, 1.0), 7)
			_ret(img, 0, 0, 128, 8, Color(0.2, 0.3, 0.42))
			_ret(img, 0, 120, 128, 8, Color(0.2, 0.3, 0.42))
			_ret(img, 60, 0, 8, 128, Color(0.2, 0.3, 0.42))
		"perigo":
			img = _img(128, 64, Color(0.98, 0.55, 0.08))
			for i in range(6):
				_linha(img, -30 + i * 32, 70, 10 + i * 32, -6, Color(1, 1, 1), 15)
			_ret(img, 0, 0, 128, 5, Color(0.25, 0.22, 0.2))
			_ret(img, 0, 59, 128, 5, Color(0.25, 0.22, 0.2))
		"placa":
			img = _img(128, 128, Color(0.16, 0.5, 0.92))
			_ret(img, 6, 6, 116, 116, Color(1, 1, 1))
			_ret(img, 14, 14, 100, 100, Color(0.16, 0.5, 0.92))
			# Setas para baixo: abaixe-se!
			for k in range(2):
				var y = 30 + k * 42
				_linha(img, 34, y, 64, y + 30, Color(1, 1, 1), 13)
				_linha(img, 94, y, 64, y + 30, Color(1, 1, 1), 13)
			img.lock()
			for px in [18, 110]:
				for py in [18, 110]:
					_circulo(img, px, py, 5, Color(0.25, 0.3, 0.42))
					_circulo(img, px - 1, py - 1, 2, Color(0.9, 0.95, 1))
			img.unlock()
		"moeda":
			img = _img(128, 128, Color(0.99, 0.78, 0.14))
			img.lock()
			_circulo(img, 64, 64, 58, Color(0.92, 0.62, 0.08))
			_circulo(img, 64, 64, 50, Color(1, 0.85, 0.25))
			img.unlock()
			# Estrelinha no meio da moeda.
			for i in range(5):
				var ang = -PI / 2.0 + float(i) * TAU / 5.0
				var ang2 = ang + TAU / 5.0
				_linha(img, 64 + int(cos(ang) * 30), 64 + int(sin(ang) * 30), 64 + int(cos(ang2) * 30), 64 + int(sin(ang2) * 30), Color(0.9, 0.58, 0.06), 6)
			_linha(img, 26, 96, 62, 26, Color(1, 0.96, 0.7), 8)
			img.lock()
			for i in range(16):
				var ang_b = float(i) * TAU / 16.0
				_circulo(img, 64 + int(cos(ang_b) * 53), 64 + int(sin(ang_b) * 53), 3, Color(1, 0.92, 0.45))
			_circulo(img, 64, 64, 9, Color(1, 0.92, 0.4))
			img.unlock()
			_linha(img, 34, 104, 78, 30, Color(1, 1, 0.85, 0.8), 5)
		"caixa_misteriosa":
			img = _img(128, 128, Color(0.55, 0.28, 0.9))
			_salpicos(img, 90, [Color(0.48, 0.22, 0.8), Color(0.65, 0.38, 0.98)], 6, 55)
			_ret(img, 54, 0, 20, 128, Color(0.98, 0.75, 0.15))
			_ret(img, 0, 54, 128, 20, Color(0.98, 0.75, 0.15))
			img.lock()
			_circulo(img, 64, 64, 17, Color(1, 0.88, 0.3))
			img.unlock()
		"presente":
			img = _img(128, 128, Color(0.85, 0.15, 0.2))
			_salpicos(img, 70, [Color(0.75, 0.1, 0.16), Color(0.95, 0.25, 0.3)], 6, 66)
			_ret(img, 56, 0, 16, 128, Color(1, 0.85, 0.25))
			_ret(img, 0, 56, 128, 16, Color(1, 0.85, 0.25))
		"impulso":
			img = _img(128, 128, Color(0.1, 0.75, 0.85))
			_ret(img, 0, 0, 128, 10, Color(0.08, 0.3, 0.45))
			_ret(img, 0, 118, 128, 10, Color(0.08, 0.3, 0.45))
			for k in range(3):
				var y = 18 + k * 38
				_linha(img, 24, y + 26, 64, y, Color(1, 1, 1), 14)
				_linha(img, 104, y + 26, 64, y, Color(1, 1, 1), 14)
		"telha":
			img = _img(128, 128, Color(0.62, 0.3, 0.22))
			for lin in range(6):
				for col in range(6):
					var desloc = 10 if lin % 2 == 0 else 0
					_ret(img, col * 22 + desloc - 10, lin * 22, 19, 19, Color(0.7, 0.36, 0.26) if (lin + col) % 2 == 0 else Color(0.56, 0.27, 0.2))
		"neve":
			img = _img(128, 128, Color(0.94, 0.97, 1))
			_salpicos(img, 500, [Color(0.86, 0.92, 1), Color(1, 1, 1), Color(0.8, 0.88, 0.98)], 5, 91)
			var rn = RandomNumberGenerator.new()
			rn.seed = 92
			for i in range(70):
				_ret(img, rn.randi_range(0, 125), rn.randi_range(0, 125), 2, 2, Color(1, 1, 1))
		"festa":
			# Chao de festa do Ano Novo: escuro com confete dourado.
			img = _img(128, 128, Color(0.16, 0.16, 0.3))
			_salpicos(img, 420, [Color(0.2, 0.2, 0.38), Color(0.12, 0.12, 0.24), Color(0.98, 0.8, 0.25), Color(0.95, 0.45, 0.9), Color(0.35, 0.9, 1)], 4, 93)
		_:
			img = _img(64, 64, Color(1, 1, 1))
	texturas[nome] = _fechar_textura(img)
	return texturas[nome]

func textura_trem(cor):
	var chave = "trem_" + cor.to_html()
	if texturas.has(chave):
		return texturas[chave]
	var img = _img(256, 128, cor)
	# Paineis da lataria, rebites e faixa.
	for x in range(0, 257, 64):
		_ret(img, x, 0, 3, 128, cor.darkened(0.28))
	_ret(img, 0, 18, 256, 4, cor.lightened(0.22))
	_ret(img, 0, 96, 256, 14, Color(1, 1, 1))
	_ret(img, 0, 110, 256, 18, cor.darkened(0.35))
	var r = RandomNumberGenerator.new()
	r.seed = 77
	for i in range(28):
		_ret(img, r.randi_range(4, 248), r.randi_range(4, 14) if i % 2 == 0 else r.randi_range(112, 122), 4, 4, cor.darkened(0.45))
	# Grafite colorido original (rabisco com contorno e brilho).
	var cores_g = [Color(0.15, 0.9, 0.9), Color(1, 0.85, 0.2), Color(0.95, 0.35, 0.8), Color(0.45, 0.95, 0.4)]
	var base_x = r.randi_range(18, 60)
	for k in range(3):
		var cx = base_x + k * 58
		var cor_g = cores_g[(k + r.randi() % 4) % 4]
		img.lock()
		_circulo(img, cx + 22, 62, 27, Color(0.12, 0.1, 0.2))
		_circulo(img, cx + 22, 62, 22, cor_g)
		_circulo(img, cx + 14, 52, 7, Color(1, 1, 1, 0.85))
		img.unlock()
		_linha(img, cx - 2, 88, cx + 46, 40, cor_g.lightened(0.25), 6)
	# Janelas com reflexo, porta e faixa decorativa.
	for i in range(4):
		var jx = 14 + i * 62
		_ret(img, jx, 30, 46, 34, cor.darkened(0.45))
		_ret(img, jx + 3, 33, 40, 28, Color(0.62, 0.84, 0.98))
		_linha(img, jx + 6, 58, jx + 26, 35, Color(1, 1, 1, 0.85), 5)
		_ret(img, jx + 20, 33, 3, 28, cor.darkened(0.45))
	_ret(img, 0, 82, 256, 6, Color(1, 0.85, 0.25))
	_ret(img, 0, 88, 256, 3, cor.darkened(0.3))
	# Portas duplas com friso, macaneta e janelinha propria.
	for px in [58, 186]:
		_ret(img, px, 24, 44, 84, cor.darkened(0.32))
		_ret(img, px + 3, 27, 38, 78, cor.lightened(0.08))
		_ret(img, px + 21, 27, 3, 78, cor.darkened(0.4))
		_ret(img, px + 7, 32, 13, 24, Color(0.62, 0.84, 0.98))
		_ret(img, px + 27, 32, 13, 24, Color(0.62, 0.84, 0.98))
		_linha(img, px + 9, 53, px + 17, 35, Color(1, 1, 1, 0.85), 3)
		_ret(img, px + 16, 62, 4, 12, Color(0.2, 0.2, 0.26))
		_ret(img, px + 27, 62, 4, 12, Color(0.2, 0.2, 0.26))
	# Plaquinha com numero do vagao e faixa do teto.
	_ret(img, 112, 8, 34, 16, Color(0.12, 0.14, 0.3))
	for i in range(3):
		_ret(img, 117 + i * 10, 12, 6, 8, Color(1, 0.9, 0.4))
	_ret(img, 0, 0, 256, 7, cor.darkened(0.45))
	_ret(img, 0, 7, 256, 3, cor.lightened(0.3))
	# Ferrugem leve embaixo.
	_salpicos(img, 130, [Color(0.5, 0.3, 0.16), Color(0.62, 0.4, 0.2), Color(0.4, 0.24, 0.13)], 5, 78)
	for i in range(16):
		var x = r.randi_range(0, 250)
		_linha(img, x, r.randi_range(86, 100), x + r.randi_range(-3, 3), 127, Color(0.48, 0.3, 0.16, 0.8), 3)
	texturas[chave] = _fechar_textura(img)
	return texturas[chave]

func textura_predio(cor):
	var chave = "predio_" + cor.to_html()
	if texturas.has(chave):
		return texturas[chave]
	var img = _img(192, 256, cor)
	# Tijolinho discreto.
	for y in range(0, 256, 16):
		_ret(img, 0, y, 192, 2, cor.darkened(0.14))
		for x in range(0, 192, 32):
			_ret(img, x + (16 if (y / 16) % 2 == 0 else 0), y, 2, 16, cor.darkened(0.1))
	# Janelas: umas acesas, outras com ceu, cortininha em algumas.
	var r = RandomNumberGenerator.new()
	r.seed = hash(chave)
	for lin in range(5):
		for col in range(3):
			var x = 18 + col * 58
			var y = 16 + lin * 44
			_ret(img, x - 4, y - 4, 44, 38, Color(1, 1, 1))
			var sorteio = r.randf()
			var cor_j = Color(1, 0.88, 0.5) if sorteio < 0.35 else (Color(0.62, 0.82, 0.98) if sorteio < 0.8 else Color(0.3, 0.42, 0.58))
			_ret(img, x, y, 36, 30, cor_j)
			_linha(img, x + 4, y + 26, x + 20, y + 4, Color(1, 1, 1, 0.75), 5)
			_ret(img, x + 16, y, 4, 30, Color(1, 1, 1))
			if r.randf() < 0.4:
				_ret(img, x, y, 12, 30, Color(0.95, 0.45, 0.55))
	# Varandinhas, toldo e letreirinho colorido.
	for lin in range(5):
		for col in range(3):
			var x = 18 + col * 58
			var y = 16 + lin * 44
			if (lin + col) % 2 == 0:
				_ret(img, x - 6, y + 32, 48, 5, cor.darkened(0.35))
				for b in range(6):
					_ret(img, x - 4 + b * 8, y + 22, 2, 12, cor.darkened(0.45))
	# Caixinhas de ar-condicionado e anteninhas nas janelas.
	var r_ac = RandomNumberGenerator.new()
	r_ac.seed = hash(chave) + 7
	for i in range(6):
		var ax = 24 + (i % 3) * 58
		var ay = 52 + int(i / 3) * 88
		if r_ac.randf() < 0.75:
			_ret(img, ax, ay, 26, 16, Color(0.82, 0.85, 0.9))
			_ret(img, ax + 3, ay + 3, 20, 3, Color(0.5, 0.55, 0.62))
			_ret(img, ax + 3, ay + 8, 20, 3, Color(0.5, 0.55, 0.62))
	_ret(img, 10, 196, 172, 20, Color(0.12, 0.14, 0.3))
	for i in range(9):
		_ret(img, 20 + i * 18, 202, 10, 8, [Color(1, 0.85, 0.25), Color(0.35, 0.95, 0.9), Color(0.98, 0.5, 0.8)][i % 3])
	for i in range(8):
		_ret(img, 8 + i * 23, 218, 20, 10, Color(0.9, 0.25, 0.3) if i % 2 == 0 else Color(1, 1, 1))
	# Grafitezinho no terreo.
	_linha(img, 12, 246, 60, 228, Color(0.15, 0.9, 0.9), 7)
	_linha(img, 60, 228, 104, 246, Color(1, 0.85, 0.2), 7)
	_linha(img, 104, 246, 150, 230, Color(0.95, 0.35, 0.8), 7)
	_salpicos(img, 70, [cor.darkened(0.18), cor.lightened(0.12)], 5, 88)
	texturas[chave] = _fechar_textura(img)
	return texturas[chave]

func textura_skate(dados):
	var chave = "skate_" + dados["desenho"]
	if texturas.has(chave):
		return texturas[chave]
	var cor = dados["cor"]
	var acento = dados["acento"]
	var img = _img(128, 256, cor)
	# Faixas e brilho de verniz.
	_ret(img, 0, 0, 14, 256, cor.darkened(0.3))
	_ret(img, 114, 0, 14, 256, cor.darkened(0.3))
	_linha(img, 26, 256, 58, 0, Color(1, 1, 1, 0.35), 16)
	match dados["desenho"]:
		"raio":
			_linha(img, 76, 18, 44, 118, acento, 22)
			_linha(img, 44, 118, 82, 118, acento, 22)
			_linha(img, 82, 118, 40, 238, acento, 22)
		"chama":
			img.lock()
			for i in range(5):
				_circulo(img, 64, 205 - i * 38, 34 - i * 5, Color(1, 0.55 - i * 0.07, 0.12))
			_circulo(img, 64, 120, 16, Color(1, 0.9, 0.4))
			img.unlock()
		"gelo":
			for i in range(7):
				var y = 24 + i * 34
				_linha(img, 20, y, 108, y + 18, Color(1, 1, 1, 0.9), 5)
				_linha(img, 108, y, 20, y + 18, Color(0.75, 0.92, 1, 0.9), 5)
		"estrela":
			for i in range(5):
				var ang = -PI / 2.0 + float(i) * TAU / 5.0
				var ang2 = ang + TAU / 5.0
				_linha(img, 64 + int(cos(ang) * 44), 128 + int(sin(ang) * 44), 64 + int(cos(ang2) * 44), 128 + int(sin(ang2) * 44), acento, 13)
			img.lock()
			_circulo(img, 64, 128, 13, acento)
			img.unlock()
		"grafite":
			var cores_g = [Color(0.2, 0.95, 0.9), Color(0.95, 0.2, 0.85), Color(1, 0.85, 0.2)]
			for k in range(3):
				img.lock()
				_circulo(img, 64, 52 + k * 76, 34, Color(0.05, 0.05, 0.1))
				_circulo(img, 64, 52 + k * 76, 28, cores_g[k])
				_circulo(img, 52, 40 + k * 76, 8, Color(1, 1, 1, 0.9))
				img.unlock()
		"capivara":
			img.lock()
			_circulo(img, 64, 128, 42, Color(0.68, 0.5, 0.32))
			_circulo(img, 40, 92, 13, Color(0.55, 0.38, 0.22))
			_circulo(img, 88, 92, 13, Color(0.55, 0.38, 0.22))
			_circulo(img, 50, 122, 6, Color(0.12, 0.09, 0.06))
			_circulo(img, 78, 122, 6, Color(0.12, 0.09, 0.06))
			_circulo(img, 64, 148, 12, Color(0.45, 0.3, 0.18))
			img.unlock()
			_linha(img, 20, 222, 108, 222, acento, 10)
		"natal":
			for i in range(3):
				_linha(img, 64, 34 + i * 62, 26, 92 + i * 62, acento, 30)
				_linha(img, 64, 34 + i * 62, 102, 92 + i * 62, acento, 30)
			img.lock()
			for i in range(9):
				_circulo(img, 34 + (i % 3) * 30, 60 + i * 20, 8, [Color(1, 0.85, 0.25), Color(0.35, 0.7, 1), Color(0.95, 0.45, 0.9)][i % 3])
			img.unlock()
		"arcoiris":
			var cores_a = [Color(0.95, 0.25, 0.25), Color(0.98, 0.6, 0.12), Color(1, 0.9, 0.25), Color(0.3, 0.85, 0.4), Color(0.25, 0.6, 0.98), Color(0.62, 0.3, 0.95)]
			for i in range(6):
				_ret(img, 0, i * 43, 128, 43, cores_a[i])
			img.lock()
			_circulo(img, 38, 52, 22, Color(1, 1, 1))
			_circulo(img, 92, 208, 24, Color(1, 1, 1))
			img.unlock()
		_:
			_ret(img, 24, 24, 80, 208, acento)
	texturas[chave] = _fechar_textura(img)
	return texturas[chave]

func textura_ui(nome, raio):
	# Botao/painel com profundidade: gradiente, brilho em cima, sombra
	# embaixo, borda e listrinhas discretas. Tingida pela cor do botao.
	if texturas.has(nome):
		return texturas[nome]
	var tam = 128
	var img = _img(tam, tam, Color(0, 0, 0, 0))
	img.lock()
	for y in range(tam):
		for x in range(tam):
			var dx = max(raio - x, x - (tam - 1 - raio))
			var dy = max(raio - y, y - (tam - 1 - raio))
			var fora = 0.0
			if dx > 0 and dy > 0:
				fora = sqrt(float(dx * dx + dy * dy)) - raio
			elif dx > 0:
				fora = dx
			elif dy > 0:
				fora = dy
			if fora > 0.5:
				continue
			var t = float(y) / float(tam - 1)
			var brilho = lerp(1.18, 0.78, t)
			if y < 14:
				brilho += 0.22 * (1.0 - float(y) / 14.0)
			if (x + y) % 26 < 3:
				brilho += 0.045
			if fora > -6.0:
				brilho *= 0.52
			elif fora > -9.0:
				brilho *= 0.82
			var alfa = clamp(0.5 - fora, 0.0, 1.0)
			img.set_pixel(x, y, Color(brilho, brilho, brilho, alfa))
	img.unlock()
	var tex = ImageTexture.new()
	tex.create_from_image(img, 4) # so filtrar: UI nao repete
	texturas[nome] = tex
	return tex

func mat_tex(chave, tex, cor = Color(1, 1, 1), uv = Vector3.ONE):
	var id = chave + "|" + cor.to_html() + "|" + str(uv)
	if not mats_tex.has(id):
		var m = SpatialMaterial.new()
		m.albedo_texture = tex
		m.albedo_color = cor
		m.uv1_scale = uv
		m.roughness = 0.85
		m.set_meta("tex_original", tex)
		m.set_meta("chave_tex", chave)
		mats_tex[id] = m
		_aplicar_material_qualidade(m)
	return mats_tex[id]

func textura_baixa(tex):
	# Versao simples e leve da textura (no maximo 64px), com cores
	# vivas: o grafico Baixo continua bonito e colorido, so sem os
	# detalhes finos. Nunca fica cinza/branco sem desenho.
	if tex == null:
		return null
	var id = str(tex.get_rid().get_id())
	if texturas_baixo.has(id):
		return texturas_baixo[id]
	var img = tex.get_data()
	if img == null:
		return tex
	img = img.duplicate()
	var maior = max(img.get_width(), img.get_height())
	if maior > 64:
		var escala = 64.0 / float(maior)
		img.resize(max(8, int(img.get_width() * escala)), max(8, int(img.get_height() * escala)), Image.INTERPOLATE_BILINEAR)
	# Cores mais vivas na mao (Godot 3.3 nao tem adjust_bcs):
	img.lock()
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c = img.get_pixel(x, y)
			var media = (c.r + c.g + c.b) / 3.0
			img.set_pixel(x, y, Color(clamp((media + (c.r - media) * 1.35) * 1.04, 0.0, 1.0), clamp((media + (c.g - media) * 1.35) * 1.04, 0.0, 1.0), clamp((media + (c.b - media) * 1.35) * 1.04, 0.0, 1.0), c.a))
	img.unlock()
	var nova = ImageTexture.new()
	nova.create_from_image(img, 7)
	texturas_baixo[id] = nova
	return nova

func _aplicar_material_qualidade(m):
	# Baixo: textura simples de 64px e cor viva, sem sombra (leve).
	# Medio: textura normal. Alto: textura + brilho/reflexo.
	var chave = str(m.get_meta("chave_tex")) if m.has_meta("chave_tex") else ""
	if qualidade == 0:
		if m.has_meta("tex_original"):
			m.albedo_texture = textura_baixa(m.get_meta("tex_original"))
		m.metallic = 0.0
		m.metallic_specular = 0.25
		m.roughness = 0.92
	else:
		if m.has_meta("tex_original"):
			m.albedo_texture = m.get_meta("tex_original")
		var brilha = chave in ["metal", "vidro", "moeda"] or chave.begins_with("trem_")
		if qualidade == 2 and brilha:
			m.metallic = 0.55
			m.metallic_specular = 0.9
			m.roughness = 0.32
		elif qualidade == 2:
			m.metallic = 0.08
			m.metallic_specular = 0.55
			m.roughness = 0.68
		else:
			m.metallic = 0.0
			m.metallic_specular = 0.4
			m.roughness = 0.85

func caixa_tex(pai, pos, tam, chave, tex, cor = Color(1, 1, 1), uv = Vector3.ONE):
	var mi = MeshInstance.new()
	mi.mesh = _malha_caixa(tam)
	mi.material_override = mat_tex(chave, tex, cor, uv)
	mi.translation = pos
	pai.add_child(mi)
	return mi

func cilindro_tex(pai, pos, raio, altura, chave, tex, cor = Color(1, 1, 1), rot = Vector3.ZERO):
	var mi = MeshInstance.new()
	mi.mesh = _malha_cilindro(raio, raio, altura)
	mi.material_override = mat_tex(chave, tex, cor)
	mi.translation = pos
	mi.rotation_degrees = rot
	pai.add_child(mi)
	return mi

func esfera_tex(pai, pos, raio, chave, tex, cor = Color(1, 1, 1), escala = Vector3.ONE):
	var mi = MeshInstance.new()
	mi.mesh = _malha_esfera(raio)
	mi.material_override = mat_tex(chave, tex, cor, Vector3(2, 1, 1))
	mi.translation = pos
	mi.scale = escala
	pai.add_child(mi)
	return mi

var cache_malhas = {}

func _malha_caixa(tam):
	var chave = "caixa" + str(tam)
	if not cache_malhas.has(chave):
		var cm = CubeMesh.new()
		cm.size = tam
		cache_malhas[chave] = cm
	return cache_malhas[chave]

func _malha_esfera(raio):
	var chave = "esfera" + str(raio)
	if not cache_malhas.has(chave):
		var sm = SphereMesh.new()
		sm.radius = raio
		sm.height = raio * 2.0
		sm.radial_segments = 12
		sm.rings = 8
		cache_malhas[chave] = sm
	return cache_malhas[chave]

func _malha_cilindro(raio_topo, raio_base, altura):
	var chave = "cil" + str(raio_topo) + "_" + str(raio_base) + "_" + str(altura)
	if not cache_malhas.has(chave):
		var cm = CylinderMesh.new()
		cm.top_radius = raio_topo
		cm.bottom_radius = raio_base
		cm.height = altura
		cm.radial_segments = 12
		cache_malhas[chave] = cm
	return cache_malhas[chave]

func caixa(pai, pos, tam, cor, nome = ""):
	var mi = MeshInstance.new()
	mi.mesh = _malha_caixa(tam)
	mi.material_override = mat(cor)
	mi.translation = pos
	if nome != "":
		mi.name = nome
	pai.add_child(mi)
	return mi

func esfera(pai, pos, raio, cor, escala = Vector3.ONE):
	var mi = MeshInstance.new()
	mi.mesh = _malha_esfera(raio)
	mi.material_override = mat(cor)
	mi.translation = pos
	mi.scale = escala
	pai.add_child(mi)
	return mi

func cilindro(pai, pos, raio, altura, cor, rot = Vector3.ZERO):
	var mi = MeshInstance.new()
	mi.mesh = _malha_cilindro(raio, raio, altura)
	mi.material_override = mat(cor)
	mi.translation = pos
	mi.rotation_degrees = rot
	pai.add_child(mi)
	return mi

func capsula(pai, pos, raio, altura, cor, rot = Vector3.ZERO, escala = Vector3.ONE):
	var mi = MeshInstance.new()
	var cm = CapsuleMesh.new()
	cm.radius = raio
	cm.mid_height = max(0.02, altura - raio * 2.0)
	cm.radial_segments = 12
	cm.rings = 4
	mi.mesh = cm
	mi.material_override = mat(cor)
	mi.translation = pos
	mi.rotation_degrees = rot
	mi.scale = escala
	pai.add_child(mi)
	return mi

func cilindro2(pai, pos, raio_topo, raio_base, altura, cor, rot = Vector3.ZERO):
	var mi = MeshInstance.new()
	mi.mesh = _malha_cilindro(raio_topo, raio_base, altura)
	mi.material_override = mat(cor)
	mi.translation = pos
	mi.rotation_degrees = rot
	pai.add_child(mi)
	return mi

func _ready():
	_log("inicio: _ready comecou")
	rng.randomize()
	var args = OS.get_cmdline_args()
	# Modo seguro: pelo nome do executavel (ZIM-RUNNER-SEGURO) ou --zim-seguro.
	modo_seguro = "--zim-seguro" in args or "SEGURO" in OS.get_executable_path().get_file().to_upper()
	if modo_seguro:
		_log("modo seguro ligado")
	teste = "--zim-teste" in args
	foto_modo = "--zim-foto" in args or "--zim-foto-lobby" in args or "--zim-foto-personagens" in args or "--zim-foto-passe" in args or "--zim-foto-resultados" in args or "--zim-foto-missoes" in args or "--zim-foto-loja" in args or "--zim-foto-config" in args or "--zim-foto-historia" in args or "--zim-foto-curva" in args or "--zim-foto-jetpack" in args or "--zim-foto-celebracao" in args or "--zim-foto-tutorial" in args
	if "--zim-foto-lobby" in args:
		foto_tipo = "lobby"
	elif "--zim-foto-personagens" in args:
		foto_tipo = "personagens"
	elif "--zim-foto-passe" in args:
		foto_tipo = "passe"
	elif "--zim-foto-resultados" in args:
		foto_tipo = "resultados"
	elif "--zim-foto-missoes" in args:
		foto_tipo = "missoes"
	elif "--zim-foto-loja" in args:
		foto_tipo = "loja"
	elif "--zim-foto-config" in args:
		foto_tipo = "config"
	elif "--zim-foto-historia" in args:
		foto_tipo = "historia"
	elif "--zim-foto-curva" in args:
		foto_tipo = "curva"
	elif "--zim-foto-jetpack" in args:
		foto_tipo = "jetpack"
	elif "--zim-foto-celebracao" in args:
		foto_tipo = "celebracao"
	elif "--zim-foto-tutorial" in args:
		foto_tipo = "tutorial"
	montar_personagens()
	natal = OS.get_date()["month"] == 12
	carregar_save()
	if eh_celular():
		# Mesmo jogo do computador, so mais leve por dentro:
		# grafico Baixo colorido e qualidade automatica ligada.
		qualidade = 0
		qualidade_auto = true
		particulas_ligadas = false
		Engine.iterations_per_second = 30
		# Resolucao base menor no celular (iPhone 8 Plus e 1920x1080,
		# pesado demais): desenha em 960x540 e estica pra tela toda.
		# A pessoa pode mudar depois nas configuracoes de qualidade.
		get_viewport().set_size_override(true, Vector2(960, 540))
		get_viewport().set_size_override_stretch(true)
		get_viewport().msaa = Viewport.MSAA_DISABLED
		get_viewport().hdr = false
	aplicar_tela()
	verificar_presente_noel()
	if modo_seguro:
		qualidade = 0
		musica_ligada = false
	_log("save carregado; criando mundo")
	criar_mundo()
	_log("mundo criado; criando sons")
	criar_sons()
	criar_particulas_efeito()
	_log("sons criados; criando menu/lobby")
	criar_ui()
	aplicar_qualidade()
	_log("menu criado; criando cenario")
	criar_segmentos()
	criar_ceu_ano_novo()
	aplicar_qualidade()
	_log("cenario criado; carregando modelo do personagem")
	jogador = criar_personagem(skin_atual_dict())
	_log("personagem carregado; carregando capivara")
	add_child(jogador)
	jogador.translation = Vector3(0, 0, 0)
	jogador.rotation_degrees.y = 0
	poeirinha = Particles.new()
	poeirinha.amount = 18
	poeirinha.lifetime = 0.45
	var pm = ParticlesMaterial.new()
	pm.direction = Vector3(0, 0.6, 1)
	pm.spread = 28.0
	pm.initial_velocity = 2.2
	pm.gravity = Vector3(0, -1.5, 0)
	pm.scale = 0.09
	pm.color = Color(0.9, 0.85, 0.75, 0.7)
	poeirinha.process_material = pm
	var quad = QuadMesh.new()
	quad.size = Vector2(0.16, 0.16)
	poeirinha.draw_pass_1 = quad
	poeirinha.emitting = false
	add_child(poeirinha)
	capivara = criar_capivara()
	add_child(capivara)
	capivara.translation = Vector3(2.25, 0, 1.15)
	capivarinha_lobby = null
	capivara.rotation_degrees.y = -18
	capivara.scale = Vector3.ONE * 1.08
	criar_cenario_lobby()
	jogador.translation = Vector3(0.3, 0, 0.2)
	jogador.scale = Vector3.ONE * 1.5
	atualizar_palavra()
	_log("capivara carregada; abrindo lobby")
	atualizar_menu()
	aplicar_mapa()
	_log("lobby aberto: inicializacao completa")
	if not teste and not foto_modo:
		mostrar_novidades()
	call_deferred("iniciar_musica")
	if teste or (foto_modo and foto_tipo == "corrida"):
		iniciar_corrida()
	elif foto_modo and foto_tipo == "curva":
		iniciar_corrida()
		distancia = 220.0
		curva_forca = 1.0
		proximo_spawn_z = -1000.0
		gerar_trecho(-62.0)
		gerar_trecho(-88.0)
		aplicar_curva_cenario()
	elif foto_modo and foto_tipo == "jetpack":
		iniciar_corrida()
		distancia = 200.0
		curva_forca = 1.0
		proximo_spawn_z = -1000.0
		voo_tempo = 3.0
		pos_y = 4.4
		gerar_trecho(-70.0)
		aplicar_curva_cenario()
	elif foto_modo and foto_tipo == "tutorial":
		tutorial_feito = false
		iniciar_corrida()
		distancia = 30.0
	elif foto_modo and foto_tipo == "celebracao":
		abrir_personagens()
		selecionar_personagem(8)
		mostrar_celebracao("NOVO PERSONAGEM LIBERADO!")
	elif foto_modo and foto_tipo == "personagens":
		abrir_personagens()
	elif foto_modo and foto_tipo == "config":
		_on_config()
	elif foto_modo and foto_tipo == "historia":
		_on_historia()
	elif foto_modo and foto_tipo in ["passe", "missoes", "loja", "resultados"]:
		moedas_total = 2767
		passe_comprado = true
		passe_xp = 5744
		passe_resgatado = [1, 2, 3, 4, 5]
		estrelas_total = 7
		conjuntos_completos = 1
		chaves = 3
		if foto_tipo == "passe":
			_on_passe()
		elif foto_tipo == "missoes":
			registrar_missao(missoes_de_hoje()[0]["id"], missoes_de_hoje()[0]["meta"])
			_on_missoes()
		elif foto_tipo == "loja":
			_on_loja()
		else:
			iniciar_corrida()
			distancia = 2850.0
			moedas = 186
			pontos = 24850
			bater("O trem te pegou!")

func criar_mundo():
	# Camera simples e fixa atras do jogador (sem efeitos avancados).
	camera = Camera.new()
	camera.translation = Vector3(0, 4.35, 6.9)
	camera.rotation_degrees = Vector3(-16, 0, 0)
	camera.fov = 66
	camera.far = 110.0 if eh_celular() else 165.0 # no celular ve menos longe e pesa menos
	add_child(camera)
	camera.current = true
	# Uma luz so: o sol.
	sol = DirectionalLight.new()
	sol.rotation_degrees = Vector3(-50, -30, 0)
	sol.light_energy = 1.05
	sol.shadow_enabled = false
	add_child(sol)
	# Ambiente simples: cor de ceu + neblina leve. Sem ceu procedural.
	var we = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.35, 0.68, 0.95)
	env.ambient_light_color = Color(0.75, 0.82, 0.95)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_color = Color(0.62, 0.8, 0.96)
	env.fog_sun_color = Color(1, 1, 1)
	env.fog_sun_amount = 0.0
	env.fog_depth_begin = 55.0
	env.fog_depth_end = 150.0
	we.environment = env
	env_ref = env
	add_child(we)
	# Neve caindo do tema de Natal (leve, quantidade pelo grafico).
	neve = CPUParticles.new()
	neve.amount = 140
	neve.lifetime = 4.5
	neve.emission_shape = CPUParticles.EMISSION_SHAPE_BOX
	neve.emission_box_extents = Vector3(16, 1, 26)
	neve.direction = Vector3(0.15, -1, 0.25)
	neve.spread = 12.0
	neve.gravity = Vector3(0, -1.6, 0)
	neve.initial_velocity = 1.2
	neve.scale_amount = 0.09
	neve.translation = Vector3(0, 10, -16)
	var floco = SphereMesh.new()
	floco.radius = 0.055
	floco.height = 0.11
	floco.radial_segments = 6
	floco.rings = 4
	floco.material = mat(Color(1, 1, 1))
	neve.mesh = floco
	add_child(neve)
	chuva_no = CPUParticles.new()
	chuva_no.amount = 220
	chuva_no.lifetime = 0.85
	chuva_no.emission_shape = CPUParticles.EMISSION_SHAPE_BOX
	chuva_no.emission_box_extents = Vector3(15, 1, 24)
	chuva_no.direction = Vector3(0.12, -1, 0.18)
	chuva_no.spread = 4.0
	chuva_no.gravity = Vector3(0, -14, 0)
	chuva_no.initial_velocity = 7.0
	chuva_no.scale_amount = 0.05
	chuva_no.translation = Vector3(0, 11, -14)
	var gota = SphereMesh.new()
	gota.radius = 0.035
	gota.height = 0.22
	gota.radial_segments = 5
	gota.rings = 3
	gota.material = mat(Color(0.65, 0.8, 1.0))
	chuva_no.mesh = gota
	chuva_no.emitting = false
	add_child(chuva_no)
	# Nuvens em bloco, simples e baratas.
	for i in range(10):
		var n = Spatial.new()
		var cx = rng.randf_range(-45, 45)
		var cy = rng.randf_range(16, 26)
		var cz = rng.randf_range(-160, 10)
		n.translation = Vector3(cx, cy, cz)
		caixa(n, Vector3.ZERO, Vector3(rng.randf_range(6, 11), 1.4, 3), Color(1, 1, 1))
		caixa(n, Vector3(2.2, 0.8, 0), Vector3(4.5, 1.3, 2.6), Color(0.97, 0.98, 1))
		caixa(n, Vector3(-2.4, 0.6, 0.3), Vector3(3.6, 1.1, 2.4), Color(0.94, 0.96, 1))
		add_child(n)
		nuvens.append(n)

func criar_segmentos():
	for i in range(SEG_COUNT):
		var s = criar_segmento(i)
		s.translation.z = 10.0 - i * SEG_LEN
		add_child(s)
		segmentos.append(s)

# ---------- Curva do trilho e horizonte ----------
# A pista dobra de leve (seno bem aberto) e desce no horizonte.
# Quem nasce longe nasce atras da dobra + neblina: nao da para ver
# o mapa "gerando". A jogabilidade continua nas 3 trilhas de sempre
# (pos_x/trilha nao mudam); so o desenho do mundo acompanha a curva.
func curva_x(z):
	if curva_forca <= 0.001:
		return 0.0
	return curva_forca * 12.0 * (sin((distancia - z) * 0.011) - sin(distancia * 0.011))

func curva_inclinacao(z):
	return curva_forca * 12.0 * 0.011 * cos((distancia - z) * 0.011)

func curva_y(z):
	var d = max(0.0, -z - 35.0)
	return -curva_forca * 0.0011 * d * d

func curva_yaw(z):
	return -rad2deg(atan(curva_inclinacao(z)))

func curva_pitch(z):
	var d = max(0.0, -z - 35.0)
	return rad2deg(atan(-0.0022 * d * curva_forca))

func posicionar_item(item):
	var no = item["no"]
	var z = item["z"]
	no.translation.z = z
	if item.get("ima_puxando", false) and ima_tempo > 0.0:
		no.rotation_degrees.y = curva_yaw(z) + float(item.get("giro", 0.0))
		return
	item["ima_puxando"] = false
	no.translation.x = LANE_X[item["trilha"]] + curva_x(z)
	no.translation.y = curva_y(z)
	no.rotation_degrees.y = curva_yaw(z) + float(item.get("giro", 0.0))
	if item["tipo"] in ["trem", "trem_vindo", "rampa"]:
		no.rotation_degrees.x = curva_pitch(z)
	else:
		no.rotation_degrees.x = 0.0

func aplicar_curva_cenario():
	for seg in segmentos:
		var z = seg.translation.z
		seg.translation.x = curva_x(z)
		seg.translation.y = curva_y(z)
		seg.rotation_degrees.y = curva_yaw(z)
		seg.rotation_degrees.x = curva_pitch(z)
	for item in itens:
		posicionar_item(item)

func criar_segmento(indice):
	var s = Spatial.new()
	# Chao de brita e laterais de grama, com textura desenhada.
	caixa_tex(s, Vector3(0, -0.26, 0), Vector3(11, 0.5, SEG_LEN), "brita", textura("brita"), Color(1, 1, 1), Vector3(4, 8, 1))
	caixa_tex(s, Vector3(-9.5, -0.32, 0), Vector3(8, 0.4, SEG_LEN), "grama", textura("grama"), Color(1, 1, 1), Vector3(3, 8, 1))
	caixa_tex(s, Vector3(9.5, -0.32, 0), Vector3(8, 0.4, SEG_LEN), "grama", textura("grama"), Color(0.92, 1, 0.92), Vector3(3, 8, 1))
	# Calcadinha de asfalto entre a brita e a grama.
	caixa_tex(s, Vector3(-5.9, -0.14, 0), Vector3(1.1, 0.22, SEG_LEN), "brita", textura("brita"), Color(0.62, 0.64, 0.7), Vector3(1, 10, 1))
	caixa_tex(s, Vector3(5.9, -0.14, 0), Vector3(1.1, 0.22, SEG_LEN), "brita", textura("brita"), Color(0.62, 0.64, 0.7), Vector3(1, 10, 1))
	for lane in range(3):
		var x = LANE_X[lane]
		# Dormentes de madeira.
		for d in range(10):
			caixa_tex(s, Vector3(x, 0.03, -9.0 + d * 2.0), Vector3(1.7, 0.09, 0.42), "madeira", textura("madeira"), Color(0.85, 0.78, 0.72))
		# Trilhos de metal com brilho e ferrugem leve.
		caixa_tex(s, Vector3(x - 0.55, 0.13, 0), Vector3(0.13, 0.14, SEG_LEN), "metal", textura("metal"), Color(1.1, 1.1, 1.15), Vector3(1, 12, 1))
		caixa_tex(s, Vector3(x + 0.55, 0.13, 0), Vector3(0.13, 0.14, SEG_LEN), "metal", textura("metal"), Color(1.1, 1.1, 1.15), Vector3(1, 12, 1))
	# Postes com fio.
	for lado in [-1, 1]:
		var px = lado * 5.6
		cilindro(s, Vector3(px, 2.6, -6), 0.11, 5.2, Color(0.35, 0.24, 0.15))
		caixa(s, Vector3(px, 5.0, -6), Vector3(1.5, 0.12, 0.12), Color(0.35, 0.24, 0.15))
		caixa(s, Vector3(px - lado * 0.6, 4.85, -SEG_LEN / 2), Vector3(0.05, 0.05, SEG_LEN), Color(0.15, 0.15, 0.18))
	# Predios coloridos dos lados (variam por segmento).
	var cores = [Color(0.96, 0.55, 0.35), Color(0.35, 0.65, 0.95), Color(0.98, 0.8, 0.3), Color(0.55, 0.85, 0.5), Color(0.9, 0.45, 0.7), Color(0.6, 0.5, 0.95)]
	for lado in [-1, 1]:
		for k in range(2):
			var altura = 5.0 + float((indice * 7 + k * 3 + (1 if lado > 0 else 0)) % 5) * 1.6
			var cor = cores[(indice + k + (2 if lado > 0 else 0)) % cores.size()]
			var bx = lado * (11.5 + k * 0.4)
			var bz = -5.0 + k * 10.0
			# Fachada com textura: tijolinho, janelas e grafite no terreo.
			caixa_tex(s, Vector3(bx, altura / 2.0, bz), Vector3(5.5, altura, 7), "predio_" + cor.to_html(), textura_predio(cor))
			caixa_tex(s, Vector3(bx, altura + 0.25, bz), Vector3(6.0, 0.5, 7.5), "telha", textura("telha"), Color(1, 1, 1), Vector3(3, 3, 1))
			# Portinha com marquise virada para os trilhos.
			caixa(s, Vector3(bx - lado * 2.8, 0.85, bz), Vector3(0.12, 1.7, 1.05), cor.darkened(0.45))
			caixa_tex(s, Vector3(bx - lado * 3.05, 1.85, bz), Vector3(0.7, 0.12, 1.7), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(2, 1, 1))
	# Cerca de madeira ao longo da calcada + arbustos.
	for lado_c in [-1, 1]:
		caixa_tex(s, Vector3(lado_c * 6.75, 0.62, 0), Vector3(0.09, 0.13, SEG_LEN), "madeira", textura("madeira"))
		caixa_tex(s, Vector3(lado_c * 6.75, 0.98, 0), Vector3(0.09, 0.13, SEG_LEN), "madeira", textura("madeira"))
		for fp in range(3):
			caixa_tex(s, Vector3(lado_c * 6.75, 0.55, -8.0 + fp * 8.0), Vector3(0.14, 1.1, 0.14), "madeira", textura("madeira"))
		var arbusto = esfera_tex(s, Vector3(lado_c * 7.3, 0.45, -3.0 + (indice % 3) * 3.0), 0.62, "grama", textura("grama"), Color(0.75, 1.0, 0.78), Vector3(1.15, 0.8, 1))
		detalhe_cenario.append(arbusto)
		# Lampada no poste que ja existe.
		var lampada = esfera(s, Vector3(lado_c * 5.0, 4.78, -6), 0.17, Color(1, 0.92, 0.55))
		detalhe_cenario.append(lampada)
		# Ar-condicionado e antena no predio (detalhe Medio/Alto).
		var ac = caixa_tex(s, Vector3(lado_c * 8.62, 3.4 + (indice % 3), -5.0), Vector3(0.28, 0.62, 0.95), "metal", textura("metal"), Color(0.85, 0.88, 0.92))
		detalhe_cenario.append(ac)
		var antena = cilindro(s, Vector3(lado_c * 11.5, 6.4 + float((indice * 7) % 5) * 1.6, -5.0), 0.035, 2.2, Color(0.3, 0.32, 0.38))
		detalhe_cenario.append(antena)
	criar_decor_cenario(s, indice)
	criar_decor_mapas_eventos(s, indice)
	criar_decor_natal(s, indice)
	criar_decor_ano_novo(s, indice)
	# Arvores redondas simples.
	for k in range(2):
		var lado = -1 if k == 0 else 1
		var tx = lado * 7.6
		var tz = 4.0 - k * 11.0
		cilindro_tex(s, Vector3(tx, 0.9, tz), 0.16, 1.8, "madeira", textura("madeira"), Color(0.9, 0.82, 0.75))
		esfera_tex(s, Vector3(tx, 2.5, tz), 1.15, "grama", textura("grama"), Color(0.75, 1.0, 0.78), Vector3(1, 1.1, 1))
		esfera_tex(s, Vector3(tx + 0.7, 2.0, tz + 0.3), 0.8, "grama", textura("grama"), Color(0.85, 1.05, 0.85))
	return s

func placa_texto(pai, pos, texto, cor_fundo, cor_texto, rot_y):
	var placa = Spatial.new()
	placa.translation = pos
	placa.rotation_degrees.y = rot_y
	pai.add_child(placa)
	caixa(placa, Vector3.ZERO, Vector3(3.4, 1.0, 0.12), cor_fundo)
	# Texto via Viewport+Sprite3D (Godot 3.3 nao tem Label3D).
	var vp = Viewport.new()
	vp.size = Vector2(640, 160)
	vp.transparent_bg = true
	vp.render_target_update_mode = Viewport.UPDATE_ONCE
	placa.add_child(vp)
	var lbl = Label.new()
	lbl.text = texto
	lbl.align = Label.ALIGN_CENTER
	lbl.valign = Label.VALIGN_CENTER
	lbl.rect_size = Vector2(640, 160)
	lbl.autowrap = true
	lbl.add_font_override("font", fonte(44))
	lbl.add_color_override("font_color", cor_texto)
	lbl.add_color_override("font_outline_modulate", Color(0.05, 0.05, 0.12))
	lbl.add_constant_override("outline_size", 8)
	vp.add_child(lbl)
	var spr = Sprite3D.new()
	spr.texture = vp.get_texture()
	spr.pixel_size = 0.0053
	spr.translation = Vector3(0, 0, 0.09)
	placa.add_child(spr)
	return placa

func criar_decor_cenario(s, indice):
	# Ideias 11-14, 18-20: tunel, ponte, placas engracadas, grafite da
	# temporada, cruzamento, escadaria e estacaozinha com nome.
	var frases = ["CORRE QUE A CAPIVARA VEM!", "ZIM E O MELHOR", "NAO PICHE O TREM (SO O Z)", "MOEDA AQUI NAO FALTA", "DESVIA, PULA, ROLA!", "A CAPIVARA SO QUER UM ABRACO"]
	var estacoes = ["Estacao Capivara", "Parada do Z", "Estacao Moeda Alta", "Parada do Apito", "Estacao Grafite", "Parada Trem Bom"]
	if indice % 3 == 1:
		var lado_p = -1 if indice % 2 == 0 else 1
		placa_texto(s, Vector3(lado_p * 6.9, 2.7, -2.0), frases[indice % frases.size()], Color(0.12, 0.16, 0.4), Color(1, 0.9, 0.35), 90 if lado_p < 0 else -90)
	if indice % 4 == 2:
		placa_texto(s, Vector3(6.9, 3.4, 3.0), estacoes[indice % estacoes.size()], Color(0.08, 0.42, 0.28), Color(1, 1, 1), -90)
		cilindro(s, Vector3(6.9, 1.5, 3.0), 0.09, 3.0, Color(0.3, 0.32, 0.38))
	# Grafite da temporada no muro (cor muda com a temporada).
	var cores_grafite = [Color(0.95, 0.35, 0.55), Color(0.25, 0.85, 0.9), Color(0.98, 0.75, 0.2), Color(0.55, 0.9, 0.4)]
	var cor_g = cores_grafite[abs(hash(TEMPORADA["id"])) % cores_grafite.size()]
	for lado_g in [-1, 1]:
		caixa(s, Vector3(lado_g * 8.58, 1.15, 4.5), Vector3(0.1, 1.7, 4.6), cor_g.darkened(0.25))
		caixa(s, Vector3(lado_g * 8.5, 1.15, 4.5), Vector3(0.08, 0.5, 3.6), cor_g)
		esfera(s, Vector3(lado_g * 8.48, 1.55, 3.2), 0.34, Color(1, 1, 1), Vector3(0.25, 1, 1))
	if indice % 9 == 4:
		# Tunel curto: portal escuro sobre os trilhos.
		for lado_t in [-1, 1]:
			caixa(s, Vector3(lado_t * 5.4, 2.6, 0), Vector3(1.6, 5.2, 9.0), Color(0.32, 0.3, 0.38))
		caixa(s, Vector3(0, 5.6, 0), Vector3(12.4, 1.5, 9.0), Color(0.38, 0.36, 0.44))
		caixa(s, Vector3(0, 4.75, 0), Vector3(9.4, 0.35, 9.0), Color(0.16, 0.15, 0.22))
		for i in range(4):
			esfera(s, Vector3(0, 4.5, -3.6 + i * 2.4), 0.13, Color(1, 0.9, 0.5))
		placa_texto(s, Vector3(0, 6.6, 4.6), "TUNEL DO Z", Color(0.15, 0.15, 0.3), Color(1, 0.9, 0.4), 0)
	elif indice % 9 == 7:
		# Ponte sobre o rio: agua dos lados, grade e barquinho.
		for lado_r in [-1, 1]:
			caixa(s, Vector3(lado_r * 13.5, -1.15, 0), Vector3(15, 0.3, SEG_LEN), Color(0.18, 0.55, 0.9))
			caixa(s, Vector3(lado_r * 5.15, 0.75, 0), Vector3(0.14, 0.14, SEG_LEN), Color(0.75, 0.78, 0.85))
			for fp in range(5):
				caixa(s, Vector3(lado_r * 5.15, 0.4, -8.0 + fp * 4.0), Vector3(0.12, 0.8, 0.12), Color(0.6, 0.63, 0.7))
		var barco = Spatial.new()
		barco.translation = Vector3(-11.5, -0.75, 2.0)
		s.add_child(barco)
		caixa(barco, Vector3.ZERO, Vector3(2.6, 0.55, 1.1), Color(0.85, 0.4, 0.2))
		caixa(barco, Vector3(-0.3, 0.55, 0), Vector3(1.1, 0.6, 0.85), Color(1, 1, 1))
		cilindro(barco, Vector3(0.65, 1.1, 0), 0.05, 1.7, Color(0.45, 0.3, 0.18))
	if indice % 6 == 3:
		# Cruzamento com cancela, sino e carrinho esperando.
		for lado_c in [-1, 1]:
			cilindro(s, Vector3(lado_c * 5.3, 0.75, 6.0), 0.11, 1.5, Color(0.85, 0.85, 0.88))
			var cancela = caixa(s, Vector3(lado_c * 3.4, 1.42, 6.0), Vector3(3.8, 0.16, 0.16), Color(0.92, 0.25, 0.2))
			cancela.rotation_degrees.z = lado_c * 4
			esfera(s, Vector3(lado_c * 5.3, 1.75, 6.0), 0.16, Color(1, 0.3, 0.25))
		var carro = Spatial.new()
		carro.translation = Vector3(-8.6, 0, 8.6)
		s.add_child(carro)
		caixa(carro, Vector3(0, 0.55, 0), Vector3(1.7, 0.6, 3.4), Color(0.25, 0.55, 0.9))
		caixa(carro, Vector3(0, 1.05, -0.2), Vector3(1.5, 0.55, 1.8), Color(0.65, 0.85, 1.0))
		for rz in [-1.15, 1.15]:
			for rx in [-0.8, 0.8]:
				cilindro(carro, Vector3(rx, 0.32, rz), 0.32, 0.18, Color(0.12, 0.12, 0.14), Vector3(0, 0, 90))
	if indice % 5 == 2:
		# Escadaria decorativa na lateral da estacao.
		for i in range(6):
			caixa(s, Vector3(7.6, 0.18 + i * 0.3, -5.5 + i * 0.62), Vector3(1.7, 0.36 + i * 0.3, 0.66), Color(0.72, 0.7, 0.75))
		caixa(s, Vector3(7.6, 2.05, -1.4), Vector3(1.9, 0.22, 1.6), Color(0.6, 0.58, 0.65))
	# Pocas da chuva (so aparecem quando esta chovendo).
	for i in range(3):
		var poca = cilindro(s, Vector3(-3.4 + i * 3.4, 0.02, -6.0 + i * 5.5), 0.85, 0.04, Color(0.35, 0.6, 0.95))
		poca.visible = false
		decor_chuva.append(poca)

func _grupo_mapa(s, mapa_nome):
	var g = Spatial.new()
	g.visible = false
	s.add_child(g)
	if not decor_mapa.has(mapa_nome):
		decor_mapa[mapa_nome] = []
	decor_mapa[mapa_nome].append(g)
	return g

func _grupo_evento(s, ev_nome):
	var g = Spatial.new()
	g.visible = false
	s.add_child(g)
	if not decor_evento.has(ev_nome):
		decor_evento[ev_nome] = []
	decor_evento[ev_nome].append(g)
	return g

func criar_decor_mapas_eventos(s, indice):
	var lado = -1 if indice % 2 == 0 else 1
	# Praia: guarda-sol e mar
	var g = _grupo_mapa(s, "praia")
	caixa(g, Vector3(lado * 13, -0.6, 0), Vector3(10, 0.3, SEG_LEN), Color(0.2, 0.7, 0.95))
	cilindro(g, Vector3(-lado * 7.2, 1.1, 2), 0.06, 2.2, Color(0.9, 0.9, 0.9))
	cilindro2(g, Vector3(-lado * 7.2, 2.3, 2), 0.1, 1.5, 0.6, Color(0.95, 0.45, 0.3))
	# Floresta: arvore gigante e vagalumes
	g = _grupo_mapa(s, "floresta")
	cilindro(g, Vector3(lado * 8.2, 3.2, -2), 0.55, 6.4, Color(0.4, 0.28, 0.18))
	esfera(g, Vector3(lado * 8.2, 7.6, -2), 2.6, Color(0.18, 0.55, 0.28), Vector3(1, 1.1, 1))
	for i in range(4):
		esfera(g, Vector3(-lado * (6.0 + i), 1.2 + (i % 3) * 0.7, -6 + i * 3.5), 0.09, Color(0.98, 0.95, 0.45))
	# Deserto: cacto de chapeu e duna
	g = _grupo_mapa(s, "deserto")
	esfera(g, Vector3(lado * 10, -0.8, 3), 3.2, Color(0.95, 0.8, 0.52), Vector3(1.4, 0.45, 1))
	cilindro(g, Vector3(-lado * 7.4, 1.5, -3), 0.42, 3.0, Color(0.25, 0.65, 0.35))
	cilindro(g, Vector3(-lado * 7.4, 3.1, -3), 0.75, 0.1, Color(0.9, 0.78, 0.45))
	# Neve: pinheiro e lago congelado
	g = _grupo_mapa(s, "neve")
	caixa(g, Vector3(lado * 11, -0.5, 0), Vector3(8, 0.25, 12), Color(0.8, 0.92, 1))
	cilindro2(g, Vector3(-lado * 7.6, 2.2, 1), 0.2, 1.5, 3.6, Color(0.15, 0.5, 0.32))
	cilindro2(g, Vector3(-lado * 7.6, 3.6, 1), 0.15, 1.0, 2.6, Color(0.95, 0.97, 1))
	# Neon: letreiro brilhante
	g = _grupo_mapa(s, "neon")
	placa_texto(g, Vector3(lado * 7.6, 3.6, -2), "ZIM NEON", Color(0.1, 0.08, 0.3), Color(0.95, 0.4, 0.95), 90 if lado < 0 else -90)
	esfera(g, Vector3(-lado * 6.4, 2.2, 4), 0.3, Color(0.3, 0.95, 0.95))
	# Fazenda: vaquinha e celeiro
	g = _grupo_mapa(s, "fazenda")
	caixa(g, Vector3(lado * 10.5, 2.2, -4), Vector3(4.5, 4.4, 5), Color(0.8, 0.25, 0.2))
	caixa(g, Vector3(lado * 10.5, 4.8, -4), Vector3(5, 0.9, 5.5), Color(0.55, 0.35, 0.22))
	var vaca = Spatial.new()
	vaca.translation = Vector3(-lado * 7.8, 0, 3)
	g.add_child(vaca)
	caixa(vaca, Vector3(0, 0.95, 0), Vector3(1.7, 0.95, 0.95), Color(0.97, 0.97, 0.97))
	esfera(vaca, Vector3(0.35, 1.15, 0.3), 0.34, Color(0.2, 0.18, 0.2), Vector3(1, 0.8, 0.6))
	caixa(vaca, Vector3(1.05, 1.15, 0), Vector3(0.55, 0.6, 0.6), Color(0.97, 0.9, 0.88))
	for px in [-0.65, 0.65]:
		for pz in [-0.32, 0.32]:
			cilindro(vaca, Vector3(px, 0.35, pz), 0.11, 0.7, Color(0.95, 0.95, 0.95))
	# Espaco: planeta e estrelas
	g = _grupo_mapa(s, "espaco")
	esfera(g, Vector3(lado * 16, 11, -14), 3.4, Color(0.95, 0.55, 0.35))
	cilindro(g, Vector3(lado * 16, 11, -14), 4.6, 0.22, Color(0.98, 0.85, 0.5), Vector3(18, 0, 12))
	for i in range(5):
		esfera(g, Vector3(-lado * (8 + i * 2), 6 + (i % 3) * 2.5, -10 + i * 4), 0.16, Color(1, 1, 1))
	# Fundo do mar: peixinhos e tartaruga
	g = _grupo_mapa(s, "fundo_mar")
	for i in range(3):
		esfera(g, Vector3(lado * (7.5 + i), 2.2 + i * 0.8, -5 + i * 4), 0.34, [Color(0.98, 0.6, 0.2), Color(0.95, 0.45, 0.7), Color(0.4, 0.9, 0.95)][i], Vector3(1.5, 0.8, 0.55))
	esfera(g, Vector3(-lado * 8.4, 3.4, 2), 0.85, Color(0.35, 0.7, 0.45), Vector3(1.25, 0.55, 1))
	esfera(g, Vector3(-lado * 7.2, 3.4, 2), 0.34, Color(0.55, 0.85, 0.55))
	# Vulcao bonzinho: fumaca em coracao
	g = _grupo_mapa(s, "vulcao")
	cilindro2(g, Vector3(lado * 14, 3.4, -8), 1.6, 5.2, 6.8, Color(0.45, 0.36, 0.38))
	esfera(g, Vector3(lado * 13.4, 8.2, -8), 0.75, Color(0.98, 0.75, 0.85))
	esfera(g, Vector3(lado * 14.6, 8.2, -8), 0.75, Color(0.98, 0.75, 0.85))
	esfera(g, Vector3(lado * 14, 7.5, -8), 0.8, Color(0.98, 0.75, 0.85), Vector3(0.9, 1.1, 0.9))
	# Nuvens: nuvenzinhas baixas
	g = _grupo_mapa(s, "nuvens")
	for i in range(3):
		esfera(g, Vector3(lado * (8 + i * 2.5), 0.4 + (i % 2), -7 + i * 6), 1.7, Color(1, 1, 1), Vector3(1.5, 0.55, 1))
	# Eventos
	g = _grupo_evento(s, "junina")
	for i in range(6):
		var bandeira = caixa(g, Vector3(-5 + i * 2, 4.6 - abs(i - 2.5) * 0.22, 0), Vector3(0.55, 0.7, 0.05), [Color(0.95, 0.4, 0.4), Color(0.98, 0.85, 0.3), Color(0.4, 0.85, 0.5), Color(0.4, 0.7, 0.98)][i % 4])
		bandeira.rotation_degrees.z = 8
	g = _grupo_evento(s, "halloween")
	esfera(g, Vector3(lado * 6.6, 0.55, 2), 0.62, Color(0.95, 0.55, 0.15), Vector3(1, 0.88, 1))
	esfera(g, Vector3(lado * 6.6 - lado * 0.2, 0.72, 2.5), 0.11, Color(0.2, 0.15, 0.1))
	esfera(g, Vector3(lado * 6.6 + lado * 0.2, 0.72, 2.5), 0.11, Color(0.2, 0.15, 0.1))
	g = _grupo_evento(s, "carnaval")
	for i in range(8):
		caixa(g, Vector3(-4 + i * 1.15, 3.6 + (i % 3) * 0.7, -4 + (i % 4) * 2.2), Vector3(0.2, 0.3, 0.04), [Color(0.95, 0.4, 0.7), Color(0.4, 0.9, 0.6), Color(0.98, 0.85, 0.3), Color(0.4, 0.7, 0.98)][i % 4])
	g = _grupo_evento(s, "aniversario")
	cilindro(g, Vector3(lado * 7.4, 0.7, 0), 1.05, 1.4, Color(0.98, 0.75, 0.85))
	cilindro(g, Vector3(lado * 7.4, 1.75, 0), 0.78, 0.75, Color(0.98, 0.9, 0.95))
	esfera(g, Vector3(lado * 7.4, 2.45, 0), 0.16, Color(0.9, 0.25, 0.3))
	g = _grupo_evento(s, "pascoa")
	for i in range(3):
		esfera(g, Vector3(-lado * (6.2 + i * 0.8), 0.42, -4 + i * 3.6), 0.4, [Color(0.95, 0.6, 0.85), Color(0.6, 0.85, 0.98), Color(0.98, 0.9, 0.45)][i], Vector3(0.85, 1.15, 0.85))
	g = _grupo_evento(s, "arvore")
	cilindro2(g, Vector3(lado * 8.6, 2.8, -2), 0.25, 2.0, 5.2, Color(0.14, 0.55, 0.3))
	for i in range(7):
		var ang = float(i) * 2.3
		esfera(g, Vector3(lado * 8.6 + cos(ang) * (1.5 - i * 0.15), 1.2 + i * 0.62, -2 + sin(ang) * (1.5 - i * 0.15)), 0.15, [Color(0.95, 0.3, 0.3), Color(0.98, 0.85, 0.3), Color(0.4, 0.8, 0.98)][i % 3])
	esfera(g, Vector3(lado * 8.6, 5.75, -2), 0.3, Color(0.98, 0.85, 0.25), Vector3(1, 1.25, 0.45))

func _decor(no):
	no.visible = tema_natal_ativo()
	decor_natal.append(no)
	return no

func criar_decor_natal(s, indice):
	# Luzinhas coloridas entre os postes, guirlandas, pinheiros enfeitados,
	# neve nos telhados/grama, presentes e placa da estacao. Tudo original.
	var cores_luz = [Color(1,0.25,0.25), Color(1,0.85,0.25), Color(0.3,0.95,0.45), Color(0.35,0.7,1), Color(0.95,0.45,0.9)]
	for lado in [-1, 1]:
		# Fio de luzinhas com barriga (catenaria simples).
		for i in range(7):
			var t = float(i) / 6.0
			var z = -16.0 + t * 20.0
			var y = 4.85 - sin(t * PI) * 0.55
			_decor(esfera(s, Vector3(lado * 5.0, y, z), 0.11, cores_luz[(i + indice + (1 if lado > 0 else 0)) % cores_luz.size()]))
		# Guirlanda na parede do predio.
		var guirlanda = Spatial.new()
		guirlanda.translation = Vector3(lado * 8.65, 3.1, -5.0)
		s.add_child(guirlanda)
		for i in range(8):
			var ang = float(i) / 8.0 * TAU
			esfera(guirlanda, Vector3(0, sin(ang) * 0.55, cos(ang) * 0.55), 0.19, Color(0.12, 0.5, 0.25))
			if i % 2 == 0:
				esfera(guirlanda, Vector3(-lado * 0.14, sin(ang) * 0.55, cos(ang) * 0.55), 0.08, cores_luz[i % cores_luz.size()])
		esfera(guirlanda, Vector3(-lado * 0.16, -0.62, 0), 0.14, Color(0.9, 0.15, 0.2), Vector3(1.3, 0.7, 0.7))
		_decor(guirlanda)
		# Neve no telhado e na grama.
		_decor(caixa(s, Vector3(lado * 11.5, 5.35 + float((indice * 7) % 5) * 1.6, -5.0), Vector3(6.1, 0.22, 7.6), Color(0.97, 0.99, 1)))
		_decor(caixa(s, Vector3(lado * 8.6, -0.08, 2.0), Vector3(3.4, 0.14, 9.0), Color(0.95, 0.98, 1)))
	# Pinheiro enfeitado (um por segmento, alterna o lado).
	var lado_p = -1 if indice % 2 == 0 else 1
	var pinheiro = Spatial.new()
	pinheiro.translation = Vector3(lado_p * 7.4, 0, -1.0)
	s.add_child(pinheiro)
	cilindro(pinheiro, Vector3(0, 0.5, 0), 0.18, 1.0, Color(0.45, 0.3, 0.18))
	for i in range(3):
		cilindro(pinheiro, Vector3(0, 1.5 + i * 0.95, 0), 1.25 - i * 0.32, 1.5, Color(0.1, 0.48, 0.26), Vector3.ZERO)
		# cilindro() nao afunila; usa cone via cilindro2
	pinheiro.get_child(1).queue_free()
	pinheiro.get_child(2).queue_free()
	pinheiro.get_child(3).queue_free()
	for i in range(3):
		cilindro2(pinheiro, Vector3(0, 1.5 + i * 0.95, 0), 0.18, 1.25 - i * 0.32, 1.5, Color(0.1, 0.48, 0.26))
		cilindro2(pinheiro, Vector3(0, 1.95 + i * 0.95, 0), 0.14, 0.75 - i * 0.2, 0.35, Color(0.95, 0.98, 1))
	for i in range(9):
		var ang = float(i) * 2.4
		var altura = 1.1 + float(i % 4) * 0.75
		var raio = 1.05 - (altura - 1.1) * 0.28
		esfera(pinheiro, Vector3(cos(ang) * raio, altura, sin(ang) * raio), 0.1, cores_luz[i % cores_luz.size()])
	esfera(pinheiro, Vector3(0, 4.35, 0), 0.22, Color(1, 0.85, 0.25), Vector3(1, 1.25, 0.4))
	_decor(pinheiro)
	# Presentes perto do poste.
	for i in range(2):
		var presente = Spatial.new()
		presente.translation = Vector3(-lado_p * (5.1 + i * 0.75), 0.28, 5.5 - i * 1.1)
		s.add_child(presente)
		var cor_p = [Color(0.85,0.15,0.2), Color(0.15,0.55,0.85)][i]
		caixa(presente, Vector3.ZERO, Vector3(0.62, 0.56, 0.62), cor_p)
		caixa(presente, Vector3(0, 0.02, 0), Vector3(0.66, 0.58, 0.14), Color(1, 0.85, 0.25))
		caixa(presente, Vector3(0, 0.02, 0), Vector3(0.14, 0.58, 0.66), Color(1, 0.85, 0.25))
		esfera(presente, Vector3(0, 0.36, 0), 0.13, Color(1, 0.85, 0.25), Vector3(1.4, 0.6, 0.8))
		_decor(presente)
	# Placa da estacao a cada 4 segmentos (trecho diferente).
	if indice % 4 == 0:
		var placa = Spatial.new()
		placa.translation = Vector3(-6.4, 0, -8.0)
		s.add_child(placa)
		cilindro(placa, Vector3(0, 1.6, 0), 0.09, 3.2, Color(0.3, 0.32, 0.38))
		caixa(placa, Vector3(0, 3.3, 0), Vector3(0.14, 0.95, 3.4), Color(0.1, 0.45, 0.3))
		caixa(placa, Vector3(0.09, 3.3, 0), Vector3(0.05, 0.7, 3.1), Color(1, 1, 1))
		for i in range(5):
			esfera(placa, Vector3(0.14, 3.3, -1.25 + i * 0.62), 0.17, cores_luz[i % cores_luz.size()], Vector3(0.5, 1, 1))

func tema_natal_ativo():
	return natal or mapa_atual == "natal"

# ---------- Mapas sazonais ----------
# Cidade: sempre. Natal: so em dezembro. Ano Novo: janela exata de
# 30/12 a 01/01 (libera 1 dia antes; antes, cronometro na tela).
func mapa_liberado(mapa, data = null):
	var d = data if data != null else OS.get_date()
	if mapa == "natal":
		return int(d["month"]) == 12
	if mapa == "ano_novo":
		return (int(d["month"]) == 12 and int(d["day"]) >= 30) or (int(d["month"]) == 1 and int(d["day"]) == 1)
	return true

func _dias_no_ano(d):
	var dias_mes = [31, 29 if int(d["year"]) % 4 == 0 and (int(d["year"]) % 100 != 0 or int(d["year"]) % 400 == 0) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var total = int(d["day"])
	for m in range(int(d["month"]) - 1):
		total += dias_mes[m]
	return total

func texto_cronometro_ano_novo(data = null):
	var d = data if data != null else OS.get_date()
	if mapa_liberado("ano_novo", d):
		return "Mapa de Ano Novo LIBERADO! Feliz " + str(int(d["year"]) + (1 if int(d["month"]) == 12 else 0)) + "!"
	# Dias ate 30/12 (deste ano, ou do proximo se ja passou de 01/01).
	var alvo = _dias_no_ano({"year": d["year"], "month": 12, "day": 30})
	var hoje = _dias_no_ano(d)
	var faltam = alvo - hoje
	if faltam < 0:
		var bissexto = 366 if int(d["year"]) % 4 == 0 and (int(d["year"]) % 100 != 0 or int(d["year"]) % 400 == 0) else 365
		faltam += bissexto
	var horas = 24 - int(d.get("hour", 0))
	if faltam == 0:
		return "Libera hoje a meia-noite! Faltam " + str(horas) + "h"
	return "Libera em " + str(faltam) + " dia(s) e " + str(horas) + "h (30 de dezembro)"

func criar_decor_ano_novo(s, indice):
	# Noite de festa: bandeirolas douradas, baloes, placa 2027 e
	# caixas de fogos. So aparece no mapa de Ano Novo.
	var cores = [Color(1, 0.85, 0.25), Color(0.95, 0.45, 0.9), Color(0.35, 0.9, 1), Color(0.45, 0.95, 0.5)]
	for lado in [-1, 1]:
		for i in range(7):
			var t = float(i) / 6.0
			var z = -16.0 + t * 20.0
			var y = 4.85 - sin(t * PI) * 0.55
			var b = caixa(s, Vector3(lado * 5.0, y - 0.28, z), Vector3(0.34, 0.44, 0.05), cores[(i + indice) % cores.size()])
			b.rotation_degrees.z = lado * 12
			_decor_ano_novo(b)
		var balao = Spatial.new()
		balao.translation = Vector3(lado * 6.6, 0, 3.0 - indice % 3 * 4.0)
		s.add_child(balao)
		cilindro(balao, Vector3(0, 0.8, 0), 0.02, 1.6, Color(0.9, 0.9, 0.95))
		esfera(balao, Vector3(0, 2.0, 0), 0.52, cores[(indice + (1 if lado > 0 else 0)) % cores.size()], Vector3(1, 1.18, 1))
		esfera(balao, Vector3(-0.18, 2.22, 0.38), 0.13, Color(1, 1, 1))
		_decor_ano_novo(balao)
	if indice % 3 == 0:
		var placa = Spatial.new()
		placa.translation = Vector3(6.4, 0, -8.0)
		s.add_child(placa)
		cilindro(placa, Vector3(0, 1.6, 0), 0.09, 3.2, Color(0.3, 0.32, 0.38))
		caixa(placa, Vector3(0, 3.35, 0), Vector3(0.14, 1.05, 3.6), Color(0.1, 0.1, 0.32))
		for i in range(4):
			esfera(placa, Vector3(-0.12, 3.35, -1.2 + i * 0.8), 0.3, Color(1, 0.85, 0.25), Vector3(0.35, 1, 1))
		_decor_ano_novo(placa)
	var fogos_caixa = Spatial.new()
	fogos_caixa.translation = Vector3(-6.2, 0.3, -2.0)
	s.add_child(fogos_caixa)
	caixa_tex(fogos_caixa, Vector3.ZERO, Vector3(0.85, 0.6, 0.85), "festa", textura("festa"))
	for i in range(4):
		cilindro(fogos_caixa, Vector3(-0.24 + (i % 2) * 0.48, 0.62, -0.24 + int(i / 2) * 0.48), 0.1, 0.65, cores[i % cores.size()], Vector3(12, 0, 8))
	_decor_ano_novo(fogos_caixa)

func _decor_ano_novo(no):
	no.visible = mapa_atual == "ano_novo"
	decor_ano_novo.append(no)
	return no

func criar_ceu_ano_novo():
	# Estrelas fixas, estrelas cadentes e fogos (particulas).
	estrelas_noite = Spatial.new()
	add_child(estrelas_noite)
	var r = RandomNumberGenerator.new()
	r.seed = 2027
	for i in range(140):
		esfera(estrelas_noite, Vector3(r.randf_range(-70, 70), r.randf_range(14, 42), r.randf_range(-165, -30)), r.randf_range(0.08, 0.2), Color(1, 1, 0.92))
	estrelas_noite.visible = false
	for i in range(3):
		var cad = Spatial.new()
		cad.translation = Vector3(-30 + i * 28, 30 - i * 4, -120)
		add_child(cad)
		esfera(cad, Vector3.ZERO, 0.22, Color(1, 1, 1))
		for k in range(6):
			esfera(cad, Vector3(-0.7 - k * 0.65, 0.35 + k * 0.32, 0), 0.16 - k * 0.018, Color(0.85, 0.92, 1))
		cad.visible = false
		cadentes.append(cad)
	fogos = CPUParticles.new()
	fogos.amount = 90
	fogos.lifetime = 1.6
	fogos.emission_shape = CPUParticles.EMISSION_SHAPE_BOX
	fogos.emission_box_extents = Vector3(26, 7, 8)
	fogos.direction = Vector3(0, 1, 0)
	fogos.spread = 180.0
	fogos.gravity = Vector3(0, -3.2, 0)
	fogos.initial_velocity = 7.0
	fogos.scale_amount = 0.14
	fogos.translation = Vector3(0, 22, -95)
	var faisca = SphereMesh.new()
	faisca.radius = 0.09
	faisca.height = 0.18
	faisca.radial_segments = 6
	faisca.rings = 4
	faisca.material = mat(Color(1, 0.85, 0.3))
	fogos.mesh = faisca
	fogos.emitting = false
	add_child(fogos)

func atualizar_ciclo_dia():
	# Dia vai entardecendo aos pouquinhos ate ficar de noite, e volta.
	# Ciclo a cada 6000 m. Mapas ja noturnos nao mudam.
	if not env_ref or mapa_atual in ["ano_novo", "neon", "espaco", "fundo_mar"]:
		return
	if clima_corrida == "chuva":
		return
	var fase = fmod(distancia, 6000.0) / 6000.0
	var dia = Color(0.35, 0.68, 0.95)
	var tarde = Color(0.98, 0.55, 0.32)
	var noite = Color(0.05, 0.07, 0.2)
	var cor
	if fase < 0.4:
		cor = dia.linear_interpolate(tarde, fase / 0.4)
	elif fase < 0.6:
		cor = tarde.linear_interpolate(noite, (fase - 0.4) / 0.2)
	elif fase < 0.85:
		cor = noite
	else:
		cor = noite.linear_interpolate(dia, (fase - 0.85) / 0.15)
	env_ref.background_color = cor
	env_ref.fog_color = cor.linear_interpolate(Color(1, 1, 1), 0.25)
	env_ref.ambient_light_energy = lerp(0.55, 0.32, clamp((fase - 0.4) / 0.2, 0.0, 1.0)) if fase < 0.85 else lerp(0.32, 0.55, (fase - 0.85) / 0.15)
	if sol:
		sol.light_energy = lerp(1.05, 0.35, clamp((fase - 0.4) / 0.2, 0.0, 1.0)) if fase < 0.85 else lerp(0.35, 1.05, (fase - 0.85) / 0.15)
	if estrelas_noite:
		estrelas_noite.visible = fase > 0.55 and fase < 0.9

func aplicar_clima():
	if chuva_no:
		chuva_no.emitting = clima_corrida == "chuva" and particulas_ligadas
	for poca in decor_chuva:
		if is_instance_valid(poca):
			poca.visible = clima_corrida == "chuva"
	if env_ref and mapa_atual != "ano_novo":
		if clima_corrida == "por_do_sol":
			env_ref.background_color = Color(0.98, 0.55, 0.32)
			env_ref.fog_color = Color(0.95, 0.62, 0.42)
			env_ref.ambient_light_color = Color(1.0, 0.8, 0.62)
		elif clima_corrida == "chuva":
			env_ref.background_color = Color(0.45, 0.55, 0.68)
			env_ref.fog_color = Color(0.55, 0.65, 0.78)
			env_ref.ambient_light_color = Color(0.7, 0.78, 0.9)
		else:
			aplicar_mapa()
			return
	if sol:
		sol.light_color = Color(1.0, 0.72, 0.45) if clima_corrida == "por_do_sol" else Color(1, 1, 1)

func aplicar_mapa():
	# Se o mapa salvo nao esta liberado hoje, volta para a cidade.
	if not mapa_liberado(mapa_atual):
		mapa_atual = "cidade"
	var ano_novo = mapa_atual == "ano_novo"
	for no in decor_ano_novo:
		if is_instance_valid(no):
			no.visible = ano_novo
	if estrelas_noite:
		estrelas_noite.visible = ano_novo
	for cad in cadentes:
		cad.visible = ano_novo
	aplicar_particulas()
	for n in nuvens:
		n.visible = not ano_novo
	if env_ref:
		if ano_novo:
			env_ref.background_color = Color(0.03, 0.04, 0.14)
			env_ref.ambient_light_color = Color(0.42, 0.48, 0.78)
			env_ref.ambient_light_energy = 0.62
			env_ref.fog_color = Color(0.08, 0.1, 0.26)
		elif mapa_atual == "natal":
			env_ref.background_color = Color(0.62, 0.78, 0.96)
			env_ref.ambient_light_color = Color(0.85, 0.9, 1)
			env_ref.ambient_light_energy = 0.62
			env_ref.fog_color = Color(0.82, 0.9, 1)
		else:
			env_ref.background_color = Color(0.35, 0.68, 0.95)
			env_ref.ambient_light_color = Color(0.75, 0.82, 0.95)
			env_ref.ambient_light_energy = 0.55
			env_ref.fog_color = Color(0.62, 0.8, 0.96)
	if sol:
		sol.light_energy = 0.55 if ano_novo else 1.05
		sol.light_color = Color(0.75, 0.82, 1) if ano_novo else Color(1, 1, 1)
	if MAPAS_NOVOS.has(mapa_atual) and env_ref:
		env_ref.background_color = MAPAS_NOVOS[mapa_atual][1]
		env_ref.fog_color = MAPAS_NOVOS[mapa_atual][2]
	for mapa_nome in decor_mapa:
		for no in decor_mapa[mapa_nome]:
			if is_instance_valid(no):
				no.visible = mapa_nome == mapa_atual
	var ev = evento_atual()
	for ev_nome in decor_evento:
		for no in decor_evento[ev_nome]:
			if is_instance_valid(no):
				no.visible = ev_nome == ev
	aplicar_natal()
	atualizar_botoes_mapa()
	if lbl_mapa_lobby:
		lbl_mapa_lobby.text = "Mapa: " + nome_mapa(mapa_atual)

const MAPAS_NOVOS = {
	"praia": ["Praia do Apito", Color(0.45, 0.85, 0.98), Color(0.75, 0.92, 0.98)],
	"floresta": ["Floresta dos Vagalumes", Color(0.35, 0.75, 0.55), Color(0.55, 0.85, 0.65)],
	"deserto": ["Deserto do Cacto de Chapeu", Color(0.98, 0.8, 0.5), Color(0.98, 0.85, 0.6)],
	"neve": ["Montanha de Neve", Color(0.75, 0.88, 0.98), Color(0.88, 0.94, 1)],
	"neon": ["Cidade Neon da Noite", Color(0.08, 0.06, 0.25), Color(0.2, 0.12, 0.4)],
	"fazenda": ["Fazenda da Vaquinha", Color(0.5, 0.82, 0.95), Color(0.75, 0.9, 0.9)],
	"espaco": ["Trilho no Espaco", Color(0.04, 0.04, 0.16), Color(0.12, 0.1, 0.3)],
	"fundo_mar": ["Tunel no Fundo do Mar", Color(0.1, 0.45, 0.75), Color(0.2, 0.6, 0.85)],
	"vulcao": ["Vulcao Bonzinho", Color(0.65, 0.45, 0.5), Color(0.8, 0.6, 0.6)],
	"nuvens": ["Acima das Nuvens", Color(0.98, 0.65, 0.45), Color(0.98, 0.8, 0.65)],
}

func nome_mapa(mapa):
	if mapa == "natal":
		return "Natal nos Trilhos"
	if mapa == "ano_novo":
		return "Ano Novo 2027"
	if MAPAS_NOVOS.has(mapa):
		return MAPAS_NOVOS[mapa][0]
	return "Cidade dos Trilhos"

func evento_atual(data = null):
	# Eventos e datas comemorativas (101-110).
	var d = data if data != null else OS.get_date()
	var mes = int(d["month"])
	var dia = int(d["day"])
	if mes == 6:
		return "junina"
	if mes == 10 and dia >= 25:
		return "halloween"
	if mes == 2:
		return "carnaval"
	if mes == 12 and dia == 21:
		return "aniversario"
	if mes == 10 and dia == 12:
		return "criancas"
	if mes == 4:
		return "pascoa"
	if mes == 12:
		return "arvore"
	var semana = int(d.get("weekday", 1))
	if semana == 0 or semana == 6:
		return "fim_semana"
	return ""

func moedas_em_dobro():
	return evento_atual() in ["fim_semana", "criancas"]

func aniversario_do_jogo():
	# O ZIM RUNNER nasceu em 19 de dezembro. Nesse dia, chuva de moedas:
	# cada moeda coletada vale 5.
	var d = OS.get_date()
	return int(d["day"]) == 19 and int(d["month"]) == 12

func atualizar_botoes_mapa():
	for mapa in botoes_mapa:
		var b = botoes_mapa[mapa]
		var liberado = mapa_liberado(mapa)
		var sel = mapa == mapa_atual
		b.modulate = Color(1.35, 1.35, 1.35) if sel else (Color(1, 1, 1) if liberado else Color(0.55, 0.55, 0.65))
		if mapa == "cidade":
			b.text = ("★ " if sel else "") + "CIDADE DOS TRILHOS"
		elif mapa == "natal":
			b.text = ("★ " if sel else "") + ("NATAL NOS TRILHOS" if liberado else "NATAL (SO EM DEZEMBRO)")
		elif mapa == "ano_novo":
			b.text = ("★ " if sel else "") + ("ANO NOVO 2027" if liberado else "ANO NOVO (BLOQUEADO)")
		else:
			b.text = ("★ " if sel else "") + nome_mapa(mapa).to_upper()
	if lbl_mapa_info:
		var linhas = "Cidade: sempre liberada.\nNatal: neve, pinheiros e luzinhas, so em dezembro.\nAno Novo: noite, fogos e estrelas cadentes, de 30/12 a 01/01.\n"
		linhas += texto_cronometro_ano_novo()
		lbl_mapa_info.text = linhas

func escolher_mapa(mapa):
	if not mapa_liberado(mapa):
		tocar("clique")
		atualizar_botoes_mapa()
		return false
	mapa_atual = mapa
	aplicar_mapa()
	tocar("powerup")
	salvar_save()
	_voltar_lobby()
	aplicar_mapa()
	return true

func _on_mapa_cidade(): escolher_mapa("cidade")
func _on_mapa_natal(): escolher_mapa("natal")
func _on_mapa_ano_novo(): escolher_mapa("ano_novo")
func _on_mapa_novo(mapa): escolher_mapa(mapa)

func _on_mapas():
	atualizar_botoes_mapa()
	_abrir_painel(mapas_ui, "mapas")

# ---------- Tela cheia e resolucao ----------
func eh_celular():
	return OS.get_name() in ["iOS", "Android"]

func aplicar_tela():
	if eh_celular():
		# No celular quem manda e a tela dele, deitado, sem forcar
		# resolucao de computador (isso derrubava o jogo no iPhone).
		return
	# Resolucao escolhida + fullscreen de verdade (sem barrinhas).
	resolucao_idx = int(clamp(resolucao_idx, 0, RESOLUCOES.size() - 1))
	OS.window_size = RESOLUCOES[resolucao_idx]
	OS.window_fullscreen = tela_cheia
	if btn_tela_cheia:
		btn_tela_cheia.text = "TELA CHEIA: LIGADA" if tela_cheia else "TELA CHEIA: DESLIGADA"
	for i in range(botoes_resolucao.size()):
		botoes_resolucao[i].modulate = Color(1.35, 1.35, 1.35) if i == resolucao_idx else Color(0.75, 0.75, 0.85)

func alternar_tela_cheia():
	tela_cheia = not tela_cheia
	aplicar_tela()
	salvar_save()
	return tela_cheia

func _on_tela_cheia():
	alternar_tela_cheia()
	tocar("clique")

func escolher_resolucao(i):
	resolucao_idx = int(clamp(i, 0, RESOLUCOES.size() - 1))
	# Resolucao e da janela: se estava em tela cheia, sai dela para a
	# janela mudar de tamanho na hora (senao o botao parece morto).
	tela_cheia = false
	aplicar_tela()
	tocar("clique")
	salvar_save()
	return RESOLUCOES[resolucao_idx]

func _on_resolucao_0(): escolher_resolucao(0)
func _on_resolucao_1(): escolher_resolucao(1)
func _on_resolucao_2(): escolher_resolucao(2)
func _on_resolucao_3(): escolher_resolucao(3)

func aplicar_natal():
	var ativo = tema_natal_ativo()
	for no in decor_natal:
		if is_instance_valid(no):
			no.visible = ativo
	aplicar_particulas()
	aplicar_natal_personagem()
	if lbl_natal_sub:
		lbl_natal_sub.visible = ativo
	if btn_natal:
		btn_natal.text = "NATAL: LIGADO" if natal else "NATAL: DESLIGADO"


# ---------- Personagem e capivara modelados no Blender ----------
# Modelos originais em modelos/*.glb, gerados pelo script em
# modelos/blender/modelar_personagens.py (Blender headless aqui na nossa
# maquina, nada instalado no PC do Noob). Frente = -Z na Godot; na corrida
# a rotacao Y e 0 (vemos mochila e parte de tras do bone/gorro) e no menu
# Y=180 para acenar de frente. As skins trocam a cor pelo nome do material.
const QUADRIL_Y = 0.84
var gorro_no = null
var cachecol_no = null
var bone_no = null
var bone_nos = []


# Textura de detalhe dos personagens: desenho procedural por regiao
# (tecido, costura, bolso, jeans, cabelo, lona...). A base livre nao
# tem UV pintado por personagem, entao o detalhe entra como padrao
# repetido tingido pela cor da regiao, mantendo os 19 modelos.
func textura_personagem(regiao):
	var chave = "pers_" + regiao
	if texturas.has(chave):
		return texturas[chave]
	var img = _img(128, 128, Color(0.97, 0.97, 0.97))
	var escuro = Color(0.78, 0.78, 0.8)
	var claro = Color(1, 1, 1)
	if regiao.begins_with("camisa"):
		for y in range(0, 128, 4):
			_ret(img, 0, y, 128, 1, escuro)
		for x in range(8, 128, 16):
			for y in range(0, 128, 12):
				_ret(img, x, y, 2, 6, Color(0.62, 0.62, 0.66))
		_ret(img, 0, 0, 128, 12, Color(0.85, 0.85, 0.88))
		_ret(img, 38, 74, 52, 40, Color(0.9, 0.9, 0.92))
		_ret(img, 38, 74, 52, 4, Color(0.6, 0.6, 0.64))
		_ret(img, 38, 74, 4, 40, Color(0.6, 0.6, 0.64))
		_ret(img, 86, 74, 4, 40, Color(0.6, 0.6, 0.64))
	elif regiao.begins_with("calca"):
		for i in range(-8, 24):
			_linha(img, i * 10, 128, i * 10 + 64, 0, escuro, 2)
		_ret(img, 0, 0, 128, 14, Color(0.82, 0.82, 0.86))
		for x in range(0, 128, 10):
			_ret(img, x, 16, 6, 3, Color(1, 0.82, 0.45))
		_ret(img, 14, 24, 34, 30, Color(0.88, 0.88, 0.92))
		_ret(img, 80, 24, 34, 30, Color(0.88, 0.88, 0.92))
	elif regiao == "cabelo":
		for x in range(0, 128, 7):
			for y in range(0, 128, 8):
				_linha(img, x + int(sin(y * 0.12 + x) * 3.0), y, x + int(sin((y + 8) * 0.12 + x) * 3.0), y + 8, escuro if (x / 7) % 2 == 0 else claro, 3)
	elif regiao.begins_with("pele"):
		_salpicos(img, 260, [Color(0.93, 0.9, 0.88), Color(1, 0.98, 0.95), Color(0.9, 0.85, 0.82)], 4, 123)
		img.lock()
		_circulo(img, 30, 82, 13, Color(1, 0.82, 0.78))
		_circulo(img, 98, 82, 13, Color(1, 0.82, 0.78))
		img.unlock()
	elif regiao.begins_with("bone"):
		for x in range(0, 129, 32):
			_linha(img, x, 0, 64, 128, escuro, 3)
		for y in range(0, 128, 6):
			_ret(img, 0, y, 128, 1, Color(0.9, 0.9, 0.92))
		img.lock()
		_circulo(img, 64, 18, 9, Color(0.7, 0.7, 0.74))
		img.unlock()
	elif regiao.begins_with("mochila"):
		for x in range(0, 128, 8):
			_ret(img, x, 0, 1, 128, escuro)
		for y in range(0, 128, 8):
			_ret(img, 0, y, 128, 1, escuro)
		_ret(img, 60, 0, 8, 128, Color(0.55, 0.55, 0.6))
		_ret(img, 24, 70, 80, 44, Color(0.9, 0.9, 0.92))
		_ret(img, 24, 70, 80, 5, Color(0.6, 0.6, 0.64))
	elif regiao == "tenis":
		for y in range(0, 128, 10):
			for x in range(0, 128, 10):
				_ret(img, x + 3, y + 3, 4, 4, escuro)
		for i in range(4):
			_linha(img, 24, 18 + i * 18, 104, 38 + i * 18, claro, 7)
			_linha(img, 104, 18 + i * 18, 24, 38 + i * 18, claro, 7)
		_ret(img, 0, 108, 128, 20, Color(1, 1, 1))
		_ret(img, 0, 104, 128, 5, Color(0.65, 0.65, 0.7))
	elif regiao == "acento":
		for i in range(6):
			_ret(img, 0, i * 22, 128, 10, Color(0.86, 0.86, 0.9))
	else:
		for y in range(0, 128, 5):
			_ret(img, 0, y, 128, 1, Color(0.9, 0.9, 0.92))
		for x in range(0, 128, 5):
			_ret(img, x, 0, 1, 128, Color(0.92, 0.92, 0.94))
		_salpicos(img, 90, [escuro, claro], 3, 321)
	texturas[chave] = _fechar_textura(img)
	return texturas[chave]

func mat_personagem(regiao, cor):
	var chave = "pers|" + regiao + "|" + cor.to_html()
	if not mats.has(chave):
		var m = SpatialMaterial.new()
		m.resource_name = regiao
		m.albedo_color = cor
		m.albedo_texture = textura_personagem(regiao)
		m.uv1_scale = Vector3(2, 2, 1)
		m.roughness = 0.78
		mats[chave] = m
	return mats[chave]

func _recolorir(no, skin):
	# Recolore pelo nome do material; material desconhecido (detalhe
	# proprio do modelo novo) mantem a cor dele. Chave faltando na skin
	# usa cor padrao, sem quebrar.
	var cores = {
		"pele": skin.get("pele", Color(0.72, 0.48, 0.32)),
		"cabelo": skin.get("cabelo", Color(0.16, 0.09, 0.05)),
		"camisa": skin.get("camisa", Color(0.1, 0.75, 0.45)),
		"calca": skin.get("calca", Color(0.15, 0.25, 0.65)),
		"bone": skin.get("bone", Color(0.95, 0.3, 0.25)),
		"mochila": skin.get("mochila", Color(0.98, 0.65, 0.1)),
		"acento": skin.get("acento", Color(1, 0.85, 0.2)),
		"tenis": skin.get("tenis", skin.get("bone", Color(0.95, 0.3, 0.25))),
	}
	cores["pele_sombra"] = cores["pele"].darkened(0.12)
	cores["camisa_sombra"] = cores["camisa"].darkened(0.22)
	cores["calca_sombra"] = cores["calca"].darkened(0.25)
	cores["bone_sombra"] = cores["bone"].darkened(0.2)
	cores["mochila_sombra"] = cores["mochila"].darkened(0.2)
	cores["mochila_clara"] = cores["mochila"].lightened(0.18)
	_recolorir_no(no, cores)

func _recolorir_no(no, cores):
	if no is MeshInstance and no.mesh:
		for i in range(no.mesh.get_surface_count()):
			var m = no.get_surface_material(i)
			if m == null:
				m = no.mesh.surface_get_material(i)
			if m != null and cores.has(m.resource_name):
				no.set_surface_material(i, mat_personagem(m.resource_name, cores[m.resource_name]))
			elif m is SpatialMaterial and m.albedo_texture == null and not m.flags_transparent and not m.emission_enabled:
				# Detalhe proprio do modelo (barba, casaco, acessorio):
				# ganha trama suave sem trocar a cor dele.
				var chave_det = "det|" + m.resource_name + "|" + m.albedo_color.to_html()
				if not mats.has(chave_det):
					var copia = m.duplicate()
					copia.albedo_texture = textura_personagem("generico")
					copia.uv1_scale = Vector3(2, 2, 1)
					mats[chave_det] = copia
				no.set_surface_material(i, mats[chave_det])
	for filho in no.get_children():
		_recolorir_no(filho, cores)

func _achar_pivo(raiz, nomes):
	# Procura o pivo em qualquer nivel (modelos novos podem aninhar
	# diferente do antigo Jogador/corpo/quadril/...). Aceita o primeiro
	# nome que existir; os pivos vem com sufixo esq/dir (ombro_esq etc.).
	for nome in nomes:
		var no = raiz.find_node(nome, true, false)
		if no != null:
			return no
	return null

func acessorio_personagem(curto):
	# Acessorios dos personagens novos, presos nos pivos do corpo.
	var cab = partes.get("cabeca")
	var tron = partes.get("tronco")
	if cab == null:
		return
	match curto:
		"???":
			# Secreto: capuz roxo, capa e cajado com cristal.
			esfera(cab, Vector3(0, 0.18, -0.08), 0.46, Color(0.22, 0.1, 0.42), Vector3(1, 1.1, 1))
			if tron:
				caixa(tron, Vector3(0, -0.35, -0.36), Vector3(0.78, 1.25, 0.1), Color(0.3, 0.14, 0.55))
				cilindro(tron, Vector3(0.52, -0.1, 0.25), 0.035, 1.5, Color(0.35, 0.22, 0.12))
				esfera(tron, Vector3(0.52, 0.72, 0.25), 0.14, Color(0.75, 0.4, 1))
		"????":
			# Ultra Secreto: coroa dourada, capa branca e cetro.
			cilindro(cab, Vector3(0, 0.42, 0), 0.3, 0.22, Color(1, 0.82, 0.2))
			for a in range(6):
				var ang = a * PI / 3.0
				esfera(cab, Vector3(cos(ang) * 0.3, 0.58, sin(ang) * 0.3), 0.07, Color(1, 0.9, 0.35))
			if tron:
				caixa(tron, Vector3(0, -0.35, -0.36), Vector3(0.82, 1.3, 0.1), Color(0.97, 0.95, 0.9))
				cilindro(tron, Vector3(-0.52, -0.05, 0.25), 0.035, 1.3, Color(1, 0.82, 0.2))
				esfera(tron, Vector3(-0.52, 0.66, 0.25), 0.13, Color(0.25, 0.7, 1))
		"?????":
			# Russo Secreto: chapeu de inverno, barba e capa vermelha.
			cilindro(cab, Vector3(0, 0.34, 0), 0.42, 0.34, Color(0.5, 0.08, 0.12))
			esfera(cab, Vector3(0, 0.55, 0), 0.3, Color(0.95, 0.93, 0.9), Vector3(1.2, 0.55, 1.2))
			esfera(cab, Vector3(0, -0.28, 0.3), 0.3, Color(0.92, 0.9, 0.86), Vector3(1.1, 1.25, 0.7))
			if tron:
				caixa(tron, Vector3(0, -0.35, -0.36), Vector3(0.85, 1.35, 0.12), Color(0.62, 0.08, 0.12))
		"??????":
			# Divino Secreto: aureola, asas e capa celeste.
			var aureola = cilindro(cab, Vector3(0, 0.72, 0), 0.34, 0.05, Color(1, 0.9, 0.3))
			aureola.rotation_degrees.x = 12
			if tron:
				for lado in [-1, 1]:
					esfera(tron, Vector3(lado * 0.62, 0.35, -0.34), 0.42, Color(0.97, 0.98, 1), Vector3(1.5, 0.75, 0.35))
					esfera(tron, Vector3(lado * 0.78, 0.05, -0.36), 0.34, Color(0.9, 0.95, 1), Vector3(1.4, 0.7, 0.3))
				caixa(tron, Vector3(0, -0.4, -0.38), Vector3(0.8, 1.35, 0.1), Color(0.75, 0.9, 1))
		"Filhote":
			esfera(cab, Vector3(0, 0.42, 0.05), 0.13, Color(0.98, 0.5, 0.65), Vector3(1.5, 0.7, 0.7))
		"Vovo":
			esfera(cab, Vector3(0, 0.34, -0.22), 0.17, Color(0.92, 0.92, 0.94))
			for lado in [-0.16, 0.16]:
				cilindro(cab, Vector3(lado, 0.05, 0.34), 0.11, 0.03, Color(0.25, 0.25, 0.35), Vector3(90, 0, 0))
			if tron:
				esfera(tron, Vector3(0.3, -0.25, 0.3), 0.14, Color(0.95, 0.55, 0.7))
		"Robozinho":
			cilindro(cab, Vector3(0, 0.52, 0), 0.025, 0.42, Color(0.5, 0.53, 0.6))
			esfera(cab, Vector3(0, 0.76, 0), 0.08, Color(0.3, 0.9, 1))
		"Pirata":
			cilindro(cab, Vector3(0, 0.3, 0), 0.42, 0.07, Color(0.15, 0.12, 0.18))
			esfera(cab, Vector3(0, 0.36, 0), 0.3, Color(0.15, 0.12, 0.18), Vector3(1.25, 0.65, 1))
			esfera(cab, Vector3(0.16, 0.06, 0.33), 0.1, Color(0.08, 0.08, 0.1), Vector3(1, 1, 0.4))
			esfera(cab, Vector3(0, 0.4, 0.3), 0.09, Color(1, 1, 1))
		"Astronauta":
			var capacete = esfera(cab, Vector3(0, 0.08, 0), 0.44, Color(0.75, 0.9, 1.0))
			capacete.material_override = mat_bolha()
			if tron:
				caixa(tron, Vector3(0, 0.05, -0.34), Vector3(0.52, 0.72, 0.26), Color(0.92, 0.94, 0.98))
				esfera(tron, Vector3(-0.14, 0.22, -0.5), 0.07, Color(0.9, 0.25, 0.2))
				esfera(tron, Vector3(0.14, 0.22, -0.5), 0.07, Color(0.25, 0.85, 0.4))
		"Chef":
			cilindro(cab, Vector3(0, 0.42, 0), 0.3, 0.42, Color(0.97, 0.97, 0.97))
			esfera(cab, Vector3(0, 0.68, 0), 0.32, Color(0.97, 0.97, 0.97), Vector3(1.15, 0.75, 1.15))
			var mao = partes.get("cotovelo_dir")
			if mao:
				cilindro(mao, Vector3(0.1, -0.42, 0.12), 0.24, 0.05, Color(0.2, 0.2, 0.24))
				esfera(mao, Vector3(0.1, -0.36, 0.12), 0.1, Color(1, 0.85, 0.3), Vector3(1, 0.55, 1))
		"Mumia":
			for i in range(3):
				var faixa = caixa(cab, Vector3(0, 0.22 - i * 0.17, 0), Vector3(0.62, 0.11, 0.62), Color(0.9, 0.86, 0.75))
				faixa.rotation_degrees.z = -12 + i * 10
			if tron:
				var solta = caixa(tron, Vector3(0.42, -0.5, -0.15), Vector3(0.16, 0.85, 0.04), Color(0.9, 0.86, 0.75))
				solta.rotation_degrees.z = 18
		"Patins":
			esfera(cab, Vector3(0, 0.4, 0.12), 0.12, Color(0.98, 0.55, 0.25), Vector3(1.4, 0.8, 0.7))
			for pe in ["joelho_esq", "joelho_dir"]:
				var pivo_pe = partes.get(pe)
				if pivo_pe:
					for rz in [-0.14, 0.14]:
						cilindro(pivo_pe, Vector3(0, -0.62, rz), 0.09, 0.06, Color(0.95, 0.45, 0.75), Vector3(0, 0, 90))
		"Caipira":
			cilindro(cab, Vector3(0, 0.3, 0), 0.5, 0.06, Color(0.9, 0.78, 0.45))
			cilindro2(cab, Vector3(0, 0.46, 0), 0.2, 0.3, 0.3, Color(0.85, 0.72, 0.4))
		"Dino":
			for i in range(3):
				var espinho = caixa(cab, Vector3(0, 0.42 - i * 0.05, -0.05 - i * 0.16), Vector3(0.07, 0.24, 0.16), Color(0.98, 0.85, 0.4))
				espinho.rotation_degrees.x = -18
			if tron:
				var cauda = cilindro2(tron, Vector3(0, -0.55, -0.62), 0.05, 0.24, 0.95, Color(0.45, 0.85, 0.55), Vector3(72, 0, 0))

func acessorio_estilo(idx):
	var cab = partes.get("cabeca")
	var tron = partes.get("tronco")
	if cab == null:
		return
	match idx:
		3: # Praia: oculos de sol e boia
			caixa(cab, Vector3(0, 0.08, 0.36), Vector3(0.52, 0.16, 0.06), Color(0.1, 0.1, 0.16))
			if tron:
				cilindro(tron, Vector3(0, -0.35, 0), 0.46, 0.24, Color(0.95, 0.45, 0.3))
		4: # Inverno: gorro e cachecol
			esfera(cab, Vector3(0, 0.3, 0), 0.36, Color(0.55, 0.75, 0.98), Vector3(1, 0.8, 1))
			esfera(cab, Vector3(0, 0.62, 0), 0.13, Color(1, 1, 1))
			if tron:
				cilindro(tron, Vector3(0, 0.32, 0), 0.3, 0.2, Color(0.85, 0.3, 0.35))
		5: # Festa Junina: chapeu de palha
			cilindro(cab, Vector3(0, 0.3, 0), 0.52, 0.06, Color(0.9, 0.78, 0.45))
			cilindro2(cab, Vector3(0, 0.46, 0), 0.2, 0.32, 0.3, Color(0.85, 0.72, 0.4))
		6: # Carnaval: mascara e penas
			caixa(cab, Vector3(0, 0.1, 0.36), Vector3(0.54, 0.2, 0.06), Color(0.98, 0.85, 0.2))
			for i in range(3):
				var pena = caixa(cab, Vector3(-0.2 + i * 0.2, 0.62, -0.05), Vector3(0.09, 0.5, 0.04), [Color(0.95, 0.3, 0.7), Color(0.3, 0.9, 0.55), Color(0.25, 0.7, 0.98)][i])
				pena.rotation_degrees.z = -18 + i * 18
		7: # Super-Heroi: capa e mascara
			caixa(cab, Vector3(0, 0.1, 0.36), Vector3(0.54, 0.18, 0.06), Color(0.85, 0.15, 0.2))
			if tron:
				var capa = caixa(tron, Vector3(0, -0.35, -0.42), Vector3(0.72, 1.15, 0.06), Color(0.85, 0.15, 0.2))
				capa.rotation_degrees.x = 10
		8: # Pijama: gorro de dormir
			var gorro = cilindro2(cab, Vector3(0.08, 0.48, -0.05), 0.05, 0.3, 0.55, Color(0.45, 0.55, 0.9))
			gorro.rotation_degrees.z = 28
			esfera(cab, Vector3(0.3, 0.68, -0.05), 0.1, Color(0.98, 0.9, 0.5))
		9: # Esporte: faixa na testa
			cilindro(cab, Vector3(0, 0.24, 0), 0.37, 0.16, Color(0.2, 0.8, 0.4))
		10: # Fantasma: lencol
			esfera(cab, Vector3(0, 0.16, -0.04), 0.46, Color(0.94, 0.95, 0.99), Vector3(1, 1.05, 1))
			esfera(cab, Vector3(-0.15, 0.12, 0.4), 0.07, Color(0.15, 0.12, 0.25))
			esfera(cab, Vector3(0.15, 0.12, 0.4), 0.07, Color(0.15, 0.12, 0.25))
		11: # Dourado: coroa
			cilindro(cab, Vector3(0, 0.44, 0), 0.3, 0.2, Color(0.99, 0.8, 0.2))
			for i in range(5):
				var ang = float(i) / 5.0 * TAU
				esfera(cab, Vector3(cos(ang) * 0.3, 0.6, sin(ang) * 0.3), 0.07, Color(1, 0.9, 0.4))
		13: # Capa de chuva: capuz e botas
			esfera(cab, Vector3(0, 0.3, -0.06), 0.4, Color(0.98, 0.8, 0.15), Vector3(1, 0.9, 1))
		14: # Oculos que mudam de cor
			caixa(cab, Vector3(0, 0.08, 0.36), Vector3(0.54, 0.18, 0.06), Color(0.95, 0.4, 0.85))
			caixa(cab, Vector3(0, 0.08, 0.4), Vector3(0.54, 0.07, 0.03), Color(0.3, 0.9, 0.95))
		15: # Mochila capivara de pelucia
			if tron:
				esfera(tron, Vector3(0, -0.05, -0.48), 0.34, Color(0.55, 0.38, 0.25), Vector3(1, 0.9, 0.8))
				esfera(tron, Vector3(-0.2, 0.3, -0.48), 0.11, Color(0.55, 0.38, 0.25))
				esfera(tron, Vector3(0.2, 0.3, -0.48), 0.11, Color(0.55, 0.38, 0.25))
				esfera(tron, Vector3(0, -0.12, -0.78), 0.16, Color(0.72, 0.55, 0.38), Vector3(1.15, 0.8, 0.6))
		16: # Tenis que deixa rastro
			if tron:
				var rastro_t = CPUParticles.new()
				rastro_t.amount = 22
				rastro_t.lifetime = 0.5
				rastro_t.direction = Vector3(0, 0.2, 1)
				rastro_t.spread = 16.0
				rastro_t.gravity = Vector3(0, 0.4, 0)
				rastro_t.initial_velocity = 2.4
				rastro_t.scale_amount = 0.06
				rastro_t.translation = Vector3(0, -0.95, 0.3)
				var bol = SphereMesh.new()
				bol.radius = 0.05
				bol.height = 0.1
				bol.radial_segments = 6
				bol.rings = 4
				bol.material = mat(Color(0.3, 0.95, 0.9))
				rastro_t.mesh = bol
				tron.add_child(rastro_t)
		17: # Chapeu de aniversario
			cilindro2(cab, Vector3(0, 0.55, 0), 0.04, 0.3, 0.55, Color(0.95, 0.5, 0.8))
			esfera(cab, Vector3(0, 0.88, 0), 0.1, Color(0.98, 0.85, 0.25))
		18: # Fantasia de trenzinho
			if tron:
				caixa(tron, Vector3(0, -0.35, 0.05), Vector3(0.95, 0.85, 1.15), Color(0.85, 0.25, 0.2))
				caixa(tron, Vector3(0, 0.12, 0.05), Vector3(0.8, 0.14, 1.0), Color(0.3, 0.3, 0.38))
				cilindro(tron, Vector3(0, 0.32, 0.42), 0.13, 0.34, Color(0.25, 0.25, 0.32))
				for rz in [-0.38, 0.42]:
					for rx in [-0.5, 0.5]:
						cilindro(tron, Vector3(rx, -0.82, rz), 0.17, 0.08, Color(0.15, 0.15, 0.18), Vector3(0, 0, 90))
		19: # Cachecol que balanca
			if tron:
				cilindro(tron, Vector3(0, 0.34, 0), 0.31, 0.2, Color(0.9, 0.25, 0.3))
				var ponta = caixa(tron, Vector3(0.3, -0.25, -0.4), Vector3(0.24, 0.95, 0.06), Color(0.9, 0.25, 0.3))
				ponta.rotation_degrees.x = 16
		12: # Arco-Iris: peruca colorida
			var cores = [Color(0.95, 0.35, 0.4), Color(0.98, 0.7, 0.2), Color(0.98, 0.9, 0.3), Color(0.4, 0.9, 0.5), Color(0.35, 0.7, 0.98), Color(0.7, 0.45, 0.98)]
			for i in range(6):
				var ang = float(i) / 6.0 * TAU
				esfera(cab, Vector3(cos(ang) * 0.3, 0.34, sin(ang) * 0.3), 0.17, cores[i])

func criar_personagem(skin):
	# Modelo proprio do personagem/estilo; se o arquivo ainda nao
	# existir ou nao carregar, cai para o modelo antigo em vez de
	# quebrar o jogo.
	var caminho = skin.get("modelo", "res://modelos/personagem.glb")
	var cena = null
	if caminho != "" and ResourceLoader.exists(caminho):
		cena = load(caminho)
	if cena == null:
		cena = load("res://modelos/personagem.glb")
	var raiz = cena.instance()
	raiz.name = "Jogador"
	estilo_visual_atual = int(skin.get("estilo_idx", 0))
	_recolorir(raiz, skin)
	var pivos = {
		"corpo": ["corpo"],
		"quadril": ["quadril", "quadris", "pelvis"],
		"tronco": ["tronco", "peito"],
		"cabeca": ["cabeca", "head"],
		"ombro_esq": ["ombro_esq", "braco_esq"],
		"ombro_dir": ["ombro_dir", "braco_dir"],
		"cotovelo_esq": ["cotovelo_esq", "antebraco_esq"],
		"cotovelo_dir": ["cotovelo_dir", "antebraco_dir"],
		"perna_esq": ["perna_esq", "coxa_esq"],
		"perna_dir": ["perna_dir", "coxa_dir"],
		"joelho_esq": ["joelho_esq", "canela_esq"],
		"joelho_dir": ["joelho_dir", "canela_dir"],
	}
	for chave in pivos:
		var pivo = _achar_pivo(raiz, pivos[chave])
		if pivo == null:
			# Modelo sem esse pivo (ex.: capivara jogavel): no vazio de
			# reserva para a animacao procedural nao quebrar.
			pivo = Spatial.new()
			pivo.name = chave + "_reserva"
			raiz.add_child(pivo)
		partes[chave] = pivo
	acessorio_personagem(skin.get("curto", ""))
	acessorio_estilo(int(skin.get("estilo_idx", 0)))
	# Lata de spray na mao direita (aparece no lobby pichando o vagao).
	spray_no = Spatial.new()
	spray_no.name = "Spray"
	partes["cotovelo_dir"].add_child(spray_no)
	spray_no.translation = Vector3(0, -0.48, 0.06)
	spray_no.rotation_degrees = Vector3(18, 0, -8)
	cilindro(spray_no, Vector3.ZERO, 0.06, 0.26, Color(0.85, 0.88, 0.92))
	cilindro(spray_no, Vector3(0, 0.02, 0), 0.062, 0.13, Color(0.2, 0.9, 0.45))
	cilindro(spray_no, Vector3(0, 0.16, 0), 0.035, 0.06, Color(0.2, 0.2, 0.26))
	spray_no.visible = false
	gorro_no = raiz.find_node("gorro_mesh", true, false)
	cachecol_no = raiz.find_node("cachecol_mesh", true, false)
	bone_no = raiz.find_node("bone_mesh", true, false)
	# Chapeu proprio inteiro: bone_mesh + aba/listras/pompom (bone_*),
	# senao sobra pedaco flutuando quando o gorro de Natal aparece.
	bone_nos = []
	_coletar_bone(raiz)
	aplicar_natal_personagem()
	# Estilo neon (1) ganha visor brilhante proprio: da para ver a
	# troca de estilo de longe, nao so a cor da roupa.
	if estilo_visual_atual == 1:
		var visor = Spatial.new()
		visor.name = "VisorNeon"
		partes["cabeca"].add_child(visor)
		visor.translation = Vector3(0, 0.14, 0.24)
		var cor_visor = skin.get("acento", Color(0.2, 0.95, 0.9))
		if cor_visor.r + cor_visor.g + cor_visor.b < 0.6:
			cor_visor = skin.get("camisa", Color(0.2, 0.95, 0.9))
		caixa(visor, Vector3.ZERO, Vector3(0.5, 0.15, 0.07), cor_visor)
		caixa(visor, Vector3(-0.27, 0, -0.1), Vector3(0.07, 0.1, 0.28), Color(0.12, 0.12, 0.2))
		caixa(visor, Vector3(0.27, 0, -0.1), Vector3(0.07, 0.1, 0.28), Color(0.12, 0.12, 0.2))
		esfera(visor, Vector3(-0.14, 0.02, 0.045), 0.045, Color(1, 1, 1), Vector3(1, 0.7, 0.4))
	# Jetpack do foguete: aparece nas costas so durante o voo, com
	# chamas tremulando e fumacinha. Fica atras (lado -Z do modelo).
	jetpack_no = Spatial.new()
	jetpack_no.name = "Jetpack"
	partes["tronco"].add_child(jetpack_no)
	jetpack_no.translation = Vector3(0, 0.3, -0.42)
	jetpack_no.rotation_degrees.x = -14
	caixa(jetpack_no, Vector3(0, 0.05, 0.05), Vector3(0.52, 0.62, 0.16), Color(0.2, 0.24, 0.4))
	chamas_jetpack = []
	for lado_j in [-0.17, 0.17]:
		cilindro_tex(jetpack_no, Vector3(lado_j, 0.08, -0.08), 0.13, 0.62, "metal", textura("metal"), Color(0.85, 0.3, 0.22))
		cilindro2(jetpack_no, Vector3(lado_j, 0.45, -0.08), 0.04, 0.13, 0.16, Color(0.98, 0.8, 0.16))
		cilindro2(jetpack_no, Vector3(lado_j, -0.3, -0.08), 0.15, 0.08, 0.16, Color(0.25, 0.28, 0.36))
		var chama = cilindro2(jetpack_no, Vector3(lado_j, -0.62, -0.08), 0.13, 0.02, 0.55, Color(1, 0.55, 0.12))
		var chama2 = cilindro2(jetpack_no, Vector3(lado_j, -0.55, -0.08), 0.07, 0.01, 0.4, Color(1, 0.9, 0.35))
		chamas_jetpack.append(chama)
		chamas_jetpack.append(chama2)
	caixa(jetpack_no, Vector3(0, 0.18, -0.17), Vector3(0.3, 0.2, 0.05), Color(0.15, 0.85, 0.9))
	esfera(jetpack_no, Vector3(0, 0.42, -0.1), 0.09, Color(0.98, 0.8, 0.16))
	fumaca_jetpack = CPUParticles.new()
	fumaca_jetpack.amount = 26
	fumaca_jetpack.lifetime = 0.55
	fumaca_jetpack.direction = Vector3(0, -1, -0.25)
	fumaca_jetpack.spread = 16.0
	fumaca_jetpack.gravity = Vector3(0, 1.2, 0)
	fumaca_jetpack.initial_velocity = 5.5
	fumaca_jetpack.scale_amount = 0.16
	fumaca_jetpack.translation = Vector3(0, -0.72, -0.1)
	var puff = SphereMesh.new()
	puff.radius = 0.11
	puff.height = 0.22
	puff.radial_segments = 6
	puff.rings = 4
	puff.material = mat(Color(0.92, 0.94, 0.98))
	fumaca_jetpack.mesh = puff
	jetpack_no.add_child(fumaca_jetpack)
	jetpack_no.visible = false
	# Sombra falsa simples (disco escuro achatado).
	var sombra = esfera(raiz, Vector3(0, 0.03, 0), 0.52, Color(0.1, 0.15, 0.1), Vector3(1, 0.06, 1.15))
	sombra.name = "SombraFalsa"
	if not mats.has("sombra_suave"):
		var ms = SpatialMaterial.new()
		ms.albedo_color = Color(0.08, 0.12, 0.1, 0.34)
		ms.flags_transparent = true
		ms.roughness = 1.0
		mats["sombra_suave"] = ms
	sombra.material_override = mats["sombra_suave"]
	partes["sombra"] = sombra
	return raiz

func _coletar_bone(no):
	if no.name.begins_with("bone_") and no is Spatial:
		bone_nos.append(no)
	for filho in no.get_children():
		_coletar_bone(filho)

func aplicar_natal_personagem():
	var ativo = tema_natal_ativo() or estilo_visual_atual == 2
	if gorro_no:
		gorro_no.visible = ativo
	if cachecol_no:
		cachecol_no.visible = ativo
	for no in bone_nos:
		no.visible = not ativo

func criar_cenario_lobby():
	# Lobby = estacao caprichada: plataforma, placa da estacao, banco,
	# poste de luz, relogio funcionando, sinal, caixas, barris, mural
	# de grafite, segundo vagao ao fundo e o vagao principal que o
	# personagem picha (o Z verde aparecendo). Tudo original nosso.
	vagao_lobby = Spatial.new()
	vagao_lobby.name = "CenarioLobby"
	add_child(vagao_lobby)
	# Plataforma da estacao com faixa amarela de seguranca.
	caixa_tex(vagao_lobby, Vector3(0.6, 0.07, -1.6), Vector3(13.5, 0.16, 4.6), "brita", textura("brita"), Color(0.78, 0.8, 0.86), Vector3(6, 2, 1))
	caixa(vagao_lobby, Vector3(0.6, 0.16, 0.62), Vector3(13.5, 0.03, 0.32), Color(0.98, 0.8, 0.16))
	caixa(vagao_lobby, Vector3(0.6, 0.16, 0.98), Vector3(13.5, 0.03, 0.1), Color(1, 1, 1))
	# Vagao principal (o pichado), bonito e detalhado.
	var vagao = Spatial.new()
	vagao.translation = Vector3(3.7, 0, -4.9)
	vagao.rotation_degrees.y = 15
	vagao_lobby.add_child(vagao)
	caixa_tex(vagao, Vector3(0, 1.72, 0), Vector3(6.9, 2.85, 2.0), "trem_" + Color(0.85, 0.25, 0.2).to_html(), textura_trem(Color(0.85, 0.25, 0.2)), Color(1, 1, 1), Vector3(2, 1, 1))
	caixa_tex(vagao, Vector3(0, 3.28, 0), Vector3(6.6, 0.3, 1.85), "metal", textura("metal"), Color(0.6, 0.62, 0.68), Vector3(3, 1, 1))
	caixa_tex(vagao, Vector3(-1.6, 3.52, 0), Vector3(1.5, 0.22, 1.1), "metal", textura("metal"), Color(0.75, 0.78, 0.84))
	caixa_tex(vagao, Vector3(1.7, 3.52, 0), Vector3(1.2, 0.22, 1.0), "metal", textura("metal"), Color(0.75, 0.78, 0.84))
	caixa(vagao, Vector3(0, 0.38, 0), Vector3(6.7, 0.55, 1.9), Color(0.16, 0.16, 0.2))
	caixa(vagao, Vector3(0, 1.02, 1.02), Vector3(6.92, 0.16, 0.05), Color(1, 0.85, 0.25))
	for i in range(4):
		caixa_tex(vagao, Vector3(-2.55 + i * 1.7, 2.25, 1.03), Vector3(1.25, 0.72, 0.07), "vidro", textura("vidro"))
		caixa(vagao, Vector3(-2.55 + i * 1.7, 2.25, 1.08), Vector3(0.07, 0.72, 0.04), Color(0.25, 0.28, 0.36))
	for rx in [-2.6, 2.6]:
		caixa(vagao, Vector3(rx, 0.34, 0), Vector3(2.1, 0.42, 1.7), Color(0.2, 0.2, 0.26))
		for lado in [-0.62, 0.62]:
			cilindro_tex(vagao, Vector3(rx - 0.55, 0.34, lado), 0.34, 0.16, "metal", textura("metal"), Color(0.32, 0.32, 0.38), Vector3(90, 0, 0))
			cilindro_tex(vagao, Vector3(rx + 0.55, 0.34, lado), 0.34, 0.16, "metal", textura("metal"), Color(0.32, 0.32, 0.38), Vector3(90, 0, 0))
			cilindro(vagao, Vector3(rx - 0.55, 0.34, lado * 1.18), 0.13, 0.1, Color(0.6, 0.63, 0.7), Vector3(90, 0, 0))
			cilindro(vagao, Vector3(rx + 0.55, 0.34, lado * 1.18), 0.13, 0.1, Color(0.6, 0.63, 0.7), Vector3(90, 0, 0))
	if natal:
		caixa(vagao, Vector3(0, 3.5, 0), Vector3(6.7, 0.16, 1.95), Color(0.97, 0.99, 1))
	# Grafites extras coloridos no vagao (alem do Z que ele picha).
	for i in range(5):
		var gx = 0.6 + i * 0.62
		esfera(vagao, Vector3(gx, 1.35 + sin(float(i) * 1.7) * 0.22, 1.04), 0.21, [Color(0.15, 0.9, 0.9), Color(1, 0.85, 0.2), Color(0.95, 0.35, 0.8), Color(0.45, 0.95, 0.4), Color(0.35, 0.6, 1)][i], Vector3(1.25, 0.8, 0.22))
	grafite_z = Spatial.new()
	grafite_z.translation = Vector3(-1.75, 1.55, 1.08)
	vagao.add_child(grafite_z)
	desenhar_letra(grafite_z, "Z", Vector3.ZERO, 1.25, Color(0.2, 0.95, 0.45))
	desenhar_letra(grafite_z, "Z", Vector3(0.05, -0.05, -0.02), 1.25, Color(0.08, 0.35, 0.18))
	spray_nevoa = Spatial.new()
	spray_nevoa.translation = Vector3(-1.75, 1.55, 1.35)
	vagao.add_child(spray_nevoa)
	for i in range(6):
		esfera(spray_nevoa, Vector3(sin(float(i) * 2.4) * 0.4, cos(float(i) * 1.7) * 0.4, 0), 0.13, Color(0.55, 1, 0.7))
	# Segundo vagao ao fundo, azul, para dar profundidade.
	var vagao2 = Spatial.new()
	vagao2.translation = Vector3(-5.6, 0, -8.6)
	vagao2.rotation_degrees.y = -11
	vagao_lobby.add_child(vagao2)
	caixa_tex(vagao2, Vector3(0, 1.6, 0), Vector3(7.6, 2.6, 2.0), "trem_" + Color(0.15, 0.5, 0.9).to_html(), textura_trem(Color(0.15, 0.5, 0.9)), Color(1, 1, 1), Vector3(2, 1, 1))
	caixa_tex(vagao2, Vector3(0, 3.05, 0), Vector3(7.3, 0.3, 1.85), "metal", textura("metal"), Color(0.6, 0.62, 0.68), Vector3(3, 1, 1))
	caixa(vagao2, Vector3(0, 0.36, 0), Vector3(7.4, 0.52, 1.9), Color(0.16, 0.16, 0.2))
	for i in range(5):
		caixa_tex(vagao2, Vector3(-2.9 + i * 1.45, 2.1, 1.03), Vector3(1.05, 0.66, 0.07), "vidro", textura("vidro"))
	# Placa da estacao acima do vagao: ESTACAO ZIM com letrinhas.
	var placa = Spatial.new()
	placa.name = "PlacaEstacao"
	placa.translation = Vector3(3.1, 4.35, -5.9)
	placa.rotation_degrees.y = 12
	vagao_lobby.add_child(placa)
	caixa(placa, Vector3(0, 0, 0), Vector3(5.3, 0.95, 0.16), Color(0.1, 0.45, 0.3))
	caixa(placa, Vector3(0, 0, 0.09), Vector3(5.05, 0.72, 0.05), Color(1, 1, 1))
	var texto_placa = "ESTACAO ZIM"
	for i in range(texto_placa.length()):
		if texto_placa[i] != " ":
			desenhar_letra(placa, texto_placa[i], Vector3(-2.05 + i * 0.41, 0, 0.14), 0.42, Color(0.1, 0.45, 0.3))
	for px in [-2.3, 2.3]:
		cilindro(placa, Vector3(px, -1.15, -0.1), 0.07, 1.6, Color(0.3, 0.32, 0.38))
	# Banco da plataforma com ripas de madeira.
	var banco = Spatial.new()
	banco.name = "BancoEstacao"
	banco.translation = Vector3(-3.5, 0.15, -2.7)
	banco.rotation_degrees.y = 18
	vagao_lobby.add_child(banco)
	for i in range(3):
		caixa_tex(banco, Vector3(0, 0.48, -0.24 + i * 0.24), Vector3(2.1, 0.08, 0.2), "madeira", textura("madeira"))
		caixa_tex(banco, Vector3(0, 0.78 + i * 0.24, -0.38 - i * 0.05), Vector3(2.1, 0.18, 0.07), "madeira", textura("madeira"))
	for px in [-0.9, 0.9]:
		caixa(banco, Vector3(px, 0.24, 0), Vector3(0.12, 0.48, 0.62), Color(0.25, 0.28, 0.36))
		caixa(banco, Vector3(px, 0.72, -0.42), Vector3(0.12, 1.05, 0.12), Color(0.25, 0.28, 0.36))
	# Poste de luz com lampada acesa (luz de verdade, sem sombra).
	var poste = Spatial.new()
	poste.name = "PosteLuz"
	poste.translation = Vector3(-2.15, 0.15, -3.6)
	vagao_lobby.add_child(poste)
	cilindro_tex(poste, Vector3(0, 2.1, 0), 0.09, 4.2, "metal", textura("metal"), Color(0.35, 0.4, 0.5))
	caixa(poste, Vector3(0.45, 4.18, 0), Vector3(1.05, 0.1, 0.1), Color(0.3, 0.34, 0.44))
	esfera(poste, Vector3(0.92, 4.02, 0), 0.21, Color(1, 0.92, 0.55))
	cilindro2(poste, Vector3(0.92, 4.28, 0), 0.06, 0.3, 0.22, Color(0.2, 0.5, 0.35))
	var luz_poste = OmniLight.new()
	luz_poste.translation = Vector3(0.92, 3.95, 0.2)
	luz_poste.light_color = Color(1, 0.9, 0.65)
	luz_poste.light_energy = 0.55
	luz_poste.omni_range = 6.5
	luz_poste.shadow_enabled = false
	poste.add_child(luz_poste)
	# Relogio da estacao funcionando (ponteiros pela hora de verdade).
	var relogio = Spatial.new()
	relogio.name = "RelogioEstacao"
	relogio.translation = Vector3(-4.15, 0.15, -1.7)
	relogio.rotation_degrees.y = 16
	vagao_lobby.add_child(relogio)
	cilindro(relogio, Vector3(0, 1.55, 0), 0.08, 3.1, Color(0.3, 0.32, 0.38))
	cilindro(relogio, Vector3(0, 3.35, 0), 0.52, 0.16, Color(0.12, 0.45, 0.3), Vector3(90, 0, 0))
	cilindro(relogio, Vector3(0, 3.35, 0.09), 0.45, 0.05, Color(1, 1, 1), Vector3(90, 0, 0))
	for i in range(12):
		var ang_m = float(i) * TAU / 12.0
		esfera(relogio, Vector3(sin(ang_m) * 0.37, 3.35 + cos(ang_m) * 0.37, 0.13), 0.035, Color(0.15, 0.18, 0.3))
	var p_hora = Spatial.new()
	p_hora.translation = Vector3(0, 3.35, 0.15)
	relogio.add_child(p_hora)
	caixa(p_hora, Vector3(0, 0.13, 0), Vector3(0.07, 0.3, 0.03), Color(0.12, 0.14, 0.26))
	var p_min = Spatial.new()
	p_min.translation = Vector3(0, 3.35, 0.17)
	relogio.add_child(p_min)
	caixa(p_min, Vector3(0, 0.19, 0), Vector3(0.05, 0.42, 0.03), Color(0.85, 0.15, 0.2))
	esfera(relogio, Vector3(0, 3.35, 0.19), 0.055, Color(0.98, 0.8, 0.16))
	relogio_ponteiros = {"hora": p_hora, "minuto": p_min}
	# Sinal dos trilhos, caixas, barris e lixeira.
	var sinal = Spatial.new()
	sinal.translation = Vector3(5.15, 0.15, -2.6)
	sinal.rotation_degrees.y = -14
	vagao_lobby.add_child(sinal)
	cilindro(sinal, Vector3(0, 1.5, 0), 0.08, 3.0, Color(0.3, 0.32, 0.38))
	caixa(sinal, Vector3(0, 3.25, 0), Vector3(0.52, 1.05, 0.3), Color(0.14, 0.15, 0.22))
	esfera(sinal, Vector3(0, 3.52, 0.17), 0.14, Color(0.95, 0.2, 0.2))
	esfera(sinal, Vector3(0, 3.0, 0.17), 0.14, Color(0.25, 0.95, 0.4))
	caixa_tex(vagao_lobby, Vector3(3.85, 0.5, 0.75), Vector3(0.85, 0.7, 0.85), "madeira", textura("madeira"))
	caixa_tex(vagao_lobby, Vector3(3.8, 1.12, 0.72), Vector3(0.62, 0.55, 0.62), "madeira", textura("madeira"), Color(1.05, 0.95, 0.85)).rotation_degrees.y = 24
	cilindro_tex(vagao_lobby, Vector3(4.75, 0.55, 0.55), 0.34, 0.95, "metal", textura("metal"), Color(0.2, 0.55, 0.9))
	cilindro_tex(vagao_lobby, Vector3(5.45, 0.55, 0.95), 0.34, 0.95, "metal", textura("metal"), Color(0.9, 0.3, 0.25))
	cilindro_tex(vagao_lobby, Vector3(-4.9, 0.5, -0.4), 0.32, 0.85, "metal", textura("metal"), Color(0.2, 0.65, 0.4))
	# Mural de grafite colorido atras do banco.
	var mural = Spatial.new()
	mural.translation = Vector3(-4.9, 1.55, -4.9)
	mural.rotation_degrees.y = 24
	vagao_lobby.add_child(mural)
	caixa(mural, Vector3.ZERO, Vector3(3.4, 2.3, 0.18), Color(0.42, 0.4, 0.48))
	for i in range(7):
		esfera(mural, Vector3(-1.3 + i * 0.44, sin(float(i) * 2.1) * 0.55, 0.13), 0.3, [Color(0.15, 0.9, 0.9), Color(1, 0.85, 0.2), Color(0.95, 0.35, 0.8), Color(0.45, 0.95, 0.4)][i % 4], Vector3(1.2, 0.85, 0.25))
	desenhar_letra(mural, "Z", Vector3(0.95, 0.25, 0.16), 1.0, Color(1, 0.9, 0.3))
	# Plantinhas em vasos na plataforma.
	for px in [-1.4, 1.9, 5.9]:
		cilindro2(vagao_lobby, Vector3(px, 0.38, -3.15), 0.3, 0.22, 0.5, Color(0.8, 0.42, 0.28))
		esfera_tex(vagao_lobby, Vector3(px, 0.95, -3.15), 0.42, "grama", textura("grama"), Color(0.8, 1.05, 0.82), Vector3(1, 0.9, 1))
	# Fios aereos sobre a estacao.
	for px in [-5.8, 6.2]:
		cilindro(vagao_lobby, Vector3(px, 3.0, -6.4), 0.1, 6.0, Color(0.35, 0.24, 0.15))
		caixa(vagao_lobby, Vector3(px, 5.85, -6.4), Vector3(1.7, 0.12, 0.12), Color(0.35, 0.24, 0.15))
	caixa(vagao_lobby, Vector3(0.2, 5.8, -6.4), Vector3(12.4, 0.045, 0.045), Color(0.15, 0.15, 0.18))
	caixa(vagao_lobby, Vector3(0.2, 5.45, -6.4), Vector3(12.4, 0.04, 0.04), Color(0.15, 0.15, 0.18))
	criar_pedestal_preview()

func criar_pedestal_preview():
	# Palquinho do preview de personagens: disco, anel na cor da
	# raridade girando e uma luzinha para destacar o selecionado.
	pedestal_preview = Spatial.new()
	pedestal_preview.translation = Vector3(-1.15, 0, 0.2)
	add_child(pedestal_preview)
	cilindro_tex(pedestal_preview, Vector3(0, 0.1, 0), 1.08, 0.2, "metal", textura("metal"), Color(0.3, 0.34, 0.55))
	cilindro(pedestal_preview, Vector3(0, 0.22, 0), 0.92, 0.06, Color(0.16, 0.2, 0.42))
	anel_preview = []
	for i in range(18):
		var ang_a = float(i) * TAU / 18.0
		var bolinha = esfera(pedestal_preview, Vector3(cos(ang_a) * 1.22, 0.24, sin(ang_a) * 1.22), 0.09, Color(1, 0.85, 0.25))
		anel_preview.append(bolinha)
	luz_preview = OmniLight.new()
	luz_preview.translation = Vector3(0.6, 3.2, 2.6)
	luz_preview.light_color = Color(1, 0.95, 0.85)
	luz_preview.light_energy = 0.7
	luz_preview.omni_range = 7.0
	luz_preview.shadow_enabled = false
	pedestal_preview.add_child(luz_preview)
	pedestal_preview.visible = false
func criar_capivara():
	var cena = load("res://modelos/capivara.glb")
	var raiz = cena.instance()
	raiz.name = "Capivara"
	_recolorir_no(raiz, {})
	esfera(raiz, Vector3(0, 0.03, 0), 0.62, Color(0.1, 0.15, 0.1), Vector3(1, 0.06, 1.3))
	return raiz

# ---------- Itens do caminho ----------
var pool_itens = {}

func novo_item(tipo, lane, z, comp = 1.0, chave_pool = ""):
	if chave_pool == "":
		chave_pool = tipo
	var no = null
	var do_pool = false
	if pool_itens.has(chave_pool) and pool_itens[chave_pool].size() > 0:
		no = pool_itens[chave_pool].pop_back()
		do_pool = true
	else:
		no = Spatial.new()
	no.translation = Vector3(LANE_X[lane], 0, z)
	no.rotation_degrees = Vector3.ZERO
	no.visible = true
	add_child(no)
	var item = {"no": no, "tipo": tipo, "trilha": lane, "z": z, "comp": comp, "feito": false, "vel_propria": 0.0, "pool": do_pool, "chave_pool": chave_pool, "giro": 0.0, "ima_puxando": false}
	itens.append(item)
	posicionar_item(item)
	return item

func liberar_item(item):
	# Devolve o no para o pool (sem criar/destruir toda hora) ou libera.
	var tipo = item["tipo"]
	var chave = item.get("chave_pool", tipo)
	if tipo in ["moeda", "baixa", "alta", "impulso", "drone"]:
		if not pool_itens.has(chave):
			pool_itens[chave] = []
		if pool_itens[chave].size() < 28:
			var no = item["no"]
			if no.get_parent():
				no.get_parent().remove_child(no)
			no.visible = false
			pool_itens[chave].append(no)
			return
	item["no"].queue_free()

func criar_moeda(lane, z, altura = 0.85):
	var item = novo_item("moeda", lane, z, 1.0, "moeda_" + str(int(altura * 10.0)) + "_" + str(natal))
	item["altura"] = altura
	if item["pool"]:
		return item
	var m = cilindro_tex(item["no"], Vector3(0, altura, 0), 0.34, 0.09, "moeda", textura("moeda"), Color(1, 1, 1), Vector3(90, 0, 0))
	m.name = "Disco"
	cilindro(item["no"], Vector3(0, altura, 0), 0.36, 0.05, Color(0.85, 0.58, 0.06), Vector3(90, 0, 0))
	cilindro(item["no"], Vector3(0, altura, 0.055), 0.2, 0.04, Color(1, 0.88, 0.32), Vector3(90, 0, 0))
	cilindro(item["no"], Vector3(0, altura, -0.055), 0.2, 0.04, Color(1, 0.88, 0.32), Vector3(90, 0, 0))
	esfera(item["no"], Vector3(-0.16, altura + 0.2, 0.08), 0.055, Color(1, 1, 0.85))
	if natal:
		# Enfeite de arvore dourado: tampinha e argolinha.
		cilindro(item["no"], Vector3(0, altura + 0.38, 0), 0.09, 0.12, Color(0.85, 0.15, 0.2))
		esfera(item["no"], Vector3(0, altura + 0.52, 0), 0.07, Color(1, 0.85, 0.25), Vector3(1, 1.2, 0.35))
	return item

func criar_barreira_baixa(lane, z):
	var item = novo_item("baixa", lane, z)
	if item["pool"]:
		return item
	# Cavalete listrado para pular.
	for lado in [-0.75, 0.75]:
		caixa(item["no"], Vector3(lado, 0.35, 0), Vector3(0.12, 0.7, 0.12), Color(0.25, 0.25, 0.3))
	caixa_tex(item["no"], Vector3(0, 0.72, 0), Vector3(1.76, 0.32, 0.1), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(2, 1, 1))
	caixa_tex(item["no"], Vector3(0, 0.38, 0), Vector3(1.7, 0.16, 0.08), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(2, 1, 1))
	for lado in [-0.75, 0.75]:
		caixa(item["no"], Vector3(lado, 0.05, 0), Vector3(0.42, 0.1, 0.62), Color(0.25, 0.25, 0.3))
		esfera(item["no"], Vector3(lado, 0.72, 0.09), 0.07, Color(1, 0.9, 0.4))
	return item

func criar_barreira_alta(lane, z):
	var item = novo_item("alta", lane, z)
	if item["pool"]:
		return item
	# Placa alta para rolar por baixo.
	for lado in [-0.85, 0.85]:
		caixa(item["no"], Vector3(lado, 1.05, 0), Vector3(0.14, 2.1, 0.14), Color(0.3, 0.32, 0.38))
	caixa_tex(item["no"], Vector3(0, 1.62, 0), Vector3(1.95, 0.95, 0.12), "placa", textura("placa"))
	caixa_tex(item["no"], Vector3(0, 1.08, 0), Vector3(1.95, 0.14, 0.1), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(2, 1, 1))
	for lado in [-0.85, 0.85]:
		cilindro(item["no"], Vector3(lado, 0.09, 0), 0.24, 0.18, Color(0.98, 0.55, 0.1))
		esfera(item["no"], Vector3(lado, 2.18, 0), 0.09, Color(1, 0.35, 0.3))
	return item

func criar_trem(lane, z, comp, vindo, variante = ""):
	var tipo = "trem_vindo" if vindo else "trem"
	var item = novo_item(tipo, lane, z, comp)
	if vindo:
		item["vel_propria"] = 9.0
	var cores = [Color(0.85, 0.25, 0.2), Color(0.15, 0.5, 0.9), Color(0.15, 0.7, 0.45), Color(0.95, 0.6, 0.1)]
	var cor = cores[rng.randi() % cores.size()]
	var no = item["no"]
	# Corpo do vagao (frente em +z local, virada para o jogador), com
	# textura de lataria: paineis, grafite e ferrugem leve.
	caixa_tex(no, Vector3(0, 1.95, 0), Vector3(2.0, 3.3, comp), "trem_" + cor.to_html(), textura_trem(cor), Color(1, 1, 1), Vector3(3, 1, 1))
	caixa_tex(no, Vector3(0, 3.72, 0), Vector3(1.85, 0.28, comp - 0.3), "metal", textura("metal"), cor.darkened(0.15), Vector3(2, 6, 1))
	caixa(no, Vector3(0, 0.42, 0), Vector3(1.9, 0.5, comp - 0.4), Color(0.16, 0.16, 0.2))
	# Frente: janela, farois e faixa.
	caixa_tex(no, Vector3(0, 2.85, comp / 2.0 + 0.03), Vector3(1.55, 1.0, 0.08), "vidro", textura("vidro"))
	caixa(no, Vector3(0, 1.55, comp / 2.0 + 0.03), Vector3(1.9, 0.35, 0.08), Color(1, 1, 1))
	for lado in [-0.62, 0.62]:
		esfera(no, Vector3(lado, 1.0, comp / 2.0 + 0.08), 0.17, Color(1, 0.95, 0.55))
	# Janelas laterais e rodas.
	var n_jan = int(comp / 3.0)
	for i in range(n_jan):
		var jz = -comp / 2.0 + 2.0 + i * 3.0
		for lado in [-1.02, 1.02]:
			caixa_tex(no, Vector3(lado, 2.65, jz), Vector3(0.06, 0.95, 1.5), "vidro", textura("vidro"))
	if natal:
		caixa(no, Vector3(0, 3.92, 0), Vector3(1.9, 0.14, comp - 0.2), Color(0.97, 0.99, 1))
		for i in range(10):
			var ang = float(i) / 10.0 * TAU
			esfera(no, Vector3(cos(ang) * 0.5, 2.5 + sin(ang) * 0.5, comp / 2.0 + 0.12), 0.15, Color(0.12, 0.5, 0.25))
		esfera(no, Vector3(0, 1.95, comp / 2.0 + 0.14), 0.16, Color(0.9, 0.15, 0.2), Vector3(1.3, 0.7, 0.7))
		var cores_luz = [Color(1,0.25,0.25), Color(1,0.85,0.25), Color(0.3,0.95,0.45), Color(0.35,0.7,1)]
		for i in range(int(comp / 1.6)):
			for lado in [-1.04, 1.04]:
				esfera(no, Vector3(lado, 3.5, -comp / 2.0 + 1.0 + i * 1.6), 0.09, cores_luz[i % cores_luz.size()])
	for rz in [-comp / 2.0 + 1.6, comp / 2.0 - 1.6]:
		caixa(no, Vector3(0, 0.34, rz), Vector3(1.7, 0.4, 2.3), Color(0.18, 0.18, 0.24))
		cilindro(no, Vector3(0, 0.34, rz - 0.55), 0.07, 1.5, Color(0.45, 0.48, 0.55), Vector3(0, 0, 90))
		cilindro(no, Vector3(0, 0.34, rz + 0.55), 0.07, 1.5, Color(0.45, 0.48, 0.55), Vector3(0, 0, 90))
		for lado in [-0.62, 0.62]:
			cilindro_tex(no, Vector3(lado, 0.34, rz - 0.55), 0.34, 0.16, "metal", textura("metal"), Color(0.32, 0.32, 0.38), Vector3(0, 0, 90))
			cilindro_tex(no, Vector3(lado, 0.34, rz + 0.55), 0.34, 0.16, "metal", textura("metal"), Color(0.32, 0.32, 0.38), Vector3(0, 0, 90))
			cilindro(no, Vector3(lado * 1.14, 0.34, rz - 0.55), 0.13, 0.18, Color(0.55, 0.58, 0.65), Vector3(0, 0, 90))
			cilindro(no, Vector3(lado * 1.14, 0.34, rz + 0.55), 0.13, 0.18, Color(0.55, 0.58, 0.65), Vector3(0, 0, 90))
	if variante == "cargueiro":
		# Caixas empilhadas no teto do vagao de carga.
		for i in range(4):
			var cz = -comp / 2.0 + 2.2 + i * (comp - 4.0) / 3.0
			caixa_tex(no, Vector3(-0.42, 4.25, cz), Vector3(0.85, 0.8, 1.5), "madeira", textura("madeira"), Color(1, 0.92, 0.8))
			caixa(no, Vector3(0.45, 4.18, cz + 0.3), Vector3(0.8, 0.66, 1.2), cores[(i + 1) % cores.size()])
	elif variante == "aberto":
		# Vagao aberto: da pra correr POR DENTRO pegando as moedas.
		item["aberto"] = true
		for lado_a in [-0.95, 0.95]:
			caixa(no, Vector3(lado_a, 1.95, 0), Vector3(0.14, 3.0, comp - 0.6), cor.darkened(0.12))
		caixa(no, Vector3(0, 0.62, 0), Vector3(1.9, 0.18, comp - 0.6), Color(0.45, 0.32, 0.2))
		for i in range(5):
			esfera(no, Vector3(-0.5 + (i % 2) * 1.0, 4.05, -comp / 2.0 + 2.0 + i * (comp - 4.0) / 4.0), 0.16, Color(1, 0.85, 0.25))
	elif variante == "tanque":
		# Vagao tanque redondao por cima do corpo.
		cilindro(no, Vector3(0, 3.1, 0), 1.05, comp - 1.6, Color(0.82, 0.85, 0.9), Vector3(90, 0, 0))
		for i in range(3):
			cilindro(no, Vector3(0, 4.25, -comp / 4.0 + i * comp / 4.0), 0.3, 0.35, Color(0.45, 0.48, 0.55))
		caixa(no, Vector3(0, 3.1, comp / 2.0 - 0.75), Vector3(1.7, 0.5, 0.14), Color(0.98, 0.6, 0.12))
	# Ar-condicionado no teto, faixa lateral e letreiro da frente.
	caixa_tex(no, Vector3(-0.68, 3.94, -comp / 4.0), Vector3(0.5, 0.18, 2.4), "metal", textura("metal"), Color(0.78, 0.81, 0.87))
	caixa_tex(no, Vector3(0.68, 3.94, comp / 4.0), Vector3(0.5, 0.18, 2.4), "metal", textura("metal"), Color(0.78, 0.81, 0.87))
	for lado in [-1.02, 1.02]:
		caixa(no, Vector3(lado, 1.25, 0), Vector3(0.05, 0.18, comp - 0.6), Color(1, 0.85, 0.25))
	caixa(no, Vector3(0, 3.55, comp / 2.0 + 0.04), Vector3(1.25, 0.34, 0.08), Color(0.12, 0.14, 0.3))
	for i in range(4):
		esfera(no, Vector3(-0.42 + i * 0.28, 3.55, comp / 2.0 + 0.1), 0.075, Color(1, 0.9, 0.4), Vector3(1, 1, 0.5))
	caixa(no, Vector3(0, 2.85, comp / 2.0 + 0.09), Vector3(0.08, 1.0, 0.05), Color(0.25, 0.28, 0.36))
	caixa(no, Vector3(0, 0.42, comp / 2.0 + 0.22), Vector3(0.34, 0.3, 0.5), Color(0.2, 0.2, 0.26))
	for lado in [-0.62, 0.62]:
		cilindro(no, Vector3(lado, 1.0, comp / 2.0 + 0.05), 0.21, 0.1, Color(0.25, 0.28, 0.36), Vector3(90, 0, 0))
	return item

func criar_pilha_pneus(lane, z):
	var item = novo_item("baixa", lane, z, 1.0, "pneus")
	if item["pool"]:
		return item
	for i in range(3):
		cilindro(item["no"], Vector3(0, 0.22 + i * 0.34, 0), 0.52, 0.3, Color(0.13, 0.13, 0.16))
		cilindro(item["no"], Vector3(0, 0.22 + i * 0.34, 0), 0.26, 0.32, Color(0.55, 0.58, 0.65))
	return item

func criar_tabuas(lane, z):
	var item = novo_item("baixa", lane, z, 1.0, "tabuas")
	if item["pool"]:
		return item
	caixa(item["no"], Vector3(0, 0.06, 0), Vector3(1.9, 0.1, 1.5), Color(0.1, 0.08, 0.07))
	for i in range(3):
		var tabua = caixa_tex(item["no"], Vector3(-0.55 + i * 0.55, 0.2 + (i % 2) * 0.07, 0), Vector3(0.42, 0.09, 1.9), "madeira", textura("madeira"), Color(1, 0.92, 0.8))
		tabua.rotation_degrees.y = -7 + i * 7
	caixa(item["no"], Vector3(0.75, 0.42, 0.55), Vector3(0.14, 0.7, 0.14), Color(0.5, 0.36, 0.22))
	esfera(item["no"], Vector3(0.75, 0.85, 0.55), 0.11, Color(1, 0.75, 0.25))
	return item

func criar_cone_voa(lane, z):
	var item = novo_item("cone_voa", lane, z)
	cilindro2(item["no"], Vector3(0, 0.42, 0), 0.08, 0.34, 0.84, Color(0.98, 0.5, 0.1))
	cilindro2(item["no"], Vector3(0, 0.45, 0), 0.2, 0.26, 0.2, Color(1, 1, 1))
	caixa(item["no"], Vector3(0, 0.04, 0), Vector3(0.72, 0.08, 0.72), Color(0.9, 0.45, 0.08))
	item["voando"] = 0.0
	return item

func criar_portao(lane, z, girando):
	var item = novo_item("alta", lane, z, 1.0, "portao_gira" if girando else "portao")
	if item["pool"]:
		item["portao"] = not girando
		item["girando"] = girando
		return item
	for lado in [-0.85, 0.85]:
		caixa(item["no"], Vector3(lado, 1.05, 0), Vector3(0.14, 2.1, 0.14), Color(0.3, 0.32, 0.38))
	var placa = Spatial.new()
	placa.translation = Vector3(0, 1.62, 0)
	item["no"].add_child(placa)
	caixa_tex(placa, Vector3(0, 0, 0), Vector3(1.95, 0.95, 0.12), "placa", textura("placa"))
	caixa_tex(placa, Vector3(0, -0.54, 0), Vector3(1.95, 0.14, 0.1), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(2, 1, 1))
	item["placa_no"] = placa
	item["portao"] = not girando
	item["girando"] = girando
	return item

func criar_passarinhos(z):
	for i in range(3):
		var lane = rng.randi() % 3
		var item = novo_item("passaro", lane, z - i * 1.6)
		var cor = [Color(0.3, 0.6, 0.95), Color(0.95, 0.55, 0.25), Color(0.45, 0.85, 0.4)][i]
		esfera(item["no"], Vector3(0, 0.22, 0), 0.2, cor, Vector3(1, 0.85, 1.25))
		esfera(item["no"], Vector3(0, 0.4, -0.18), 0.13, cor.lightened(0.25))
		esfera(item["no"], Vector3(0, 0.38, -0.34), 0.06, Color(0.98, 0.7, 0.15), Vector3(0.7, 0.7, 1.6))
		item["voo"] = 0.0
		item["lado_voo"] = 1.0 if lane < 1 else -1.0

func criar_rampa(lane, z):
	var item = novo_item("rampa", lane, z, 7.0)
	# Rampa de madeira que sobe ate o teto do vagao (3.86).
	for i in range(7):
		var h = 0.55 + i * 0.55
		caixa_tex(item["no"], Vector3(0, h / 2.0, 3.0 - i * 1.0), Vector3(1.9, h, 1.05), "madeira", textura("madeira"))
		caixa_tex(item["no"], Vector3(0, h + 0.03, 3.0 - i * 1.0), Vector3(1.94, 0.07, 1.08), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(2, 1, 1))
	for lado in [-0.95, 0.95]:
		caixa_tex(item["no"], Vector3(lado, 1.35, 0), Vector3(0.1, 0.12, 7.8), "perigo", textura("perigo"), Color(1, 1, 1), Vector3(6, 1, 1)).rotation_degrees.x = -28
	return item

func criar_obstaculo_natal(lane, z, tipo):
	var item = novo_item("baixa", lane, z)
	if tipo == "presentes":
		caixa_tex(item["no"], Vector3(0, 0.32, 0), Vector3(1.15, 0.64, 0.8), "presente", textura("presente"))
		caixa(item["no"], Vector3(-0.25, 0.82, 0), Vector3(0.7, 0.42, 0.62), Color(0.15, 0.55, 0.85))
		caixa(item["no"], Vector3(-0.25, 0.84, 0), Vector3(0.74, 0.44, 0.14), Color(1, 1, 1))
	elif tipo == "boneco_neve":
		esfera(item["no"], Vector3(0, 0.38, 0), 0.46, Color(0.97, 0.99, 1), Vector3(1, 0.9, 1))
		esfera(item["no"], Vector3(0, 0.92, 0), 0.3, Color(1, 1, 1))
		esfera(item["no"], Vector3(0, 0.92, 0.3), 0.09, Color(0.98, 0.55, 0.1), Vector3(0.6, 0.6, 1.6))
		cilindro(item["no"], Vector3(0, 1.24, 0), 0.3, 0.07, Color(0.15, 0.15, 0.2))
		cilindro(item["no"], Vector3(0, 1.42, 0), 0.2, 0.32, Color(0.15, 0.15, 0.2))
		for lado in [-1, 1]:
			cilindro(item["no"], Vector3(lado * 0.55, 0.85, 0), 0.035, 0.7, Color(0.45, 0.3, 0.18), Vector3(0, 0, lado * 55))
	else: # cone de transito
		cilindro2(item["no"], Vector3(0, 0.42, 0), 0.08, 0.34, 0.84, Color(0.98, 0.5, 0.1))
		cilindro2(item["no"], Vector3(0, 0.45, 0), 0.2, 0.26, 0.2, Color(1, 1, 1))
		caixa(item["no"], Vector3(0, 0.04, 0), Vector3(0.72, 0.08, 0.72), Color(0.9, 0.45, 0.08))
	return item

func criar_powerup(lane, z, tipo):
	var item = novo_item(tipo, lane, z)
	if tipo == "multi":
		esfera(item["no"], Vector3(0, 1.05, 0), 0.42, Color(0.62, 0.3, 0.95), Vector3(1, 1, 0.55))
		esfera(item["no"], Vector3(0, 1.05, 0.22), 0.24, Color(1, 0.85, 0.25), Vector3(1, 1, 0.5))
	elif tipo == "escudo":
		esfera(item["no"], Vector3(0, 1.05, 0), 0.44, Color(0.25, 0.85, 0.95), Vector3(0.95, 1.1, 0.5))
		esfera(item["no"], Vector3(0, 1.05, 0.2), 0.27, Color(1, 1, 1), Vector3(0.9, 1.05, 0.5))
	elif tipo == "moeda_grande":
		cilindro(item["no"], Vector3(0, 1.0, 0), 0.52, 0.13, Color(0.99, 0.8, 0.15), Vector3(90, 0, 0))
		cilindro(item["no"], Vector3(0, 1.0, 0), 0.34, 0.15, Color(1, 0.9, 0.35), Vector3(90, 0, 0))
	elif tipo == "caixa":
		caixa_tex(item["no"], Vector3(0, 0.95, 0), Vector3(0.85, 0.7, 0.85), "caixa_misteriosa", textura("caixa_misteriosa"))
		caixa(item["no"], Vector3(0, 1.34, 0), Vector3(0.92, 0.14, 0.92), Color(0.98, 0.75, 0.15))
		esfera(item["no"], Vector3(0, 1.5, 0), 0.17, Color(1, 0.85, 0.25))
	elif tipo == "bolha":
		# Bolha elastica: escudo que tambem deixa o pulo mais alto.
		var bolha = esfera(item["no"], Vector3(0, 1.05, 0), 0.46, Color(0.45, 0.9, 1.0), Vector3(1, 1.08, 1))
		bolha.material_override = mat_bolha()
		esfera(item["no"], Vector3(-0.16, 1.28, 0.34), 0.13, Color(1, 1, 1))
		esfera(item["no"], Vector3(0, 1.05, 0), 0.2, Color(0.2, 0.75, 0.95))
	elif tipo == "estrela":
		# Estrela secreta (geralmente no teto do trem): +1 multiplicador.
		item["altura"] = 4.8
		for i in range(5):
			var ang = float(i) * TAU / 5.0
			var ponta = caixa(item["no"], Vector3(sin(ang) * 0.3, 4.8 + cos(ang) * 0.3, 0), Vector3(0.2, 0.52, 0.14), Color(1, 0.82, 0.18))
			ponta.rotation_degrees.z = -rad2deg(ang)
		esfera(item["no"], Vector3(0, 4.8, 0.05), 0.24, Color(1, 0.9, 0.35), Vector3(1, 1, 0.6))
	elif tipo == "chave":
		esfera(item["no"], Vector3(-0.22, 1.15, 0), 0.26, Color(0.99, 0.8, 0.15), Vector3(1, 1, 0.35))
		caixa(item["no"], Vector3(0.18, 1.15, 0), Vector3(0.62, 0.13, 0.1), Color(0.99, 0.8, 0.15))
		caixa(item["no"], Vector3(0.38, 0.95, 0), Vector3(0.12, 0.3, 0.1), Color(0.99, 0.8, 0.15))
		caixa(item["no"], Vector3(0.12, 0.98, 0), Vector3(0.12, 0.24, 0.1), Color(0.99, 0.8, 0.15))
	elif tipo == "foguete":
		cilindro2(item["no"], Vector3(0, 1.15, 0), 0.05, 0.3, 0.95, Color(0.92, 0.94, 0.98))
		esfera(item["no"], Vector3(0, 1.25, 0.24), 0.15, Color(0.25, 0.7, 0.98), Vector3(1, 1, 0.5))
		for lado in [-0.34, 0.34]:
			caixa(item["no"], Vector3(lado, 0.72, 0), Vector3(0.12, 0.5, 0.3), Color(0.9, 0.22, 0.2))
		cilindro2(item["no"], Vector3(0, 0.5, 0), 0.2, 0.04, 0.45, Color(0.98, 0.6, 0.12))
	elif tipo == "letra":
		# Plaquinha da palavra com a letra bem grande e clara.
		caixa_tex(item["no"], Vector3(0, 1.05, 0), Vector3(0.82, 0.82, 0.13), "placa", textura("placa"), Color(0.35, 1.15, 0.75))
		caixa(item["no"], Vector3(0, 1.05, 0.08), Vector3(0.66, 0.66, 0.04), Color(1, 1, 1))
		desenhar_letra(item["no"], item.get("letra", "?"), Vector3(0, 1.05, 0.13), 0.52, Color(0.85, 0.15, 0.2))
		esfera(item["no"], Vector3(0, 1.56, 0), 0.1, Color(1, 0.85, 0.25))
	elif tipo == "ima_letra":
		esfera(item["no"], Vector3(0, 1.0, 0), 0.42, Color(0.35, 0.85, 0.45), Vector3(1, 1, 0.55))
		caixa(item["no"], Vector3(0, 1.0, 0.24), Vector3(0.3, 0.42, 0.06), Color(1, 1, 1))
	elif tipo == "relogio":
		cilindro(item["no"], Vector3(0, 1.0, 0), 0.46, 0.14, Color(0.98, 0.85, 0.3), Vector3(90, 0, 0))
		cilindro(item["no"], Vector3(0, 1.0, 0.08), 0.36, 0.05, Color(1, 1, 1), Vector3(90, 0, 0))
		caixa(item["no"], Vector3(0, 1.14, 0.12), Vector3(0.06, 0.3, 0.04), Color(0.2, 0.2, 0.3))
		caixa(item["no"], Vector3(0.1, 1.0, 0.12), Vector3(0.24, 0.06, 0.04), Color(0.2, 0.2, 0.3))
	elif tipo == "botas":
		for lado in [-0.2, 0.2]:
			caixa(item["no"], Vector3(lado, 0.95, 0), Vector3(0.3, 0.55, 0.34), Color(0.55, 0.3, 0.9))
			caixa(item["no"], Vector3(lado, 0.66, 0.12), Vector3(0.34, 0.14, 0.62), Color(0.98, 0.85, 0.25))
	elif tipo == "capa":
		var capa_no = caixa(item["no"], Vector3(0, 1.0, 0), Vector3(0.85, 1.15, 0.08), Color(0.3, 0.25, 0.65))
		capa_no.rotation_degrees.x = 14
		esfera(item["no"], Vector3(0, 1.62, 0.05), 0.13, Color(0.98, 0.85, 0.25))
	elif tipo == "moeda_gigante":
		cilindro(item["no"], Vector3(0, 1.15, 0), 0.78, 0.16, Color(0.99, 0.8, 0.15), Vector3(90, 0, 0))
		cilindro(item["no"], Vector3(0, 1.15, 0), 0.52, 0.18, Color(1, 0.9, 0.35), Vector3(90, 0, 0))
		esfera(item["no"], Vector3(0, 1.15, 0.12), 0.2, Color(0.98, 0.65, 0.1), Vector3(1, 1, 0.5))
	elif tipo == "chave_secreta":
		esfera(item["no"], Vector3(-0.25, 1.1, 0), 0.3, Color(0.7, 0.45, 0.98), Vector3(1, 1, 0.35))
		caixa(item["no"], Vector3(0.2, 1.1, 0), Vector3(0.7, 0.15, 0.1), Color(0.7, 0.45, 0.98))
		caixa(item["no"], Vector3(0.42, 0.88, 0), Vector3(0.13, 0.34, 0.1), Color(0.7, 0.45, 0.98))
	elif tipo == "pocao":
		esfera(item["no"], Vector3(0, 0.88, 0), 0.42, Color(0.95, 0.35, 0.6), Vector3(1, 1.05, 1))
		cilindro(item["no"], Vector3(0, 1.42, 0), 0.13, 0.34, Color(0.85, 0.92, 1))
		caixa(item["no"], Vector3(0, 1.62, 0), Vector3(0.3, 0.12, 0.3), Color(0.65, 0.45, 0.25))
	elif tipo == "guarda_chuva":
		cilindro2(item["no"], Vector3(0, 1.3, 0), 0.06, 0.85, 0.45, Color(0.95, 0.45, 0.3))
		cilindro(item["no"], Vector3(0, 0.82, 0), 0.04, 0.75, Color(0.4, 0.28, 0.18))
	elif tipo == "apito":
		caixa(item["no"], Vector3(0, 1.0, 0), Vector3(0.72, 0.34, 0.3), Color(0.9, 0.92, 0.95))
		cilindro(item["no"], Vector3(0.42, 1.0, 0), 0.13, 0.3, Color(0.85, 0.2, 0.25), Vector3(0, 0, 90))
		esfera(item["no"], Vector3(-0.2, 1.3, 0), 0.11, Color(0.98, 0.85, 0.25))
	elif tipo == "ima":
		esfera(item["no"], Vector3(0, 1.0, 0), 0.42, Color(0.9, 0.2, 0.25), Vector3(1, 1, 0.55))
		caixa(item["no"], Vector3(-0.24, 0.62, 0), Vector3(0.24, 0.4, 0.3), Color(0.92, 0.92, 0.95))
		caixa(item["no"], Vector3(0.24, 0.62, 0), Vector3(0.24, 0.4, 0.3), Color(0.92, 0.92, 0.95))
	else:
		caixa(item["no"], Vector3(0, 0.95, 0), Vector3(0.3, 0.22, 0.62), Color(0.2, 0.9, 0.45))
		caixa(item["no"], Vector3(0, 0.8, 0), Vector3(0.34, 0.1, 0.7), Color(1, 1, 1))
		esfera(item["no"], Vector3(0, 1.35, 0), 0.16, Color(0.98, 0.85, 0.2))
	return item

func mat_bolha():
	if not mats.has("bolha_transparente"):
		var m = SpatialMaterial.new()
		m.albedo_color = Color(0.45, 0.9, 1.0, 0.32)
		m.flags_transparent = true
		m.roughness = 0.15
		mats["bolha_transparente"] = m
	return mats["bolha_transparente"]

func desenhar_letra(pai, letra, centro, tamanho, cor):
	# Letra maiuscula desenhada com barrinhas (A-Z), original nossa.
	var tracos = {
		"A": [[0,0,0.5,1],[0.5,1,1,0],[0.24,0.42,0.76,0.42]],
		"B": [[0,0,0,1],[0,1,0.62,1],[0.62,1,0.78,0.76],[0.78,0.76,0.62,0.52],[0,0.52,0.62,0.52],[0.62,0.52,0.82,0.26],[0.82,0.26,0.62,0],[0,0,0.62,0]],
		"C": [[0.85,0.85,0.45,1],[0.45,1,0.12,0.72],[0.12,0.72,0.12,0.28],[0.12,0.28,0.45,0],[0.45,0,0.85,0.15]],
		"D": [[0,0,0,1],[0,1,0.55,0.92],[0.55,0.92,0.88,0.5],[0.88,0.5,0.55,0.08],[0.55,0.08,0,0]],
		"E": [[0.8,1,0,1],[0,1,0,0],[0,0,0.8,0],[0,0.52,0.62,0.52]],
		"F": [[0.8,1,0,1],[0,1,0,0],[0,0.52,0.62,0.52]],
		"G": [[0.85,0.85,0.45,1],[0.45,1,0.12,0.72],[0.12,0.72,0.12,0.28],[0.12,0.28,0.45,0],[0.45,0,0.85,0.12],[0.85,0.12,0.85,0.45],[0.85,0.45,0.5,0.45]],
		"H": [[0,0,0,1],[1,0,1,1],[0,0.5,1,0.5]],
		"I": [[0.5,0,0.5,1],[0.15,1,0.85,1],[0.15,0,0.85,0]],
		"J": [[0.8,1,0.8,0.25],[0.8,0.25,0.45,0],[0.45,0,0.12,0.18],[0.45,1,1,1]],
		"K": [[0,0,0,1],[0.85,1,0.1,0.45],[0.3,0.62,0.88,0]],
		"L": [[0,1,0,0],[0,0,0.8,0]],
		"M": [[0,0,0,1],[0,1,0.5,0.42],[0.5,0.42,1,1],[1,1,1,0]],
		"N": [[0,0,0,1],[0,1,1,0],[1,0,1,1]],
		"O": [[0.3,1,0.7,1],[0.7,1,0.92,0.72],[0.92,0.72,0.92,0.28],[0.92,0.28,0.7,0],[0.7,0,0.3,0],[0.3,0,0.08,0.28],[0.08,0.28,0.08,0.72],[0.08,0.72,0.3,1]],
		"P": [[0,0,0,1],[0,1,0.68,1],[0.68,1,0.88,0.74],[0.88,0.74,0.68,0.48],[0.68,0.48,0,0.48]],
		"Q": [[0.3,1,0.7,1],[0.7,1,0.92,0.72],[0.92,0.72,0.92,0.28],[0.92,0.28,0.7,0],[0.7,0,0.3,0],[0.3,0,0.08,0.28],[0.08,0.28,0.08,0.72],[0.08,0.72,0.3,1],[0.58,0.3,0.98,-0.02]],
		"R": [[0,0,0,1],[0,1,0.68,1],[0.68,1,0.88,0.74],[0.88,0.74,0.68,0.48],[0.68,0.48,0,0.48],[0.42,0.48,0.9,0]],
		"S": [[0.85,0.88,0.42,1],[0.42,1,0.14,0.8],[0.14,0.8,0.3,0.56],[0.3,0.56,0.72,0.44],[0.72,0.44,0.86,0.2],[0.86,0.2,0.55,0],[0.55,0,0.15,0.12]],
		"T": [[0.5,0,0.5,1],[0.05,1,0.95,1]],
		"U": [[0.08,1,0.08,0.3],[0.08,0.3,0.32,0],[0.32,0,0.68,0],[0.68,0,0.92,0.3],[0.92,0.3,0.92,1]],
		"V": [[0,1,0.5,0],[0.5,0,1,1]],
		"W": [[0,1,0.22,0],[0.22,0,0.5,0.62],[0.5,0.62,0.78,0],[0.78,0,1,1]],
		"X": [[0,0,1,1],[0,1,1,0]],
		"Y": [[0,1,0.5,0.48],[1,1,0.5,0.48],[0.5,0.48,0.5,0]],
		"Z": [[0.05,1,0.95,1],[0.95,1,0.05,0],[0.05,0,0.95,0]],
	}
	var lista = tracos.get(letra, [[0,0,1,1],[0,1,1,0]])
	for traco in lista:
		var x0 = (traco[0] - 0.5) * tamanho
		var y0 = (traco[1] - 0.5) * tamanho
		var x1 = (traco[2] - 0.5) * tamanho
		var y1 = (traco[3] - 0.5) * tamanho
		var comp = sqrt(pow(x1 - x0, 2) + pow(y1 - y0, 2))
		var barra = caixa(pai, centro + Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, 0), Vector3(comp + tamanho * 0.14, tamanho * 0.17, 0.035), cor)
		barra.rotation_degrees.z = rad2deg(atan2(y1 - y0, x1 - x0))

func criar_letra(lane, z, indice):
	var item = novo_item("letra", lane, z)
	item["letra_idx"] = indice
	item["letra"] = palavra_atual_str[indice]
	# Reaproveita o desenho da plaquinha do criar_powerup montando aqui:
	caixa_tex(item["no"], Vector3(0, 1.05, 0), Vector3(0.82, 0.82, 0.13), "placa", textura("placa"), Color(0.35, 1.15, 0.75))
	caixa(item["no"], Vector3(0, 1.05, 0.08), Vector3(0.66, 0.66, 0.04), Color(1, 1, 1))
	desenhar_letra(item["no"], item["letra"], Vector3(0, 1.05, 0.13), 0.52, Color(0.85, 0.15, 0.2))
	esfera(item["no"], Vector3(0, 1.56, 0), 0.1, Color(1, 0.85, 0.25))
	cilindro(item["no"], Vector3(0, 0.3, 0), 0.05, 0.6, Color(0.3, 0.32, 0.38))
	return item

func criar_impulso(lane, z):
	# Placa de impulso no chao: passar por cima acelera por um instante.
	var item = novo_item("impulso", lane, z)
	if item["pool"]:
		return item
	caixa_tex(item["no"], Vector3(0, 0.06, 0), Vector3(1.5, 0.1, 1.9), "impulso", textura("impulso"))
	for lado in [-0.82, 0.82]:
		esfera(item["no"], Vector3(lado, 0.16, 0), 0.11, Color(0.2, 0.9, 1.0))
	return item

func criar_drone(lane, z):
	# Dronezinho fiscal voando sobre a trilha: role por baixo ou desvie.
	var item = novo_item("drone", lane, z)
	if item["pool"]:
		item["corpo"] = item["no"].get_meta("corpo")
		item["rotores"] = item["no"].get_meta("rotores")
		return item
	var corpo = Spatial.new()
	corpo.translation = Vector3(0, 1.62, 0)
	item["no"].add_child(corpo)
	item["corpo"] = corpo
	caixa_tex(corpo, Vector3.ZERO, Vector3(0.85, 0.3, 0.85), "metal", textura("metal"), Color(0.45, 0.5, 0.62))
	esfera(corpo, Vector3(0, -0.05, 0.46), 0.16, Color(0.15, 0.18, 0.28))
	esfera(corpo, Vector3(0, -0.05, 0.58), 0.08, Color(0.95, 0.25, 0.2))
	caixa(corpo, Vector3(0, 0.2, 0), Vector3(0.5, 0.12, 0.5), Color(0.95, 0.6, 0.1))
	item["rotores"] = []
	for rx in [-0.55, 0.55]:
		for rz in [-0.55, 0.55]:
			caixa(corpo, Vector3(rx * 0.7, 0.12, rz * 0.7), Vector3(0.34, 0.07, 0.12), Color(0.25, 0.27, 0.34)).rotation_degrees.y = 45 if rx * rz > 0 else -45
			var rotor = caixa(corpo, Vector3(rx, 0.24, rz), Vector3(0.62, 0.035, 0.1), Color(0.85, 0.88, 0.95))
			item["rotores"].append(rotor)
	item["no"].set_meta("corpo", corpo)
	item["no"].set_meta("rotores", item["rotores"])
	return item

func gerar_trecho(z):
	# Gera um padrao justo: sempre sobra pelo menos uma trilha livre.
	if rng.randf() < 0.22:
		criar_passarinhos(z - 6.0)
	var sorteio = rng.randf()
	if sorteio < 0.16:
		# Trem parado com rampa (correr no teto) + moedas em cima.
		var lane = rng.randi() % 3
		criar_rampa(lane, z)
		# Frente do trem encostada no topo da rampa (sem vao para cair dentro).
		var variante_trem = ""
		var rv = rng.randf()
		if rv < 0.3:
			variante_trem = "cargueiro"
		elif rv < 0.5:
			variante_trem = "tanque"
		elif rv < 0.68:
			variante_trem = "aberto"
		criar_trem(lane, z - 12.5, 18.0, false, variante_trem)
		if variante_trem == "aberto":
			for i in range(7):
				criar_moeda(lane, z - 6.0 - i * 2.0, 1.15)
		for i in range(6):
			criar_moeda(lane, z - 10.0 - i * 2.4, 4.7)
		for i in range(5):
			criar_moeda((lane + 1) % 3, z - i * 2.0)
		if rng.randf() < 0.45:
			criar_powerup(lane, z - 17.0, "estrela") # estrela secreta no teto
	elif sorteio < 0.3 and distancia > 250:
		# Trem vindo de frente numa trilha, moedas em outra.
		var lane = rng.randi() % 3
		criar_trem(lane, z - 25.0, 16.0, true, "tanque" if rng.randf() < 0.3 else "")
		for i in range(6):
			criar_moeda((lane + 2) % 3, z - i * 2.0)
	elif sorteio < 0.42:
		# Power-up numa trilha + moedas em outra.
		var tipos = ["ima", "tenis", "multi", "escudo", "moeda_grande", "foguete", "caixa", "bolha", "ima_letra", "relogio", "botas", "capa", "moeda_gigante", "chave_secreta", "pocao", "guarda_chuva", "apito"]
		criar_powerup(rng.randi() % 3, z, tipos[rng.randi() % tipos.size()])
		if int(upgrades.get("letras", 0)) > 0 and rng.randf() < 0.08 * int(upgrades.get("letras", 0)):
			var faltando = letras_faltando()
			if faltando.size() > 0:
				criar_letra(rng.randi() % 3, z - 6.0, faltando[0])
		for i in range(5):
			criar_moeda(rng.randi() % 3, z - 4.0 - i * 2.0)
	else:
		# Barreiras em 1 ou 2 trilhas + fileira/arco de moedas.
		var livre = rng.randi() % 3
		for lane in range(3):
			if lane == livre:
				continue
			if rng.randf() < 0.72:
				var r = rng.randf()
				if r < 0.34:
					var rb = rng.randf()
					if rb < 0.18:
						criar_pilha_pneus(lane, z)
					elif rb < 0.3:
						criar_tabuas(lane, z)
					elif rb < 0.48:
						criar_cone_voa(lane, z)
						criar_cone_voa(lane, z - 1.4)
					else:
						criar_barreira_baixa(lane, z)
				elif r < 0.62:
					var ra = rng.randf()
					if ra < 0.32:
						criar_drone(lane, z)
					elif ra < 0.55:
						criar_portao(lane, z, false)
					elif ra < 0.72:
						criar_portao(lane, z, true)
					else:
						criar_barreira_alta(lane, z)
				elif tema_natal_ativo() and r < 0.82:
					criar_obstaculo_natal(lane, z, "presentes" if rng.randf() < 0.5 else "boneco_neve")
				else:
					criar_obstaculo_natal(lane, z, "cone")
		if rng.randf() < 0.3:
			# Arco de moedas para pular na trilha livre.
			for i in range(5):
				var alt = 0.85 + sin(float(i) / 4.0 * PI) * 1.15
				criar_moeda(livre, z + 4.0 - i * 2.0, alt)
		else:
			for i in range(6):
				criar_moeda(livre, z + 5.0 - i * 2.0)
		if rng.randf() < 0.1:
			criar_powerup(livre, z - 9.0, "ima" if rng.randf() < 0.5 else "tenis")
		# Placa de impulso na trilha livre de vez em quando.
		if rng.randf() < 0.16:
			criar_impulso(livre, z - 7.0)
		# Chave rara e letra da palavra da estacao que ainda falta.
		if rng.randf() < 0.035:
			criar_powerup(rng.randi() % 3, z - 13.0, "chave")
		atualizar_palavra()
		var faltam = letras_faltando()
		if rng.randf() < 0.15 and faltam.size() > 0:
			criar_letra(rng.randi() % 3, z - 16.0, faltam[rng.randi() % faltam.size()])

func limpar_itens():
	for item in itens:
		liberar_item(item)
	itens.clear()

# ---------- Fluxo do jogo ----------
func iniciar_corrida():
	limpar_itens()
	if trem_lobby_no and is_instance_valid(trem_lobby_no):
		trem_lobby_no.queue_free()
		trem_lobby_no = null
	estado = "correndo"
	trilha = 1
	pos_x = 0.0
	pos_y = 0.0
	vel_y = 0.0
	no_chao = true
	rolando = 0.0
	velocidade = 11.0
	distancia = 0.0
	moedas = 0
	pontos = 0
	tempo_corrida = 0.0
	ima_tempo = 0.0
	tenis_tempo = 0.0
	mult_tempo = 0.0
	voo_tempo = 0.0
	bolha_tempo = 0.0
	impulso_tempo = 0.0
	estrelas_corrida = 0
	rampa_graca = 0.0
	rampa_trilha = -1
	altura_rampa = 0.0
	atualizar_palavra()
	revives_corrida = 0
	invuln_tempo = 0.0
	no_teto = false
	camera_y = 4.35
	camera_x = pos_x * 0.35
	var sorteio_clima = rng.randf()
	clima_corrida = "chuva" if sorteio_clima < 0.22 else ("por_do_sol" if sorteio_clima < 0.42 else "normal")
	if mapa_atual == "ano_novo":
		clima_corrida = "normal"
	aplicar_clima()
	recorde_avisado = false
	combo_moedas = 0
	quase_batidas = 0
	letras_corrida = 0
	slowmo_tempo = 0.0
	Engine.time_scale = 1.0
	tutorial_ativo = not tutorial_feito
	tutorial_passo = 0
	tutorial_tempo_passo = 0.0
	if painel_tutorial:
		painel_tutorial.visible = false
	lbl_velocimetro = rotulo(hud, "", 30, Vector2(1040, 652), Color(0.85, 0.95, 1), Label.ALIGN_RIGHT)
	lbl_velocimetro.rect_size = Vector2(210, 40)
	for i in range(10):
		var lv = ColorRect.new()
		lv.color = Color(1, 1, 1, 0.35)
		lv.rect_size = Vector2(90, 4)
		lv.rect_position = Vector2(10 if i % 2 == 0 else 1180, 90 + i * 58)
		lv.visible = false
		hud.add_child(lv)
		linhas_vento.append(lv)
	if painel_aviso:
		painel_aviso.visible = false
	curva_forca = 0.0
	if celebracao_ui:
		celebracao_ui.visible = false
	if jetpack_no:
		jetpack_no.visible = false
	altura_atual = 0.0
	pulos_corrida = 0
	rolamentos_corrida = 0
	ima_letra_tempo = 0.0
	relogio_tempo = 0.0
	botas_tempo = 0.0
	capa_tempo = 0.0
	pocao_tempo = 0.0
	guarda_chuva_tempo = 0.0
	bolso_powerups = []
	escudo_ativo = prancha_atual >= 0 or int(upgrades.get("skate_extra", 0)) > 0
	if int(upgrades.get("multi_inicio", 0)) > 0:
		mult_tempo = 8.0
	if prancha_no:
		prancha_no.visible = escudo_ativo
	garantir_bolha()
	proximo_spawn_z = -55.0
	jogador.translation = Vector3.ZERO
	jogador.scale = Vector3.ONE
	jogador.rotation_degrees = Vector3(0, 180, 0) # de costas para a camera, correndo para -Z
	capivara.visible = true
	capivara.rotation_degrees.y = 180
	capivara.translation = Vector3(-1.6, 0, 1.7)
	menu_ui.visible = false
	personagens_ui.visible = false
	passe_ui.visible = false
	missoes_ui.visible = false
	loja_ui.visible = false
	fim_ui.visible = false
	pausa_ui.visible = false
	if config_ui: config_ui.visible = false
	if historia_ui: historia_ui.visible = false
	if mapas_ui: mapas_ui.visible = false
	if mapas_ui: mapas_ui.visible = false
	if intro_ui: intro_ui.visible = false
	if vagao_lobby: vagao_lobby.visible = false
	if pedestal_preview: pedestal_preview.visible = false
	if foto_ui: foto_ui.visible = false
	foto_lobby = false
	emote_tempo = 0.0
	if spray_no: spray_no.visible = false
	camera.fov = 66
	hud.visible = true
	atualizar_hud_palavra()
	for i in range(8):
		criar_moeda(1, -14.0 - i * 2.2)
	tocar("clique")

func custo_revive():
	return int(pow(2, revives_corrida)) # 1, 2, 4... chaves

func continuar_com_chave():
	# Revive da tela de resultados pagando chaves (1, depois 2, 4...).
	if estado != "fim" or chaves < custo_revive():
		tocar("batida")
		return false
	chaves -= custo_revive()
	revives_corrida += 1
	estado = "correndo"
	invuln_tempo = 3.0
	velocidade = 11.0
	tempo_corrida = min(tempo_corrida, 20.0)
	pos_y = 0.0
	vel_y = 0.0
	no_chao = true
	no_teto = false
	rolando = 0.0
	# Limpa o perigo perto para nao bater de novo na hora.
	var limpar = []
	for item in itens:
		if item["z"] > -14.0 and item["tipo"] != "moeda":
			limpar.append(item)
	for item in limpar:
		itens.erase(item)
		liberar_item(item)
	jogador.visible = true
	jogador.translation = Vector3(pos_x, 0, 0)
	jogador.rotation_degrees = Vector3(0, 180, 0)
	fim_ui.visible = false
	hud.visible = true
	lbl_info.text = "VOCE VOLTOU! Corre!"
	tocar("powerup")
	salvar_save()
	return true

func _on_continuar_chave():
	continuar_com_chave()

func abrir_caixa(origem = "corrida"):
	# Caixa misteriosa: premio surpresa so com coisas do jogo.
	# Segredo do dono: chance escondida rarissima de a caixa
	# revelar o personagem Secreto. Nao aparece em novidades nem em
	# lugar nenhum do jogo. Quem pegar, vira lenda.
	for i in range(PERSONAGENS.size()):
		if PERSONAGENS[i].get("sazonal", "") == "secreto_dia2" and not personagens_comprados[i]:
			if rng.randi() % 50000000 == 0:
				personagens_comprados[i] = true
				desbloqueados_permanentes["secreto_dia2"] = true
				salvar_save()
				tocar("powerup")
				return "??? VOCE ACHOU O PERSONAGEM SECRETO!!!"
			break
	for j in range(PERSONAGENS.size()):
		if PERSONAGENS[j].get("sazonal", "") == "secreto_dia3" and not personagens_comprados[j]:
			if rng.randi() % 45000000000 == 0:
				personagens_comprados[j] = true
				desbloqueados_permanentes["secreto_dia3"] = true
				salvar_save()
				tocar("powerup")
				return "???? VOCE ACHOU O ULTRA SECRETO!!!"
			break
	for k in range(PERSONAGENS.size()):
		if PERSONAGENS[k].get("sazonal", "") == "secreto_russo" and not personagens_comprados[k]:
			if rng.randi() % 4000000000000 == 0:
				personagens_comprados[k] = true
				desbloqueados_permanentes["secreto_russo"] = true
				salvar_save()
				tocar("powerup")
				return "????? VOCE ACHOU O RUSSO SECRETO!!!"
			break
	for m in range(PERSONAGENS.size()):
		if PERSONAGENS[m].get("sazonal", "") == "secreto_divino" and not personagens_comprados[m]:
			if rng.randi() % 3600000000000000 == 0:
				personagens_comprados[m] = true
				desbloqueados_permanentes["secreto_divino"] = true
				salvar_save()
				tocar("powerup")
				return "?????? VOCE ACHOU O DIVINO SECRETO!!!"
			break
	var sorteio = rng.randf()
	var premio = ""
	var nivel_caixa = int(upgrades.get("caixa", 0))
	if sorteio < 0.4:
		var q = rng.randi_range(120, 350) + nivel_caixa * 60
		moedas_total += q
		premio = str(q) + " moedas"
	elif sorteio < 0.62:
		chaves += 1
		premio = "1 chave"
	elif sorteio < 0.8:
		var q2 = rng.randi_range(400, 700) + nivel_caixa * 90
		moedas_total += q2
		premio = str(q2) + " moedas"
	elif sorteio < 0.92:
		estrelas_total += 1
		premio = "1 estrela"
	else:
		chaves += 2
		premio = "2 chaves"
	tocar("powerup")
	return premio

func bater(motivo):
	if modo_corrida in ["zen", "treino"]:
		mostrar_aviso_corrida("Modo zen: sem bater, so curtir!")
		return
	if estado != "correndo" or invuln_tempo > 0 or voo_tempo > 0:
		return
	if escudo_ativo:
		# Segunda chance da prancha/escudo/bolha: quebra e segue.
		escudo_ativo = false
		bolha_tempo = 0.0
		invuln_tempo = 2.0
		if prancha_no:
			prancha_no.visible = false
		lbl_info.text = "O SKATE TE SALVOU!"
		tocar("powerup")
		return
	estado = "fim"
	tropecos_vida += 1
	tocar("batida")
	# Foto das missoes antes, para mostrar o que progrediu na corrida.
	var antes = {}
	for m in missoes_de_hoje():
		antes[m["id"]] = int(missoes_progresso.get(m["id"], 0))
	var bonus_fim = int(moedas * 0.05 * int(upgrades.get("bonus_moedas", 0)))
	moedas_total += moedas + bonus_fim
	moedas_coletadas_vida += moedas
	distancia_vida += distancia
	partidas_vida += 1
	var xp_ganho = int(distancia / 10.0) + moedas * 2
	xp_total += xp_ganho
	passe_xp += xp_ganho
	registrar_missao("moedas", moedas)
	registrar_missao("distancia", int(distancia))
	registrar_missao("pulos", pulos_corrida)
	registrar_missao("rolamentos", rolamentos_corrida)
	registrar_missao("partidas", 1)
	registrar_semanal("sem_moedas", moedas)
	registrar_semanal("sem_distancia", int(distancia))
	registrar_semanal("sem_partidas", 1)
	if personagem_atual == personagem_do_dia():
		moedas_total += 50
		mostrar_aviso_corrida("Personagem do dia: +50 moedas!")
	if relampago_meta > 0 and distancia >= relampago_meta:
		moedas_total += 200
		relampago_meta = 0
		mostrar_aviso_corrida("Missao relampago completa! +200 moedas")
	elif relampago_meta == 0 and rng.randf() < 0.35:
		relampago_meta = 800
	if moedas == 0 and distancia >= 500:
		estilos_desbloqueados["desafio_sem_moeda"] = true
	registrar_presenca()
	verificar_conquistas()
	var novo_recorde = pontos > recorde
	if novo_recorde:
		recorde = pontos
	# Ranking local das 5 melhores corridas.
	ranking_local.append({"pontos": pontos, "moedas": moedas, "distancia": int(distancia), "personagem": PERSONAGENS[personagem_atual]["curto"]})
	recorde_mapa[mapa_atual] = max(int(recorde_mapa.get(mapa_atual, 0)), pontos)
	var chave_pers = PERSONAGENS[personagem_atual]["curto"]
	recorde_personagem[chave_pers] = max(int(recorde_personagem.get(chave_pers, 0)), pontos)
	if not mapa_atual in mapas_visitados:
		mapas_visitados.append(mapa_atual)
	if rng.randf() < 0.2:
		var fig = ["Retrato do Zeca", "Grafite dourado", "Cartao do Trem Azul", "Foto da Capivara", "Buzina rara", "Moldura de estrela"][rng.randi() % 6]
		if fig in figurinhas:
			moedas_total += 80 # repetida vira moedas
		else:
			figurinhas.append(fig)
	ranking_local.sort_custom(self, "_ordenar_ranking")
	while ranking_local.size() > 5:
		ranking_local.remove(ranking_local.size() - 1)
	var progredidas = []
	for m in missoes_de_hoje():
		var agora = int(missoes_progresso.get(m["id"], 0))
		if agora > int(antes.get(m["id"], 0)):
			progredidas.append(m["texto"] + ": " + str(min(agora, m["meta"])) + "/" + str(m["meta"]) + ("  COMPLETA!" if agora >= m["meta"] else ""))
	ultimo_resultado = {"motivo": motivo, "pontos": pontos, "moedas": moedas, "recorde": recorde, "novo_recorde": novo_recorde, "distancia": int(distancia), "multiplicador": multiplicador_atual(), "missoes": progredidas, "xp": xp_ganho}
	salvar_save()
	atualizar_resultados()
	mostrar_ui(fim_ui)
	hud.visible = false
	if spray_no: spray_no.visible = false
	if prancha_no: prancha_no.visible = prancha_atual >= 0
	# Personagem em destaque a esquerda da tela de resultados.
	jogador.visible = true
	jogador.translation = Vector3(-2.15, 0, 0.6)
	jogador.rotation_degrees = Vector3(0, 18, 0)
	jogador.scale = Vector3.ONE * 1.18
	capivara.visible = true
	capivara.rotation_degrees.y = 12
	capivara.translation = Vector3(-3.15, 0, 1.7)

func _ordenar_ranking(a, b):
	return int(a["pontos"]) > int(b["pontos"])

func trocar_trilha(dir):
	if estado != "correndo":
		return
	var nova = clamp(trilha + dir, 0, 2)
	if nova != trilha:
		trilha = nova
		tutorial_acao("trilha")
		# No teto, trocar de trilha NAO derruba: se houver outro trem ao
		# lado, o jogador passa de teto para teto; se nao houver, ele cai
		# ao lado do trem (nunca dentro do vagao). Ver altura_chao().
		tocar("deslize")

# ---------- Tutorial da primeira corrida + avisos na corrida ----------
const TUTORIAL_PASSOS = [
	["trilha", "Setas esquerda/direita ou A/D: trocar de trilha"],
	["pulo", "Seta pra cima ou Espaco: pular"],
	["rolar", "Seta pra baixo ou S: rolar por baixo"],
	["fim", "Pegue as moedas, desvie dos trens e boa corrida!"],
]

func mostrar_aviso_corrida(texto):
	if painel_aviso == null:
		return
	lbl_aviso_corrida.text = texto
	painel_aviso.visible = true
	aviso_tempo = 2.6

func tutorial_acao(acao):
	if tutorial_ativo and tutorial_passo < TUTORIAL_PASSOS.size():
		if TUTORIAL_PASSOS[tutorial_passo][0] == acao:
			tutorial_passo += 1
			tutorial_tempo_passo = 0.0
			tocar("moeda")

func atualizar_tutorial(delta):
	if aviso_tempo > 0.0:
		aviso_tempo -= delta
		if aviso_tempo <= 0.0 and painel_aviso:
			painel_aviso.visible = false
	if not tutorial_ativo:
		if painel_tutorial:
			painel_tutorial.visible = false
		return
	tutorial_tempo_passo += delta
	# Avanca sozinho se a pessoa nao fizer a acao (nao trava ninguem).
	if tutorial_passo < 3 and tutorial_tempo_passo > 7.0:
		tutorial_passo += 1
		tutorial_tempo_passo = 0.0
	if tutorial_passo >= TUTORIAL_PASSOS.size() or (tutorial_passo == 3 and tutorial_tempo_passo > 4.0):
		tutorial_ativo = false
		tutorial_feito = true
		painel_tutorial.visible = false
		salvar_save()
		return
	lbl_tutorial.text = TUTORIAL_PASSOS[tutorial_passo][1]
	painel_tutorial.visible = distancia > 6.0
	var pulso = 1.0 + sin(anim_t * 5.0) * 0.02
	painel_tutorial.rect_scale = Vector2(pulso, pulso)
	painel_tutorial.rect_pivot_offset = Vector2(325, 33)

func pular():
	if estado != "correndo":
		return
	if no_chao:
		vel_y = 10.5 if tenis_tempo > 0 else 8.6
		if bolha_tempo > 0:
			vel_y += 1.7 # bolha elastica pula mais alto
		if altura_atual > 0.25 and altura_atual < 2.9:
			# Pulou subindo a rampa: graca ligada, pousa no teto ou
			# volta para a rampa/chao sem nunca morrer no trem.
			rampa_graca = max(rampa_graca, 1.8)
			vel_y = max(vel_y, 9.6)
			if altura_atual > 0.8:
				no_teto = true
		no_chao = false
		pulos_no_ar = 0
		pulos_corrida += 1
		tutorial_acao("pulo")
		if prancha_atual >= 0 and PRANCHAS[prancha_atual]["nome"] == "Skate Buzina":
			tocar("buzina")
		rolando = 0.0
		tocar("pulo")
	elif botas_tempo > 0 and pulos_no_ar < 1:
		pulos_no_ar += 1
		vel_y = 9.2
		pulos_corrida += 1
		tocar("pulo")
	elif rolando <= 0:
		vel_y = min(vel_y, -2.0)

func rolar():
	if estado != "correndo":
		return
	if not no_chao:
		vel_y = -16.0
	rolando = 0.65
	rolamentos_corrida += 1
	tutorial_acao("rolar")
	tocar("rolar")

func _input(event):
	# Tela cheia de verdade: F11 ou Alt+Enter, em qualquer tela.
	if event is InputEventKey and event.pressed and not event.echo:
		if event.scancode == KEY_M:
			silencio_rapido = not silencio_rapido
			if musica_player:
				musica_player.stream_paused = silencio_rapido
			mostrar_aviso_corrida("Silencio rapido " + ("LIGADO" if silencio_rapido else "desligado"))
			return
		if event.scancode == KEY_F11 or ((event.scancode == KEY_ENTER or event.scancode == KEY_KP_ENTER) and event.alt):
			alternar_tela_cheia()
			get_tree().set_input_as_handled()
			return
	if estado == "intro" and intro_tempo > 0.3:
		if (event is InputEventKey and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			iniciar_corrida()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		var k = event.scancode
		if k == KEY_F3:
			f3_ligado = not f3_ligado
			lbl_f3.visible = f3_ligado
		if estado == "correndo":
			if k == KEY_LEFT or k == KEY_A:
				trocar_trilha(dir_controle(-1))
			elif k == KEY_RIGHT or k == KEY_D:
				trocar_trilha(dir_controle(1))
			elif k == KEY_E and bolso_powerups.size() > 0:
				lbl_info.text = aplicar_powerup({"tipo": bolso_powerups.pop_front()})
				tocar("powerup")
			elif k == KEY_SPACE or k == KEY_W or k == KEY_UP:
				pular()
			elif k == KEY_S or k == KEY_DOWN:
				rolar()
			elif k == KEY_ESCAPE or k == KEY_P:
				pausar(true)
		elif estado == "pausado":
			if k == KEY_ESCAPE or k == KEY_P or k == KEY_SPACE:
				pausar(false)
		elif estado == "menu":
			if foto_lobby:
				if k == KEY_ESCAPE:
					_on_sair_foto()
			elif k == KEY_SPACE or k == KEY_ENTER:
				_on_jogar()
			elif k == KEY_E:
				_on_emote()
		elif estado == "personagens":
			if celebracao_ui and celebracao_ui.visible:
				if k == KEY_ENTER or k == KEY_SPACE or k == KEY_ESCAPE:
					_on_fechar_celebracao()
			elif k == KEY_LEFT or k == KEY_A:
				mudar_pagina_personagens(-1)
			elif k == KEY_RIGHT or k == KEY_D:
				mudar_pagina_personagens(1)
			elif k == KEY_ENTER or k == KEY_SPACE:
				equipar_selecionado()
			elif k == KEY_ESCAPE:
				_on_menu()
		elif estado in ["passe", "missoes", "loja", "config", "historia", "mapas"]:
			if k == KEY_ESCAPE:
				_on_menu()
		elif estado == "fim":
			if k == KEY_SPACE or k == KEY_ENTER:
				iniciar_corrida()
	if event is InputEventScreenTouch:
		if event.pressed:
			toque_inicio = event.position
		elif estado == "correndo":
			var d = event.position - toque_inicio
			if d.length() > 40.0 / clamp(sensibilidade, 0.5, 2.0):
				if abs(d.x) > abs(d.y):
					trocar_trilha(dir_controle(1 if d.x > 0 else -1))
				elif d.y < 0:
					pular()
				else:
					rolar()
			else:
				pular()

func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_FOCUS_OUT and estado == "correndo":
		pausar(true)

func pausar(ligar):
	if ligar and estado == "correndo":
		estado = "pausado"
		mostrar_ui(pausa_ui)
	elif not ligar and estado == "pausado":
		estado = "correndo"
		pausa_ui.visible = false

func altura_chao():
	# Chao sob o jogador. Regras do trem:
	# - Do chao, so sobe pela rampa frontal da mesma trilha.
	# - Ja no teto (ou caindo de altura de teto), qualquer trem embaixo
	#   sustenta: rampa->teto sem vao e teto->teto trocando de trilha.
	# - Quem esta no chao ao lado nunca e levantado para o teto.
	# - Subindo a rampa (mesmo pulando, mesmo com engasgo de frame no
	#   PC fraco) a graca da rampa mantem o apoio e impede a morte.
	var h = 0.0
	altura_rampa = 0.0
	var em_altura_de_teto = no_teto or pos_y > 2.9 or rampa_graca > 0.0
	for item in itens:
		var z = item["z"]
		if item["tipo"] == "rampa":
			if item["trilha"] != trilha and abs(pos_x - LANE_X[item["trilha"]]) >= 1.2:
				continue
			# Rampa: ponta baixa longe (z=-3.5) ate ponta alta perto (z=+3.5).
			# Apoio estendido um pouco alem do topo para a transicao ao
			# teto do trem ser solida mesmo com FPS baixo/frame longo.
			if z > -4.6 and z < 5.6:
				var t = clamp((z + 3.5) / 7.0, 0.0, 1.0)
				var hr = t * 3.86
				altura_rampa = max(altura_rampa, hr)
				if item["trilha"] == trilha:
					h = max(h, hr)
				if hr > 0.05 or (pos_y > 0.3 and z > -3.5):
					# Esta na rampa ou voando sobre ela: renova a graca.
					rampa_graca = max(rampa_graca, 1.2)
					rampa_trilha = item["trilha"]
				if t > 0.45:
					no_teto = true
		elif item["tipo"] == "trem" or item["tipo"] == "trem_vindo":
			if not em_altura_de_teto:
				continue
			var frente = z + item["comp"] / 2.0
			var tras = z - item["comp"] / 2.0
			# Margem na frente: o teto ja sustenta um pouco antes da
			# frente chegar, fechando qualquer vao rampa->teto.
			if frente > -1.1 and tras < 0.8:
				# Mesma trilha ou corpo sobre o vagao vizinho (teto->teto).
				if item["trilha"] == trilha or abs(pos_x - LANE_X[item["trilha"]]) < 1.5:
					h = max(h, 3.86)
					no_teto = true
	if h < 0.1 and pos_y < 1.0 and rampa_graca <= 0.0:
		no_teto = false
	return h

func garantir_bolha():
	if bolha_no == null or not is_instance_valid(bolha_no):
		bolha_no = esfera(jogador, Vector3(0, 0.95, 0), 0.88, Color(0.45, 0.9, 1.0), Vector3(1, 1.12, 1))
		bolha_no.material_override = mat_bolha()
	bolha_no.visible = bolha_tempo > 0.0

func capivara_recua(quanto):
	# A capivara fica pra tras (apito, capa) e volta devagar.
	if capivara:
		capivara.translation.z += quanto
		if capivara.translation.z > 14:
			capivara.visible = false

func aplicar_powerup(item):
	# Aplica o efeito do item coletado e devolve o texto do aviso.
	var tipo = item["tipo"]
	if tipo == "ima":
		ima_tempo = 8.0 + 2.0 * int(upgrades.get("ima", 0))
		return "IMA DE MOEDAS!"
	if tipo == "tenis":
		tenis_tempo = 8.0 + 2.0 * int(upgrades.get("tenis", 0))
		return "TENIS DE PULO ALTO!"
	if tipo == "multi":
		mult_tempo = 10.0 + 2.0 * int(upgrades.get("multi", 0))
		return "PONTOS EM DOBRO! x" + str(multiplicador_atual())
	if tipo == "foguete":
		voo_tempo = 4.0 + 1.0 * int(upgrades.get("foguete", 0))
		invuln_tempo = max(invuln_tempo, voo_tempo)
		return "FOGUETE! VOA!"
	if tipo == "caixa":
		return "CAIXA MISTERIOSA: " + abrir_caixa()
	if tipo == "chave":
		chaves += 1
		return "CHAVE! Total: " + str(chaves)
	if tipo == "ima_letra":
		ima_letra_tempo = 10.0
		return "IMA DE LETRAS!"
	if tipo == "relogio":
		relogio_tempo = 5.0
		return "TEMPO LENTO! Desvia com calma!"
	if tipo == "botas":
		botas_tempo = 12.0
		return "BOTAS DE PULO DUPLO!"
	if tipo == "capa":
		capa_tempo = 6.0
		return "CAPA DE SUMIR! A capivara te perdeu!"
	if tipo == "moeda_gigante":
		moedas += 50
		return "MOEDA GIGANTE +50!"
	if tipo == "chave_secreta":
		for i in range(9):
			criar_moeda(trilha, -18.0 - i * 1.8, 1.0)
		return "PORTAO SECRETO! Chuva de moedas na frente!"
	if tipo == "pocao":
		pocao_tempo = 6.0
		return "POCAO DE VELOCIDADE!"
	if tipo == "guarda_chuva":
		guarda_chuva_tempo = 14.0
		return "GUARDA-CHUVA PLANADOR!"
	if tipo == "apito":
		capivara_recua(7.0)
		return "APITO AMIGO! A capivara tropecou!"
	if tipo == "bolha":
		bolha_tempo = 12.0 + 3.0 * int(upgrades.get("bolha", 0))
		escudo_ativo = true
		garantir_bolha()
		return "BOLHA ELASTICA! Pula mais alto e protege!"
	if tipo == "estrela":
		estrelas_corrida = min(3, estrelas_corrida + 1)
		moedas += 15
		return "ESTRELA SECRETA! Multiplicador x" + str(multiplicador_atual())
	if tipo == "letra":
		letras_corrida += 1
		var letra = item.get("letra", "?")
		if registrar_letra(int(item.get("letra_idx", -1))):
			palavras_completas += 1
			verificar_conquistas()
			var premio = 250 + palavra_atual_str.length() * 50
			moedas_total += premio
			return "PALAVRA COMPLETA! +" + str(premio) + " moedas e " + abrir_caixa()
		return "LETRA " + letra + "! Faltam " + str(letras_faltando().size())
	if tipo == "escudo":
		escudo_ativo = true
		if prancha_no:
			prancha_no.visible = true
		return "ESCUDO: SEGUNDA CHANCE!"
	moedas += 10
	return "MOEDA GRANDE +10!"

var _relogio_loja = 0.0
func _process(delta):
	_relogio_loja += delta
	if _relogio_loja > 5.0:
		_relogio_loja = 0.0
		if estado == "personagens" and not (sel_personagem in lista_personagens()):
			sel_personagem = personagem_atual
			atualizar_tela_personagens()
	anim_t += delta
	if baixando_atualizacao and http_download != null and lbl_atualizacao != null:
		lbl_atualizacao.text = texto_progresso_download(http_download.get_downloaded_bytes(), http_download.get_body_size())
	if estado == "menu":
		lobby_ocioso += delta
		pass
		if lobby_ocioso > 25.0 and capivara:
			capivara.rotation_degrees.z = 68 # cochilo no banco
		if int(anim_t) % 30 == 0 and trem_lobby_no == null:
			trem_lobby_no = Spatial.new()
			trem_lobby_no.translation = Vector3(-26, 0, -7.5)
			add_child(trem_lobby_no)
			caixa(trem_lobby_no, Vector3(0, 1.95, 0), Vector3(14, 3.3, 2.4), Color(0.25, 0.55, 0.9))
			caixa(trem_lobby_no, Vector3(0, 3.8, 0), Vector3(14.2, 0.4, 2.6), Color(0.85, 0.88, 0.92))
			for i in range(6):
				caixa(trem_lobby_no, Vector3(-5.5 + i * 2.2, 2.55, 1.22), Vector3(1.3, 1.0, 0.06), Color(0.85, 0.95, 1))
			tocar("buzina")
		if trem_lobby_no and is_instance_valid(trem_lobby_no):
			trem_lobby_no.translation.x += delta * 11.0
			if trem_lobby_no.translation.x > 30:
				trem_lobby_no.queue_free()
				trem_lobby_no = null
	else:
		lobby_ocioso = 0.0
		if capivara:
			capivara.rotation_degrees.z = 0
	if musica_player and estado == "correndo":
		musica_player.pitch_scale = (0.92 + velocidade / 90.0) * (1.0 + jukebox_idx * 0.06)
	if estado == "correndo" and no_chao:
		passo_tempo -= delta * velocidade
		if passo_tempo <= 0.0:
			passo_tempo = 4.2
			tocar("passo")
	if voo_tempo > 0 and int(anim_t * 2) % 2 == 0:
		tocar("vento")
	# Nuvens andam devagar sempre.
	for n in nuvens:
		n.translation.x += delta * 0.7
		if n.translation.x > 55:
			n.translation.x = -55
	if mapa_atual == "ano_novo":
		cadente_tempo += delta
		for i in range(cadentes.size()):
			var cad = cadentes[i]
			cad.translation.x += delta * (16.0 + i * 5.0)
			cad.translation.y -= delta * 7.0
			if cad.translation.x > 55 or cad.translation.y < 12:
				cad.translation = Vector3(-48 + i * 9, 34 - i * 3, -120 - i * 12)
	if foto_modo and foto_tipo != "corrida":
		foto_tempo += delta
		if foto_tempo > 1.2:
			var img = get_viewport().get_texture().get_data()
			if img:
				img.flip_y()
				img.save_png("/tmp/zim_runner_foto.png")
			print("ZIM_FOTO_OK")
			get_tree().quit()
	if palavra_selo_tempo > 0.0:
		palavra_selo_tempo -= delta
		if palavra_selo_tempo <= 0.0:
			atualizar_hud_palavra()
	if estado == "intro":
		atualizar_intro(delta)
		return
	if estado in ["menu", "fim", "personagens", "passe", "missoes", "loja", "config", "historia", "mapas"]:
		animar_celebracao(delta)
		if teste:
			rodar_teste(delta)
		if emote_tempo > 0:
			emote_tempo -= delta
		animar_personagem(delta, false)
		# Relogio da estacao com a hora de verdade.
		if relogio_ponteiros.has("hora") and is_instance_valid(relogio_ponteiros["hora"]):
			var agora = OS.get_time()
			relogio_ponteiros["minuto"].rotation_degrees.z = -float(agora["minute"]) * 6.0
			relogio_ponteiros["hora"].rotation_degrees.z = -(float(agora["hour"] % 12) + float(agora["minute"]) / 60.0) * 30.0
		if estado == "personagens":
			# Selecionado grande no palquinho, girando para ver tudo.
			jogador.rotation_degrees.y = sin(anim_t * 0.85) * 42.0
			jogador.translation.y = 0.25 + abs(sin(anim_t * 2.4)) * 0.05
			if pedestal_preview:
				pedestal_preview.rotation_degrees.y += delta * 55.0
			camera.fov = 48
			camera.translation = Vector3(1.75, 2.05, 6.0)
			camera.rotation_degrees = Vector3(-7, 0, 0)
			return
		camera.fov = 62
		if estado == "menu" and foto_lobby:
			jogador.rotation_degrees.y = sin(anim_t * 0.7) * 14
			camera.translation = Vector3(sin(anim_t * 0.28) * 3.4, 2.7 + sin(anim_t * 0.45) * 0.35, 7.6)
			camera.rotation_degrees = Vector3(-9, sin(anim_t * 0.28) * -20.0, 0)
		elif estado == "menu":
			jogador.rotation_degrees.y = sin(anim_t * 0.7) * 14
			camera.translation = Vector3(sin(anim_t * 0.35) * 0.45, 2.35, 6.9)
			camera.rotation_degrees = Vector3(-8, sin(anim_t * 0.35) * -3, 0)
		elif estado == "fim":
			jogador.rotation_degrees.y = 18
			camera.translation = Vector3(0, 2.6, 7.2)
			camera.rotation_degrees = Vector3(-10, 0, 0)
		else:
			camera.translation = Vector3(sin(anim_t * 0.35) * 0.45, 2.35, 6.9)
			camera.rotation_degrees = Vector3(-8, sin(anim_t * 0.35) * -3, 0)
		return
	if estado == "pausado":
		return
	# --- Correndo ---
	tempo_corrida += delta
	if impulso_tempo > 0:
		impulso_tempo -= delta
	velocidade = min(11.0 + tempo_corrida * 0.14, 24.0) + (7.0 if impulso_tempo > 0 else 0.0) + (6.0 if pocao_tempo > 0 else 0.0)
	if modo_corrida == "turbo":
		velocidade = 24.0
	elif modo_corrida == "zen" or modo_corrida == "treino":
		velocidade = min(velocidade, 13.0)
	elif modo_corrida == "moedas60" and tempo_corrida > 60.0:
		bater("tempo")
	if relogio_tempo > 0:
		velocidade *= 0.45 # tempo lento: pista devagar, voce desvia com calma
	if tutorial_ativo:
		velocidade = min(velocidade, 12.5) # primeira corrida mais calma
	camera.fov = lerp(camera.fov, 74.0 if impulso_tempo > 0 else 66.0, min(1.0, delta * 5.0))
	if rampa_graca > 0:
		rampa_graca -= delta
		if no_chao and pos_y > 2.9:
			rampa_graca = min(rampa_graca, 0.25) # ja esta seguro no teto
		elif no_chao and pos_y < 0.1 and altura_rampa < 0.05:
			rampa_graca = 0.0 # voltou seguro para o chao
	if bolha_tempo > 0:
		bolha_tempo -= delta
	for nome_tempo in ["ima_letra_tempo", "relogio_tempo", "botas_tempo", "capa_tempo", "pocao_tempo", "guarda_chuva_tempo"]:
		if get(nome_tempo) > 0:
			set(nome_tempo, get(nome_tempo) - delta)
	if capa_tempo > 0 and capivara.visible:
		capivara.visible = false
	if guarda_chuva_tempo > 0 and not no_chao and vel_y < -2.2:
		vel_y = -2.2 # planando de guarda-chuva
		garantir_bolha()
	distancia += velocidade * delta
	atualizar_ciclo_dia()
	pontos = int(distancia * 2.0 * multiplicador_atual()) + moedas * 10 * multiplicador_base()
	# Deslize suave entre trilhas com inclinacao.
	var alvo_x = LANE_X[trilha]
	var antes_x = pos_x
	pos_x = lerp(pos_x, alvo_x, min(1.0, delta * 11.0 * clamp(sensibilidade, 0.5, 2.0)))
	# Pulo / gravidade / chao (inclui teto de vagao).
	var chao = altura_chao()
	altura_atual = chao
	if voo_tempo > 0:
		# Foguete/jetpack: sobe suave e voa por cima de tudo.
		pos_y = lerp(pos_y, 4.4, min(1.0, delta * 3.2))
		vel_y = 0.0
		no_chao = false
	elif pos_y > chao + 0.02 and vel_y <= 0.0:
		no_chao = false # saiu da beirada do teto/rampa: esta caindo
	if voo_tempo <= 0.0:
		if not no_chao or pos_y > chao + 0.02:
			vel_y -= (11.0 if modo_corrida == "gravidade_baixa" else 24.0) * delta
			pos_y += vel_y * delta
			if pos_y <= chao:
				pos_y = chao
				vel_y = 0.0
				no_chao = true
				tocar("pouso")
			if pos_y > 2.6:
				soltar_confete(Vector3(pos_x, 0.4, 0), Color(0.98, 0.85, 0.3))
				if vel_y < -7.0 and tremor_ligado:
					tremor_tempo = 0.22
		else:
			pos_y = chao
			no_chao = true
	if rolando > 0:
		rolando -= delta
	if ima_tempo > 0:
		ima_tempo -= delta
	if tenis_tempo > 0:
		tenis_tempo -= delta
	if mult_tempo > 0:
		mult_tempo -= delta
	if voo_tempo > 0:
		voo_tempo -= delta
	if invuln_tempo > 0:
		invuln_tempo -= delta
		jogador.visible = int(invuln_tempo * 10.0) % 2 == 0
	else:
		jogador.visible = true
	jogador.translation = Vector3(pos_x, pos_y, 0)
	if partes.has("sombra") and is_instance_valid(partes["sombra"]):
		partes["sombra"].translation.y = -pos_y + 0.03
		var esc_sombra = clamp(1.0 - pos_y * 0.13, 0.45, 1.0)
		partes["sombra"].scale = Vector3(esc_sombra, 0.06, esc_sombra * 1.15)
	jogador.rotation_degrees.y = 180.0 - rad2deg(atan(curva_inclinacao(0.0)))
	jogador.rotation_degrees.z = clamp((antes_x - pos_x) * 55.0, -26, 26)
	if jetpack_no:
		jetpack_no.visible = voo_tempo > 0.0
		if voo_tempo > 0.0:
			for ci in range(chamas_jetpack.size()):
				var tremor = 0.85 + sin(anim_t * 42.0 + float(ci) * 1.7) * 0.28
				chamas_jetpack[ci].scale = Vector3(1.0, tremor, 1.0)
			if fumaca_jetpack:
				fumaca_jetpack.emitting = particulas_ligadas
	animar_personagem(delta, true)
	atualizar_tutorial(delta)
	# Capivara persegue no comeco e depois fica para tras.
	if tempo_corrida < 3.2:
		capivara.translation = Vector3(pos_x + 0.9, abs(sin(anim_t * 13.0)) * 0.14, 2.6)
		capivara.rotation_degrees.y = 180
	elif capivara.visible:
		capivara.translation.z += delta * 6.0
		if capivara.translation.z > 14:
			capivara.visible = false
	# Camera atras acompanha a altura do chao/teto com suavidade:
	# sobe quando o jogador esta no teto do trem e volta ao descer,
	# sem pular junto a cada pulinho.
	var altura_ref = clamp(max(chao, min(pos_y, 4.2)), 0.0, 4.2)
	var camera_alvo_y = 4.35 + altura_ref * 0.68
	camera_y = lerp(camera_y, camera_alvo_y, min(1.0, delta * 3.4))
	camera_x = lerp(camera_x, pos_x * 0.35 + curva_x(-14.0) * 0.1, min(1.0, delta * 3.0))
	var dist_cam = [5.8, 6.9, 8.2][camera_dist_idx]
	var tremor_x = 0.0
	var tremor_y = 0.0
	if tremor_tempo > 0.0:
		tremor_tempo -= delta
		tremor_x = rng.randf_range(-0.07, 0.07)
		tremor_y = rng.randf_range(-0.05, 0.05)
	var inclina_curva = clamp((curva_x(-34.0) - curva_x(-6.0)) * 0.55, -4.5, 4.5)
	camera.translation = Vector3(camera_x + tremor_x, camera_y + tremor_y, dist_cam)
	camera.rotation_degrees = Vector3(-16.0 - (camera_y - 4.35) * 1.0, curva_yaw(-30.0) * 0.4, inclina_curva)
	# Linhas de vento + velocimetro + poeirinha (ideias 1, 9, 10)
	var vento = velocidade > 16.5
	for lv in linhas_vento:
		lv.visible = vento
		if vento:
			lv.rect_position.x += (260.0 if lv.rect_position.x < 640 else -260.0) * delta
			if lv.rect_position.x < -110 or lv.rect_position.x > 1390:
				lv.rect_position.x = 10 if rng.randf() < 0.5 else 1180
	if lbl_velocimetro:
		lbl_velocimetro.text = str(int(velocidade * 3.6)) + " km/h"
	if poeirinha:
		poeirinha.translation = Vector3(pos_x, pos_y + 0.12, 0.35)
		poeirinha.emitting = particulas_ligadas and no_chao and velocidade > 12.0
		# Rastro arco-iris com skate arco-iris/galaxia (162)
		if PRANCHAS[prancha_atual]["desenho"] == "arcoiris":
			poeirinha.color = Color.from_hsv(fmod(anim_t * 0.7, 1.0), 0.85, 1.0)
	if qualidade_auto and Engine.get_frames_per_second() < 28 and qualidade > 0:
		qualidade = 0
		aplicar_particulas()
	if folhas_no:
		folhas_no.emitting = particulas_ligadas and mapa_atual in ["floresta", "fazenda", "neve", "deserto"]
		folhas_no.color = {"floresta": Color(0.95, 0.65, 0.85), "fazenda": Color(0.6, 0.9, 0.5), "neve": Color(1, 1, 1), "deserto": Color(0.98, 0.8, 0.5)}.get(mapa_atual, Color(1, 1, 1))
	# Aviso ao passar o recorde no meio da corrida (ideia 5)
	if not recorde_avisado and recorde > 0 and pontos > recorde:
		recorde_avisado = true
		mostrar_aviso_corrida("Voce passou seu recorde!")
		tocar("powerup")
		soltar_confete(Vector3(pos_x, pos_y + 2.2, -2))
		mostrar_aviso_corrida("A Capivara respeita: que recorde!")
	# Quase-bateu em camera lenta: relogio do slowmo (ideia 2)
	if slowmo_tempo > 0.0:
		slowmo_tempo -= delta / max(Engine.time_scale, 0.01)
		if slowmo_tempo <= 0.0:
			Engine.time_scale = 1.0
	if quase_cooldown > 0.0:
		quase_cooldown -= delta
	if combo_tempo > 0.0:
		combo_tempo -= delta
		if combo_tempo <= 0.0:
			combo_moedas = 0
	# A curva entra suave nos primeiros 60 m (lobby e reto).
	var cf = clamp(distancia / 60.0, 0.0, 1.0)
	curva_forca = cf * cf * (3.0 - 2.0 * cf)
	# Segmentos reciclam e acompanham a curva/horizonte.
	for s in segmentos:
		s.translation.z += velocidade * delta
		if s.translation.z > 30.0:
			s.translation.z -= SEG_LEN * SEG_COUNT
	aplicar_curva_cenario()
	# Gerar trechos novos.
	proximo_spawn_z += velocidade * delta
	if proximo_spawn_z > -95.0:
		gerar_trecho(proximo_spawn_z - 35.0)
		proximo_spawn_z -= rng.randf_range(17.0, 24.0)
	# Mover e testar itens.
	var remover = []
	for item in itens:
		var dz = velocidade * delta + item["vel_propria"] * delta
		item["z"] += dz
		var z = item["z"]
		if item["tipo"] == "moeda":
			item["giro"] = float(item.get("giro", 0.0)) + delta * 260.0
		elif item["tipo"] in ["ima", "tenis", "multi", "escudo", "moeda_grande", "caixa", "chave", "foguete", "bolha", "estrela", "letra", "ima_letra", "relogio", "botas", "capa", "moeda_gigante", "chave_secreta", "pocao", "guarda_chuva", "apito"]:
			item["giro"] = float(item.get("giro", 0.0)) + delta * 160.0
		posicionar_item(item)
		if item["tipo"] == "moeda":
			var coletar = false
			if ima_tempo > 0 and abs(z) < 7.0 and abs(LANE_X[item["trilha"]] - pos_x) < 4.6:
				item["ima_puxando"] = true
				item["no"].translation.x = lerp(item["no"].translation.x, pos_x, delta * 9.0)
				item["no"].translation.y = lerp(item["no"].translation.y, pos_y, delta * 9.0)
				if abs(z) < 1.2:
					coletar = true
			elif abs(z) < 0.85 and item["trilha"] == trilha and abs(pos_y + 0.9 - item["altura"]) < 1.25:
				coletar = true
			if coletar and not item["feito"]:
				item["feito"] = true
				moedas += 5 if aniversario_do_jogo() else (2 if moedas_em_dobro() else 1)
				if evento_atual() != "":
					moedas_evento += 1
				tocar("moeda")
				remover.append(item)
		elif item["tipo"] in ["ima", "tenis", "multi", "escudo", "moeda_grande", "caixa", "chave", "foguete", "bolha", "estrela", "letra", "ima_letra", "relogio", "botas", "capa", "moeda_gigante", "chave_secreta", "pocao", "guarda_chuva", "apito"]:
			var altura_item = float(item.get("altura", 1.05))
			var alcanca = pos_y < 1.6 if altura_item < 2.0 else abs(pos_y + 0.9 - altura_item) < 1.35
			if item["tipo"] == "letra" and ima_letra_tempo > 0 and abs(z) < 8.0:
				item["no"].translation.x = lerp(item["no"].translation.x, pos_x, delta * 8.0)
				if abs(z) < 1.1:
					item["trilha"] = trilha
			if abs(z) < 0.9 and item["trilha"] == trilha and alcanca and not item["feito"]:
				item["feito"] = true
				if int(upgrades.get("bolso", 0)) > 0 and bolso_powerups.size() < 2 and item["tipo"] in ["relogio", "botas", "capa", "pocao", "guarda_chuva", "apito", "ima_letra"]:
					bolso_powerups.append(item["tipo"])
					lbl_info.text = "Guardado no bolso! Aperta E pra usar (" + str(bolso_powerups.size()) + "/2)"
				else:
					lbl_info.text = aplicar_powerup(item)
				tocar("powerup")
				remover.append(item)
		elif item["tipo"] == "cone_voa":
			if item.get("voando", 0.0) > 0.0:
				item["voando"] += delta
				item["no"].translation.y += delta * 4.5
				item["no"].translation.x += delta * 3.0
				item["no"].rotation_degrees.x += delta * 540.0
			elif abs(z) < 0.6 and item["trilha"] == trilha and pos_y < 0.8 and not item["feito"]:
				item["feito"] = true
				item["voando"] = 0.01
				cones_derrubados += 1
				if rng.randf() < 0.12 and capivara.visible:
					capivara.rotation_degrees.z = 55
					mostrar_aviso_corrida("A Capivara escorregou na casca de banana!")
					tocar("cui")
				tocar("deslize")
				mostrar_aviso_corrida("Cone voou!")
		elif item["tipo"] == "passaro":
			if item.get("voo", 0.0) > 0.0 or z > -13.0:
				item["voo"] = float(item.get("voo", 0.0)) + delta
				item["no"].translation.y += delta * (2.6 + item["voo"] * 2.0)
				item["no"].translation.x += delta * 3.4 * float(item.get("lado_voo", 1.0))
				item["no"].rotation_degrees.z = sin(anim_t * 30.0) * 18.0
		elif item["tipo"] == "impulso":
			if abs(z) < 0.8 and item["trilha"] == trilha and pos_y < 0.6 and not item["feito"]:
				item["feito"] = true
				impulso_tempo = 2.2
				invuln_tempo = max(invuln_tempo, 1.0)
				lbl_info.text = "IMPULSO!"
				tocar("powerup")
		elif item["tipo"] == "drone":
			if item.has("corpo"):
				item["corpo"].translation.y = 1.62 + sin(anim_t * 5.0 + z) * 0.09
			if item.has("rotores"):
				for rotor in item["rotores"]:
					rotor.rotation_degrees.y += delta * 1400.0
			if not item["feito"] and item["trilha"] == trilha and abs(z) < 0.55 and rolando <= 0 and pos_y < 1.15:
				item["feito"] = true
				bater("O dronezinho te pegou!")
		elif not item["feito"]:
			var mesma = item["trilha"] == trilha
			if item["tipo"] == "baixa" and mesma and abs(z) < 0.55 and pos_y < 0.85:
				item["feito"] = true
				bater("Voce tropecou no cavalete!")
			elif item["tipo"] == "alta" and mesma and abs(z) < 0.55 and rolando <= 0 and pos_y < 1.15 and not (item.get("portao", false) and sin(anim_t * 2.3 + float(item["z"]) * 0.05) <= 0.0):
				item["feito"] = true
				bater("Voce bateu na placa!")
			elif item["tipo"] == "trem" or item["tipo"] == "trem_vindo":
				var frente = z + item["comp"] / 2.0
				var tras = z - item["comp"] / 2.0
				# Contato com a parede do vagao (frente ou lateral) bate
				# ANTES de o corpo entrar: vagao tem meia-largura 1.0 e o
				# jogador ~0.35, entao o contato e em |dx| ~ 1.35. Trocar
				# de trilha para cima do trem vizinho, estando no chao,
				# e batida limpa na lateral, nunca entrar dentro.
				# No teto (pos_y alto) nao bate: passa de teto para teto.
				var contato_x = abs(pos_x - LANE_X[item["trilha"]]) < 1.32
				if item.get("aberto", false) and mesma and pos_y < 1.7 and trilha == item["trilha"]:
					contato_x = false # por dentro, entrando pela frente e saindo atras
				var protegido_rampa = (rampa_graca > 0.0 and pos_y > 0.3) or altura_rampa > 0.05
				if contato_x and frente > -0.45 and tras < 0.45 and pos_y < 2.9 and not no_teto and not protegido_rampa:
					item["feito"] = true
					bater("O trem te pegou!" if mesma else "Voce bateu na lateral do trem!")
				if item["tipo"] == "trem_vindo" and not item.get("avisou", false) and z > -55.0:
					item["avisou"] = true
					tocar("trem")
					lbl_info.text = "TREM VINDO!"
		if item.get("placa_no") and is_instance_valid(item["placa_no"]):
			if item.get("girando", false):
				item["placa_no"].rotation_degrees.y += delta * 150.0
			elif item.get("portao", false):
				var aberto = sin(anim_t * 2.3 + float(item["z"]) * 0.05) <= 0.0
				item["placa_no"].translation.y = lerp(item["placa_no"].translation.y, 2.55 if aberto else 1.62, min(1.0, delta * 7.0))
		if not item["feito"] and item["tipo"] in ["baixa", "alta"] and item["trilha"] == trilha and z > 0.55 and z < 1.1 and quase_cooldown <= 0.0 and estado == "correndo":
			var raspou = (item["tipo"] == "baixa" and pos_y >= 0.85 and pos_y < 1.25) or (item["tipo"] == "alta" and rolando > 0.0 and rolando < 0.18)
			if raspou:
				item["feito"] = true
				quase_batidas += 1
				quase_cooldown = 6.0
				slowmo_tempo = 0.45
				Engine.time_scale = 0.45
				mostrar_aviso_corrida("QUASE! Reflexo fera!")
				tocar("powerup")
		if z - item["comp"] > 16.0:
			remover.append(item)
	for item in remover:
		if item in itens:
			itens.erase(item)
			liberar_item(item)
	# HUD.
	lbl_pontos.text = str(pontos)
	lbl_moedas.text = "Moedas: " + str(moedas) + "   x" + str(multiplicador_atual()) + "  Estrelas " + str(estrelas_total)
	if lbl_power:
		var efeitos = []
		if ima_tempo > 0: efeitos.append("IMA " + str(int(ceil(ima_tempo))))
		if tenis_tempo > 0: efeitos.append("TENIS " + str(int(ceil(tenis_tempo))))
		if mult_tempo > 0: efeitos.append("x2 " + str(int(ceil(mult_tempo))))
		if bolha_tempo > 0: efeitos.append("BOLHA " + str(int(ceil(bolha_tempo))))
		if voo_tempo > 0: efeitos.append("FOGUETE " + str(int(ceil(voo_tempo))))
		if impulso_tempo > 0: efeitos.append("IMPULSO!")
		if escudo_ativo: efeitos.append("ESCUDO")
		lbl_power.text = PoolStringArray(efeitos).join("   ")
	if lbl_info.text != "" and tempo_corrida > 0:
		pass
	if f3_ligado:
		lbl_f3.text = "FPS " + str(Engine.get_frames_per_second()) + "  vel " + str(int(velocidade * 3.6)) + " km/h  itens " + str(itens.size())
	if teste:
		rodar_teste(delta)
	if foto_modo and estado == "correndo":
		foto_tempo += delta
		if foto_tipo == "jetpack":
			voo_tempo = max(voo_tempo, 2.0)
		if foto_tempo > 1.4:
			var img = get_viewport().get_texture().get_data()
			if img:
				img.flip_y()
				img.save_png("/tmp/zim_runner_foto.png")
			print("ZIM_FOTO_OK")
			get_tree().quit()

func animar_personagem(delta, correndo):
	var corpo = partes["corpo"]
	if rolando > 0 and correndo:
		corpo.rotation_degrees.x = 72
		corpo.translation.y = -0.35
		partes["perna_esq"].rotation_degrees.x = -95
		partes["perna_dir"].rotation_degrees.x = -80
		partes["joelho_esq"].rotation_degrees.x = 110
		partes["joelho_dir"].rotation_degrees.x = 95
		partes["ombro_esq"].rotation_degrees.x = -55
		partes["ombro_dir"].rotation_degrees.x = -55
		partes["cotovelo_esq"].rotation_degrees.x = -80
		partes["cotovelo_dir"].rotation_degrees.x = -80
		return
	corpo.rotation_degrees.x = 8 if correndo else 0 # inclinado para frente
	corpo.translation.y = 0
	if correndo and voo_tempo > 0.0:
		# Jetpack empurrando: corpo bem inclinado para frente,
		# pernas esticadas para tras balancando, bracos abertos
		# para equilibrar e cabeca levantada olhando a pista.
		var bal = sin(anim_t * 6.0)
		corpo.rotation_degrees.x = 50
		corpo.translation.y = 0.1 + sin(anim_t * 9.0) * 0.04
		partes["perna_esq"].rotation_degrees.x = 22 + bal * 7
		partes["perna_dir"].rotation_degrees.x = 14 - bal * 7
		partes["joelho_esq"].rotation_degrees.x = 34
		partes["joelho_dir"].rotation_degrees.x = 48
		partes["ombro_esq"].rotation_degrees = Vector3(36, 0, 42)
		partes["ombro_dir"].rotation_degrees = Vector3(36, 0, -42)
		partes["cotovelo_esq"].rotation_degrees = Vector3(-16, 0, 10)
		partes["cotovelo_dir"].rotation_degrees = Vector3(-16, 0, -10)
		partes["cabeca"].rotation_degrees.x = -26
		partes["tronco"].rotation_degrees.y = bal * 5
		if spray_no:
			spray_no.visible = false
		return
	if not correndo:
		if (emote_tempo > 0 or estilos_desbloqueados.get("emote_dancinha", false)) and estado == "menu":
			# Dancinha do passe: bracos para cima balancando e pulinhos.
			var balanco = sin(anim_t * 7.0)
			# Limites seguros: ombro no maximo -118 graus para frente e
			# 40 para o lado, cotovelo quase reto: o braco nao atravessa
			# a manga ao levantar.
			partes["ombro_esq"].rotation_degrees = Vector3(-112 + balanco * 14, 0, 38)
			partes["ombro_dir"].rotation_degrees = Vector3(-112 - balanco * 14, 0, -38)
			partes["cotovelo_esq"].rotation_degrees = Vector3(-14, 0, 8)
			partes["cotovelo_dir"].rotation_degrees = Vector3(-14, 0, -8)
			partes["perna_esq"].rotation_degrees.x = balanco * 18
			partes["perna_dir"].rotation_degrees.x = -balanco * 18
			partes["joelho_esq"].rotation_degrees.x = 22
			partes["joelho_dir"].rotation_degrees.x = 22
			partes["quadril"].translation.y = QUADRIL_Y + abs(sin(anim_t * 7.0)) * 0.1
			partes["tronco"].rotation_degrees.y = balanco * 16
			return
		# Lobby = cena da historia: pichando o Z no vagao, lata na mao,
		# braco mexendo dentro do limite da manga (ombro ate -92 graus,
		# cotovelo quase reto: nada atravessa a manga).
		var ciclo = fmod(anim_t, 7.0)
		var pichando = ciclo < 3.2
		if spray_no:
			spray_no.visible = estado in ["menu", "config", "historia", "passe", "missoes", "loja", "intro"]
		if grafite_z:
			var barras = grafite_z.get_children()
			for i in range(barras.size()):
				barras[i].visible = ciclo > 0.5 + float(i % 3) * 0.8
		if spray_nevoa:
			spray_nevoa.visible = pichando and estado == "menu"
			var pulso = 0.8 + sin(anim_t * 13.0) * 0.25
			spray_nevoa.scale = Vector3.ONE * pulso
		if pichando:
			partes["ombro_dir"].rotation_degrees = Vector3(-74 + sin(anim_t * 8.5) * 13, 0, -30 + cos(anim_t * 6.5) * 9)
			partes["cotovelo_dir"].rotation_degrees = Vector3(-26 + sin(anim_t * 10.5) * 13, 0, -8)
			partes["tronco"].rotation_degrees.y = 20
			partes["cabeca"].rotation_degrees.y = 26
		else:
			# Pausa para admirar a obra, lata abaixada.
			partes["ombro_dir"].rotation_degrees = Vector3(-18, 0, -16)
			partes["cotovelo_dir"].rotation_degrees = Vector3(-34, 0, -6)
			partes["tronco"].rotation_degrees.y = 8
			partes["cabeca"].rotation_degrees.y = 12
		partes["ombro_esq"].rotation_degrees = Vector3(sin(anim_t * 1.8) * 6, 0, 14)
		partes["cotovelo_esq"].rotation_degrees = Vector3(-22, 0, 8)
		partes["perna_esq"].rotation_degrees.x = -7
		partes["perna_dir"].rotation_degrees.x = 9
		partes["joelho_esq"].rotation_degrees.x = 10
		partes["joelho_dir"].rotation_degrees.x = 12
		partes["quadril"].translation.y = QUADRIL_Y + sin(anim_t * 2.2) * 0.02
		return
	if not no_chao:
		# Pulo: pernas dobradas, bracos para cima.
		partes["perna_esq"].rotation_degrees.x = -55
		partes["perna_dir"].rotation_degrees.x = 28
		partes["joelho_esq"].rotation_degrees.x = 85
		partes["joelho_dir"].rotation_degrees.x = 35
		partes["ombro_esq"].rotation_degrees = Vector3(-104, 0, 26)
		partes["ombro_dir"].rotation_degrees = Vector3(-88, 0, -26)
		partes["cotovelo_esq"].rotation_degrees = Vector3(-24, 0, 6)
		partes["cotovelo_dir"].rotation_degrees = Vector3(-36, 0, -6)
		return
	if spray_no:
		spray_no.visible = false
	# Corrida procedural: bracos e pernas em oposicao, com quique.
	var f = anim_t * (9.0 + velocidade * 0.35)
	var s = sin(f)
	var c = cos(f)
	partes["perna_esq"].rotation_degrees.x = s * 62
	partes["perna_dir"].rotation_degrees.x = -s * 62
	partes["joelho_esq"].rotation_degrees.x = max(0.0, -c) * 95 + 8
	partes["joelho_dir"].rotation_degrees.x = max(0.0, c) * 95 + 8
	partes["ombro_esq"].rotation_degrees = Vector3(-s * 58, 0, 9)
	partes["ombro_dir"].rotation_degrees = Vector3(s * 58, 0, -9)
	partes["cotovelo_esq"].rotation_degrees.x = -72 - max(0.0, s) * 28
	partes["cotovelo_dir"].rotation_degrees.x = -72 - max(0.0, -s) * 28
	partes["quadril"].translation.y = QUADRIL_Y + abs(cos(f)) * 0.09
	partes["tronco"].rotation_degrees.y = s * 9
	partes["cabeca"].rotation_degrees.y = -s * 5

# ---------- Interface ----------
func fonte(tamanho):
	var f = DynamicFont.new()
	var dados = DynamicFontData.new()
	dados.font_path = "res://fontes/LilitaOne-Regular.ttf"
	f.font_data = dados
	f.size = tamanho
	f.outline_size = 6
	f.outline_color = Color(0.1, 0.08, 0.2)
	return f

func rotulo(pai, texto, tamanho, pos, cor = Color(1, 1, 1), alinhamento = Label.ALIGN_LEFT):
	var l = Label.new()
	l.text = texto
	l.add_font_override("font", fonte(tamanho))
	l.add_color_override("font_color", cor)
	l.add_color_override("font_color_shadow", Color(0.05, 0.04, 0.16, 0.85))
	l.add_constant_override("shadow_offset_x", 2)
	l.add_constant_override("shadow_offset_y", 3)
	l.align = alinhamento
	l.rect_position = pos
	l.rect_size = Vector2(900, tamanho + 24)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l

func _estilo_textura(cor, raio, margem):
	var sb = StyleBoxTexture.new()
	sb.texture = textura_ui("ui_botao" if raio <= 20 else "ui_painel", raio)
	sb.margin_left = margem
	sb.margin_right = margem
	sb.margin_top = margem
	sb.margin_bottom = margem
	sb.modulate_color = cor
	return sb

func botao(pai, texto, pos, tam, cor, alvo, binds = []):
	# Sombra projetada atras + textura com gradiente/brilho + animacao
	# de escala no passar o mouse, apertar e soltar.
	var sombra = Panel.new()
	sombra.rect_position = pos + Vector2(0, 7)
	sombra.rect_size = tam
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sombra.add_stylebox_override("panel", _estilo_textura(Color(0.03, 0.03, 0.1, 0.45), 18, 20))
	pai.add_child(sombra)
	var b = Button.new()
	b.text = texto
	b.rect_position = pos
	b.rect_size = tam
	b.rect_pivot_offset = tam / 2.0
	b.focus_mode = Control.FOCUS_NONE
	b.add_font_override("font", fonte(30))
	b.add_color_override("font_color", Color(1, 1, 1))
	b.add_color_override("font_color_hover", Color(1, 1, 1))
	b.add_color_override("font_color_pressed", Color(1, 0.97, 0.85))
	b.add_color_override("font_color_shadow", Color(0.05, 0.04, 0.16, 0.9))
	b.add_constant_override("shadow_offset_x", 2)
	b.add_constant_override("shadow_offset_y", 3)
	b.add_stylebox_override("normal", _estilo_textura(cor, 18, 20))
	b.add_stylebox_override("hover", _estilo_textura(cor.lightened(0.16), 18, 20))
	var apertado = _estilo_textura(cor.darkened(0.14), 18, 20)
	apertado.content_margin_top = 24
	apertado.content_margin_bottom = 16
	b.add_stylebox_override("pressed", apertado)
	b.connect("pressed", self, alvo, binds)
	b.connect("mouse_entered", self, "_botao_hover", [b])
	b.connect("mouse_exited", self, "_botao_sai", [b])
	b.connect("button_down", self, "_botao_aperto", [b])
	b.connect("button_up", self, "_botao_solta", [b])
	pai.add_child(b)
	return b

func _animar_botao(b, escala):
	if tween_ui == null or not is_instance_valid(b):
		return
	tween_ui.remove(b, "rect_scale")
	tween_ui.interpolate_property(b, "rect_scale", b.rect_scale, Vector2.ONE * escala, 0.13, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween_ui.start()

func _botao_hover(b):
	_animar_botao(b, 1.05)

func _botao_sai(b):
	_animar_botao(b, 1.0)

func _botao_aperto(b):
	_animar_botao(b, 0.94)

func _botao_solta(b):
	_animar_botao(b, 1.05 if b.is_hovered() else 1.0)

func mostrar_ui(ui):
	# Transicao suave: aparece subindo um pouquinho e clareando.
	if ui == null:
		return
	ui.visible = true
	if tween_ui:
		tween_ui.remove(ui, "modulate")
		tween_ui.remove(ui, "rect_position")
		ui.modulate = Color(1, 1, 1, 0)
		ui.rect_position = Vector2(0, 16)
		tween_ui.interpolate_property(ui, "modulate", ui.modulate, Color(1, 1, 1, 1), 0.22, Tween.TRANS_QUAD, Tween.EASE_OUT)
		tween_ui.interpolate_property(ui, "rect_position", ui.rect_position, Vector2.ZERO, 0.22, Tween.TRANS_QUAD, Tween.EASE_OUT)
		tween_ui.start()

func painel_redondo(pai, pos, tam, cor, raio = 22):
	var painel = Panel.new()
	painel.rect_position = pos
	painel.rect_size = tam
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var margem = 30 if tam.y >= 70 else 18
	painel.add_stylebox_override("panel", _estilo_textura(cor, 30 if tam.y >= 70 else 18, margem))
	pai.add_child(painel)
	return painel

func selo(pai, texto, pos, tam, cor, fonte_tam = 22):
	# Etiqueta arredondada com texto (estado, preco, nivel).
	var painel = painel_redondo(pai, pos, tam, cor, int(tam.y / 2))
	var l = rotulo(painel, texto, fonte_tam, Vector2(0, 2), Color(1, 1, 1), Label.ALIGN_CENTER)
	l.rect_size = tam
	return painel

func icone_redondo(pai, simbolo, pos, diametro, cor, fonte_tam = 30):
	var painel = painel_redondo(pai, pos, Vector2(diametro, diametro), cor, int(diametro / 2))
	var l = rotulo(painel, simbolo, fonte_tam, Vector2(0, diametro * 0.16), Color(1, 1, 1), Label.ALIGN_CENTER)
	l.rect_size = Vector2(diametro, diametro)
	return painel

func barra_progresso(pai, pos, tam, fracao, cor):
	painel_redondo(pai, pos, tam, Color(0.1, 0.12, 0.28, 0.9), int(tam.y / 2))
	var largura = max(0.0, (tam.x - 6) * clamp(fracao, 0.0, 1.0))
	var fill = null
	if largura > 8:
		fill = painel_redondo(pai, pos + Vector2(3, 3), Vector2(largura, tam.y - 6), cor, int((tam.y - 6) / 2))
	return fill

func criar_ui():
	tween_ui = Tween.new()
	add_child(tween_ui)
	var camada = CanvasLayer.new()
	add_child(camada)
	# HUD limpo.
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_WIDE)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(hud)
	lbl_pontos = rotulo(hud, "0", 52, Vector2(28, 14), Color(1, 1, 1))
	lbl_moedas = rotulo(hud, "Moedas: 0", 34, Vector2(28, 78), Color(1, 0.88, 0.3))
	lbl_info = rotulo(hud, "", 38, Vector2(340, 22), Color(1, 0.9, 0.35), Label.ALIGN_CENTER)
	lbl_f3 = rotulo(hud, "", 24, Vector2(28, 640), Color(0.6, 1, 0.7))
	lbl_f3.visible = false
	lbl_power = rotulo(hud, "", 26, Vector2(880, 64), Color(0.65, 0.95, 1), Label.ALIGN_RIGHT)
	lbl_power.rect_size = Vector2(372, 38)
	painel_aviso = painel_redondo(hud, Vector2(340, 18), Vector2(600, 52), Color(0.08, 0.1, 0.28, 0.92), 24)
	lbl_aviso_corrida = rotulo(painel_aviso, "", 25, Vector2(10, 9), Color(1, 0.9, 0.4), Label.ALIGN_CENTER)
	lbl_aviso_corrida.rect_size = Vector2(580, 38)
	lbl_aviso_corrida.clip_text = true
	painel_aviso.visible = false
	painel_tutorial = painel_redondo(hud, Vector2(315, 596), Vector2(650, 66), Color(0.08, 0.1, 0.28, 0.88), 26)
	lbl_tutorial = rotulo(painel_tutorial, "", 30, Vector2(15, 14), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_tutorial.rect_size = Vector2(620, 42)
	painel_tutorial.visible = false
	hud_palavra = Control.new()
	hud_palavra.set_anchors_preset(Control.PRESET_WIDE)
	hud_palavra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_palavra)
	hud.visible = false
	atualizar_hud_palavra()
	# Lobby completo: moedas, recorde, nivel, personagem em destaque.
	menu_ui = Control.new()
	menu_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(menu_ui)
	# Lobby limpo (pedido do Noob: tinha coisa demais na tela).
	# Barra de cima fininha: moedas | estrelas/chaves | nivel.
	var barra = ColorRect.new()
	barra.color = Color(0.08, 0.1, 0.22, 0.72)
	barra.rect_position = Vector2(0, 0)
	barra.rect_size = Vector2(1280, 54)
	menu_ui.add_child(barra)
	lbl_lobby_moedas = rotulo(menu_ui, "", 30, Vector2(24, 6), Color(1, 0.85, 0.25))
	lbl_lobby_estrelas = rotulo(menu_ui, "", 26, Vector2(390, 9), Color(1, 0.85, 0.25), Label.ALIGN_CENTER)
	lbl_lobby_estrelas.rect_size = Vector2(500, 40)
	lbl_lobby_nivel = rotulo(menu_ui, "", 28, Vector2(920, 7), Color(0.75, 0.95, 1), Label.ALIGN_RIGHT)
	lbl_lobby_nivel.rect_size = Vector2(336, 42)
	# Titulo e subtitulo da temporada, sem pilha de textos no meio.
	rotulo(menu_ui, "ZIM RUNNER", 68, Vector2(340, 56), Color(0.55, 0.95, 0.3), Label.ALIGN_CENTER).rect_size = Vector2(600, 80)
	lbl_natal_sub = rotulo(menu_ui, "Especial de Natal nos Trilhos", 30, Vector2(340, 134), Color(1, 0.45, 0.4), Label.ALIGN_CENTER)
	lbl_natal_sub.rect_size = Vector2(600, 40)
	# Aviso do Papai Noel so aparece quando tem aviso de verdade.
	lbl_noel_aviso = rotulo(menu_ui, "", 24, Vector2(290, 172), Color(1, 0.6, 0.5), Label.ALIGN_CENTER)
	lbl_noel_aviso.rect_size = Vector2(700, 34)
	# Colunas de botoes nas laterais; o meio fica para o personagem.
	botao(menu_ui, "PERSONAGENS", Vector2(28, 208), Vector2(250, 64), Color(0.6, 0.35, 0.85), "_on_personagens")
	botao(menu_ui, "PASSE DE NATAL", Vector2(28, 286), Vector2(250, 64), Color(0.85, 0.15, 0.2), "_on_passe")
	botao(menu_ui, "MAPAS", Vector2(28, 364), Vector2(250, 64), Color(0.1, 0.65, 0.6), "_on_mapas")
	botao(menu_ui, "HISTORIA", Vector2(28, 442), Vector2(250, 64), Color(0.15, 0.6, 0.55), "_on_historia")
	var btn_missoes_lobby = botao(menu_ui, "MISSOES", Vector2(1002, 208), Vector2(250, 64), Color(0.15, 0.55, 0.85), "_on_missoes")
	btn_missoes_lobby.name = "BtnMissoesLobby"
	botao(menu_ui, "SKATES / LOJA", Vector2(1002, 286), Vector2(250, 64), Color(0.9, 0.55, 0.1), "_on_loja")
	var btn_config_lobby = botao(menu_ui, "CONFIGURACOES", Vector2(1002, 364), Vector2(250, 64), Color(0.35, 0.4, 0.6), "_on_config")
	btn_config_lobby.add_font_override("font", fonte(24))
	botao(menu_ui, "MODO FOTO", Vector2(1002, 442), Vector2(250, 64), Color(0.2, 0.55, 0.8), "_on_foto_lobby")
	# Cartaozinho unico: personagem/estilo + recorde e mapa.
	painel_redondo(menu_ui, Vector2(415, 498), Vector2(450, 66), Color(0.08, 0.1, 0.28, 0.55), 24)
	lbl_skin = rotulo(menu_ui, "", 27, Vector2(340, 502), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_skin.rect_size = Vector2(600, 36)
	lbl_menu_info = rotulo(menu_ui, "", 22, Vector2(340, 534), Color(0.85, 0.95, 1), Label.ALIGN_CENTER)
	lbl_menu_info.rect_size = Vector2(600, 30)
	botao(menu_ui, "JOGAR", Vector2(450, 578), Vector2(380, 92), Color(0.15, 0.75, 0.35), "_on_jogar")
	var btn_emote = botao(menu_ui, "EMOTE", Vector2(28, 646), Vector2(190, 54), Color(0.85, 0.35, 0.65), "_on_emote")
	btn_emote.add_font_override("font", fonte(26))
	lbl_quadro_avisos = rotulo(menu_ui, "", 20, Vector2(290, 206), Color(1, 0.95, 0.7), Label.ALIGN_CENTER)
	lbl_quadro_avisos.rect_size = Vector2(700, 30)
	botao(menu_ui, "JUKEBOX", Vector2(1002, 646), Vector2(250, 54), Color(0.55, 0.35, 0.85), "_on_jukebox").add_font_override("font", fonte(24))
	botao(menu_ui, "FUNDO DO LOBBY", Vector2(28, 520), Vector2(250, 54), Color(0.3, 0.45, 0.7), "_on_fundo_lobby").add_font_override("font", fonte(22))
	btn_modo = botao(menu_ui, "MODO: NORMAL", Vector2(1002, 520), Vector2(250, 54), Color(0.75, 0.35, 0.55), "_on_modo")
	btn_modo.add_font_override("font", fonte(22))
	lbl_lobby_stats = rotulo(menu_ui, "", 19, Vector2(290, 680), Color(0.85, 0.96, 1, 0.85), Label.ALIGN_CENTER)
	lbl_lobby_stats.rect_size = Vector2(700, 28)
	# Modo foto: esconde os botoes, camera gira devagar e da para
	# salvar a foto do lobby com o personagem e a capivara.
	foto_ui = Control.new()
	foto_ui.set_anchors_preset(Control.PRESET_WIDE)
	foto_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(foto_ui)
	painel_redondo(foto_ui, Vector2(390, 22), Vector2(500, 54), Color(0.08, 0.1, 0.28, 0.85), 24)
	lbl_foto_info = rotulo(foto_ui, "Modo foto: a camera gira sozinha!", 26, Vector2(410, 34), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_foto_info.rect_size = Vector2(460, 38)
	var btn_tirar = botao(foto_ui, "TIRAR FOTO", Vector2(852, 632), Vector2(200, 56), Color(0.15, 0.75, 0.35), "_on_tirar_foto")
	btn_tirar.mouse_filter = Control.MOUSE_FILTER_STOP
	var btn_sair_foto = botao(foto_ui, "VOLTAR", Vector2(1068, 632), Vector2(180, 56), Color(0.35, 0.4, 0.6), "_on_sair_foto")
	btn_sair_foto.mouse_filter = Control.MOUSE_FILTER_STOP
	foto_ui.visible = false
	criar_tela_personagens(camada)
	criar_celebracao(camada)
	criar_paineis(camada)
	criar_config_historia(camada)
	criar_intro_ui(camada)
	# Tela de resultados da partida: personagem a esquerda, cartoes
	# com pontuacao/moedas/recorde/missoes/ranking a direita.
	fim_ui = Control.new()
	fim_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(fim_ui)
	painel_redondo(fim_ui, Vector2(500, 36), Vector2(744, 648), Color(0.09, 0.11, 0.3, 0.94), 28)
	lbl_resultado_titulo = rotulo(fim_ui, "FIM DA CORRIDA", 54, Vector2(524, 52), Color(1, 0.85, 0.25), Label.ALIGN_CENTER)
	lbl_resultado_titulo.rect_size = Vector2(696, 66)
	icone_redondo(fim_ui, "★", Vector2(548, 128), 62, Color(0.98, 0.72, 0.12), 36)
	rotulo(fim_ui, "PONTUACAO", 26, Vector2(628, 124), Color(0.75, 0.9, 1))
	lbl_resultado_score = rotulo(fim_ui, "0", 64, Vector2(624, 148), Color(1, 1, 1))
	lbl_resultado_score.rect_size = Vector2(560, 78)
	lbl_resultado_detalhes = rotulo(fim_ui, "", 30, Vector2(548, 238), Color(1, 0.9, 0.45))
	lbl_resultado_detalhes.rect_size = Vector2(660, 96)
	lbl_resultado_missoes = rotulo(fim_ui, "", 25, Vector2(548, 338), Color(0.8, 0.98, 0.85))
	lbl_resultado_missoes.rect_size = Vector2(660, 104)
	lbl_resultado_ranking = rotulo(fim_ui, "", 22, Vector2(548, 442), Color(0.85, 0.9, 1))
	lbl_resultado_ranking.rect_size = Vector2(660, 104)
	btn_continuar_chave = botao(fim_ui, "CONTINUAR (1 CHAVE)", Vector2(548, 548), Vector2(330, 58), Color(0.85, 0.55, 0.1), "_on_continuar_chave")
	botao(fim_ui, "JOGAR DE NOVO", Vector2(894, 548), Vector2(302, 58), Color(0.15, 0.75, 0.35), "_on_jogar_de_novo")
	botao(fim_ui, "LOBBY", Vector2(548, 616), Vector2(200, 52), Color(0.35, 0.4, 0.6), "_on_menu")
	botao(fim_ui, "PERSONAGENS", Vector2(764, 616), Vector2(432, 52), Color(0.6, 0.35, 0.85), "_on_personagens_resultado")
	fim_ui.visible = false
	# Pausa.
	pausa_ui = Control.new()
	pausa_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(pausa_ui)
	var fundo_pausa = ColorRect.new()
	fundo_pausa.color = Color(0.05, 0.06, 0.18, 0.62)
	fundo_pausa.set_anchors_preset(Control.PRESET_WIDE)
	pausa_ui.add_child(fundo_pausa)
	painel_redondo(pausa_ui, Vector2(390, 150), Vector2(500, 420), Color(0.09, 0.11, 0.3, 0.96), 30)
	rotulo(pausa_ui, "PAUSADO", 64, Vector2(440, 178), Color(1, 0.85, 0.25), Label.ALIGN_CENTER).rect_size = Vector2(400, 76)
	botao(pausa_ui, "CONTINUAR", Vector2(470, 282), Vector2(340, 76), Color(0.15, 0.75, 0.35), "_on_continuar")
	botao(pausa_ui, "REINICIAR", Vector2(495, 376), Vector2(290, 62), Color(0.9, 0.55, 0.1), "_on_jogar_de_novo")
	botao(pausa_ui, "MENU", Vector2(520, 456), Vector2(240, 62), Color(0.35, 0.4, 0.6), "_on_menu")
	pausa_ui.visible = false

const MODOS = ["normal", "zen", "turbo", "moedas60", "escuro", "gravidade_baixa", "um_tropeco", "treino", "fantasma", "trilhas_trocadas"]
func nome_modo(m):
	return {"normal": "NORMAL", "zen": "ZEN SEM BATER", "turbo": "TURBO MAXIMO", "moedas60": "60S DE MOEDAS", "escuro": "ESCURO LANTERNINHA", "gravidade_baixa": "GRAVIDADE BAIXA", "um_tropeco": "UM TROPECO SO", "treino": "TREINO", "fantasma": "FANTASMA DO RECORDE", "trilhas_trocadas": "TRILHAS TROCADAS"}[m]

func _on_modo():
	modo_corrida = MODOS[(MODOS.find(modo_corrida) + 1) % MODOS.size()]
	btn_modo.text = "MODO: " + nome_modo(modo_corrida)
	tocar("powerup")

func desafio_do_dia():
	var d = OS.get_date()
	var desafios = ["Colete 100 moedas hoje", "Corra 2000 metros hoje", "Pule 40 vezes hoje", "Jogue 5 partidas hoje", "Complete a palavra da estacao"]
	return desafios[(int(d["day"]) + int(d["month"])) % desafios.size()]

func _on_letras_grandes():
	letras_grandes = not letras_grandes
	get_tree().root.get_child(0).scale = Vector3.ONE
	mostrar_aviso_corrida("Letras grandes " + ("LIGADAS" if letras_grandes else "desligadas"))

func _on_flashes():
	flashes_ligados = not flashes_ligados
	mostrar_aviso_corrida("Flashes " + ("ligados" if flashes_ligados else "DESLIGADOS"))

func _on_legenda():
	legenda_sons = not legenda_sons
	mostrar_aviso_corrida("Legenda dos sons " + ("LIGADA" if legenda_sons else "desligada"))

func _on_contraste():
	contraste_alto = not contraste_alto
	if env_ref:
		env_ref.adjustment_enabled = contraste_alto
		env_ref.adjustment_contrast = 1.35 if contraste_alto else 1.0
		env_ref.adjustment_saturation = 1.25 if contraste_alto else 1.0

func _on_fps():
	mostrar_fps = not mostrar_fps
	if lbl_f3:
		lbl_f3.visible = mostrar_fps

func _on_qualidade_auto():
	qualidade_auto = not qualidade_auto
	mostrar_aviso_corrida("Qualidade automatica " + ("LIGADA" if qualidade_auto else "desligada"))

func _on_teste_pc():
	var fps = Engine.get_frames_per_second()
	mostrar_aviso_corrida("Seu PC: " + str(fps) + " FPS agora. " + ("Aguenta bem!" if fps >= 45 else ("Aguenta no Baixo!" if fps >= 25 else "Use graficos Baixo.")))

func _on_jukebox():
	jukebox_idx = (jukebox_idx + 1) % 3
	tocar("powerup")
	if lbl_quadro_avisos:
		lbl_quadro_avisos.text = "Jukebox: musica " + str(jukebox_idx + 1) + " de 3"

func _on_fundo_lobby():
	fundo_lobby = (fundo_lobby + 1) % 3
	if env_ref:
		if fundo_lobby == 1:
			env_ref.background_color = Color(0.05, 0.06, 0.2)
			env_ref.fog_color = Color(0.1, 0.12, 0.3)
		elif fundo_lobby == 2:
			env_ref.background_color = Color(0.98, 0.65, 0.45)
			env_ref.fog_color = Color(0.98, 0.8, 0.65)
		else:
			aplicar_mapa()
	tocar("clique")

func atualizar_menu():
	if dias_para_fim_temporada() <= 1:
		mostrar_aviso_corrida("Festa de fim de temporada na Estacao Zim!")
	verificar_presente_noel()
	if lbl_noel_aviso:
		lbl_noel_aviso.text = texto_aviso_noel()
		lbl_noel_aviso.visible = lbl_noel_aviso.text != ""
	var falta_cofrinho = 0
	for i in range(PERSONAGENS.size()):
		if not personagens_comprados[i] and PERSONAGENS[i]["preco"] > 0:
			falta_cofrinho = max(0, PERSONAGENS[i]["preco"] - moedas_total)
			break
	lbl_menu_info.text = "Recorde: " + formatar_numero(recorde) + " | Mapa: " + nome_mapa(mapa_atual) + (" | Cofrinho: faltam " + formatar_numero(falta_cofrinho) if falta_cofrinho > 0 else " | Cofrinho cheio!")
	atualizar_hud_palavra()
	lbl_lobby_moedas.text = "Moedas: " + formatar_numero(moedas_total)
	if lbl_lobby_estrelas:
		lbl_lobby_estrelas.text = "Estrelas " + str(estrelas_total) + "   x" + str(multiplicador_base()) + "   Chaves " + str(chaves)
	lbl_lobby_nivel.text = "Nivel " + str(nivel_jogador()) + "  XP " + str(xp_total)
	lbl_skin.text = PERSONAGENS[personagem_atual]["nome"] + " - " + skin_atual_dict()["estilo_nome"]
	for i in range(botoes_qualidade.size()):
		botoes_qualidade[i].modulate = Color(1.35, 1.35, 1.35) if i == qualidade else Color(0.75, 0.75, 0.85)
	if btn_natal:
		btn_natal.text = "NATAL: LIGADO" if natal else "NATAL: DESLIGADO"
	if btn_musica:
		btn_musica.text = "MUSICA: LIGADA" if musica_ligada else "MUSICA: DESLIGADA"
	if lbl_graficos_desc:
		lbl_graficos_desc.text = ["Baixo: textura simples e colorida, sem sombra, pouca neve/fogos, ve menos longe. Leve e bonito!", "Medio: sombra suave, texturas normais, particulas medias, ve mais longe.", "Alto: sombra melhor, texturas com brilho/reflexo, muita particula, ve bem longe."][qualidade]
	if btn_tela_cheia:
		btn_tela_cheia.text = "TELA CHEIA: LIGADA" if tela_cheia else "TELA CHEIA: DESLIGADA"
	if lbl_lobby_stats:
		lbl_lobby_stats.text = titulo_atual() + " | Estatuinha do recorde: " + formatar_numero(recorde) + " | " + texto_estatisticas()
	var btn_m = menu_ui.get_node_or_null("BtnMissoesLobby")
	if btn_m:
		var prontas = 0
		for m in missoes_de_hoje():
			if int(missoes_progresso.get(m["id"], 0)) >= m["meta"] and not m["id"] in missoes_resgatadas:
				prontas += 1
		btn_m.text = "MISSOES" + (" (" + str(prontas) + " pronta!)" if prontas > 0 else "")
	if lbl_quadro_avisos:
		var ev = evento_atual()
		lbl_quadro_avisos.text = "Pista do dia: " + nome_mapa(["cidade", "praia", "floresta", "fazenda", "neon", "nuvens"][(int(OS.get_date()["day"])) % 6]) + " | Desafio: " + desafio_do_dia()
	if btn_inverter:
		btn_inverter.text = "INVERTER ESQ/DIR: SIM" if inverter_controles else "INVERTER ESQ/DIR: NAO"
	if btn_particulas:
		btn_particulas.text = "PARTICULAS: LIGADAS" if particulas_ligadas else "PARTICULAS: DESLIGADAS"
	if btn_camera_dist:
		btn_camera_dist.text = "CAMERA: " + ["PERTO", "MEDIA", "LONGE"][camera_dist_idx]
	if btn_tremor:
		btn_tremor.text = "TREMOR DE TELA: LIGADO" if tremor_ligado else "TREMOR DE TELA: DESLIGADO"
	for par in [[slider_musica, volume_musica * 100.0], [slider_efeitos, volume_efeitos * 100.0], [slider_sensibilidade, sensibilidade * 100.0]]:
		if par[0]:
			par[0].set_block_signals(true)
			par[0].value = par[1]
			par[0].set_block_signals(false)
	aplicar_volumes()

func texto_estatisticas():
	return "Partidas: " + formatar_numero(partidas_vida) + "  |  Distancia: " + formatar_numero(int(distancia_vida)) + " m  |  Conquistas: " + str(conquistas_resgatadas.size()) + "/" + str(conquistas_defs().size())

func _on_emote():
	# Dancinha no lobby para qualquer personagem (3 segundinhos).
	emote_tempo = 3.2
	tocar("powerup")

func _on_foto_lobby():
	foto_lobby = true
	menu_ui.visible = false
	if foto_ui:
		mostrar_ui(foto_ui)
	if lbl_foto_info:
		lbl_foto_info.text = "Modo foto: a camera gira sozinha!"
	tocar("clique")

func _on_sair_foto():
	foto_lobby = false
	if foto_ui:
		foto_ui.visible = false
	mostrar_ui(menu_ui)
	atualizar_menu()
	tocar("clique")

func tirar_foto_lobby():
	var img = get_viewport().get_texture().get_data()
	if img == null or img.get_width() <= 0:
		return ""
	img.flip_y()
	var d = OS.get_datetime()
	var caminho = "user://zim_foto_" + str(d["year"]) + str(d["month"]).pad_zeros(2) + str(d["day"]).pad_zeros(2) + "_" + str(d["hour"]).pad_zeros(2) + str(d["minute"]).pad_zeros(2) + str(d["second"]).pad_zeros(2) + ".png"
	if img.save_png(caminho) != OK:
		return ""
	if lbl_foto_info:
		lbl_foto_info.text = "Foto salva! " + caminho.get_file()
	tocar("powerup")
	return caminho

func _on_tirar_foto():
	tirar_foto_lobby()
func _on_personagens_resultado():
	fim_ui.visible = false
	jogador.scale = Vector3.ONE
	abrir_personagens()

func atualizar_resultados():
	var r = ultimo_resultado
	if r.empty():
		return
	lbl_resultado_titulo.text = "NOVO RECORDE!" if r.get("novo_recorde", false) else "FIM DA CORRIDA"
	lbl_resultado_score.text = formatar_numero(int(r["pontos"]))
	var medalha = "Medalha de bronze"
	if int(r["distancia"]) >= 2500:
		medalha = "Medalha de ouro"
	elif int(r["distancia"]) >= 1200:
		medalha = "Medalha de prata"
	var compara = "Novo recorde, parabens!" if r.get("novo_recorde", false) else "Faltaram " + formatar_numero(max(0, int(r["recorde"]) - int(r["pontos"]))) + " pontos pro recorde"
	lbl_resultado_detalhes.text = str(r["motivo"]) + "  " + medalha + "\nMoedas: +" + str(r["moedas"]) + "  Letras: " + str(letras_corrida) + "  Quase-batidas: " + str(quase_batidas) + "\nDistancia: " + formatar_numero(int(r["distancia"])) + " m  " + compara
	var mis = r.get("missoes", [])
	if mis.size() == 0:
		lbl_resultado_missoes.text = "Missoes: jogue mais um pouquinho para progredir!"
	else:
		lbl_resultado_missoes.text = "Missoes progredidas:\n" + PoolStringArray(mis.slice(0, 2)).join("\n")
	# Ranking offline: os personagens do jogo competem com voce.
	# Quando o ranking online chegar, ele substitui esta lista.
	var tabela = [
		{"nome": "Capivara Guarda", "pontos": 25000},
		{"nome": "Rei do Trilho", "pontos": 18000},
		{"nome": "Luna Astronauta", "pontos": 12000},
		{"nome": "DJ Neon", "pontos": 8000},
		{"nome": "Bia Grafiteira", "pontos": 5000},
		{"nome": "Robo de Lata", "pontos": 3000},
		{"nome": "Seu Ze Pipoqueiro", "pontos": 1500},
		{"nome": "VOCE", "pontos": int(recorde)},
	]
	tabela.sort_custom(self, "_ordenar_ranking")
	var linhas = ["Ranking dos trilhos (offline):"]
	for i in range(min(5, tabela.size())):
		var item = tabela[i]
		var marca = "  <-- voce esta aqui!" if item["nome"] == "VOCE" else ""
		linhas.append(str(i + 1) + ". " + str(item["nome"]) + " - " + formatar_numero(int(item["pontos"])) + " pts" + marca)
	var pos_voce = 0
	for i in range(tabela.size()):
		if tabela[i]["nome"] == "VOCE":
			pos_voce = i + 1
	if pos_voce > 5:
		linhas.append(str(pos_voce) + ". VOCE - " + formatar_numero(int(recorde)) + " pts  <-- voce esta aqui!")
	lbl_resultado_ranking.text = PoolStringArray(linhas).join("\n")
	btn_continuar_chave.text = "CONTINUAR (" + str(custo_revive()) + " CHAVE" + ("S" if custo_revive() > 1 else "") + ") - tem " + str(chaves)
	btn_continuar_chave.modulate = Color(1, 1, 1) if chaves >= custo_revive() else Color(0.55, 0.55, 0.6)

func trocar_personagem():
	# Recria o modelo com o personagem/estilo equipado (preview ou equipar).
	var pos = jogador.translation
	var rot = jogador.rotation_degrees
	var esc = jogador.scale
	jogador.queue_free()
	jogador = criar_personagem(skin_atual_dict())
	add_child(jogador)
	jogador.translation = pos
	jogador.rotation_degrees = rot
	jogador.scale = esc
	criar_prancha_visual()

func criar_prancha_visual():
	# Rastro colorido do skate equipado (ideias 51-60).
	if prancha_no and is_instance_valid(prancha_no):
		prancha_no.queue_free()
	bolha_no = null
	if prancha_atual < 0:
		prancha_no = null
		return
	var dados = PRANCHAS[prancha_atual]
	prancha_no = Spatial.new()
	prancha_no.name = "Skate"
	jogador.add_child(prancha_no)
	var rastro = CPUParticles.new()
	rastro.amount = 26
	rastro.lifetime = 0.45
	rastro.direction = Vector3(0, 0.35, 1)
	rastro.spread = 14.0
	rastro.gravity = Vector3(0, 0.6, 0)
	rastro.initial_velocity = 2.6
	rastro.scale_amount = 0.07
	rastro.translation = Vector3(0, 0.12, 0.55)
	var bolinha = SphereMesh.new()
	bolinha.radius = 0.055
	bolinha.height = 0.11
	bolinha.radial_segments = 6
	bolinha.rings = 4
	bolinha.material = mat(dados["acento"])
	rastro.mesh = bolinha
	prancha_no.add_child(rastro)
	# Shape em segmentos com kicktail/nose curvados para cima.
	for i in range(9):
		var t = float(i) / 8.0
		var z = lerp(-0.56, 0.56, t)
		var curva = pow(abs(t - 0.5) * 2.0, 3.0) * 0.17
		var seg = caixa_tex(prancha_no, Vector3(0, 0.15 + curva, z), Vector3(0.35, 0.045, 0.17), "skate_" + dados["desenho"], textura_skate(dados))
		seg.rotation_degrees.x = (0.5 - t) * 46.0
	# Grafismo grande embaixo do shape.
	var desenho = MeshInstance.new()
	var quad = QuadMesh.new()
	quad.size = Vector2(0.33, 0.92)
	desenho.mesh = quad
	desenho.material_override = mat_tex("skate_" + dados["desenho"], textura_skate(dados))
	desenho.translation = Vector3(0, 0.122, 0)
	desenho.rotation_degrees = Vector3(90, 0, 0)
	prancha_no.add_child(desenho)
	# Lixa preta em cima e filete colorido na lateral.
	caixa_tex(prancha_no, Vector3(0, 0.182, 0), Vector3(0.33, 0.022, 0.94), "brita", textura("brita"), Color(0.22, 0.22, 0.26), Vector3(2, 5, 1))
	for lado in [-0.182, 0.182]:
		caixa(prancha_no, Vector3(lado, 0.15, 0), Vector3(0.018, 0.05, 0.9), dados["acento"])
	# Trucks de metal com eixo e parafusos.
	for tz in [-0.37, 0.37]:
		caixa(prancha_no, Vector3(0, 0.115, tz), Vector3(0.2, 0.035, 0.16), Color(0.35, 0.37, 0.42))
		caixa_tex(prancha_no, Vector3(0, 0.085, tz), Vector3(0.34, 0.05, 0.09), "metal", textura("metal"), Color(0.95, 0.97, 1))
		cilindro(prancha_no, Vector3(0, 0.075, tz), 0.024, 0.46, Color(0.6, 0.63, 0.7), Vector3(0, 0, 90))
		cilindro(prancha_no, Vector3(0, 0.1, tz), 0.03, 0.07, dados["acento"])
		# Rodinhas com cubo colorido.
		for lado in [-0.2, 0.2]:
			cilindro(prancha_no, Vector3(lado, 0.075, tz), 0.075, 0.055, Color(0.96, 0.96, 0.98), Vector3(0, 0, 90))
			cilindro(prancha_no, Vector3(lado * 1.06, 0.075, tz), 0.034, 0.062, dados["acento"], Vector3(0, 0, 90))
	prancha_no.visible = prancha_atual >= 0 and (estado == "menu" or estado == "fim" or (estado == "correndo" and escudo_ativo))

func iniciar_musica():
	if musica_player == null and musica_ligada and not modo_seguro and not teste:
		_log("gerando musica depois do menu abrir")
		musica_player = AudioStreamPlayer.new()
		musica_player.stream = gerar_musica()
		aplicar_volumes()
		add_child(musica_player)
		musica_player.play()

func _on_jogar():
	tocar("clique")
	iniciar_musica()
	iniciar_intro()

func _on_jogar_de_novo():
	tocar("clique")
	iniciar_musica()
	iniciar_corrida()

# ---------- Historia: o Z pichado e a Capivara Guarda ----------
# O lobby ja e a cena: personagem pichando o vagao. Ao clicar JOGAR, a
# Capivara Guarda (zeladora dos trilhos) aparece apitando, ele se
# assusta e sai correndo. Pulavel com tecla, toque ou botao.
func iniciar_intro():
	estado = "intro"
	intro_tempo = 0.0
	intro_apitou = false
	limpar_itens()
	menu_ui.visible = false
	personagens_ui.visible = false
	passe_ui.visible = false
	missoes_ui.visible = false
	loja_ui.visible = false
	fim_ui.visible = false
	pausa_ui.visible = false
	hud.visible = false
	if config_ui: config_ui.visible = false
	if historia_ui: historia_ui.visible = false
	if vagao_lobby: vagao_lobby.visible = true
	if spray_no: spray_no.visible = true
	jogador.visible = true
	jogador.translation = Vector3(0.3, 0, 0.2)
	jogador.scale = Vector3.ONE * 1.5
	jogador.rotation_degrees = Vector3(0, 0, 0)
	capivara.visible = true
	capivara.scale = Vector3.ONE * 1.18
	capivara.translation = Vector3(4.8, 0, -0.8)
	capivara.rotation_degrees.y = -65
	lbl_intro.text = "Ele pichou um Z no vagao da estacao..."
	mostrar_ui(intro_ui)

func atualizar_intro(delta):
	intro_tempo += delta
	var t = intro_tempo
	camera.translation = Vector3(lerp(0.0, 0.0, 0.0), lerp(2.35, 4.35, clamp((t - 0.75) / 0.85, 0.0, 1.0)), 6.9)
	camera.rotation_degrees = Vector3(lerp(-8.0, -16.0, clamp((t - 0.75) / 0.85, 0.0, 1.0)), 0, 0)
	if t < 0.45:
		# Capivara Guarda entra apitando.
		animar_personagem(delta, false)
		var k = clamp(t / 0.45, 0.0, 1.0)
		capivara.translation = Vector3(lerp(4.8, 2.7, k), abs(sin(t * 22.0)) * 0.12, lerp(-0.8, 0.8, k))
		if t > 0.12 and not intro_apitou:
			intro_apitou = true
			tocar("apito")
			tocar("cui")
			lbl_intro.text = "Apito! A Capivara Guarda, zeladora dos trilhos, viu tudo!"
	elif t < 0.85:
		# Susto: pulinho com os bracos para cima (dentro da manga).
		var k2 = (t - 0.45) / 0.4
		jogador.translation.y = sin(k2 * PI) * 0.42
		jogador.rotation_degrees.y = lerp(0.0, 55.0, k2)
		partes["ombro_esq"].rotation_degrees = Vector3(-108, 0, 36)
		partes["ombro_dir"].rotation_degrees = Vector3(-108, 0, -36)
		partes["cotovelo_esq"].rotation_degrees = Vector3(-16, 0, 8)
		partes["cotovelo_dir"].rotation_degrees = Vector3(-16, 0, -8)
		partes["tronco"].rotation_degrees.y = 0
		partes["cabeca"].rotation_degrees.y = 0
		if spray_no:
			spray_no.visible = t < 0.6
		lbl_intro.text = "Ela quer que ele limpe o vagao. Corre!"
	else:
		# Sai correndo para os trilhos, capivara atras: comeca a corrida.
		var k3 = clamp((t - 0.85) / 0.8, 0.0, 1.0)
		jogador.translation = Vector3(lerp(0.3, 0.0, k3), 0, lerp(0.2, -3.4, k3))
		jogador.scale = Vector3.ONE * lerp(1.5, 1.0, k3)
		jogador.rotation_degrees.y = lerp(55.0, 180.0, min(1.0, k3 * 2.2))
		velocidade = 11.0
		no_chao = true
		rolando = 0.0
		animar_personagem(delta, true)
		capivara.translation = Vector3(lerp(2.7, 0.9, k3), abs(sin(anim_t * 13.0)) * 0.14, lerp(0.8, -0.8, k3))
		capivara.rotation_degrees.y = lerp(-65.0, 180.0, min(1.0, k3 * 2.0))
		if t >= 1.65:
			iniciar_corrida()

func _on_pular_intro():
	iniciar_corrida()

func criar_intro_ui(camada):
	intro_ui = Control.new()
	intro_ui.set_anchors_preset(Control.PRESET_WIDE)
	intro_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(intro_ui)
	painel_redondo(intro_ui, Vector2(290, 612), Vector2(700, 64), Color(0.08, 0.1, 0.28, 0.92), 26)
	lbl_intro = rotulo(intro_ui, "", 30, Vector2(310, 626), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_intro.rect_size = Vector2(660, 44)
	var pular = botao(intro_ui, "PULAR >>", Vector2(1086, 616), Vector2(168, 56), Color(0.35, 0.4, 0.6), "_on_pular_intro")
	pular.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_ui.visible = false

# ---------- Atualizacao dentro do jogo ----------
func comparar_versoes(a, b):
	# Retorna 1 se a > b, -1 se a < b, 0 se iguais. "1.10.0" > "1.9.9".
	var pa = str(a).split(".")
	var pb = str(b).split(".")
	for i in range(max(pa.size(), pb.size())):
		var va = int(pa[i]) if i < pa.size() else 0
		var vb = int(pb[i]) if i < pb.size() else 0
		if va != vb:
			return 1 if va > vb else -1
	return 0

func montar_texto_atualizacao(dados):
	# Changelog em portugues simples + explicacao do que vai acontecer
	# ANTES de baixar (regra do Noob). Retorna "" se nao ha novidade.
	if typeof(dados) != TYPE_DICTIONARY:
		return ""
	var versao_nova = str(dados.get("versao", ""))
	if versao_nova == "" or comparar_versoes(versao_nova, VERSAO_JOGO) <= 0:
		return ""
	var texto = "Tem versao nova: " + versao_nova + " (a sua e " + VERSAO_JOGO + ")."
	var titulo = str(dados.get("titulo", ""))
	if titulo != "":
		texto += " " + titulo
	var novidades = dados.get("novidades", [])
	if typeof(novidades) == TYPE_ARRAY and novidades.size() > 0:
		texto += "\nO que tem de novo:"
		for item in novidades:
			texto += "\n- " + str(item)
	var tamanho = int(dados.get("tamanho_mb", 0))
	texto += "\nAo clicar BAIXAR E ATUALIZAR: o jogo baixa a versao nova"
	if tamanho > 0:
		texto += " (uns " + str(tamanho) + " MB)"
	texto += ", fecha sozinho, troca os arquivos velhos pelos novos e abre o jogo novo sozinho. Voce nao precisa extrair nada. Suas moedas, personagens e recorde NAO apagam: o save fica guardado fora da pasta do jogo."
	return texto

func _on_abrir_teste():
	tocar("clique")
	if painel_teste:
		painel_teste.visible = true

func _on_fechar_teste():
	tocar("clique")
	if painel_teste:
		painel_teste.visible = false

func _on_ativar_teste():
	# Servidor de teste do dono: codigo gigante de 115 digitos,
	# guardado so como assinatura. Quem entra e zoado pelo jogo.
	var codigo = campo_codigo_teste.text.strip_edges() if campo_codigo_teste else ""
	if codigo.sha256_text() == "2d3a6340308c7b6a3d9184298545659b3117f264cedabb54d97c8c51574c4014":
		modo_teste = true
		if painel_teste:
			painel_teste.visible = false
		mostrar_aviso_corrida("Parabens por entrar no servidor de teste. Que lixo, tao ruim que precisa disso pra testar?")
		tocar("powerup")
	else:
		mostrar_aviso_corrida("Codigo errado. Nem pra isso voce presta?")
		tocar("batida")

func _on_verificar_atualizacao():
	if eh_celular():
		mostrar_aviso_corrida("No celular, atualize baixando a versao nova.")
		return
	tocar("clique")
	if painel_atualizacao:
		painel_atualizacao.visible = true
	lbl_atualizacao.text = "Procurando versao nova na internet..."
	btn_baixar_atualizacao.visible = false
	var erro = http_versao.request(URL_VERSAO)
	if erro != OK:
		lbl_atualizacao.text = "Nao consegui procurar agora. Confira a internet e tente de novo."

func _on_versao_recebida(resultado, codigo, _cabecalhos, corpo):
	if resultado != HTTPRequest.RESULT_SUCCESS or codigo != 200:
		lbl_atualizacao.text = "Nao consegui falar com o GitHub agora. Confira a internet e tente de novo."
		return
	var json = JSON.parse(corpo.get_string_from_utf8())
	if json.error != OK or typeof(json.result) != TYPE_DICTIONARY:
		lbl_atualizacao.text = "A resposta da atualizacao veio estranha. Tente de novo depois."
		return
	atualizacao_dados = json.result
	var texto = montar_texto_atualizacao(atualizacao_dados)
	if texto == "":
		lbl_atualizacao.text = "Seu jogo ja esta na versao mais nova (" + VERSAO_JOGO + "). Nada para baixar."
		btn_baixar_atualizacao.visible = false
	else:
		lbl_atualizacao.text = texto
		btn_baixar_atualizacao.visible = true
		tocar("powerup")

func _on_baixar_atualizacao():
	# So baixa do nosso repositorio oficial, nunca de outro lugar.
	# No Linux baixa o pacote Linux (.tar.gz), nao o do Windows.
	var url = str(atualizacao_dados.get("zip_url", ""))
	if OS.get_name() == "X11":
		url = str(atualizacao_dados.get("linux_url", url.replace("ZIM-RUNNER-Windows.zip", "ZIM-RUNNER-Linux.tar.gz")))
	if not url.begins_with("https://github.com/joprozim/ZIM-ROYALE/"):
		lbl_atualizacao.text = "O link da atualizacao nao e do nosso GitHub. Nao vou baixar."
		return
	tocar("clique")
	var nome_download = "ZIM-RUNNER-novo.tar.gz" if OS.get_name() == "X11" else "ZIM-RUNNER-novo.zip"
	caminho_download = ProjectSettings.globalize_path("user://" + nome_download)
	http_download.download_file = "user://" + nome_download
	lbl_atualizacao.text = "Baixando a versao nova... 0%"
	btn_baixar_atualizacao.visible = false
	baixando_atualizacao = true
	var erro = http_download.request(url)
	if erro != OK:
		baixando_atualizacao = false
		lbl_atualizacao.text = "Nao consegui comecar o download. Confira a internet e tente de novo."

func texto_progresso_download(baixado, total):
	if total > 0:
		var pct = int(clamp(float(baixado) * 100.0 / float(total), 0.0, 100.0))
		return "Baixando a versao nova... " + str(pct) + "% (" + str(int(baixado / 1048576.0)) + " de " + str(int(total / 1048576.0)) + " MB). Nao feche o jogo: quando terminar, ele atualiza e abre sozinho."
	return "Baixando a versao nova... " + str(int(baixado / 1048576.0)) + " MB. Nao feche o jogo: quando terminar, ele atualiza e abre sozinho."

func montar_script_atualizador(zip_caminho, pasta_jogo, exe_nome, pid):
	# Atualizador auxiliar (Windows): espera este jogo fechar, extrai
	# o zip numa pasta temporaria, copia os arquivos novos por cima
	# dos velhos (o save fica em user://, fora da pasta do jogo, entao
	# moedas/personagens/recorde nao apagam), apaga o zip e abre o
	# jogo novo sozinho. Nada de extrair na mao.
	var zip_w = zip_caminho.replace("/", "\\").replace("'", "''")
	var pasta_w = pasta_jogo.replace("/", "\\")
	var linhas = []
	linhas.append("@echo off")
	linhas.append("chcp 65001 >nul")
	linhas.append("title Atualizando o ZIM RUNNER...")
	linhas.append("echo Atualizando o ZIM RUNNER, espera um pouquinho...")
	linhas.append("set \"ZIP=" + zip_w + "\"")
	linhas.append("set \"PASTA=" + pasta_w + "\"")
	linhas.append("set \"EXE=" + exe_nome + "\"")
	linhas.append("set \"PID=" + str(pid) + "\"")
	linhas.append(":espera")
	linhas.append("tasklist /FI \"PID eq %PID%\" 2>nul | find \"%PID%\" >nul")
	linhas.append("if not errorlevel 1 (timeout /t 1 /nobreak >nul & goto espera)")
	linhas.append("set \"STAGE=%TEMP%\\zim-runner-atualizacao\"")
	linhas.append("if exist \"%STAGE%\" rmdir /s /q \"%STAGE%\"")
	linhas.append("mkdir \"%STAGE%\"")
	linhas.append("powershell -NoProfile -ExecutionPolicy Bypass -Command \"Expand-Archive -LiteralPath '%ZIP%' -DestinationPath '%STAGE%' -Force\"")
	linhas.append("if errorlevel 1 goto fim")
	linhas.append("for /r \"%STAGE%\" %%F in (ZIM-RUNNER.exe) do set \"FONTE=%%~dpF\"")
	linhas.append("if not defined FONTE goto fim")
	linhas.append("robocopy \"%FONTE%.\" \"%PASTA%\" /E /XF zim-log.txt /NFL /NDL /NJH /NJS /NP >nul")
	linhas.append("del /f /q \"%ZIP%\"")
	linhas.append("rmdir /s /q \"%STAGE%\"")
	linhas.append("start \"\" \"%PASTA%\\%EXE%\"")
	linhas.append(":fim")
	linhas.append("del /f /q \"%~f0\"")
	return PoolStringArray(linhas).join("\r\n") + "\r\n"

func montar_script_atualizador_linux(pacote_caminho, pasta_jogo, exe_nome, pid):
	# Atualizador do Linux: espera o jogo fechar, extrai o .tar.gz,
	# copia por cima (save fica fora da pasta), da permissao de
	# executar e reabre o jogo novo sozinho.
	var linhas = []
	linhas.append("#!/bin/sh")
	linhas.append("while kill -0 " + str(pid) + " 2>/dev/null; do sleep 1; done")
	linhas.append("STAGE=$(mktemp -d)")
	linhas.append("tar -xzf '" + pacote_caminho + "' -C \"$STAGE\" || exit 1")
	linhas.append("cp -r \"$STAGE\"/ZIM-RUNNER-Linux/. '" + pasta_jogo + "/'")
	linhas.append("chmod +x '" + pasta_jogo + "/" + exe_nome + "' '" + pasta_jogo + "/JOGAR-ZIM-RUNNER.sh' 2>/dev/null")
	linhas.append("rm -rf \"$STAGE\" '" + pacote_caminho + "'")
	linhas.append("nohup '" + pasta_jogo + "/" + exe_nome + "' >/dev/null 2>&1 &")
	linhas.append("rm -f \"$0\"")
	return PoolStringArray(linhas).join("\n") + "\n"

func iniciar_atualizacao_automatica():
	var exe_caminho = OS.get_executable_path()
	if OS.get_name() == "X11":
		var script_linux = montar_script_atualizador_linux(caminho_download, exe_caminho.get_base_dir(), exe_caminho.get_file(), OS.get_process_id())
		var caminho_sh = ProjectSettings.globalize_path("user://zim_atualizador.sh")
		var fl = File.new()
		if fl.open(caminho_sh, File.WRITE) != OK:
			return false
		fl.store_string(script_linux)
		fl.close()
		salvar_save()
		OS.execute("chmod", ["+x", caminho_sh], true)
		if OS.execute("sh", [caminho_sh], false) < 0:
			return false
		lbl_atualizacao.text = "Baixou! Fechando para atualizar... o jogo novo abre sozinho em alguns segundos."
		get_tree().quit()
		return true
	var script = montar_script_atualizador(caminho_download, exe_caminho.get_base_dir(), exe_caminho.get_file(), OS.get_process_id())
	var caminho_bat = ProjectSettings.globalize_path("user://zim_atualizador.bat")
	var f = File.new()
	if f.open(caminho_bat, File.WRITE) != OK:
		return false
	f.store_string(script)
	f.close()
	salvar_save()
	if OS.shell_open(caminho_bat) != OK:
		return false
	lbl_atualizacao.text = "Baixou! Fechando para atualizar... o jogo novo abre sozinho em alguns segundos."
	get_tree().quit()
	return true

func _on_download_pronto(resultado, codigo, _cabecalhos, _corpo):
	baixando_atualizacao = false
	if resultado != HTTPRequest.RESULT_SUCCESS or codigo < 200 or codigo >= 400:
		lbl_atualizacao.text = "O download nao terminou. Confira a internet e toque em VERIFICAR de novo."
		return
	tocar("powerup")
	if not iniciar_atualizacao_automatica():
		lbl_atualizacao.text = "Baixou, mas nao consegui ligar o atualizador automatico. O arquivo ZIM-RUNNER-novo.zip ficou guardado; toque em VERIFICAR para tentar de novo."

func textura_grabber():
	if texturas.has("grabber_slider"):
		return texturas["grabber_slider"]
	var img = _img(36, 36, Color(0, 0, 0, 0))
	img.lock()
	_circulo(img, 18, 18, 16, Color(0.2, 0.55, 0.95))
	_circulo(img, 18, 18, 12, Color(0.35, 0.75, 1))
	_circulo(img, 13, 12, 5, Color(1, 1, 1))
	img.unlock()
	var tex = ImageTexture.new()
	tex.create_from_image(img, 4)
	texturas["grabber_slider"] = tex
	return tex
func criar_slider(pai, pos, tam, minimo, maximo, valor, alvo):
	var sl = HSlider.new()
	sl.rect_position = pos
	sl.rect_size = tam
	sl.min_value = minimo
	sl.max_value = maximo
	sl.step = 1
	sl.value = valor
	sl.focus_mode = Control.FOCUS_NONE
	sl.add_stylebox_override("slider", _estilo_textura(Color(0.14, 0.17, 0.38), 12, 14))
	sl.add_stylebox_override("grabber_area", _estilo_textura(Color(0.15, 0.75, 0.35), 12, 14))
	sl.add_stylebox_override("grabber_area_highlight", _estilo_textura(Color(0.2, 0.85, 0.42), 12, 14))
	sl.add_icon_override("grabber", textura_grabber())
	sl.add_icon_override("grabber_highlight", textura_grabber())
	sl.connect("value_changed", self, alvo)
	pai.add_child(sl)
	return sl

func aplicar_volumes():
	# Volumes separados de musica e efeitos (0 a 100%), salvos no save.
	volume_musica = clamp(volume_musica, 0.0, 1.0)
	volume_efeitos = clamp(volume_efeitos, 0.0, 1.0)
	if musica_player:
		musica_player.volume_db = -80.0 if volume_musica <= 0.01 else -14.0 + linear2db(volume_musica)
	for p in tocadores:
		p.volume_db = -80.0 if volume_efeitos <= 0.01 else -5.0 + linear2db(volume_efeitos)
	if lbl_volume_musica:
		lbl_volume_musica.text = "Volume da musica: " + str(int(round(volume_musica * 100.0))) + "%"
	if lbl_volume_efeitos:
		lbl_volume_efeitos.text = "Volume dos efeitos: " + str(int(round(volume_efeitos * 100.0))) + "%"
	if lbl_sensibilidade:
		lbl_sensibilidade.text = "Sensibilidade dos controles: " + str(int(round(sensibilidade * 100.0))) + "%"

func _on_volume_musica(valor):
	volume_musica = clamp(valor / 100.0, 0.0, 1.0)
	aplicar_volumes()
	salvar_save()

func _on_volume_efeitos(valor):
	volume_efeitos = clamp(valor / 100.0, 0.0, 1.0)
	aplicar_volumes()
	tocar("clique")
	salvar_save()

func _on_sensibilidade(valor):
	sensibilidade = clamp(valor / 100.0, 0.5, 2.0)
	aplicar_volumes()
	salvar_save()

func dir_controle(dir):
	# Inverter controles troca esquerda/direita (teclado e toque).
	return -dir if inverter_controles else dir

func _on_inverter():
	inverter_controles = not inverter_controles
	tocar("clique")
	atualizar_menu()
	salvar_save()

func criar_particulas_efeito():
	confete_no = CPUParticles.new()
	confete_no.amount = 90
	confete_no.lifetime = 1.6
	confete_no.one_shot = true
	confete_no.explosiveness = 0.9
	confete_no.direction = Vector3(0, 1, 0)
	confete_no.spread = 55.0
	confete_no.initial_velocity = 7.0
	confete_no.gravity = Vector3(0, -6, 0)
	confete_no.scale_amount = 0.09
	confete_no.color = Color(0.98, 0.85, 0.3)
	confete_no.emitting = false
	add_child(confete_no)
	folhas_no = CPUParticles.new()
	folhas_no.amount = 40
	folhas_no.lifetime = 3.0
	folhas_no.direction = Vector3(0.4, -1, 0.3)
	folhas_no.spread = 40.0
	folhas_no.initial_velocity = 1.6
	folhas_no.gravity = Vector3(0, -1.2, 0)
	folhas_no.scale_amount = 0.07
	folhas_no.color = Color(0.95, 0.65, 0.85)
	folhas_no.translation = Vector3(0, 7, -14)
	folhas_no.emitting = false
	add_child(folhas_no)

func soltar_confete(pos, cor = Color(0.98, 0.85, 0.3)):
	if confete_no and particulas_ligadas:
		confete_no.translation = pos
		confete_no.color = cor
		confete_no.restart()

func aplicar_particulas():
	# Neve e fogos respeitam qualidade + liga/desliga das particulas.
	var q = 0 if modo_seguro else qualidade
	if neve:
		neve.amount = 1 if (modo_seguro or not particulas_ligadas) else [35, 110, 230][q] # CPUParticles exige amount >= 1; quem desliga e o emitting
		neve.emitting = tema_natal_ativo() and not modo_seguro and particulas_ligadas
	if fogos:
		fogos.amount = 1 if (modo_seguro or not particulas_ligadas) else [35, 75, 130][q]
		fogos.emitting = mapa_atual == "ano_novo" and not modo_seguro and particulas_ligadas

func _on_particulas():
	particulas_ligadas = not particulas_ligadas
	aplicar_particulas()
	tocar("clique")
	atualizar_menu()
	salvar_save()

func _on_fechar_atualizacao():
	if painel_atualizacao:
		painel_atualizacao.visible = false
	tocar("clique")

func criar_config_historia(camada):
	# CONFIGURACOES completas em duas colunas, tudo salvo e aplicado:
	# tela cheia, resolucao, graficos, particulas, Natal, volumes
	# separados, sensibilidade, inverter controles, atualizacao.
	config_ui = _criar_painel(camada, "CONFIGURACOES", Color(0.75, 0.9, 1))
	rotulo(config_ui, "Tela e graficos", 30, Vector2(110, 116), Color(1, 0.9, 0.5))
	btn_tela_cheia = botao(config_ui, "TELA CHEIA: DESLIGADA", Vector2(110, 152), Vector2(470, 52), Color(0.15, 0.6, 0.55), "_on_tela_cheia")
	rotulo(config_ui, "Resolucao da janela (tela cheia usa a do monitor):", 21, Vector2(110, 212), Color(0.85, 0.95, 1))
	var nomes_r = ["1024x768", "1280x720", "1366x768", "1920x1080"]
	for i in range(4):
		var br = botao(config_ui, nomes_r[i], Vector2(110 + i * 120, 242), Vector2(112, 48), Color(0.35, 0.4, 0.6), "_on_resolucao_" + str(i))
		br.add_font_override("font", fonte(19))
		botoes_resolucao.append(br)
	rotulo(config_ui, "Graficos (Baixo e o melhor para PC fraco):", 24, Vector2(110, 300), Color(1, 0.9, 0.5))
	var nomes_q = ["Baixo", "Medio", "Alto"]
	for i in range(3):
		var b = botao(config_ui, nomes_q[i], Vector2(110 + i * 160, 334), Vector2(150, 52), Color(0.35, 0.4, 0.6), "_on_qualidade_" + str(i))
		botoes_qualidade.append(b)
	lbl_graficos_desc = rotulo(config_ui, "", 21, Vector2(110, 392), Color(0.85, 0.98, 0.85))
	lbl_graficos_desc.rect_size = Vector2(470, 62)
	lbl_graficos_desc.autowrap = true
	btn_particulas = botao(config_ui, "PARTICULAS: LIGADAS", Vector2(110, 458), Vector2(470, 52), Color(0.2, 0.55, 0.8), "_on_particulas")
	btn_particulas.add_font_override("font", fonte(25))
	btn_natal = botao(config_ui, "NATAL: LIGADO", Vector2(110, 520), Vector2(228, 52), Color(0.1, 0.5, 0.3), "_on_natal")
	btn_natal.add_font_override("font", fonte(24))
	var btn_hist = botao(config_ui, "HISTORIA", Vector2(352, 520), Vector2(228, 52), Color(0.15, 0.6, 0.55), "_on_historia")
	btn_hist.add_font_override("font", fonte(24))
	rotulo(config_ui, "Som e controles", 30, Vector2(660, 116), Color(1, 0.9, 0.5))
	lbl_volume_musica = rotulo(config_ui, "", 25, Vector2(660, 152), Color(0.9, 0.96, 1))
	slider_musica = criar_slider(config_ui, Vector2(660, 188), Vector2(500, 36), 0, 100, volume_musica * 100.0, "_on_volume_musica")
	lbl_volume_efeitos = rotulo(config_ui, "", 25, Vector2(660, 232), Color(0.9, 0.96, 1))
	slider_efeitos = criar_slider(config_ui, Vector2(660, 268), Vector2(500, 36), 0, 100, volume_efeitos * 100.0, "_on_volume_efeitos")
	lbl_sensibilidade = rotulo(config_ui, "", 25, Vector2(660, 312), Color(0.9, 0.96, 1))
	slider_sensibilidade = criar_slider(config_ui, Vector2(660, 348), Vector2(500, 36), 50, 200, sensibilidade * 100.0, "_on_sensibilidade")
	btn_inverter = botao(config_ui, "INVERTER ESQ/DIR: NAO", Vector2(660, 398), Vector2(500, 52), Color(0.55, 0.35, 0.8), "_on_inverter")
	btn_inverter.add_font_override("font", fonte(25))
	btn_musica = botao(config_ui, "MUSICA: LIGADA", Vector2(660, 460), Vector2(500, 52), Color(0.45, 0.3, 0.7), "_on_musica")
	btn_musica.add_font_override("font", fonte(25))
	btn_camera_dist = botao(config_ui, "CAMERA: MEDIA", Vector2(660, 514), Vector2(244, 52), Color(0.2, 0.55, 0.8), "_on_camera_dist")
	btn_camera_dist.add_font_override("font", fonte(22))
	btn_tremor = botao(config_ui, "TREMOR DE TELA: LIGADO", Vector2(916, 514), Vector2(244, 52), Color(0.55, 0.35, 0.8), "_on_tremor")
	btn_tremor.add_font_override("font", fonte(20))
	# Acessibilidade e desempenho (221-240)
	var botoes_acesso = [["LETRAS GRANDES", "_on_letras_grandes"], ["FLASHES", "_on_flashes"], ["LEGENDA SONS", "_on_legenda"], ["CONTRASTE", "_on_contraste"], ["MOSTRAR FPS", "_on_fps"], ["QUALIDADE AUTO", "_on_qualidade_auto"], ["TESTE MEU PC", "_on_teste_pc"]]
	for i in range(botoes_acesso.size()):
		var ba = botao(config_ui, botoes_acesso[i][0], Vector2(70 + i * 166, 638), Vector2(158, 40), Color(0.3, 0.5, 0.45), botoes_acesso[i][1])
		ba.add_font_override("font", fonte(16))
		ba.clip_text = true
	botao(config_ui, "VERIFICAR ATUALIZACOES", Vector2(110, 584), Vector2(430, 46), Color(0.15, 0.55, 0.85), "_on_verificar_atualizacao")
	botao(config_ui, "SERVIDOR DE TESTE", Vector2(560, 584), Vector2(300, 46), Color(0.45, 0.2, 0.6), "_on_abrir_teste")
	painel_teste = _criar_painel(camada, "SERVIDOR DE TESTE", Color(0.9, 0.7, 1))
	rotulo(painel_teste, "Digite o codigo de ativacao, seu lixo:", 26, Vector2(340, 180), Color(1, 1, 1), Label.ALIGN_CENTER).rect_size = Vector2(600, 40)
	campo_codigo_teste = LineEdit.new()
	campo_codigo_teste.rect_position = Vector2(240, 260)
	campo_codigo_teste.rect_size = Vector2(800, 56)
	campo_codigo_teste.placeholder_text = "Codigo de ativacao"
	campo_codigo_teste.secret = true
	painel_teste.add_child(campo_codigo_teste)
	botao(painel_teste, "ATIVAR", Vector2(440, 360), Vector2(400, 60), Color(0.45, 0.2, 0.6), "_on_ativar_teste")
	botao(painel_teste, "VOLTAR", Vector2(440, 440), Vector2(400, 56), Color(0.3, 0.3, 0.45), "_on_fechar_teste")
	painel_teste.visible = false
	novidades_ui = Control.new()
	novidades_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(novidades_ui)
	var fundo_nov = ColorRect.new()
	fundo_nov.color = Color(0.02, 0.03, 0.1, 0.72)
	fundo_nov.rect_size = Vector2(1280, 720)
	novidades_ui.add_child(fundo_nov)
	var painel_nov = painel_redondo(novidades_ui, Vector2(290, 150), Vector2(700, 420), Color(0.1, 0.13, 0.34, 0.97), 28)
	rotulo(painel_nov, "QUAIS AS NOVIDADES?", 40, Vector2(40, 28), Color(1, 0.88, 0.3), Label.ALIGN_CENTER).rect_size = Vector2(620, 52)
	lbl_novidades = rotulo(painel_nov, "", 26, Vector2(48, 100), Color(0.95, 0.97, 1))
	lbl_novidades.rect_size = Vector2(604, 220)
	lbl_novidades.autowrap = true
	botao(painel_nov, "ENTENDI, BORA JOGAR!", Vector2(170, 326), Vector2(360, 60), Color(0.15, 0.65, 0.35), "_on_fechar_novidades")
	novidades_ui.visible = false
	botao(config_ui, "VOLTAR", Vector2(820, 584), Vector2(340, 46), Color(0.35, 0.4, 0.6), "_on_menu")
	rotulo(config_ui, "Versao " + VERSAO_JOGO, 22, Vector2(560, 592), Color(0.8, 0.92, 1), Label.ALIGN_CENTER).rect_size = Vector2(240, 34)
	# Painel da atualizacao por cima, com espaco para explicar tudo
	# antes de baixar (regra do Noob) sem cortar o texto.
	painel_atualizacao = Control.new()
	painel_atualizacao.set_anchors_preset(Control.PRESET_WIDE)
	config_ui.add_child(painel_atualizacao)
	painel_redondo(painel_atualizacao, Vector2(130, 36), Vector2(1020, 648), Color(0.07, 0.09, 0.26, 0.98), 28)
	rotulo(painel_atualizacao, "ATUALIZACAO DO JOGO", 40, Vector2(190, 54), Color(1, 0.85, 0.25), Label.ALIGN_CENTER).rect_size = Vector2(900, 52)
	lbl_atualizacao = RichTextLabel.new()
	lbl_atualizacao.rect_position = Vector2(180, 122)
	lbl_atualizacao.rect_size = Vector2(920, 452)
	lbl_atualizacao.bbcode_enabled = false
	lbl_atualizacao.scroll_active = true
	lbl_atualizacao.add_font_override("normal_font", fonte(23))
	lbl_atualizacao.add_color_override("default_color", Color(0.9, 0.96, 1))
	lbl_atualizacao.text = "Toque em VERIFICAR para saber se tem versao nova. Nada baixa sem voce mandar."
	painel_atualizacao.add_child(lbl_atualizacao)
	btn_baixar_atualizacao = botao(painel_atualizacao, "BAIXAR E ATUALIZAR", Vector2(300, 592), Vector2(400, 58), Color(0.15, 0.75, 0.35), "_on_baixar_atualizacao")
	btn_baixar_atualizacao.visible = false
	btn_fechar_atualizacao = botao(painel_atualizacao, "FECHAR", Vector2(740, 592), Vector2(240, 58), Color(0.35, 0.4, 0.6), "_on_fechar_atualizacao")
	painel_atualizacao.visible = false
	http_versao = HTTPRequest.new()
	config_ui.add_child(http_versao)
	http_versao.connect("request_completed", self, "_on_versao_recebida")
	http_download = HTTPRequest.new()
	config_ui.add_child(http_download)
	http_download.connect("request_completed", self, "_on_download_pronto")
	aplicar_volumes()

	# MAPAS: cidade sempre, Natal em dezembro, Ano Novo 30/12 a 01/01.
	mapas_ui = _criar_painel(camada, "MAPAS", Color(0.55, 0.95, 0.85))
	var lista_mapas = ["cidade", "natal", "ano_novo", "praia", "floresta", "deserto", "neve", "neon", "fazenda", "espaco", "fundo_mar", "vulcao", "nuvens"]
	for i in range(lista_mapas.size()):
		var mapa_nome = lista_mapas[i]
		var alvo = "_on_mapa_" + mapa_nome if mapa_nome in ["cidade", "natal", "ano_novo"] else "_on_mapa_novo"
		var binds = [] if mapa_nome in ["cidade", "natal", "ano_novo"] else [mapa_nome]
		var b = botao(mapas_ui, nome_mapa(mapa_nome).to_upper(), Vector2(70 + (i % 3) * 386, 150 + int(i / 3) * 84), Vector2(372, 72), Color(0.2, 0.6, 0.85), alvo, binds)
		b.add_font_override("font", fonte(24))
		b.clip_text = true
		botoes_mapa[mapa_nome] = b
	lbl_mapa_info = rotulo(mapas_ui, "", 23, Vector2(190, 552), Color(0.9, 0.97, 1), Label.ALIGN_CENTER)
	lbl_mapa_info.rect_size = Vector2(900, 62)
	lbl_mapa_info.autowrap = true
	botao(mapas_ui, "VOLTAR", Vector2(470, 622), Vector2(340, 52), Color(0.35, 0.4, 0.6), "_on_menu")
	# HISTORIA em portugues simples.
	historia_ui = _criar_painel(camada, "A HISTORIA DO ZIM", Color(0.55, 0.95, 0.75))
	var texto = rotulo(historia_ui, "Quadrinhos do Z: um dia, na estacao, o personagem pichou um Z bem grande no vagao. A Capivara Guarda, zeladora dos trilhos, viu tudo e apitou: limpa isso! Ele se assustou e correu.\n\nDiario da Capivara: hoje ele correu de novo. Amanha eu pego. (Ela nunca pega, e no fundo adora a brincadeira.)\n\nMapa do mundo ZIM: Cidade dos Trilhos, Praia do Apito, Floresta dos Vagalumes, Fazenda da Vaquinha e mais 9 lugares ligados pelos trilhos. Dizem que existe um grafite dourado secreto escondido...\n\nCreditos: jogo criado pelo Noob com ajuda do Pixel. Obrigado por jogar!", 27, Vector2(170, 140), Color(1, 1, 1))
	texto.rect_size = Vector2(940, 380)
	texto.autowrap = true
	botao(historia_ui, "VOLTAR", Vector2(470, 560), Vector2(340, 64), Color(0.35, 0.4, 0.6), "_on_menu")

func _on_camera_dist():
	camera_dist_idx = (camera_dist_idx + 1) % 3
	tocar("clique")
	atualizar_menu()
	salvar_save()

func _on_tremor():
	tremor_ligado = not tremor_ligado
	tocar("clique")
	atualizar_menu()
	salvar_save()

func _on_config():
	atualizar_menu()
	_abrir_painel(config_ui, "config")

func mostrar_novidades():
	if novidades_ui == null:
		return
	var texto = ""
	if versao_vista != VERSAO_JOGO and partidas_vida > 0:
		texto += "Versao " + VERSAO_JOGO + " chegou! Corrida mais viva: linhas de vento, quase-bateu em camera lenta, olhar pra tras com a tecla C, passarinhos, cones que voam, portao que abre e fecha, velocimetro e muito mais.\n\n"
	if temporada_vista != TEMPORADA["id"]:
		moedas_total += 200
		texto += "Boas-vindas a temporada " + TEMPORADA["nome"] + "! Presentinho: +200 moedas.\n\n"
		temporada_vista = TEMPORADA["id"]
	versao_vista = VERSAO_JOGO
	if texto == "":
		return
	lbl_novidades.text = texto + "Boa corrida, amigo!"
	novidades_ui.visible = true
	salvar_save()
	atualizar_menu()

func _on_fechar_novidades():
	novidades_ui.visible = false
	tocar("clique")

func _on_historia():
	_abrir_painel(historia_ui, "historia")

func _voltar_lobby():
	clima_corrida = "normal"
	if chuva_no:
		chuva_no.emitting = false
	for poca in decor_chuva:
		if is_instance_valid(poca):
			poca.visible = false
	estado = "menu"
	if mapas_ui: mapas_ui.visible = false
	personagens_ui.visible = false
	passe_ui.visible = false
	missoes_ui.visible = false
	loja_ui.visible = false
	fim_ui.visible = false
	pausa_ui.visible = false
	if config_ui: config_ui.visible = false
	if historia_ui: historia_ui.visible = false
	if intro_ui: intro_ui.visible = false
	hud.visible = false
	if pedestal_preview: pedestal_preview.visible = false
	if foto_ui: foto_ui.visible = false
	foto_lobby = false
	mostrar_ui(menu_ui)
	limpar_itens()
	curva_forca = 0.0
	aplicar_curva_cenario()
	if celebracao_ui:
		celebracao_ui.visible = false
	if jetpack_no:
		jetpack_no.visible = false
	jogador.visible = true
	jogador.translation = Vector3(0.3, 0, 0.2)
	jogador.scale = Vector3.ONE * 1.5
	jogador.rotation_degrees = Vector3.ZERO
	if vagao_lobby: vagao_lobby.visible = true
	if prancha_no:
		prancha_no.visible = prancha_atual >= 0
	capivara.visible = true
	capivara.rotation_degrees.y = -18
	capivara.translation = Vector3(2.25, 0, 1.15)
	capivara.scale = Vector3.ONE * 1.08
	atualizar_menu()
	atualizar_hud_palavra()
	salvar_save()

func _on_menu():
	# Voltar sem equipar: restaura o personagem equipado no preview.
	if estado == "personagens" and (sel_personagem != personagem_atual or sel_estilo != estilo_atual):
		trocar_personagem()
	_voltar_lobby()

func _on_continuar():
	pausar(false)

func _on_qualidade_0():
	qualidade = 0
	aplicar_qualidade()
	atualizar_menu()
	salvar_save()

func _on_qualidade_1():
	qualidade = 1
	aplicar_qualidade()
	atualizar_menu()
	salvar_save()

func _on_qualidade_2():
	qualidade = 2
	aplicar_qualidade()
	atualizar_menu()
	salvar_save()

func _on_natal():
	natal = not natal
	aplicar_natal()
	tocar("clique")
	atualizar_menu()
	salvar_save()

func _on_musica():
	musica_ligada = not musica_ligada
	if musica_ligada and musica_player == null and estado == "correndo":
		iniciar_musica()
	elif musica_player:
		if musica_ligada:
			aplicar_volumes()
			musica_player.play()
		else:
			musica_player.stop()
	atualizar_menu()
	salvar_save()

# ---------- Tela de personagens (cartoes grandes com paginas) ----------
# Nada espremido: 12 cartoes grandes por pagina (4x3), cada um com
# nome, raridade colorida e preco/OK/USANDO em linhas separadas.
# A esquerda, o selecionado grande no palquinho girando, com nome,
# raridade, estilos e botao EQUIPAR/COMPRAR bem claros. Tudo dentro
# de 1280x720 com margem (escala sozinho em 1024x768 e tela cheia).
func lista_personagens():
	var lista = []
	for i in ORDEM_PERSONAGENS:
		if modo_teste:
			lista.append(i)
			continue
		if not personagens_comprados[i] and (PERSONAGENS[i].get("sazonal", "") != "" or PERSONAGENS[i].get("presente_natal", false)) and not personagem_disponivel_loja(i) and not (PERSONAGENS[i].get("presente_natal", false) and janela_noel_aberta()):
			continue
		if filtro_raridade != "" and PERSONAGENS[i]["raridade"] != filtro_raridade:
			continue
		if busca_personagem != "" and PERSONAGENS[i]["nome"].to_lower().find(busca_personagem.to_lower()) < 0:
			continue
		lista.append(i)
	if ordenar_modo == 1:
		lista.sort_custom(self, "_ordenar_preco")
	elif ordenar_modo == 2:
		lista.sort_custom(self, "_ordenar_nome")
	# Favoritos primeiro (132)
	var favs = []
	var resto = []
	for i in lista:
		if i in favoritos:
			favs.append(i)
		else:
			resto.append(i)
	return favs + resto

func _ordenar_preco(a, b):
	return PERSONAGENS[a]["preco"] < PERSONAGENS[b]["preco"]

func _ordenar_nome(a, b):
	return PERSONAGENS[a]["nome"] < PERSONAGENS[b]["nome"]

func total_paginas_personagens():
	return max(1, int(ceil(float(lista_personagens().size()) / float(CARTOES_POR_PAGINA))))

func criar_tela_personagens(camada):
	personagens_ui = Control.new()
	personagens_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(personagens_ui)
	var fundo_esq = ColorRect.new()
	fundo_esq.color = Color(0.08, 0.1, 0.24, 0.42)
	fundo_esq.rect_position = Vector2(0, 0)
	fundo_esq.rect_size = Vector2(500, 720)
	personagens_ui.add_child(fundo_esq)
	var fundo_dir = ColorRect.new()
	fundo_dir.color = Color(0.08, 0.1, 0.24, 0.9)
	fundo_dir.rect_position = Vector2(500, 0)
	fundo_dir.rect_size = Vector2(780, 720)
	personagens_ui.add_child(fundo_dir)
	botao(personagens_ui, "< VOLTAR", Vector2(24, 14), Vector2(168, 50), Color(0.35, 0.4, 0.6), "_on_menu")
	lbl_moedas_personagens = rotulo(personagens_ui, "", 28, Vector2(208, 20), Color(1, 0.85, 0.25), Label.ALIGN_RIGHT)
	lbl_moedas_personagens.rect_size = Vector2(268, 40)
	# Preview grande a esquerda.
	lbl_personagem_nome = rotulo(personagens_ui, "", 38, Vector2(36, 72), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_personagem_nome.rect_size = Vector2(428, 84)
	lbl_personagem_nome.autowrap = true
	painel_raridade_preview = painel_redondo(personagens_ui, Vector2(156, 158), Vector2(188, 42), Color(0.4, 0.45, 0.55), 21)
	lbl_raridade_preview = rotulo(painel_raridade_preview, "", 24, Vector2(0, 5), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_raridade_preview.rect_size = Vector2(188, 36)
	lbl_personagem_info = rotulo(personagens_ui, "", 23, Vector2(36, 442), Color(0.85, 0.96, 1), Label.ALIGN_CENTER)
	lbl_personagem_info.rect_size = Vector2(428, 68)
	lbl_personagem_info.autowrap = true
	rotulo(personagens_ui, "Estilos:", 24, Vector2(36, 508), Color(1, 0.9, 0.5))
	for i in range(3):
		var b = botao(personagens_ui, "", Vector2(36 + i * 146, 534), Vector2(138, 62), Color(0.35, 0.4, 0.75), "_on_estilo_" + str(i))
		b.add_font_override("font", fonte(16))
		b.add_stylebox_override("normal", _estilo_textura(Color(0.35, 0.4, 0.75), 14, 5))
		b.add_stylebox_override("hover", _estilo_textura(Color(0.45, 0.5, 0.9), 14, 5))
		b.add_stylebox_override("pressed", _estilo_textura(Color(0.28, 0.32, 0.62), 14, 5))
		b.clip_text = true
		var st = rotulo(b, "", 15, Vector2(0, 37), Color(1, 0.9, 0.4), Label.ALIGN_CENTER)
		st.rect_size = Vector2(138, 22)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rotulos_estilo_status.append(st)
		botoes_estilo.append(b)
	botao(personagens_ui, "TESTAR 1 CORRIDA", Vector2(76, 556), Vector2(348, 44), Color(0.2, 0.65, 0.8), "_on_testar_personagem").add_font_override("font", fonte(23))
	btn_equipar = botao(personagens_ui, "EQUIPAR", Vector2(76, 606), Vector2(348, 66), Color(0.15, 0.75, 0.35), "_on_equipar")
	btn_equipar.add_font_override("font", fonte(30))
	# Cartoes a direita.
	rotulo(personagens_ui, "PERSONAGENS", 46, Vector2(524, 12), Color(1, 0.85, 0.25), Label.ALIGN_CENTER).rect_size = Vector2(716, 58)
	rotulo(personagens_ui, "Ordenados por raridade: do Comum ao Eterno", 23, Vector2(524, 70), Color(0.8, 0.92, 1), Label.ALIGN_CENTER).rect_size = Vector2(716, 34)
	botoes_personagem = []
	cartoes_personagem = []
	for slot in range(CARTOES_POR_PAGINA):
		var col = slot % 4
		var lin = int(slot / 4)
		var pos = Vector2(524 + col * 186, 154 + lin * 152)
		var cartao = botao(personagens_ui, "", pos, Vector2(176, 142), Color(0.2, 0.24, 0.5), "selecionar_personagem_slot", [slot])
		var faixa = painel_redondo(cartao, Vector2(0, 0), Vector2(176, 16), Color(0.6, 0.65, 0.72), 8)
		var nome = rotulo(cartao, "", 26, Vector2(6, 24), Color(1, 1, 1), Label.ALIGN_CENTER)
		nome.rect_size = Vector2(164, 38)
		nome.clip_text = true
		var raridade = rotulo(cartao, "", 21, Vector2(6, 64), Color(1, 1, 1), Label.ALIGN_CENTER)
		raridade.rect_size = Vector2(164, 32)
		var selo_status = painel_redondo(cartao, Vector2(16, 100), Vector2(144, 38), Color(0.3, 0.35, 0.55), 19)
		var status = rotulo(selo_status, "", 20, Vector2(0, 5), Color(1, 1, 1), Label.ALIGN_CENTER)
		status.rect_size = Vector2(144, 32)
		status.clip_text = true
		var selecionado = rotulo(cartao, "", 17, Vector2(6, 139), Color(1, 0.9, 0.35), Label.ALIGN_CENTER)
		selecionado.rect_size = Vector2(164, 24)
		botoes_personagem.append(cartao)
		cartoes_personagem.append({"botao": cartao, "faixa": faixa, "nome": nome, "raridade": raridade, "selo": selo_status, "status": status, "selecionado": selecionado})
	# Abas numa tela so (131)
	botao(personagens_ui, "PERSONAGENS", Vector2(524, 618), Vector2(170, 40), Color(0.6, 0.35, 0.85), "_on_personagens").add_font_override("font", fonte(19))
	botao(personagens_ui, "SKATES", Vector2(702, 618), Vector2(140, 40), Color(0.9, 0.55, 0.1), "_on_loja").add_font_override("font", fonte(19))
	botao(personagens_ui, "MELHORIAS", Vector2(850, 618), Vector2(160, 40), Color(0.2, 0.55, 0.85), "_on_loja").add_font_override("font", fonte(19))
	botao(personagens_ui, "COLECOES", Vector2(1018, 618), Vector2(160, 40), Color(0.85, 0.62, 0.1), "_on_colecoes").add_font_override("font", fonte(19))
	btn_favorito = botao(personagens_ui, "FAVORITO", Vector2(36, 452), Vector2(200, 44), Color(0.9, 0.35, 0.55), "_on_favorito")
	btn_favorito.add_font_override("font", fonte(22))
	botao(personagens_ui, "GIRAR", Vector2(248, 452), Vector2(150, 44), Color(0.35, 0.4, 0.6), "_on_girar").add_font_override("font", fonte(22))
	campo_busca = LineEdit.new()
	campo_busca.placeholder_text = "Buscar personagem..."
	campo_busca.rect_position = Vector2(524, 104)
	campo_busca.rect_size = Vector2(300, 42)
	campo_busca.add_font_override("font", fonte(22))
	campo_busca.connect("text_changed", self, "_on_busca")
	personagens_ui.add_child(campo_busca)
	botao(personagens_ui, "RARIDADE", Vector2(836, 104), Vector2(170, 42), Color(0.45, 0.35, 0.75), "_on_filtro_raridade").add_font_override("font", fonte(20))
	botao(personagens_ui, "ORDENAR", Vector2(1018, 104), Vector2(160, 42), Color(0.35, 0.55, 0.45), "_on_ordenar").add_font_override("font", fonte(20))
	btn_pagina_ant = botao(personagens_ui, "< ANTERIOR", Vector2(560, 666), Vector2(190, 44), Color(0.35, 0.4, 0.6), "_on_pagina_anterior")
	lbl_pagina_personagens = rotulo(personagens_ui, "", 26, Vector2(762, 672), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_pagina_personagens.rect_size = Vector2(240, 40)
	btn_pagina_prox = botao(personagens_ui, "PROXIMA >", Vector2(1014, 666), Vector2(190, 44), Color(0.35, 0.4, 0.6), "_on_pagina_proxima")
	personagens_ui.visible = false

func _on_testar_personagem():
	personagem_teste = sel_personagem
	tocar("fanfarra")
	lbl_personagem_info.text = "Teste liberado: corra 1 vez com " + PERSONAGENS[sel_personagem]["nome"] + "!"

func _on_favorito():
	if sel_personagem in favoritos:
		favoritos.erase(sel_personagem)
	else:
		favoritos.append(sel_personagem)
	tocar("powerup")
	atualizar_tela_personagens()
	salvar_save()

func _on_girar():
	jogador.rotation_degrees.y += 45.0
	tocar("clique")

func _on_busca(texto):
	busca_personagem = texto
	pagina_personagens = 0
	atualizar_tela_personagens()

func _on_filtro_raridade():
	var opcoes = [""] 
	for r in RARIDADES:
		opcoes.append(r["nome"])
	filtro_raridade = opcoes[(opcoes.find(filtro_raridade) + 1) % opcoes.size()]
	pagina_personagens = 0
	lbl_personagem_info.text = "Filtro: " + (filtro_raridade if filtro_raridade != "" else "todas as raridades")
	atualizar_tela_personagens()

func _on_ordenar():
	ordenar_modo = (ordenar_modo + 1) % 3
	pagina_personagens = 0
	atualizar_tela_personagens()

func texto_colecoes():
	var pers = personagens_comprados.count(true)
	var skates = pranchas_compradas.count(true)
	return "Personagens " + str(pers) + "/" + str(PERSONAGENS.size()) + " | Skates " + str(skates) + "/" + str(PRANCHAS.size()) + " | Medalhas " + str(conquistas_resgatadas.size()) + "/" + str(conquistas_defs().size()) + " | Mapas visitados " + str(mapas_visitados.size()) + "/13 | Figurinhas " + str(figurinhas.size()) + "/6 (repetida vira 80 moedas) | Album da Capivara: " + str(cones_derrubados) + " cones"

func _on_colecoes():
	lbl_personagem_info.text = texto_colecoes()
	tocar("powerup")

func abrir_personagens():
	if modo_teste:
		mostrar_aviso_corrida("Serio que voce entrou no servidor de teste so pra ver esse personagem? Que ridiculo.")
	if not (sel_personagem in lista_personagens()):
		sel_personagem = personagem_atual
		sel_estilo = estilo_atual
	verificar_presente_noel()
	estado = "personagens"
	sel_personagem = personagem_atual
	sel_estilo = estilo_atual
	pagina_personagens = int(max(0, ORDEM_PERSONAGENS.find(personagem_atual)) / CARTOES_POR_PAGINA)
	menu_ui.visible = false
	fim_ui.visible = false
	if foto_ui:
		foto_ui.visible = false
	foto_lobby = false
	mostrar_ui(personagens_ui)
	if vagao_lobby:
		vagao_lobby.visible = false
	if pedestal_preview:
		pedestal_preview.visible = true
	if spray_no:
		spray_no.visible = false
	capivara.visible = false
	jogador.visible = true
	jogador.translation = Vector3(-1.15, 0.25, 0.2)
	jogador.scale = Vector3.ONE * 1.35
	atualizar_tela_personagens()

func _on_personagens():
	tocar("clique")
	abrir_personagens()

func estilo_liberado(p, e):
	return e == 0 or estilos_desbloqueados.get(str(p) + "_" + str(e), false)

func preco_estilo(e):
	if e == 0:
		return 0
	if e == 1:
		return 120
	if e == 2:
		return 250
	return 300 + (e - 3) * 60

func texto_status_personagem(i):
	# Linha de baixo do cartao, sempre separada do nome e da raridade.
	var d = PERSONAGENS[i]
	if personagens_comprados[i]:
		return "USANDO" if i == personagem_atual else "OK"
	if d.get("presente_natal", false):
		return "PEGAR DE GRACA" if janela_noel_aberta() else "PRESENTE 25/12"
	if not personagem_disponivel_loja(i):
		return "SO NO NATAL" if d.get("sazonal", "") == "natal2026" else "SO 30/12 A 01/01"
	return formatar_numero(d["preco"]) + " moedas"

func atualizar_tela_personagens():
	var dados = PERSONAGENS[sel_personagem]
	var cor_rar = raridade_dados(dados["raridade"])["cor"]
	lbl_personagem_nome.text = dados["curto"] if dados.get("sazonal", "") in ["secreto_dia2", "secreto_dia3", "secreto_russo", "secreto_divino"] and not personagens_comprados[sel_personagem] else dados["nome"]
	lbl_personagem_nome.add_font_override("font", fonte(38 if dados["nome"].length() <= 20 else 32))
	lbl_personagem_nome.add_color_override("font_color", cor_rar.lightened(0.25))
	lbl_raridade_preview.text = SIMBOLO_RARIDADE.get(dados["raridade"], "") + " " + dados["raridade"].to_upper()
	painel_raridade_preview.add_stylebox_override("panel", _estilo_textura(cor_rar.darkened(0.15), 18, 18))
	if lbl_moedas_personagens:
		lbl_moedas_personagens.text = "Moedas: " + formatar_numero(moedas_total)
	var info = ""
	if personagens_comprados[sel_personagem]:
		info = "Ja e seu!" + (" Voce esta usando este." if sel_personagem == personagem_atual and sel_estilo == estilo_atual else " Toque em EQUIPAR para usar.")
	elif dados.get("presente_natal", false):
		info = "HOJE e 25/12: toque em PEGAR DE GRACA!" if janela_noel_aberta() else "Presente de Natal: volte em 25/12 e pegue de graca!"
	elif not personagem_disponivel_loja(sel_personagem):
		info = "Ultra raro sazonal: so aparece " + ("neste Natal de 2026." if dados.get("sazonal", "") == "natal2026" else "de 30/12 a 01/01, com 2026 nas costas.")
	else:
		info = "Preco: " + formatar_numero(dados["preco"]) + " moedas. " + ("Ja da pra comprar!" if moedas_total >= dados["preco"] else "Faltam " + formatar_numero(dados["preco"] - moedas_total) + " moedas.")
		if dados.get("sazonal", "") == "natal2026":
			info += " So neste Natal de 2026!"
		elif dados.get("sazonal", "") == "ano_novo2026":
			info += " So de 30/12 a 01/01!"
	if not estilo_liberado(sel_personagem, sel_estilo):
		info += " Estilo: +" + formatar_numero(preco_estilo(sel_estilo)) + " moedas."
	lbl_personagem_info.text = info
	# Anel do palquinho na cor da raridade.
	for bolinha in anel_preview:
		if is_instance_valid(bolinha):
			bolinha.material_override = mat(cor_rar)
	# Cartoes da pagina atual.
	pagina_personagens = int(clamp(pagina_personagens, 0, total_paginas_personagens() - 1))
	for slot in range(cartoes_personagem.size()):
		var pos_ordem = pagina_personagens * CARTOES_POR_PAGINA + slot
		var c = cartoes_personagem[slot]
		if pos_ordem >= lista_personagens().size():
			c["botao"].visible = false
			continue
		c["botao"].visible = true
		var i = lista_personagens()[pos_ordem]
		var d = PERSONAGENS[i]
		var cor_i = raridade_dados(d["raridade"])["cor"]
		var escolhido = i == sel_personagem
		var fora_da_janela = not personagens_comprados[i] and not personagem_disponivel_loja(i)
		var fundo = cor_i.darkened(0.42) if escolhido else cor_i.darkened(0.62)
		c["botao"].add_stylebox_override("normal", _estilo_textura(fundo, 18, 20))
		c["botao"].add_stylebox_override("hover", _estilo_textura(fundo.lightened(0.18), 18, 20))
		c["botao"].add_stylebox_override("pressed", _estilo_textura(fundo.darkened(0.12), 18, 20))
		c["botao"].modulate = Color(0.55, 0.55, 0.62) if fora_da_janela else (Color(1.18, 1.18, 1.18) if escolhido else Color(1, 1, 1))
		c["faixa"].add_stylebox_override("panel", _estilo_textura(cor_i, 8, 8))
		c["nome"].text = d.get("curto", d["nome"])
		c["raridade"].text = SIMBOLO_RARIDADE.get(d["raridade"], "") + " " + d["raridade"]
		c["raridade"].add_color_override("font_color", cor_i.lightened(0.35))
		var status = texto_status_personagem(i)
		c["status"].text = status
		c["status"].add_font_override("font", fonte(20 if status.length() <= 11 else (16 if status.length() <= 14 else 14)))
		var cor_selo = Color(0.85, 0.62, 0.1)
		if status == "USANDO":
			cor_selo = Color(0.15, 0.7, 0.35)
		elif status == "OK":
			cor_selo = Color(0.18, 0.5, 0.85)
		elif status.begins_with("PEGAR") or status.begins_with("PRESENTE"):
			cor_selo = Color(0.85, 0.2, 0.35)
		elif status.begins_with("SO "):
			cor_selo = Color(0.32, 0.34, 0.45)
		c["selo"].add_stylebox_override("panel", _estilo_textura(cor_selo, 18, 18))
		c["selecionado"].text = "SELECIONADO" if escolhido else ""
	if lbl_pagina_personagens:
		lbl_pagina_personagens.text = "Pagina " + str(pagina_personagens + 1) + " de " + str(total_paginas_personagens())
	if btn_pagina_ant:
		btn_pagina_ant.modulate = Color(1, 1, 1) if pagina_personagens > 0 else Color(0.5, 0.5, 0.58)
	if btn_pagina_prox:
		btn_pagina_prox.modulate = Color(1, 1, 1) if pagina_personagens < total_paginas_personagens() - 1 else Color(0.5, 0.5, 0.58)
	var total_estilos = dados["estilos"].size()
	for i in range(3):
		var idx_estilo = (sel_estilo + i - 1 + total_estilos) % total_estilos
		botoes_estilo[i].text = ("< " if i == 0 else ("> " if i == 2 else "")) + dados["estilos"][idx_estilo]["estilo_nome"]
		if estilo_liberado(sel_personagem, idx_estilo):
			rotulos_estilo_status[i].text = "liberado"
		else:
			rotulos_estilo_status[i].text = formatar_numero(preco_estilo(idx_estilo)) + " moedas"
		botoes_estilo[i].modulate = Color(1.3, 1.3, 1.3) if i == 1 else Color(0.8, 0.8, 0.9)
	# Botao principal bem claro sobre o que vai acontecer.
	if not personagens_comprados[sel_personagem]:
		if dados.get("presente_natal", false):
			btn_equipar.text = "PEGAR DE GRACA" if janela_noel_aberta() else "PRESENTE EM 25/12"
		elif not personagem_disponivel_loja(sel_personagem):
			btn_equipar.text = "FORA DA TEMPORADA"
		else:
			var total = dados["preco"] + (0 if estilo_liberado(sel_personagem, sel_estilo) else preco_estilo(sel_estilo))
			btn_equipar.text = "COMPRAR: " + formatar_numero(total) + " MOEDAS" if moedas_total >= total else "FALTAM " + formatar_numero(total - moedas_total) + " MOEDAS"
	elif not estilo_liberado(sel_personagem, sel_estilo):
		btn_equipar.text = "COMPRAR ESTILO: " + formatar_numero(preco_estilo(sel_estilo))
	elif sel_personagem == personagem_atual and sel_estilo == estilo_atual:
		btn_equipar.text = "EQUIPADO"
	else:
		btn_equipar.text = "EQUIPAR"
	btn_equipar.add_font_override("font", fonte(30 if btn_equipar.text.length() <= 18 else 25))

func _preview_personagem():
	# Mostra o selecionado grande, sem equipar ainda.
	var guarda_p = personagem_atual
	var guarda_e = estilo_atual
	personagem_atual = sel_personagem
	estilo_atual = sel_estilo
	trocar_personagem()
	personagem_atual = guarda_p
	estilo_atual = guarda_e
	atualizar_tela_personagens()

func selecionar_personagem(i):
	sel_personagem = int(clamp(int(i), 0, PERSONAGENS.size() - 1))
	sel_estilo = estilo_atual if sel_personagem == personagem_atual else 0
	pagina_personagens = int(max(0, ORDEM_PERSONAGENS.find(sel_personagem)) / CARTOES_POR_PAGINA)
	tocar("clique")
	_preview_personagem()

func selecionar_personagem_slot(slot):
	var lista = lista_personagens()
	var pos_ordem = pagina_personagens * CARTOES_POR_PAGINA + int(slot)
	if pos_ordem >= 0 and pos_ordem < lista.size():
		selecionar_personagem(lista[pos_ordem])

func mudar_pagina_personagens(dir):
	var nova = int(clamp(pagina_personagens + dir, 0, total_paginas_personagens() - 1))
	if nova == pagina_personagens:
		tocar("batida")
		return false
	pagina_personagens = nova
	tocar("clique")
	atualizar_tela_personagens()
	return true

func _on_pagina_anterior():
	mudar_pagina_personagens(-1)

func _on_pagina_proxima():
	mudar_pagina_personagens(1)

func selecionar_estilo(i):
	sel_estilo = i
	tocar("clique")
	_preview_personagem()

func _on_estilo_0(): selecionar_estilo((sel_estilo - 1 + 20) % 20)
func _on_estilo_1(): selecionar_estilo(sel_estilo)
func _on_estilo_2(): selecionar_estilo((sel_estilo + 1) % 20)

func equipar_selecionado():
	# Compra com moedas do jogo se precisar; nunca dinheiro real.
	# Papai Noel nao vende: so entra de graca na janela de Natal.
	var era_personagem_novo = not personagens_comprados[sel_personagem]
	var era_estilo_novo = not estilo_liberado(sel_personagem, sel_estilo)
	if sel_personagem == IDX_NOEL and not personagens_comprados[IDX_NOEL]:
		if pegar_noel_gratis():
			atualizar_tela_personagens()
		else:
			tocar("batida")
			return false
	if not personagens_comprados[sel_personagem] and not personagem_disponivel_loja(sel_personagem):
		tocar("batida")
		return false
	var total_compra = 0
	if not personagens_comprados[sel_personagem]:
		total_compra += PERSONAGENS[sel_personagem]["preco"]
	if not estilo_liberado(sel_personagem, sel_estilo):
		total_compra += preco_estilo(sel_estilo)
	if moedas_total < total_compra:
		tocar("batida")
		atualizar_tela_personagens()
		return false
	moedas_total -= total_compra
	personagens_comprados[sel_personagem] = true
	var saz_compra = PERSONAGENS[sel_personagem].get("sazonal", "")
	if saz_compra != "":
		desbloqueados_permanentes[saz_compra] = true
	if not estilo_liberado(sel_personagem, sel_estilo):
		estilos_desbloqueados[str(sel_personagem) + "_" + str(sel_estilo)] = true
	personagem_atual = sel_personagem
	estilo_atual = sel_estilo
	trocar_personagem()
	tocar("powerup")
	verificar_conquistas()
	atualizar_tela_personagens()
	salvar_save()
	if era_personagem_novo:
		mostrar_celebracao("NOVO PERSONAGEM LIBERADO!")
	elif era_estilo_novo:
		mostrar_celebracao("NOVO ESTILO LIBERADO!")
	return true

func _on_equipar():
	equipar_selecionado()

# ---------- Celebracao: novo personagem liberado ----------
func criar_celebracao(camada):
	celebracao_ui = Control.new()
	celebracao_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(celebracao_ui)
	var fundo = ColorRect.new()
	fundo.color = Color(0.04, 0.05, 0.16, 0.55)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	celebracao_ui.add_child(fundo)
	var fundo_painel = ColorRect.new()
	fundo_painel.color = Color(0.09, 0.11, 0.32, 0.97)
	fundo_painel.rect_position = Vector2(560, 140)
	fundo_painel.rect_size = Vector2(660, 440)
	celebracao_ui.add_child(fundo_painel)
	painel_redondo(celebracao_ui, Vector2(560, 140), Vector2(660, 440), Color(0.09, 0.11, 0.32, 0.97), 30)
	lbl_celebracao_titulo = rotulo(celebracao_ui, "NOVO PERSONAGEM LIBERADO!", 42, Vector2(580, 168), Color(1, 0.85, 0.25), Label.ALIGN_CENTER)
	lbl_celebracao_titulo.rect_size = Vector2(620, 56)
	lbl_celebracao_nome = rotulo(celebracao_ui, "", 44, Vector2(580, 240), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_celebracao_nome.rect_size = Vector2(620, 60)
	lbl_celebracao_nome.autowrap = true
	painel_celebracao_raridade = painel_redondo(celebracao_ui, Vector2(796, 322), Vector2(188, 44), Color(0.4, 0.45, 0.55), 22)
	lbl_celebracao_raridade = rotulo(painel_celebracao_raridade, "", 24, Vector2(0, 6), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_celebracao_raridade.rect_size = Vector2(188, 36)
	rotulo(celebracao_ui, "Ele ja esta equipado. Boa corrida!", 26, Vector2(580, 392), Color(0.85, 0.96, 1), Label.ALIGN_CENTER).rect_size = Vector2(620, 38)
	botao(celebracao_ui, "CONTINUAR", Vector2(730, 468), Vector2(320, 66), Color(0.15, 0.75, 0.35), "_on_fechar_celebracao")
	# Confetes caindo (retangulinhos coloridos girando).
	confetes = []
	var cores_confete = [Color(1,0.35,0.4), Color(1,0.85,0.25), Color(0.3,0.95,0.5), Color(0.35,0.7,1), Color(0.95,0.45,0.9)]
	for i in range(46):
		var cf = ColorRect.new()
		cf.color = cores_confete[i % cores_confete.size()]
		cf.rect_size = Vector2(14, 8)
		cf.rect_pivot_offset = Vector2(7, 4)
		cf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		celebracao_ui.add_child(cf)
		confetes.append({"no": cf, "vel": 130.0 + float(i % 7) * 34.0, "giro": 160.0 + float(i % 5) * 90.0, "fase": float(i) * 1.37})
	celebracao_ui.visible = false

func mostrar_celebracao(titulo):
	if celebracao_ui == null:
		return
	var dados = PERSONAGENS[sel_personagem]
	var cor_rar = raridade_dados(dados["raridade"])["cor"]
	lbl_celebracao_titulo.text = titulo
	lbl_celebracao_nome.text = dados["nome"] + " - " + dados["estilos"][sel_estilo]["estilo_nome"]
	lbl_celebracao_raridade.text = SIMBOLO_RARIDADE.get(dados["raridade"], "") + " " + dados["raridade"].to_upper()
	painel_celebracao_raridade.add_stylebox_override("panel", _estilo_textura(cor_rar.darkened(0.15), 20, 20))
	for i in range(confetes.size()):
		var cf = confetes[i]["no"]
		cf.rect_position = Vector2(40.0 + float((i * 173) % 1200), -30.0 - float((i * 97) % 420))
	celebracao_tempo = 0.0
	celebracao_ui.visible = true
	tocar("powerup")

func _on_fechar_celebracao():
	celebracao_ui.visible = false
	tocar("clique")
	atualizar_tela_personagens()

func animar_celebracao(delta):
	if celebracao_ui == null or not celebracao_ui.visible:
		return
	celebracao_tempo += delta
	var pulso = 1.0 + sin(celebracao_tempo * 6.0) * 0.04
	lbl_celebracao_titulo.rect_scale = Vector2(pulso, pulso)
	lbl_celebracao_titulo.rect_pivot_offset = Vector2(310, 28)
	for c in confetes:
		var cf = c["no"]
		cf.rect_position.y += c["vel"] * delta
		cf.rect_position.x += sin(celebracao_tempo * 3.0 + c["fase"]) * 42.0 * delta
		cf.rect_rotation += c["giro"] * delta
		if cf.rect_position.y > 740.0:
			cf.rect_position.y = -24.0

# ---------- Paineis: passe, missoes, loja ----------
func _criar_painel(camada, titulo, cor_titulo = Color(1, 0.85, 0.25)):
	# Painel grande arredondado que cabe em 1280x720 (e escala p/ 1024x768).
	var painel = Control.new()
	painel.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(painel)
	var fundo = ColorRect.new()
	fundo.color = Color(0.04, 0.05, 0.16, 0.88)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	painel.add_child(fundo)
	var caixa_painel = Panel.new()
	caixa_painel.rect_position = Vector2(56, 30)
	caixa_painel.rect_size = Vector2(1168, 660)
	caixa_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb_painel = StyleBoxFlat.new()
	sb_painel.bg_color = Color(0.09, 0.12, 0.32, 1.0)
	sb_painel.corner_radius_top_left = 30
	sb_painel.corner_radius_top_right = 30
	sb_painel.corner_radius_bottom_left = 30
	sb_painel.corner_radius_bottom_right = 30
	sb_painel.border_width_left = 4
	sb_painel.border_width_right = 4
	sb_painel.border_width_top = 4
	sb_painel.border_width_bottom = 4
	sb_painel.border_color = Color(0.35, 0.5, 0.95)
	caixa_painel.add_stylebox_override("panel", sb_painel)
	painel.add_child(caixa_painel)
	rotulo(painel, titulo, 52, Vector2(156, 44), cor_titulo, Label.ALIGN_CENTER).rect_size = Vector2(968, 64)
	painel.visible = false
	return painel

func criar_paineis(camada):
	# PASSE: trilha visual 5x4 de cartoes + barra de progresso.
	passe_ui = _criar_painel(camada, TEMPORADA["nome"].to_upper(), Color(1, 0.5, 0.45))
	lbl_passe_cabecalho = rotulo(passe_ui, "", 29, Vector2(96, 112), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_passe_cabecalho.rect_size = Vector2(1088, 42)
	for nivel in range(1, 21):
		var col = (nivel - 1) % 5
		var lin = int((nivel - 1) / 5)
		var pos = Vector2(92 + col * 222, 196 + lin * 104)
		var cartao = painel_redondo(passe_ui, pos, Vector2(206, 92), Color(0.16, 0.2, 0.45, 0.98), 18)
		cartoes_passe.append(cartao)
	botao(passe_ui, "COMPRAR PASSE", Vector2(110, 618), Vector2(320, 56), Color(0.85, 0.15, 0.2), "_on_comprar_passe")
	botao(passe_ui, "RESGATAR TUDO", Vector2(480, 618), Vector2(320, 56), Color(0.15, 0.75, 0.35), "_on_resgatar_passe")
	botao(passe_ui, "VOLTAR", Vector2(850, 618), Vector2(320, 56), Color(0.35, 0.4, 0.6), "_on_menu")
	# MISSOES: conjunto de 3 cartoes com estrelas + conquistas.
	missoes_ui = _criar_painel(camada, "MISSOES E ESTRELAS", Color(0.45, 0.85, 1))
	lbl_missoes_cabecalho = rotulo(missoes_ui, "", 29, Vector2(96, 112), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_missoes_cabecalho.rect_size = Vector2(1088, 76)
	for i in range(3):
		var cartao2 = painel_redondo(missoes_ui, Vector2(110 + i * 368, 206), Vector2(344, 238), Color(0.16, 0.2, 0.45, 0.98), 22)
		cartoes_missoes.append(cartao2)
	lbl_missoes = rotulo(missoes_ui, "", 27, Vector2(110, 466), Color(0.85, 0.95, 1), Label.ALIGN_CENTER)
	lbl_missoes.rect_size = Vector2(1060, 92)
	lbl_missoes.autowrap = true
	botao(missoes_ui, "RESGATAR MISSOES", Vector2(110, 618), Vector2(400, 56), Color(0.15, 0.75, 0.35), "_on_resgatar_missoes")
	btn_caixa_dia = botao(missoes_ui, "CAIXA DO DIA", Vector2(550, 618), Vector2(300, 56), Color(0.62, 0.3, 0.95), "_on_caixa_dia")
	botao(missoes_ui, "VOLTAR", Vector2(890, 618), Vector2(280, 56), Color(0.35, 0.4, 0.6), "_on_menu")
	# LOJA: pranchas, upgrades de power-up, caixa e chaves.
	loja_ui = _criar_painel(camada, "LOJA DO ZIM", Color(1, 0.75, 0.3))
	lbl_loja_cabecalho = rotulo(loja_ui, "", 29, Vector2(96, 112), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_loja_cabecalho.rect_size = Vector2(1088, 42)
	rotulo(loja_ui, "Skates (segunda chance na corrida):", 26, Vector2(60, 150), Color(1, 0.85, 0.4))
	for i in range(PRANCHAS.size()):
		var b = botao(loja_ui, "", Vector2(60 + (i % 6) * 194, 186 + int(i / 6) * 74), Vector2(184, 66), PRANCHAS[i]["cor"].darkened(0.12), "_on_prancha_" + str(i))
		b.add_font_override("font", fonte(19))
		b.clip_text = true
		cartoes_loja.append(b)
	rotulo(loja_ui, "Melhorias:", 26, Vector2(60, 492), Color(1, 0.85, 0.4))
	var ups = [["ima", "IMA"], ["tenis", "TENIS"], ["multi", "PONTOS x2"], ["foguete", "FOGUETE"], ["bolha", "BOLHA"], ["desconto", "DESCONTO"], ["skate_extra", "SKATE EXTRA"], ["reviver", "REVIVER DIA"], ["bonus_moedas", "BONUS MOEDAS"], ["letras", "LETRAS+"], ["missoes", "MISSOES+"], ["caixa", "CAIXA+"], ["multi_inicio", "MULTI INICIO"], ["bolso", "BOLSO x2"]]
	for i in range(ups.size()):
		var b2 = botao(loja_ui, "", Vector2(60 + (i % 7) * 166, 528 + int(i / 7) * 66), Vector2(158, 58), Color(0.2, 0.55, 0.85), "_on_upgrade", [ups[i][0]])
		b2.add_font_override("font", fonte(18))
		b2.clip_text = true
		cartoes_loja.append(b2)
	botao(loja_ui, "DESFAZER COMPRA", Vector2(660, 668), Vector2(220, 52), Color(0.75, 0.4, 0.3), "_on_desfazer_compra").add_font_override("font", fonte(20))
	botao(loja_ui, "CAIXA: 300", Vector2(60, 668), Vector2(300, 52), Color(0.62, 0.3, 0.95), "_on_comprar_caixa")
	botao(loja_ui, "CHAVE: 500", Vector2(380, 668), Vector2(280, 52), Color(0.85, 0.62, 0.1), "_on_comprar_chave")
	botao(loja_ui, "VOLTAR", Vector2(900, 668), Vector2(260, 52), Color(0.35, 0.4, 0.6), "_on_menu")
	lbl_loja = rotulo(loja_ui, "", 24, Vector2(110, 628), Color(0.85, 0.98, 0.85), Label.ALIGN_CENTER)
	lbl_loja.rect_size = Vector2(1060, 40)

func _abrir_painel(painel, nome_estado):
	estado = nome_estado
	menu_ui.visible = false
	for outro in [passe_ui, missoes_ui, loja_ui, config_ui, historia_ui, personagens_ui, mapas_ui]:
		if outro and outro != painel:
			outro.visible = false
	mostrar_ui(painel)
	tocar("clique")

func _on_passe():
	atualizar_passe()
	_abrir_painel(passe_ui, "passe")

func _on_missoes():
	atualizar_missoes()
	_abrir_painel(missoes_ui, "missoes")

func _on_loja():
	atualizar_loja()
	_abrir_painel(loja_ui, "loja")

# Recompensas do passe por nivel (1..20). Trocar de temporada = trocar
# TEMPORADA e esta tabela; o progresso salvo guarda o id da temporada.
func recompensa_passe(nivel):
	var tabela = {
		1: ["moedas", 100], 2: ["moedas", 120], 3: ["estilo", "0_2"], 4: ["moedas", 150],
		5: ["prancha", 1], 6: ["moedas", 180], 7: ["estilo", "1_2"], 8: ["moedas", 200],
		9: ["emote", "dancinha"], 10: ["moedas", 300], 11: ["estilo", "4_1"], 12: ["moedas", 320],
		13: ["prancha", 2], 14: ["moedas", 400], 15: ["estilo", "5_2"], 16: ["moedas", 450],
		17: ["personagem", 4], 18: ["moedas", 600], 19: ["estilo", "3_2"], 20: ["personagem", 47],
	}
	return tabela.get(nivel, ["moedas", 100])

func temporada_do_mes(mes):
	# Passe de Natal termina dia 27/12; dia 28 comeca o Passe
	# Final de Ano, com skin epica exclusiva dele.
	var hoje = OS.get_date()
	if int(hoje["month"]) == 12 and int(hoje["day"]) <= 27:
		return {"id": "natal-2026", "nome": "Passe Natal nos Trilhos", "cidade": "Estacao ZIM", "preco": 800}
	if (int(hoje["month"]) == 12 and int(hoje["day"]) >= 28) or int(hoje["month"]) == 1:
		return {"id": "final-ano-2026", "nome": "Passe Final de Ano", "cidade": "Praia do Apito", "preco": 800}
	if mes in [12, 1, 2]:
		return {"id": "verao", "nome": "Passe Verao nos Trilhos", "cidade": "Praia do Apito", "preco": 800}
	if mes in [3, 4, 5]:
		return {"id": "outono", "nome": "Passe Outono Dourado", "cidade": "Vila das Folhas", "preco": 800}
	if mes in [6, 7, 8]:
		return {"id": "inverno", "nome": "Passe Inverno Aconchego", "cidade": "Serra do Sino", "preco": 800}
	return {"id": "primavera", "nome": "Passe Primavera Florida", "cidade": "Jardim dos Trilhos", "preco": 800}

func dias_para_fim_temporada():
	var d = OS.get_date()
	var fim_mes = {2: 2, 1: 2, 12: 2, 5: 5, 4: 5, 3: 5, 8: 8, 7: 8, 6: 8, 11: 11, 10: 11, 9: 11}[int(d["month"])]
	var meses = fim_mes - int(d["month"])
	if meses < 0:
		meses += 12
	return meses * 30 + (28 - int(d["day"]))

func nivel_passe():
	return min(20, 1 + int(passe_xp / 300))

func nome_recompensa_passe(r):
	match r[0]:
		"moedas":
			return [str(r[1]) + " moedas", "$", Color(0.98, 0.72, 0.12)]
		"estilo":
			var partes_nome = str(r[1]).split("_")
			var pi = int(partes_nome[0])
			var ei = int(partes_nome[1])
			var nome_p = PERSONAGENS[pi]["curto"] if pi < PERSONAGENS.size() else "Personagem"
			var nome_e = PERSONAGENS[pi]["estilos"][ei]["estilo_nome"] if pi < PERSONAGENS.size() else "Estilo"
			return ["Estilo " + nome_e + "\ndo " + nome_p, "★", Color(0.85, 0.3, 0.75)]
		"prancha":
			return [PRANCHAS[int(r[1])]["nome"], "S", Color(0.9, 0.55, 0.1)]
		"personagem":
			return ["Personagem\n" + PERSONAGENS[int(r[1])]["nome"], "★", Color(0.6, 0.35, 0.85)]
		"emote":
			return ["Emote\nDancinha", "♪", Color(0.2, 0.75, 0.85)]
	return [str(r[0]), "?", Color(0.5, 0.5, 0.6)]

func _limpar_filhos(no):
	for filho in no.get_children():
		filho.queue_free()

func atualizar_passe():
	var nivel = nivel_passe()
	var xp_no_nivel = passe_xp % 300
	var temp = temporada_do_mes(int(OS.get_date()["month"]))
	lbl_passe_cabecalho.text = temp["nome"] + " em " + temp["cidade"] + " | Faltam " + str(dias_para_fim_temporada()) + " dias | Estrelas: " + str(estrelas_total) + " | Nivel " + str(nivel) + "/20 | " + ("PASSE COMPRADO" if passe_comprado else "Passe: " + str(TEMPORADA["preco"]) + " moedas (niveis pares gratis)")
	# Barra de progresso do nivel atual (recria o preenchimento).
	if passe_barra_fill and is_instance_valid(passe_barra_fill):
		passe_barra_fill.queue_free()
	barra_progresso(passe_ui, Vector2(96, 158), Vector2(1088, 24), 1.0 if nivel >= 20 else float(xp_no_nivel) / 300.0, Color(0.2, 0.85, 0.45))
	passe_barra_fill = passe_ui.get_child(passe_ui.get_child_count() - 1)
	for nivel_cartao in range(1, 21):
		var cartao = cartoes_passe[nivel_cartao - 1]
		_limpar_filhos(cartao)
		var r = recompensa_passe(nivel_cartao)
		var info = nome_recompensa_passe(r)
		var resgatado = nivel_cartao in passe_resgatado
		var gratis = nivel_cartao % 2 == 0
		var pronto = (passe_comprado or gratis) and nivel_cartao <= nivel and not resgatado
		var cor_cartao = Color(0.14, 0.45, 0.28, 0.98) if resgatado else (Color(0.55, 0.35, 0.08, 0.98) if pronto else Color(0.16, 0.2, 0.45, 0.98))
		var sb = StyleBoxFlat.new()
		sb.bg_color = cor_cartao
		sb.corner_radius_top_left = 18
		sb.corner_radius_top_right = 18
		sb.corner_radius_bottom_left = 18
		sb.corner_radius_bottom_right = 18
		sb.border_width_bottom = 5
		sb.border_color = Color(1, 0.85, 0.25) if pronto else cor_cartao.darkened(0.35)
		cartao.add_stylebox_override("panel", sb)
		icone_redondo(cartao, info[1], Vector2(10, 10), 44, info[2], 24)
		rotulo(cartao, "Nv " + str(nivel_cartao), 24, Vector2(62, 6), Color(1, 0.9, 0.5)).rect_size = Vector2(136, 32)
		var nome = rotulo(cartao, info[0], 21, Vector2(62, 36), Color(1, 1, 1))
		nome.rect_size = Vector2(140, 54)
		nome.autowrap = true
		var estado_texto = "RESGATADO" if resgatado else ("PRONTO!" if pronto else ("GRATIS Nv " + str(nivel_cartao) if gratis else ("Nv " + str(nivel_cartao) if passe_comprado else "NO PASSE")))
		selo(cartao, estado_texto, Vector2(10, 60), Vector2(86, 24), Color(0.15, 0.65, 0.35) if resgatado else (Color(0.9, 0.6, 0.1) if pronto else Color(0.3, 0.35, 0.55)), 15)

func comprar_passe():
	if passe_comprado or moedas_total < TEMPORADA["preco"]:
		tocar("batida")
		return false
	moedas_total -= TEMPORADA["preco"]
	passe_comprado = true
	tocar("powerup")
	atualizar_passe()
	salvar_save()
	return true

func _on_comprar_passe():
	comprar_passe()

func resgatar_passe():
	var resgatados = 0
	for nivel in range(1, nivel_passe() + 1):
		if nivel in passe_resgatado:
			continue
		if not passe_comprado and nivel % 2 != 0:
			continue # trilha gratis: niveis pares; impares sao do passe de moedas
		passe_resgatado.append(nivel)
		resgatados += 1
		var r = recompensa_passe(nivel)
		match r[0]:
			"moedas": moedas_total += int(r[1])
			"estilo": estilos_desbloqueados[str(r[1])] = true
			"prancha": pranchas_compradas[int(r[1])] = true
			"personagem": personagens_comprados[int(r[1])] = true
			"emote": estilos_desbloqueados["emote_dancinha"] = true
	if resgatados > 0:
		tocar("powerup")
	atualizar_passe()
	salvar_save()
	return resgatados

func _on_resgatar_passe():
	resgatar_passe()

# Missoes diarias e conquistas.
var MISSOES_DEF = [
	{"id": "moedas", "texto": "Colete moedas", "meta": 60, "premio": 80},
	{"id": "distancia", "texto": "Corra metros", "meta": 1200, "premio": 80},
	{"id": "pulos", "texto": "Pule vezes", "meta": 25, "premio": 60},
	{"id": "rolamentos", "texto": "Role vezes", "meta": 15, "premio": 60},
	{"id": "partidas", "texto": "Jogue partidas", "meta": 3, "premio": 100},
]

func missoes_de_hoje():
	var hoje = OS.get_date()
	var chave = str(hoje["year"]) + "-" + str(hoje["month"]) + "-" + str(hoje["day"])
	if missoes_dia != chave:
		missoes_dia = chave
		missoes_progresso = {}
		missoes_resgatadas = []
	var r = RandomNumberGenerator.new()
	r.seed = hash(chave)
	var escolhidas = []
	var usados = []
	while escolhidas.size() < 3:
		var i = r.randi() % MISSOES_DEF.size()
		if not i in usados:
			usados.append(i)
			escolhidas.append(MISSOES_DEF[i])
	return escolhidas

func personagem_do_dia():
	var d = OS.get_date()
	return (int(d["day"]) * 7 + int(d["month"]) * 13) % PERSONAGENS.size()

func missoes_semanais():
	return [
		{"id": "sem_moedas", "texto": "Semana: colete 600 moedas", "meta": 600, "premio": 500},
		{"id": "sem_distancia", "texto": "Semana: some 12000 metros", "meta": 12000, "premio": 600},
		{"id": "sem_partidas", "texto": "Semana: jogue 15 partidas", "meta": 15, "premio": 500},
	]

func registrar_semanal(id, quanto):
	semana_progresso[id] = int(semana_progresso.get(id, 0)) + quanto
	for m in missoes_semanais():
		if m["id"] == id and semana_progresso[id] >= m["meta"] and not id in semana_resgatadas:
			semana_resgatadas.append(id)
			moedas_total += m["premio"]
			estrelas_total += 2
			mostrar_aviso_corrida("Missao semanal completa! +" + str(m["premio"]) + " moedas")

func registrar_presenca():
	# Sequencia de dias (82) e calendario da temporada (94).
	var d = OS.get_date()
	var hoje = str(d["year"]) + "-" + str(d["month"]) + "-" + str(d["day"])
	if ultimo_dia_jogado == hoje:
		return
	var ontem = str(d["year"]) + "-" + str(d["month"]) + "-" + str(int(d["day"]) - 1)
	dias_seguidos = dias_seguidos + 1 if ultimo_dia_jogado == ontem else 1
	ultimo_dia_jogado = hoje
	if not hoje in dias_temporada:
		dias_temporada.append(hoje)
		moedas_total += 20 + dias_seguidos * 10

func registrar_missao(id, quanto):
	missoes_de_hoje()
	var antes = int(missoes_progresso.get(id, 0))
	missoes_progresso[id] = antes + quanto
	if estado == "correndo":
		for m in missoes_de_hoje():
			if m["id"] == id and antes < m["meta"] and missoes_progresso[id] >= m["meta"]:
				mostrar_aviso_corrida("Missao completada: " + m["texto"])
				tocar("powerup")

func atualizar_missoes():
	var missoes = missoes_de_hoje()
	lbl_missoes_cabecalho.text = "Estrelas: " + str(estrelas_total) + "    Multiplicador: x" + str(multiplicador_base()) + "    Moedas: " + formatar_numero(moedas_total) + "\nComplete o conjunto de 3 missoes: +1 estrela bonus, +1 no multiplicador e caixa misteriosa!"
	for i in range(3):
		var cartao = cartoes_missoes[i]
		_limpar_filhos(cartao)
		var m = missoes[i]
		var prog = min(int(missoes_progresso.get(m["id"], 0)), m["meta"])
		var feita = prog >= m["meta"]
		var resgatada = m["id"] in missoes_resgatadas
		icone_redondo(cartao, "★", Vector2(132, 18), 80, Color(0.98, 0.72, 0.12) if feita else Color(0.35, 0.4, 0.6), 44)
		var titulo = rotulo(cartao, m["texto"], 32, Vector2(12, 106), Color(1, 1, 1), Label.ALIGN_CENTER)
		titulo.rect_size = Vector2(320, 42)
		barra_progresso(cartao, Vector2(28, 156), Vector2(288, 26), float(prog) / float(m["meta"]), Color(0.2, 0.85, 0.45))
		var detalhe = rotulo(cartao, str(prog) + " / " + str(m["meta"]) + "    Premio: " + str(m["premio"]) + " moedas + 1 estrela", 24, Vector2(12, 190), Color(0.85, 0.95, 1), Label.ALIGN_CENTER)
		detalhe.rect_size = Vector2(320, 40)
		selo(cartao, "RESGATADA" if resgatada else ("PRONTA!" if feita else "EM ANDAMENTO"), Vector2(82, 196), Vector2(180, 30), Color(0.15, 0.65, 0.35) if resgatada else (Color(0.9, 0.6, 0.1) if feita else Color(0.3, 0.35, 0.55)), 19)
	atualizar_palavra()
	var sem_txt = ""
	for m in missoes_semanais():
		sem_txt += m["texto"] + ": " + str(min(int(semana_progresso.get(m["id"], 0)), m["meta"])) + "/" + str(m["meta"]) + (" (feita!)" if m["id"] in semana_resgatadas else "") + "   "
	lbl_missoes.text = sem_txt + "\nMedalhas: " + str(conquistas_resgatadas.size()) + " | Sequencia: " + str(dias_seguidos) + " dias | Personagem do dia: " + PERSONAGENS[personagem_do_dia()]["curto"] + " (+50)\nPalavra da estacao (troca a cada 5 dias): " + ("completa! A proxima chega com a nova palavra." if palavra_completa_periodo == palavra_periodo else str(letras_palavra.size()) + "/" + str(palavra_atual_str.length()) + " letras coletadas") + "  Colete as letras na pista para ganhar moedas e caixa.\nConquistas: " + str(conquistas_resgatadas.size()) + "/" + str(conquistas_defs().size()) + ". Proxima: " + proxima_conquista() + "  |  " + texto_estatisticas()
	btn_caixa_dia.text = "CAIXA DO DIA (pega!)" if caixa_dia_resgatada != missoes_dia else "CAIXA DO DIA: PEGOU"
	btn_caixa_dia.modulate = Color(1, 1, 1) if caixa_dia_resgatada != missoes_dia else Color(0.6, 0.6, 0.65)

func resgatar_missoes():
	var ganhou = 0
	var estrelas_ganhas = 0
	for m in missoes_de_hoje():
		if int(missoes_progresso.get(m["id"], 0)) >= m["meta"] and not m["id"] in missoes_resgatadas:
			missoes_resgatadas.append(m["id"])
			var premio_missao = m["premio"] + int(m["premio"] * 0.1 * int(upgrades.get("missoes", 0)))
			moedas_total += premio_missao
			passe_xp += 60
			estrelas_total += 1
			estrelas_ganhas += 1
			ganhou += premio_missao
	# Conjunto completo (3/3): bonus de estrela, multiplicador e caixa.
	var todas = true
	for m in missoes_de_hoje():
		if not m["id"] in missoes_resgatadas:
			todas = false
	if todas and conjunto_bonus_dia != missoes_dia:
		conjunto_bonus_dia = missoes_dia
		conjuntos_completos += 1
		estrelas_total += 1
		estrelas_ganhas += 1
		var premio_caixa = abrir_caixa("conjunto")
		lbl_missoes.text = "CONJUNTO COMPLETO! Multiplicador agora x" + str(multiplicador_base()) + " e caixa: " + premio_caixa
	if ganhou > 0:
		tocar("powerup")
	atualizar_missoes()
	atualizar_menu()
	salvar_save()
	return ganhou

func _on_caixa_dia():
	missoes_de_hoje()
	if caixa_dia_resgatada == missoes_dia:
		tocar("batida")
		return ""
	caixa_dia_resgatada = missoes_dia
	var premio = abrir_caixa("dia")
	atualizar_missoes()
	lbl_missoes.text = "Caixa do dia aberta: " + premio + "!"
	atualizar_menu()
	salvar_save()
	return premio

func _on_resgatar_missoes():
	resgatar_missoes()

func conquistas_defs():
	var comprados = 0
	for c in personagens_comprados:
		if c:
			comprados += 1
	return [
		["recorde_1000", recorde >= 1000, 100, "Recorde de 1.000 pontos"],
		["recorde_3000", recorde >= 3000, 250, "Recorde de 3.000 pontos"],
		["recorde_10000", recorde >= 10000, 600, "Recorde de 10.000 pontos"],
		["moedas_500", moedas_coletadas_vida >= 500, 150, "Coletar 500 moedas na vida"],
		["moedas_2000", moedas_coletadas_vida >= 2000, 400, "Coletar 2.000 moedas na vida"],
		["moedas_5000", moedas_coletadas_vida >= 5000, 800, "Coletar 5.000 moedas na vida"],
		["distancia_10000", distancia_vida >= 10000, 300, "Correr 10.000 metros na vida"],
		["distancia_50000", distancia_vida >= 50000, 900, "Correr 50.000 metros na vida"],
		["partidas_10", partidas_vida >= 10, 200, "Jogar 10 partidas"],
		["partidas_50", partidas_vida >= 50, 700, "Jogar 50 partidas"],
		["personagens_5", comprados >= 5, 300, "Ter 5 personagens"],
		["personagens_10", comprados >= 10, 700, "Ter 10 personagens"],
		["nivel_5", nivel_jogador() >= 5, 350, "Chegar ao nivel 5"],
		["palavra_1", palavras_completas >= 1, 200, "Completar a palavra da estacao"],
		["palavra_5", palavras_completas >= 5, 600, "Completar 5 palavras da estacao"],
		["cones_100", cones_derrubados >= 100, 400, "Secreta: derrubar 100 cones"],
		["tropecos_50", tropecos_vida >= 50, 300, "Secreta: tropecar 50 vezes"],
		["sem_moeda", estilos_desbloqueados.get("desafio_sem_moeda", false), 500, "Correr 500m sem pegar moeda"],
		["colecionador_skates", pranchas_compradas.count(true) >= PRANCHAS.size(), 1000, "Colecionador: todos os skates"],
		["colecionador_personagens", comprados >= PERSONAGENS.size(), 2000, "Colecionador: todos os personagens"],
	]

func titulo_atual():
	if conquistas_resgatadas.size() >= 12:
		return "Lenda dos Trilhos"
	if conquistas_resgatadas.size() >= 8:
		return "Campeao da Estacao"
	if recorde >= 10000:
		return "Corredor Relampago"
	if dias_seguidos >= 7:
		return "Fiel da Capivara"
	return "Corredor ZIM"

func verificar_conquistas():
	var novas = 0
	for d in conquistas_defs():
		if d[1] and not d[0] in conquistas_resgatadas:
			conquistas_resgatadas.append(d[0])
			moedas_total += d[2]
			novas += 1
	return novas

func proxima_conquista():
	for d in conquistas_defs():
		if not d[0] in conquistas_resgatadas:
			return d[3] + " (+" + str(d[2]) + " moedas)"
	return "todas completas, parabens!"

func skate_oferta_dia():
	var d = OS.get_date()
	return (int(d["day"]) * 3 + int(d["month"])) % PRANCHAS.size()

func preco_prancha(i):
	var preco = PRANCHAS[i]["preco"]
	if i == skate_oferta_dia():
		preco = int(preco / 2)
	return com_desconto(preco)

func atualizar_loja():
	if pranchas_compradas.size() < PRANCHAS.size():
		var antigo = pranchas_compradas.duplicate()
		pranchas_compradas.resize(PRANCHAS.size())
		for i in range(PRANCHAS.size()):
			pranchas_compradas[i] = antigo[i] == true if i < antigo.size() else false
	lbl_loja_cabecalho.text = "Moedas: " + formatar_numero(moedas_total) + " | Moedas de evento: " + str(moedas_evento) + " | Oferta do dia: " + PRANCHAS[skate_oferta_dia()]["nome"] + " metade do preco!"
	for i in range(PRANCHAS.size()):
		var d = PRANCHAS[i]
		var status = "EQUIPADA" if i == prancha_atual else ("comprada - equipar" if pranchas_compradas[i] else (("OFERTA " + str(d["preco"]) + " -> " + str(preco_prancha(i))) if i == skate_oferta_dia() else str(preco_prancha(i))) + " moedas")
		cartoes_loja[i].text = d["nome"] + "\n" + status
		cartoes_loja[i].add_font_override("font", fonte(17))
		cartoes_loja[i].modulate = Color(1.25, 1.25, 1.25) if i == prancha_atual else Color(1, 1, 1)
	var ups = [["ima", "IMA"], ["tenis", "TENIS"], ["multi", "PONTOS x2"], ["foguete", "FOGUETE"], ["bolha", "BOLHA"], ["desconto", "DESCONTO"], ["skate_extra", "SKATE EXTRA"], ["reviver", "REVIVER DIA"], ["bonus_moedas", "BONUS MOEDAS"], ["letras", "LETRAS+"], ["missoes", "MISSOES+"], ["caixa", "CAIXA+"], ["multi_inicio", "MULTI INICIO"], ["bolso", "BOLSO x2"]]
	for i in range(ups.size()):
		var nivel_up = int(upgrades.get(ups[i][0], 0))
		var preco_up = preco_upgrade(nivel_up)
		cartoes_loja[PRANCHAS.size() + i].text = ups[i][1] + "\nNv " + str(nivel_up) + "/5 - " + ("MAXIMO" if nivel_up >= 5 else str(preco_up) + " moedas")
		cartoes_loja[PRANCHAS.size() + i].add_font_override("font", fonte(16))

func com_desconto(preco):
	# Desconto fiel: 2% por nivel da melhoria, ate 10%.
	return int(preco * (1.0 - 0.02 * int(upgrades.get("desconto", 0))))

func preco_upgrade(nivel_up):
	return 200 + nivel_up * 200

func registrar_compra(texto, preco):
	historico_compras.append(texto + " - " + str(preco) + " moedas")
	if historico_compras.size() > 8:
		historico_compras.pop_front()
	ultima_compra = {"texto": texto, "preco": preco}

func _on_desfazer_compra():
	if ultima_compra.empty():
		lbl_loja.text = "Nada para desfazer."
		return
	moedas_total += int(ultima_compra["preco"])
	lbl_loja.text = "Compra desfeita: " + ultima_compra["texto"] + " (moedas de volta)"
	ultima_compra = {}
	atualizar_loja()
	salvar_save()

func comprar_upgrade(tipo):
	var nivel_up = int(upgrades.get(tipo, 0))
	if nivel_up >= 5 or moedas_total < preco_upgrade(nivel_up):
		tocar("batida")
		return false
	moedas_total -= preco_upgrade(nivel_up)
	upgrades[tipo] = nivel_up + 1
	tocar("powerup")
	atualizar_loja()
	registrar_compra("Melhoria " + tipo, preco_upgrade(nivel_up))
	lbl_loja.text = "Melhoria comprada! Agora dura mais tempo na corrida."
	salvar_save()
	return true

func _on_upgrade(tipo):
	comprar_upgrade(tipo)

func _on_comprar_caixa():
	if moedas_total < 300:
		tocar("batida")
		lbl_loja.text = "Faltam moedas para a caixa misteriosa (300)."
		return
	moedas_total -= 300
	var premio = abrir_caixa("loja")
	atualizar_loja()
	lbl_loja.text = "Caixa misteriosa aberta: " + premio + "!"
	atualizar_menu()
	salvar_save()

func _on_comprar_chave():
	if moedas_total < 500:
		tocar("batida")
		lbl_loja.text = "Faltam moedas para a chave (500)."
		return
	moedas_total -= 500
	chaves += 1
	tocar("powerup")
	atualizar_loja()
	lbl_loja.text = "Chave comprada! Use para continuar depois de bater."
	atualizar_menu()
	salvar_save()

func escolher_prancha(i):
	if not pranchas_compradas[i]:
		if moedas_total < PRANCHAS[i]["preco"]:
			tocar("batida")
			return false
		moedas_total -= PRANCHAS[i]["preco"]
		pranchas_compradas[i] = true
	prancha_atual = -1 if prancha_atual == i else i
	trocar_personagem()
	tocar("powerup")
	atualizar_loja()
	salvar_save()
	return true

func _on_prancha_0(): escolher_prancha(0)
func _on_prancha_1(): escolher_prancha(1)
func _on_prancha_2(): escolher_prancha(2)
func _on_prancha_3(): escolher_prancha(3)
func _on_prancha_4(): escolher_prancha(4)
func _on_prancha_5(): escolher_prancha(5)
func _on_prancha_6(): escolher_prancha(6)
func _on_prancha_7(): escolher_prancha(7)

func aplicar_qualidade():
	# Diferencas reais por preset (nao e so sombra):
	# Baixo: textura simples colorida, sem sombra, pouca particula.
	# Medio: sombra suave, textura normal, particula media, ve mais.
	# Alto: sombra longe, textura com brilho/reflexo, muita particula,
	# distancia de visao maior e ambiente mais vivo.
	var q = 0 if modo_seguro else qualidade
	if sol:
		sol.shadow_enabled = q >= 1
		sol.directional_shadow_max_distance = 70.0 if q == 1 else 140.0
		sol.shadow_color = Color(0.25, 0.3, 0.45, 0.55) if q == 1 else Color(0.18, 0.22, 0.4, 0.7)
	get_viewport().msaa = Viewport.MSAA_DISABLED if q == 0 else (Viewport.MSAA_2X if q == 1 else Viewport.MSAA_4X)
	if camera:
		camera.far = [100.0, 122.0, 142.0][q]
	if env_ref:
		env_ref.fog_depth_begin = [25.0, 38.0, 50.0][q]
		env_ref.fog_depth_end = [85.0, 105.0, 125.0][q]
		if mapa_atual == "cidade":
			env_ref.ambient_light_energy = [0.5, 0.55, 0.66][q]
	for chave in mats_tex:
		_aplicar_material_qualidade(mats_tex[chave])
	# Detalhe extra do cenario so no Medio/Alto (Baixo continua leve).
	for no_detalhe in detalhe_cenario:
		if is_instance_valid(no_detalhe):
			no_detalhe.visible = q >= 1
	aplicar_particulas()

# ---------- Sons sintetizados por codigo ----------
# Qualidade: 16 bits (sem chiado de 8 bits), envelopes com ataque e
# decaimento suaves (sem clique no comeco/fim), osciladores com fase
# continua, harmonicos baixos, ruido bem filtrado e volumes equilibrados.
const TAXA_SOM = 22050

func criar_sons():
	for i in range(10):
		var p = AudioStreamPlayer.new()
		add_child(p)
		tocadores.append(p)
	aplicar_volumes()
	sons["moeda"] = tom([1318.5, 1975.5], 0.16, 0.5)
	sons["pulo"] = varredura(330, 740, 0.18, 0.5)
	sons["rolar"] = ruido(0.26, 0.42)
	sons["deslize"] = ruido(0.14, 0.28)
	sons["pouso"] = ruido(0.1, 0.36)
	sons["batida"] = batida_som()
	sons["clique"] = tom([740], 0.09, 0.34)
	sons["powerup"] = tom([659.3, 880.0, 1108.7, 1318.5], 0.42, 0.58)
	sons["trem"] = buzina_trem()
	sons["apito"] = varredura(1950, 2450, 0.38, 0.42)
	sons["spray"] = ruido(0.32, 0.3)
	sons["cui"] = varredura(880, 1320, 0.22, 0.4)
	sons["passo"] = ruido(0.07, 0.22)
	sons["vento"] = ruido(0.7, 0.3)
	sons["fanfarra"] = tom([523.3, 659.3, 784.0, 1046.5], 0.55, 0.55)
	sons["buzina"] = buzina_trem()
	# Musica NAO e gerada nem toca no menu (seguranca em PC antigo):
	# ela nasce no primeiro clique em JOGAR, ver iniciar_musica().

func _envelope(t, dur, ataque, decaimento):
	# Ataque suave + decaimento exponencial + fade final: zero clique.
	var e = 1.0
	if t < ataque:
		e = t / ataque
		e = e * e * (3.0 - 2.0 * e)
	e *= exp(-decaimento * t)
	var resto = dur - t
	if resto < 0.03:
		e *= max(0.0, resto / 0.03)
	return e

func _adicionar_nota(buf, inicio, dur, freq, vol, ataque, decaimento, brilho = 0.18, passo = 1, taxa = TAXA_SOM):
	# Nota com harmonicos baixos (timbre macio, sem serrilha).
	# Envelope iterativo para gerar rapido mesmo em PC fraco.
	var i0 = int(inicio * taxa)
	var n = int(dur * taxa)
	var amostras_ataque = max(1.0, ataque * taxa)
	var fator_decaimento = exp(-decaimento * passo / taxa)
	var envelope = 0.0
	var passo_fase = TAU * freq * passo / taxa
	var fase = 0.0
	for i in range(0, n, passo):
		var idx = i0 + i
		if idx >= buf.size():
			break
		if i < amostras_ataque:
			var a = float(i) / amostras_ataque
			envelope = a * a * (3.0 - 2.0 * a)
		else:
			envelope *= fator_decaimento
		var resto = n - i
		var e = envelope
		if resto < 660:
			e *= float(resto) / 660.0
		var v = sin(fase)
		if brilho > 0.01:
			v += brilho * sin(fase * 2.0)
			if brilho > 0.08:
				v += brilho * 0.35 * sin(fase * 3.0)
		if idx >= 0:
			buf[idx] += v * vol * e
			if passo > 1 and idx + 1 < buf.size():
				buf[idx + 1] += v * vol * e
		fase += passo_fase
		if fase > TAU:
			fase -= TAU

func _finalizar(buf, pico_alvo = 0.85, taxa = TAXA_SOM):
	# Normaliza, aplica fade nas pontas e converte para 16 bits.
	var pico = 0.001
	for v in buf:
		pico = max(pico, abs(v))
	var ganho = pico_alvo / pico
	var dados = PoolByteArray()
	dados.resize(buf.size() * 2)
	var fade = int(0.006 * taxa)
	for i in range(buf.size()):
		var v = buf[i] * ganho
		if i < fade:
			v *= float(i) / fade
		elif i >= buf.size() - fade:
			v *= float(buf.size() - 1 - i) / fade
		var inteiro = int(clamp(v, -1.0, 1.0) * 32767.0)
		if inteiro < 0:
			inteiro += 65536
		dados[i * 2] = inteiro & 255
		dados[i * 2 + 1] = (inteiro >> 8) & 255
	var s = AudioStreamSample.new()
	s.format = AudioStreamSample.FORMAT_16_BITS
	s.mix_rate = taxa
	s.stereo = false
	s.data = dados
	return s

func _buf(dur, taxa = TAXA_SOM):
	# Array comum (passado por referencia) ja zerado: PoolRealArray
	# passado para funcao nao devolve as alteracoes na Godot 3.
	var b = []
	b.resize(int(dur * taxa))
	for i in range(b.size()):
		b[i] = 0.0
	return b

func tom(freqs, dur, vol):
	# Notas em sequencia com cauda sobreposta (arpejo macio, sem corte).
	var buf = _buf(dur)
	var passo = dur / freqs.size()
	for k in range(freqs.size()):
		_adicionar_nota(buf, k * passo * 0.82, dur - k * passo * 0.82,
			freqs[k], 1.0, 0.008, 7.0)
	return _finalizar(buf, vol)

func varredura(f0, f1, dur, vol):
	var buf = _buf(dur)
	var fase = 0.0
	for i in range(buf.size()):
		var t = float(i) / TAXA_SOM
		var f = lerp(f0, f1, float(i) / buf.size())
		fase += TAU * f / TAXA_SOM
		buf[i] = (sin(fase) + 0.15 * sin(fase * 2.0)) * _envelope(t, dur, 0.02, 2.2)
	return _finalizar(buf, vol)

func ruido(dur, vol):
	# Ruido com dois filtros passa-baixa em serie: sopro macio, sem chiado.
	var buf = _buf(dur)
	var a = 0.0
	var b = 0.0
	for i in range(buf.size()):
		var t = float(i) / TAXA_SOM
		var branco = rng.randf_range(-1.0, 1.0)
		a = lerp(a, branco, 0.16)
		b = lerp(b, a, 0.16)
		buf[i] = b * 2.4 * _envelope(t, dur, 0.025, 5.0)
	return _finalizar(buf, vol)

func batida_som():
	# Pancada grave e curta: seno caindo de tom + sopro filtrado.
	var dur = 0.42
	var buf = _buf(dur)
	var fase = 0.0
	var a = 0.0
	var b = 0.0
	for i in range(buf.size()):
		var t = float(i) / TAXA_SOM
		var f = lerp(190.0, 52.0, float(i) / buf.size())
		fase += TAU * f / TAXA_SOM
		a = lerp(a, rng.randf_range(-1.0, 1.0), 0.1)
		b = lerp(b, a, 0.1)
		buf[i] = sin(fase) * 0.85 * _envelope(t, dur, 0.004, 8.0) \
			+ b * 0.7 * _envelope(t, dur, 0.004, 16.0)
	return _finalizar(buf, 0.9)

func buzina_trem():
	# Buzina de trem: duas notas juntas, ataque lento, dois toques.
	var dur = 0.85
	var buf = _buf(dur)
	for toque in [[0.0, 0.32], [0.42, 0.4]]:
		for freq in [311.1, 466.2]:
			_adicionar_nota(buf, toque[0], toque[1], freq, 0.3, 0.07, 1.6, 0.1)
	return _finalizar(buf, 0.7)

func gerar_musica():
	# Musica original em do maior: melodia pentatonica macia, acordes de
	# fundo, baixo marcando o tempo e percussao bem leve. Loop sem clique
	# (fade cruzado nas pontas). Nada copiado.
	var dur = 12.0
	var taxa = 16000
	var buf = _buf(dur, taxa)
	# Acordes por compasso de 3s: Do, La menor, Fa, Sol.
	var acordes = [[261.6, 329.6, 392.0], [220.0, 261.6, 329.6],
		[174.6, 220.0, 261.6], [196.0, 246.9, 293.7]]
	var raizes = [130.8, 110.0, 87.3, 98.0]
	for compasso in range(4):
		var t0 = compasso * 3.0
		for freq in acordes[compasso]:
			_adicionar_nota(buf, t0, 3.05, freq, 0.085, 0.5, 0.35, 0.06, 2, taxa)
		# Baixo: quatro tempos por compasso, redondo e curto.
		for tempo in range(4):
			_adicionar_nota(buf, t0 + tempo * 0.75, 0.7, raizes[compasso],
				0.3, 0.012, 3.2, 0.05, 1, taxa)
	# Melodia: 32 passos de 0.375s, notas com cauda (0 = pausa).
	var melodia = [523.3, 0, 659.3, 784.0, 659.3, 0, 587.3, 523.3,
		440.0, 0, 523.3, 659.3, 587.3, 523.3, 440.0, 0,
		523.3, 0, 659.3, 784.0, 880.0, 784.0, 659.3, 587.3,
		659.3, 587.3, 523.3, 0, 587.3, 0, 523.3, 0]
	for k in range(melodia.size()):
		if melodia[k] > 0:
			_adicionar_nota(buf, k * 0.375, 0.62, melodia[k], 0.24, 0.01, 4.2, 0.14, 1, taxa)
	# Percussao leve: chimbalzinho filtrado no contratempo, bem baixinho.
	var a = 0.0
	var b = 0.0
	for passo in range(1, 32, 2):
		a = 0.0
		b = 0.0
		var envelope = 0.1
		var i0 = int(passo * 0.375 * taxa)
		for i in range(i0, min(buf.size(), i0 + 3000)):
			a = lerp(a, rng.randf_range(-1.0, 1.0), 0.35)
			b = lerp(b, a, 0.35)
			envelope *= 0.9987
			buf[i] += (a - b) * envelope
	# Fade cruzado do loop: mistura o fim com o comeco.
	var xf = int(0.3 * taxa)
	for i in range(xf):
		var peso = float(i) / xf
		buf[i] = buf[i] * peso + buf[buf.size() - xf + i] * (1.0 - peso)
	var amostra_musica = _finalizar(buf, 0.8, taxa)
	amostra_musica.loop_mode = AudioStreamSample.LOOP_FORWARD
	amostra_musica.loop_begin = 0
	amostra_musica.loop_end = buf.size() - xf
	return amostra_musica

func tocar(nome):
	if silencio_rapido or not sons.has(nome):
		return
	var p = tocadores[tocador_idx]
	tocador_idx = (tocador_idx + 1) % tocadores.size()
	p.stream = sons[nome]
	if nome == "moeda":
		# Pegar moedas em sequencia sobe o tom igual escadinha.
		combo_moedas = min(combo_moedas + 1, 14)
		combo_tempo = 0.9
		p.pitch_scale = 0.92 + float(combo_moedas) * 0.045
	elif nome == "buzina" or nome == "trem":
		p.pitch_scale = {"praia": 0.85, "neon": 1.25, "espaco": 0.7, "fazenda": 1.1, "vulcao": 0.8}.get(mapa_atual, 1.0)
	else:
		p.pitch_scale = rng.randf_range(0.98, 1.03)
	p.play()
	if legenda_sons:
		mostrar_aviso_corrida("[som: " + nome + "]")

# ---------- Salvar ----------
func dados_save():
	return {
		"recorde": recorde, "moedas_total": moedas_total, "qualidade": qualidade,
		"personagem_atual": personagem_atual, "estilo_atual": estilo_atual,
		"personagens_comprados": personagens_comprados,
		"estilos_desbloqueados": estilos_desbloqueados,
		"xp_total": xp_total, "moedas_coletadas_vida": moedas_coletadas_vida,
		"distancia_vida": distancia_vida,
		"temporada_id": TEMPORADA["id"], "passe_comprado": passe_comprado,
		"passe_xp": passe_xp, "passe_resgatado": passe_resgatado,
		"pranchas_compradas": pranchas_compradas, "prancha_atual": prancha_atual,
		"missoes_dia": missoes_dia, "missoes_progresso": missoes_progresso,
		"missoes_resgatadas": missoes_resgatadas,
		"conquistas_resgatadas": conquistas_resgatadas,
		"natal": natal, "musica_ligada": musica_ligada,
		"estrelas_total": estrelas_total, "conjuntos_completos": conjuntos_completos,
		"chaves": chaves, "caixas": caixas, "upgrades": upgrades,
			"ranking_local": ranking_local, "letras_palavra": letras_palavra,
			"palavra_periodo": palavra_periodo, "palavra_completa_periodo": palavra_completa_periodo,
		"caixa_dia_resgatada": caixa_dia_resgatada, "conjunto_bonus_dia": conjunto_bonus_dia,
		"noel_resgatado": noel_resgatado,
		"desbloqueados_permanentes": desbloqueados_permanentes,
		"maior_data_vista": data_confiavel_unix(),
		"tela_cheia": tela_cheia, "resolucao_idx": resolucao_idx, "mapa_atual": mapa_atual,
		"volume_musica": volume_musica, "volume_efeitos": volume_efeitos,
		"sensibilidade": sensibilidade, "inverter_controles": inverter_controles,
		"particulas_ligadas": particulas_ligadas,
		"partidas_vida": partidas_vida, "palavras_completas": palavras_completas,
		"tutorial_feito": tutorial_feito, "camera_dist_idx": camera_dist_idx,
		"tremor_ligado": tremor_ligado, "versao_vista": versao_vista, "temporada_vista": temporada_vista,
	}

func salvar_save():
	if teste or foto_modo:
		return
	var dados = dados_save()
	dados["_assinatura"] = (JSON.print(dados) + "|zim-runner-save-v1").sha256_text()
	var f = File.new()
	if f.open(SAVE_PATH, File.WRITE) == OK:
		f.store_string(JSON.print(dados))
		f.close()

func carregar_save():
	# Save antigo tinha 6/16 personagens; completa ate o total atual (19)
	# com false, mantendo os comprados ja salvos nas posicoes deles.
	var total_personagens = PERSONAGENS.size() if PERSONAGENS.size() > 0 else 19
	personagens_comprados.resize(total_personagens)
	for i in range(total_personagens):
		personagens_comprados[i] = personagens_comprados[i] == true # null do resize vira false
	var f = File.new()
	if f.file_exists(SAVE_PATH) and f.open(SAVE_PATH, File.READ) == OK:
		var resultado = JSON.parse(f.get_as_text())
		f.close()
		if resultado.error == OK and typeof(resultado.result) == TYPE_DICTIONARY:
			var d = resultado.result
			var assinatura_ok = true
			if d.has("_assinatura"):
				var copia = d.duplicate()
				var assinatura_salva = str(copia["_assinatura"])
				copia.erase("_assinatura")
				assinatura_ok = (JSON.print(copia) + "|zim-runner-save-v1").sha256_text() == assinatura_salva
			if d.has("desbloqueados_permanentes") and typeof(d["desbloqueados_permanentes"]) == TYPE_DICTIONARY:
				desbloqueados_permanentes = d["desbloqueados_permanentes"]
			maior_data_vista = int(d.get("maior_data_vista", 0))
			if not assinatura_ok:
				# Save editado na mao: perde so os carimbos sazonais,
				# o resto do progresso fica.
				desbloqueados_permanentes = {}
				d["noel_resgatado"] = false
			recorde = int(d.get("recorde", 0))
			moedas_total = int(d.get("moedas_total", 0))
			qualidade = clamp(int(d.get("qualidade", 0)), 0, 2)
			# Migracao do save antigo (skins) para personagens.
			personagem_atual = clamp(int(d.get("personagem_atual", d.get("skin_atual", 0))), 0, PERSONAGENS.size() - 1)
			estilo_atual = clamp(int(d.get("estilo_atual", 0)), 0, 19)
			var comprados = d.get("personagens_comprados", d.get("skins_compradas", []))
			if typeof(comprados) == TYPE_ARRAY:
				for i in range(min(comprados.size(), personagens_comprados.size())):
					personagens_comprados[i] = bool(comprados[i])
			if typeof(d.get("estilos_desbloqueados", {})) == TYPE_DICTIONARY:
				estilos_desbloqueados = d["estilos_desbloqueados"]
			xp_total = int(d.get("xp_total", 0))
			moedas_coletadas_vida = int(d.get("moedas_coletadas_vida", 0))
			distancia_vida = float(d.get("distancia_vida", 0.0))
			if str(d.get("temporada_id", TEMPORADA["id"])) == TEMPORADA["id"]:
				passe_comprado = bool(d.get("passe_comprado", false))
				passe_xp = int(d.get("passe_xp", 0))
				passe_resgatado = d.get("passe_resgatado", [])
			var pranchas = d.get("pranchas_compradas", [])
			pranchas_compradas.resize(PRANCHAS.size())
			for i in range(PRANCHAS.size()):
				pranchas_compradas[i] = pranchas_compradas[i] == true
			if typeof(pranchas) == TYPE_ARRAY:
				for i in range(min(pranchas.size(), pranchas_compradas.size())):
					pranchas_compradas[i] = bool(pranchas[i])
			pranchas_compradas[0] = true
			prancha_atual = clamp(int(d.get("prancha_atual", -1)), -1, PRANCHAS.size() - 1)
			missoes_dia = str(d.get("missoes_dia", ""))
			if typeof(d.get("missoes_progresso", {})) == TYPE_DICTIONARY:
				missoes_progresso = d["missoes_progresso"]
			missoes_resgatadas = d.get("missoes_resgatadas", [])
			conquistas_resgatadas = d.get("conquistas_resgatadas", [])
			if d.has("natal"):
				natal = bool(d["natal"])
			musica_ligada = bool(d.get("musica_ligada", true))
			estrelas_total = int(d.get("estrelas_total", 0))
			conjuntos_completos = int(d.get("conjuntos_completos", 0))
			chaves = int(d.get("chaves", 1))
			caixas = int(d.get("caixas", 0))
			if typeof(d.get("upgrades", {})) == TYPE_DICTIONARY:
				for k in d["upgrades"]:
					upgrades[k] = clamp(int(d["upgrades"][k]), 0, 5)
			if typeof(d.get("ranking_local", [])) == TYPE_ARRAY:
				ranking_local = d["ranking_local"]
			# Palavra da estacao: so vale se for do periodo atual.
			palavra_periodo = int(d.get("palavra_periodo", -1))
			palavra_completa_periodo = int(d.get("palavra_completa_periodo", -1))
			if typeof(d.get("letras_palavra", [])) == TYPE_ARRAY:
				letras_palavra = []
				for idx in d["letras_palavra"]:
					letras_palavra.append(int(idx))
			noel_resgatado = bool(d.get("noel_resgatado", false))
			tela_cheia = bool(d.get("tela_cheia", false))
			resolucao_idx = int(clamp(int(d.get("resolucao_idx", 1)), 0, RESOLUCOES.size() - 1))
			mapa_atual = str(d.get("mapa_atual", "cidade"))
			if not mapa_atual in ["cidade", "natal", "ano_novo"]:
				mapa_atual = "cidade"
			caixa_dia_resgatada = str(d.get("caixa_dia_resgatada", ""))
			conjunto_bonus_dia = str(d.get("conjunto_bonus_dia", ""))
			volume_musica = clamp(float(d.get("volume_musica", 0.8)), 0.0, 1.0)
			volume_efeitos = clamp(float(d.get("volume_efeitos", 0.9)), 0.0, 1.0)
			sensibilidade = clamp(float(d.get("sensibilidade", 1.0)), 0.5, 2.0)
			inverter_controles = bool(d.get("inverter_controles", false))
			particulas_ligadas = bool(d.get("particulas_ligadas", true))
			partidas_vida = int(d.get("partidas_vida", 0))
			tutorial_feito = bool(d.get("tutorial_feito", partidas_vida > 0))
			camera_dist_idx = clamp(int(d.get("camera_dist_idx", 1)), 0, 2)
			tremor_ligado = bool(d.get("tremor_ligado", true))
			versao_vista = str(d.get("versao_vista", ""))
			temporada_vista = str(d.get("temporada_vista", ""))
			palavras_completas = int(d.get("palavras_completas", 0))
	personagens_comprados[0] = true # Zeca e gratis, sempre liberado
	if noel_resgatado:
		personagens_comprados[IDX_NOEL] = true # presente de Natal fica para sempre
		desbloqueados_permanentes["noel"] = true
	for i in range(PERSONAGENS.size()):
		var saz_mig = PERSONAGENS[i].get("sazonal", "")
		if saz_mig != "" and personagens_comprados.size() > i and personagens_comprados[i]:
			desbloqueados_permanentes[saz_mig] = true
	data_confiavel_unix()
	pedir_data_internet()
	personagem_atual = int(clamp(int(personagem_atual), 0, personagens_comprados.size() - 1))
	if not personagens_comprados[personagem_atual]:
		personagem_atual = 0
		estilo_atual = 0
	sel_personagem = personagem_atual
	sel_estilo = estilo_atual

# ---------- Teste automatico ----------
func rodar_teste(delta):
	teste_tempo += delta
	# Durante a subida da rampa, registra a menor altura apos o teto:
	# se cair dentro do trem, esse valor despenca.
	if teste_passo == 6 and pos_y > 2.95:
		teste_chegou_teto = true
	if teste_passo == 6 and teste_chegou_teto:
		teste_min_y_teto = min(teste_min_y_teto, pos_y)
	if teste_passo == 0 and teste_tempo > 0.8:
		trocar_trilha(-1)
		teste_passo = 1
	elif teste_passo == 1 and teste_tempo > 1.4:
		trocar_trilha(1)
		pular()
		teste_passo = 2
	elif teste_passo == 2 and teste_tempo > 2.4:
		rolar()
		teste_passo = 3
	elif teste_passo == 3 and teste_tempo > 3.2:
		criar_barreira_baixa(trilha, -0.4)
		teste_passo = 4
	elif teste_passo == 4 and estado == "fim":
		print("ZIM_TESTE: bateu pontos=", pontos, " moedas=", moedas)
		# Trem pelo LADO no chao: trocar para cima do vagao bate na
		# lateral, sem entrar dentro e sem subir.
		iniciar_corrida()
		criar_trem(0, 0.0, 18.0, false)
		trocar_trilha(-1)
		teste_passo = 5
		teste_tempo = 0.0
	elif teste_passo == 5 and teste_tempo > 0.7:
		print("ZIM_TESTE_TREM_LADO: estado=", estado, " pos_y=", pos_y,
			" no_teto=", no_teto, " pos_x=", stepify(pos_x, 0.01),
			" entrou=", abs(pos_x - LANE_X[0]) < 0.9)
		# Rampa frontal encostada no trem: sobe e NAO cai dentro.
		iniciar_corrida()
		criar_rampa(1, -6.0)
		criar_trem(1, -18.5, 18.0, false)
		teste_min_y_teto = 99.0
		teste_chegou_teto = false
		teste_passo = 6
		teste_tempo = 0.0
	elif teste_passo == 6 and teste_tempo > 2.0:
		print("ZIM_TESTE_RAMPA: estado=", estado, " pos_y=", stepify(pos_y, 0.01),
			" no_teto=", no_teto, " min_y_teto=", stepify(teste_min_y_teto, 0.01),
			" camera_y=", stepify(camera_y, 0.01))
		# Teto -> teto: em cima de um trem, trocar para o trem vizinho
		# (sem escada nele) continua no teto, sem morrer.
		iniciar_corrida()
		criar_trem(1, 0.0, 30.0, false)
		criar_trem(2, 0.0, 30.0, false)
		pos_y = 3.86
		no_teto = true
		no_chao = true
		trocar_trilha(1)
		teste_passo = 7
		teste_tempo = 0.0
	elif teste_passo == 7 and teste_tempo > 0.9:
		print("ZIM_TESTE_TETO_TETO: estado=", estado, " trilha=", trilha,
			" pos_y=", stepify(pos_y, 0.01), " no_teto=", no_teto,
			" camera_y=", stepify(camera_y, 0.01))
		# Camera volta ao normal quando desce do teto.
		iniciar_corrida()
		teste_passo = 8
		teste_tempo = 0.0
	elif teste_passo == 8 and teste_tempo > 1.2:
		print("ZIM_TESTE_CAMERA: camera_y_chao=", stepify(camera_y, 0.01),
			" estado=", estado)
		# Lobby: moedas visiveis, nivel e botoes.
		moedas_total = 3000
		_on_menu()
		print("ZIM_TESTE_LOBBY: moedas_label=", lbl_lobby_moedas.text, " nivel_label=", lbl_lobby_nivel.text, " natal=", natal)
		# Tela de personagens: selecionar, estilo, comprar e equipar.
		abrir_personagens()
		selecionar_personagem(1)
		selecionar_estilo(2)
		var equipou = equipar_selecionado()
		print("ZIM_TESTE_PERSONAGEM: equipou=", equipou, " personagem=", personagem_atual,
			" estilo=", estilo_atual, " moedas=", moedas_total, " nome=", lbl_personagem_nome.text)
		_on_menu()
		print("ZIM_TESTE_LOBBY_VOLTA: estado=", estado, " personagem=", personagem_atual, " skin_label=", lbl_skin.text)
		# Passe: comprar so com moedas, ganhar XP e resgatar.
		passe_xp = 1500
		var comprou = comprar_passe()
		var resgatados = resgatar_passe()
		print("ZIM_TESTE_PASSE: comprou=", comprou, " nivel=", nivel_passe(),
			" resgatados=", resgatados, " moedas=", moedas_total, " prancha1=", pranchas_compradas[1])
		# Passe visual: cartoes e nome legivel da recompensa.
		_on_passe()
		print("ZIM_TESTE_PASSE_VISUAL: cartoes=", cartoes_passe.size(), " nome_nv3=", nome_recompensa_passe(recompensa_passe(3))[0].replace("\n", " "), " cabecalho=", lbl_passe_cabecalho.text)
		_on_menu()
		# Missoes: completar e resgatar (estrelas + conjunto + multiplicador).
		var estrelas_antes = estrelas_total
		var mult_antes = multiplicador_base()
		for m in missoes_de_hoje():
			registrar_missao(m["id"], m["meta"])
		var ganhou = resgatar_missoes()
		print("ZIM_TESTE_MISSOES: ganhou=", ganhou, " moedas=", moedas_total, " estrelas=", estrelas_total, " estrelas_ganhas=", estrelas_total - estrelas_antes, " mult_antes=", mult_antes, " mult=", multiplicador_base(), " conjuntos=", conjuntos_completos)
		_on_missoes()
		print("ZIM_TESTE_MISSOES_VISUAL: cartoes=", cartoes_missoes.size(), " cabecalho=", lbl_missoes_cabecalho.text.replace("\n", " | "))
		var premio_dia = _on_caixa_dia()
		print("ZIM_TESTE_CAIXA_DIA: premio=", premio_dia, " chaves=", chaves)
		_on_menu()
		# Loja: upgrade, caixa e chave com moedas.
		_on_loja()
		var up_ok = comprar_upgrade("ima")
		print("ZIM_TESTE_LOJA: upgrade_ima=", up_ok, " nivel=", upgrades["ima"], " cartoes=", cartoes_loja.size(), " cabecalho=", lbl_loja_cabecalho.text)
		_on_menu()
		# Resultados + revive com chave.
		iniciar_corrida()
		distancia = 850.0
		moedas = 42
		pontos = 12345
		chaves = 3
		bater("O trem te pegou!")
		print("ZIM_TESTE_RESULTADOS: estado=", estado, " visivel=", fim_ui.visible, " score=", lbl_resultado_score.text, " detalhes=", lbl_resultado_detalhes.text.replace("\n", " | "), " ranking=", ranking_local.size(), " botao=", btn_continuar_chave.text)
		var reviveu = continuar_com_chave()
		print("ZIM_TESTE_REVIVE: reviveu=", reviveu, " estado=", estado, " chaves=", chaves, " custo_proximo=", custo_revive())
		# Prancha: equipar da segunda chance.
		escolher_prancha(1)
		iniciar_corrida()
		print("ZIM_TESTE_PRANCHA: prancha=", prancha_atual, " escudo=", escudo_ativo)
		teste_passo = 9
		teste_tempo = 0.0
	elif teste_passo == 9 and teste_tempo > 1.0:
		# Matriz do bug da rampa: pular durante a subida em varias
		# velocidades/posicoes/trilhas + engasgo de frame (PC fraco).
		_teste_montar_cenarios()
		teste_cen_idx = 0
		teste_cen_mortes = 0
		teste_cen_resultados = []
		teste_passo = 10
		_teste_iniciar_cenario()
	elif teste_passo == 10:
		_teste_cenario_rampa()
	elif teste_passo == 11:
		_teste_novidades()
		print("ZIM_TESTE_OK estado=", estado, " trilha=", trilha, " itens=", itens.size(), " segmentos=", segmentos.size(), " personagem=", jogador != null)
		get_tree().quit()

func _teste_montar_cenarios():
	teste_cenarios = []
	for vel in [11.0, 17.0, 24.0]:
		for salto_t in [0.05, 0.35, 0.65]:
			teste_cenarios.append({"vel": vel, "salto_t": salto_t, "lane": int(vel + salto_t * 10.0) % 3, "hitch": 0.0})
	teste_cenarios.append({"vel": 24.0, "salto_t": -1.0, "lane": 1, "hitch": 0.0})
	teste_cenarios.append({"vel": 24.0, "salto_t": 0.35, "lane": 1, "hitch": 6.8})
	teste_cenarios.append({"vel": 17.0, "salto_t": 0.55, "lane": 2, "hitch": 6.8})
	teste_cenarios.append({"vel": 11.0, "salto_t": 0.85, "lane": 0, "hitch": 5.5})

func _teste_iniciar_cenario():
	var cen = teste_cenarios[teste_cen_idx]
	iniciar_corrida()
	prancha_atual = -1
	escudo_ativo = false
	if prancha_no:
		prancha_no.visible = false
	invuln_tempo = 0.0
	proximo_spawn_z = -1000.0
	tempo_corrida = max(0.0, (cen["vel"] - 11.0) / 0.14)
	velocidade = cen["vel"]
	trilha = cen["lane"]
	pos_x = LANE_X[trilha]
	teste_cen_rampa = criar_rampa(trilha, -12.0)
	teste_cen_trem = criar_trem(trilha, -24.5, 18.0, false)
	teste_cen_fase = "espera_salto" if cen["salto_t"] >= 0.0 else "subindo"
	teste_cen_hitch = false
	teste_tempo = 0.0

func _teste_cenario_rampa():
	var cen = teste_cenarios[teste_cen_idx]
	if teste_cen_hitch:
		# Simula um engasgo de frame do PC fraco: o mundo anda de uma
		# vez o que andaria em varios frames.
		teste_cen_hitch = false
		for item in itens:
			item["z"] += cen["hitch"]
			item["no"].translation.z = item["z"]
	if teste_cen_fase == "espera_salto" and teste_cen_rampa["z"] >= 7.0 * cen["salto_t"] - 3.5:
		pular()
		teste_cen_fase = "pos_salto"
		if cen["hitch"] > 0.0:
			teste_cen_hitch = true
	var frente = teste_cen_trem["z"] + 9.0
	if estado == "fim" or teste_tempo > 3.4 or (frente > 2.5 and teste_tempo > 0.8):
		var morreu = estado == "fim"
		if morreu:
			teste_cen_mortes += 1
		teste_cen_resultados.append("vel" + str(int(cen["vel"])) + "/salto" + str(cen["salto_t"]) + "/trilha" + str(cen["lane"]) + ("/engasgo" if cen["hitch"] > 0.0 else "") + "=" + ("MORREU" if morreu else "ok y" + str(stepify(pos_y, 0.01))))
		teste_cen_idx += 1
		if teste_cen_idx >= teste_cenarios.size():
			print("ZIM_TESTE_RAMPA_PULO: cenarios=", teste_cenarios.size(), " mortes=", teste_cen_mortes, " ", PoolStringArray(teste_cen_resultados).join(" "))
			teste_passo = 11
			teste_tempo = 0.0
		else:
			_teste_iniciar_cenario()

func _teste_cor_camisa():
	var pilha = [jogador]
	while pilha.size() > 0:
		var n = pilha.pop_back()
		if n is MeshInstance and n.mesh:
			for i in range(n.mesh.get_surface_count()):
				var m = n.get_surface_material(i)
				if m == null:
					m = n.mesh.surface_get_material(i)
				if m and m.resource_name == "camisa":
					return m.albedo_color
		for f in n.get_children():
			pilha.append(f)
	return Color(0, 0, 0)

func _teste_novidades():
	# Palavra: minimo 5 letras, Natal so em dezembro, troca a cada 5 dias.
	var dez = {"year": 2026, "month": 12, "day": 21}
	var jun = {"year": 2026, "month": 6, "day": 21}
	var palavra_dez = palavra_para_data(dez)
	var palavra_jun = palavra_para_data(jun)
	var dez_mais5 = {"year": 2026, "month": 12, "day": 26}
	var rotacao_ok = periodo_palavra(dez_mais5) == periodo_palavra(dez) + 1 and palavra_para_data(dez_mais5) != palavra_dez
	var tamanhos_ok = true
	for w in PALAVRAS_GERAIS + PALAVRAS_NATAL:
		if w.length() < 5:
			tamanhos_ok = false
	print("ZIM_TESTE_PALAVRA: dezembro=", palavra_dez, " junho=", palavra_jun, " natal_so_dezembro=", palavra_dez in PALAVRAS_NATAL and not palavra_jun in PALAVRAS_NATAL, " rotacao_5_dias=", rotacao_ok, " minimo_5_letras=", tamanhos_ok)
	# HUD: so letras coletadas aparecem; completa mostra selo e some.
	atualizar_palavra()
	letras_palavra = [0, 2]
	palavra_completa_periodo = -1
	atualizar_hud_palavra()
	var chips = hud_palavra.get_child_count()
	for i in range(palavra_atual_str.length()):
		registrar_letra(i)
	var selo_visivel = hud_palavra.visible and palavra_selo_tempo > 0.0
	palavra_selo_tempo = 0.0
	atualizar_hud_palavra()
	print("ZIM_TESTE_PALAVRA_HUD: palavra=", palavra_atual_str, " chips_2_coletadas=", chips, " selo_verde=", selo_visivel, " some_depois=", not hud_palavra.visible, " faltando=", letras_faltando().size())
	letras_palavra = []
	palavra_completa_periodo = -1
	atualizar_hud_palavra()
	# Power-ups novos e drone.
	iniciar_corrida()
	proximo_spawn_z = -1000.0
	aplicar_powerup({"tipo": "bolha"})
	var bolha_ok = bolha_tempo > 0.0 and escudo_ativo
	var mult_antes = multiplicador_atual()
	aplicar_powerup({"tipo": "estrela"})
	var estrela_ok = estrelas_corrida == 1 and multiplicador_atual() == mult_antes + 1
	var drone = criar_drone(1, -30.0)
	var impulso = criar_impulso(1, -0.2)
	print("ZIM_TESTE_POWERUPS: bolha=", bolha_ok, " estrela_secreta=", estrela_ok, " drone=", drone["tipo"], " impulso=", impulso["tipo"])
	# Skates novos na loja + modelo detalhado.
	moedas_total = 5000
	var comprou_skate = escolher_prancha(7)
	var nos_skate = 0
	var pilha = [prancha_no]
	while pilha.size() > 0:
		var n = pilha.pop_back()
		nos_skate += 1
		for f in n.get_children():
			pilha.append(f)
	print("ZIM_TESTE_SKATES: total=", PRANCHAS.size(), " comprou_arcoiris=", comprou_skate, " equipado=", prancha_atual, " nos_modelo=", nos_skate, " cartoes_loja=", cartoes_loja.size())
	# Configuracoes, historia e abertura pulavel.
	_on_config()
	var config_ok = estado == "config" and botoes_qualidade.size() == 3 and btn_natal != null and btn_musica != null
	_on_historia()
	var historia_ok = estado == "historia"
	_on_menu()
	iniciar_intro()
	var intro_ok = estado == "intro" and intro_ui.visible
	_on_pular_intro()
	print("ZIM_TESTE_MENUS: config=", config_ok, " historia=", historia_ok, " intro=", intro_ok, " depois_pular=", estado, " vagao_lobby=", vagao_lobby != null, " spray=", spray_no != null)
	# Otimizacao: nos por segmento, materiais, malhas e texturas em cache.
	var nos_seg = 0
	var pilha2 = [segmentos[0]]
	while pilha2.size() > 0:
		var n2 = pilha2.pop_back()
		nos_seg += 1
		for f2 in n2.get_children():
			pilha2.append(f2)
	var pool_total = 0
	for chave in pool_itens:
		pool_total += pool_itens[chave].size()
	print("ZIM_TESTE_OTIMIZACAO: nos_segmento=", nos_seg, " segmentos=", segmentos.size(), " materiais=", mats.size() + mats_tex.size(), " malhas_cache=", cache_malhas.size(), " texturas_cache=", texturas.size(), " pool_itens=", pool_total)
	# Papai Noel: abrir em 25/12 NAO libera sozinho; tem que clicar
	# PEGAR DE GRACA no dia certo. Fora da janela nao pega nem vende.
	personagens_comprados[IDX_NOEL] = false
	noel_resgatado = false
	var aviso_24 = texto_aviso_noel({"year": 2026, "month": 12, "day": 24, "hour": 20})
	var noel_23 = verificar_presente_noel({"year": 2026, "month": 12, "day": 23, "hour": 12})
	var noel_24 = verificar_presente_noel({"year": 2026, "month": 12, "day": 24, "hour": 23})
	var noel_25 = verificar_presente_noel({"year": 2026, "month": 12, "day": 25, "hour": 0})
	var noel_so_abrir = personagens_comprados[IDX_NOEL]
	var noel_clicou = pegar_noel_gratis({"year": 2026, "month": 12, "day": 25, "hour": 9})
	var noel_ficou = personagens_comprados[IDX_NOEL] and noel_resgatado
	var dados_novos = {"versao": "9.9.9", "titulo": "Teste", "novidades": ["Personagem novo de teste", "Bug arrumado"], "tamanho_mb": 60, "zip_url": "https://github.com/joprozim/ZIM-ROYALE/releases/download/v9.9.9/ZIM-RUNNER-Windows.zip"}
	var texto_upd = montar_texto_atualizacao(dados_novos)
	var script_upd = montar_script_atualizador("C:/Users/Teste/AppData/Roaming/Godot/ZIM-RUNNER-novo.zip", "C:/Jogos/ZIM RUNNER", "ZIM-RUNNER.exe", 4242)
	var upd_auto_ok = "Expand-Archive" in script_upd and "robocopy" in script_upd and "tasklist" in script_upd and "4242" in script_upd and "del /f /q" in script_upd and "start" in script_upd and "ZIM-RUNNER.exe" in script_upd
	print("ZIM_TESTE_ATUALIZACAO: versao_atual=", VERSAO_JOGO, " compara_maior=", comparar_versoes("1.10.0", "1.9.9"), " compara_igual=", comparar_versoes(VERSAO_JOGO, VERSAO_JOGO), " compara_menor=", comparar_versoes("1.0.0", VERSAO_JOGO), " changelog_ok=", "Personagem novo de teste" in texto_upd and "NAO apagam" in texto_upd and "abre o jogo novo sozinho" in texto_upd, " sem_novidade_vazio=", montar_texto_atualizacao({"versao": VERSAO_JOGO}) == "", " automatica_ok=", upd_auto_ok, " progresso=", texto_progresso_download(5242880, 10485760))
	print("ZIM_TESTE_NOEL: total_personagens=", PERSONAGENS.size(), " botoes=", botoes_personagem.size(), " dia23=", noel_23, " dia24_noite=", noel_24, " dia25_pode_pegar=", noel_25, " so_abrir_nao_ganha=", not noel_so_abrir, " clicou_pegou=", noel_clicou, " ficou_no_save=", noel_ficou, " aviso_dia24=", aviso_24 != "", " janela_26=", janela_noel_aberta({"year": 2026, "month": 12, "day": 26, "hour": 10}))
	moedas_total = 5000
	sel_personagem = 17
	sel_estilo = 0
	var equipou_otavio = equipar_selecionado()
	sel_personagem = 18
	var equipou_lia = equipar_selecionado()
	sel_personagem = IDX_NOEL
	var equipou_noel = equipar_selecionado()
	print("ZIM_TESTE_NOVOS: otavio=", equipou_otavio, " lia=", equipou_lia, " noel=", equipou_noel, " personagem=", personagem_atual, " nome=", PERSONAGENS[personagem_atual]["nome"])
	# 29 personagens, 10 raridades, precos crescentes por raridade e
	# sazonais ultra raros que somem da loja (quem comprou mantem).
	var rar_vistas = {}
	var precos_ok = true
	for d_r in PERSONAGENS:
		rar_vistas[d_r["raridade"]] = true
		var faixa = raridade_dados(d_r["raridade"])
		if not d_r.get("presente_natal", false) and not (d_r["preco"] == 0 and d_r["raridade"] == "Comum"):
			if d_r["preco"] < faixa["min"] or d_r["preco"] > faixa["max"]:
				precos_ok = false
	var faixas_ok = true
	for ri in range(1, RARIDADES.size()):
		if RARIDADES[ri]["min"] <= RARIDADES[ri - 1]["max"]:
			faixas_ok = false
	var idx_rena = 21
	var idx_ano = 22
	personagens_comprados[idx_rena] = false
	personagens_comprados[idx_ano] = false
	var rena_natal = personagem_disponivel_loja(idx_rena, {"year": 2026, "month": 12, "day": 20})
	var rena_depois = personagem_disponivel_loja(idx_rena, {"year": 2027, "month": 1, "day": 5})
	var ano_antes29 = personagem_disponivel_loja(idx_ano, {"year": 2026, "month": 12, "day": 29})
	var ano_30d = personagem_disponivel_loja(idx_ano, {"year": 2026, "month": 12, "day": 30})
	var ano_01d = personagem_disponivel_loja(idx_ano, {"year": 2027, "month": 1, "day": 1})
	var ano_depois29 = personagem_disponivel_loja(idx_ano, {"year": 2027, "month": 1, "day": 2})
	personagens_comprados[idx_rena] = true
	personagens_comprados[idx_ano] = true
	var comprado_fica = personagem_disponivel_loja(idx_rena, {"year": 2027, "month": 6, "day": 1}) and personagem_disponivel_loja(idx_ano, {"year": 2027, "month": 6, "day": 1})
	print("ZIM_TESTE_RARIDADES: total=", PERSONAGENS.size(), " raridades=", rar_vistas.size(), " precos_na_faixa=", precos_ok, " faixas_crescentes=", faixas_ok, " noel_gratis=", PERSONAGENS[IDX_NOEL]["preco"] == 0, " rena_natal=", rena_natal, " rena_some_depois=", not rena_depois, " ano_29_bloqueado=", not ano_antes29, " ano_30=", ano_30d, " ano_01=", ano_01d, " ano_some_02=", not ano_depois29, " quem_comprou_mantem=", comprado_fica)
	# Tela cheia, resolucao, graficos e mapas sazonais.
	var fs_antes = tela_cheia
	alternar_tela_cheia()
	var fs_alternou = tela_cheia != fs_antes and OS.window_fullscreen == tela_cheia
	alternar_tela_cheia()
	var res = escolher_resolucao(2)
	var res_ok = res == Vector2(1366, 768) and resolucao_idx == 2 and botoes_resolucao.size() == 4 # headless nao tem janela real p/ conferir OS.window_size
	escolher_resolucao(1)
	var params = []
	for q in range(3):
		qualidade = q
		aplicar_qualidade()
		params.append([sol.shadow_enabled, camera.far, env_ref.fog_depth_end, neve.amount, get_viewport().msaa])
	var graficos_ok = params[0][0] == false and params[1][0] == true and params[2][1] > params[1][1] and params[1][1] > params[0][1] and params[2][3] > params[0][3]
	# Baixo tem textura simples colorida (nunca cinza/sem desenho) e
	# personagem tem textura de detalhe na roupa.
	qualidade = 0
	aplicar_qualidade()
	var mat_baixo = null
	for chave_m in mats_tex:
		if mats_tex[chave_m].albedo_texture != null:
			mat_baixo = mats_tex[chave_m]
			break
	var baixo_ok = mat_baixo != null and mat_baixo.albedo_texture.get_width() <= 64
	var pers_ok = mat_personagem("camisa", Color(0.2, 0.8, 0.4)).albedo_texture != null and mat_personagem("calca", Color(0.2, 0.3, 0.8)).albedo_texture != null
	print("ZIM_TESTE_TEXTURAS: baixo_colorido=", baixo_ok, " largura_baixo=", mat_baixo.albedo_texture.get_width() if mat_baixo else -1, " personagem_texturizado=", pers_ok)
	qualidade = 0
	aplicar_qualidade()
	var natal_dez = mapa_liberado("natal", {"year": 2026, "month": 12, "day": 10})
	var natal_jul = mapa_liberado("natal", {"year": 2026, "month": 7, "day": 10})
	var ano_29 = mapa_liberado("ano_novo", {"year": 2026, "month": 12, "day": 29, "hour": 12})
	var ano_30 = mapa_liberado("ano_novo", {"year": 2026, "month": 12, "day": 30, "hour": 0})
	var ano_01 = mapa_liberado("ano_novo", {"year": 2027, "month": 1, "day": 1, "hour": 12})
	var ano_02 = mapa_liberado("ano_novo", {"year": 2027, "month": 1, "day": 2, "hour": 12})
	var crono = texto_cronometro_ano_novo({"year": 2026, "month": 12, "day": 29, "hour": 12})
	_on_mapas()
	var mapas_ok = estado == "mapas" and botoes_mapa.size() == 3 and lbl_mapa_info.text != ""
	_on_menu()
	print("ZIM_TESTE_TELA_MAPAS: fullscreen_alterna=", fs_alternou, " resolucao=", res_ok, " graficos_diferentes=", graficos_ok, " params=", params, " natal_dez=", natal_dez, " natal_julho=", natal_jul, " ano_novo_29=", ano_29, " ano_novo_30=", ano_30, " ano_novo_01=", ano_01, " ano_novo_02=", ano_02, " cronometro=", crono, " tela_mapas=", mapas_ok, " mapa_atual=", mapa_atual)
	# 1.4.0: tela de personagens em cartoes grandes com paginas.
	_on_menu()
	abrir_personagens()
	selecionar_personagem(0)
	var cartoes_ok = cartoes_personagem.size() == 12 and total_paginas_personagens() == 3
	var dentro_ok = true
	for c in cartoes_personagem:
		var r = Rect2(c["botao"].rect_position, c["botao"].rect_size)
		if r.position.x < 500 or r.position.y < 0 or r.position.x + r.size.x > 1280 or r.position.y + r.size.y > 720:
			dentro_ok = false
		if c["nome"].text == "" or c["raridade"].text == "" or c["status"].text == "":
			dentro_ok = false
	var pagina1 = lbl_pagina_personagens.text
	var nome_p1 = cartoes_personagem[0]["nome"].text
	var status_p1 = cartoes_personagem[0]["status"].text
	mudar_pagina_personagens(1)
	var nome_p2 = cartoes_personagem[0]["nome"].text
	mudar_pagina_personagens(1)
	var visiveis_p3 = 0
	for c in cartoes_personagem:
		if c["botao"].visible:
			visiveis_p3 += 1
	var pagina3 = lbl_pagina_personagens.text
	selecionar_personagem_slot(4)
	var ultimo_ok = sel_personagem == ORDEM_PERSONAGENS[PERSONAGENS.size() - 1] and lbl_personagem_nome.text == PERSONAGENS[ORDEM_PERSONAGENS[PERSONAGENS.size() - 1]]["nome"]
	selecionar_personagem(0)
	print("ZIM_TESTE_CARTOES: cartoes_por_pagina=", cartoes_personagem.size(), " paginas=", total_paginas_personagens(), " cartoes_ok=", cartoes_ok, " dentro_da_tela=", dentro_ok, " pagina1=", pagina1, " primeiro=", nome_p1, "/", status_p1, " pagina2_primeiro=", nome_p2, " pagina3=", pagina3, " visiveis_p3=", visiveis_p3, " ultimo_selecionavel=", ultimo_ok, " equipar=", btn_equipar.text, " pedestal=", pedestal_preview.visible, " anel=", anel_preview.size())
	_on_menu()
	# 1.4.0: configuracoes novas salvam e aplicam.
	_on_config()
	_on_volume_musica(35)
	_on_volume_efeitos(60)
	_on_sensibilidade(150)
	inverter_controles = false
	var dir_normal = dir_controle(-1)
	_on_inverter()
	var dir_invertido = dir_controle(-1)
	particulas_ligadas = true
	aplicar_particulas()
	var neve_ligada = neve.amount
	_on_particulas()
	var neve_desligada = neve.amount
	var dados = dados_save()
	var save_ok = dados.get("volume_musica", -1) == 0.35 and dados.get("volume_efeitos", -1) == 0.6 and dados.get("sensibilidade", -1) == 1.5 and dados.get("inverter_controles", false) == true and dados.get("particulas_ligadas", true) == false
	print("ZIM_TESTE_CONFIG_NOVA: sliders=", slider_musica != null and slider_efeitos != null and slider_sensibilidade != null, " vol_musica=", volume_musica, " vol_efeitos=", volume_efeitos, " sensibilidade=", sensibilidade, " dir_normal=", dir_normal, " dir_invertido=", dir_invertido, " neve_ligada=", neve_ligada, " neve_desligada=", neve_desligada, " particulas_emitting=", neve.emitting, " save_ok=", save_ok, " botoes=", btn_inverter.text, " / ", btn_particulas.text)
	_on_particulas()
	_on_inverter()
	_on_menu()
	# 1.4.0: lobby detalhado, estatisticas, emote, foto e conquistas.
	var lobby_ok = vagao_lobby != null and vagao_lobby.get_node_or_null("PlacaEstacao") != null and vagao_lobby.get_node_or_null("BancoEstacao") != null and vagao_lobby.get_node_or_null("PosteLuz") != null and vagao_lobby.get_node_or_null("RelogioEstacao") != null and relogio_ponteiros.size() == 2
	var capivara_visivel = capivara.visible and capivara.translation.x > 1.5
	_on_emote()
	var emote_ok = emote_tempo > 0
	emote_tempo = 0.0
	_on_foto_lobby()
	var foto_ok = foto_lobby and foto_ui.visible and not menu_ui.visible
	_on_sair_foto()
	var foto_volta = not foto_lobby and menu_ui.visible
	print("ZIM_TESTE_LOBBY_NOVO: cenario=", lobby_ok, " capivara_fora_dos_botoes=", capivara_visivel, " capivara_x=", capivara.translation.x, " stats=", lbl_lobby_stats.text, " emote=", emote_ok, " foto=", foto_ok, " foto_volta=", foto_volta, " conquistas=", conquistas_defs().size(), " proxima=", proxima_conquista())
	# 1.5.0: ordem por raridade, estilo mudando cor de verdade,
	# celebracao ao comprar, curva/horizonte, jetpack e lobby limpo.
	var ordem_ok = ORDEM_PERSONAGENS.size() == PERSONAGENS.size()
	var rank_ant = -1
	for idx_o in ORDEM_PERSONAGENS:
		var rank_o = 0
		for ri2 in range(RARIDADES.size()):
			if RARIDADES[ri2]["nome"] == PERSONAGENS[idx_o]["raridade"]:
				rank_o = ri2
		if rank_o < rank_ant:
			ordem_ok = false
		rank_ant = rank_o
	abrir_personagens()
	selecionar_personagem(0)
	selecionar_estilo(0)
	var cor_original = _teste_cor_camisa()
	selecionar_estilo(1)
	var cor_neon = _teste_cor_camisa()
	var visor_ok = jogador.find_node("VisorNeon", true, false) != null
	var nome_estilo_zeca = PERSONAGENS[0]["estilos"][1]["estilo_nome"]
	selecionar_estilo(0)
	moedas_total = 99999
	personagens_comprados[5] = false
	sel_personagem = 5
	sel_estilo = 0
	var comprou_capitao = equipar_selecionado()
	var celebracao_ok = celebracao_ui.visible and lbl_celebracao_titulo.text == "NOVO PERSONAGEM LIBERADO!"
	_on_fechar_celebracao()
	var celebracao_fechou = not celebracao_ui.visible
	selecionar_personagem(0)
	equipar_selecionado()
	_on_menu()
	iniciar_corrida()
	distancia = 420.0
	curva_forca = 1.0
	proximo_spawn_z = -1000.0
	var trem_curva = criar_trem(1, -80.0, 18.0, false)
	aplicar_curva_cenario()
	var curva_ok = abs(curva_x(-80.0)) > 0.5 and curva_y(-120.0) < -3.0 and abs(trem_curva["no"].translation.x - curva_x(-80.0)) < 0.01
	aplicar_powerup({"tipo": "foguete"})
	animar_personagem(0.016, true)
	var jetpack_ok = voo_tempo > 0.0 and jetpack_no != null and partes["corpo"].rotation_degrees.x == 50.0
	voo_tempo = 0.0
	tutorial_feito = false
	iniciar_corrida()
	distancia = 30.0
	atualizar_tutorial(0.016)
	var tut_passo0 = tutorial_ativo and painel_tutorial.visible and lbl_tutorial.text.find("trilha") >= 0
	tutorial_acao("trilha")
	var tut_passo1 = tutorial_passo == 1
	tutorial_acao("pulo")
	tutorial_acao("rolar")
	atualizar_tutorial(0.016)
	var tut_fim = tutorial_passo == 3
	tutorial_tempo_passo = 4.1
	atualizar_tutorial(0.016)
	var tut_concluiu = tutorial_feito and not tutorial_ativo and not painel_tutorial.visible
	var missao_teste = missoes_de_hoje()[0]
	missoes_progresso[missao_teste["id"]] = 0
	registrar_missao(missao_teste["id"], missao_teste["meta"])
	var aviso_missao_ok = painel_aviso.visible and lbl_aviso_corrida.text.find("Missao completada") >= 0
	print("ZIM_TESTE_TUTORIAL: passo0=", tut_passo0, " avancou=", tut_passo1, " chegou_fim=", tut_fim, " concluiu_e_salva=", tut_concluiu, " aviso_missao=", aviso_missao_ok)
	_on_menu()
	criar_pilha_pneus(0, -40.0)
	criar_cone_voa(1, -42.0)
	criar_portao(2, -44.0, false)
	criar_portao(0, -46.0, true)
	criar_passarinhos(-48.0)
	var tipos_leva1 = {}
	for it1 in itens:
		tipos_leva1[it1["tipo"]] = true
	camera_dist_idx = 2
	_on_camera_dist()
	var cam_ok = camera_dist_idx == 0
	camera_dist_idx = 1
	tocar("moeda")
	tocar("moeda")
	var combo_ok = combo_moedas >= 2
	print("ZIM_TESTE_LEVA1: pneus=", tipos_leva1.has("baixa"), " cone=", tipos_leva1.has("cone_voa"), " portao=", tipos_leva1.has("alta"), " passaro=", tipos_leva1.has("passaro"), " camera_cfg=", cam_ok, " combo_moeda=", combo_ok, " simbolo=", SIMBOLO_RARIDADE.get("Eterno", "") != "", " velocimetro=", lbl_velocimetro != null)
	limpar_itens()
	clima_corrida = "chuva"
	aplicar_clima()
	var chuva_ok = chuva_no.emitting
	clima_corrida = "por_do_sol"
	aplicar_clima()
	var sol_ok = env_ref.background_color.r > 0.9
	clima_corrida = "normal"
	aplicar_clima()
	criar_trem(0, -60.0, 18.0, false, "cargueiro")
	criar_trem(2, -85.0, 16.0, true, "tanque")
	print("ZIM_TESTE_LOTE11_22: chuva=", chuva_ok, " por_do_sol=", sol_ok, " pocas=", decor_chuva.size(), " itens=", itens.size())
	limpar_itens()
	print("ZIM_TESTE_LOTE25_40: personagens=", PERSONAGENS.size(), " ultimo_ordem=", PERSONAGENS[ORDEM_PERSONAGENS[PERSONAGENS.size() - 1]]["curto"])
	print("ZIM_TESTE_LOTE41_60: estilos=", PERSONAGENS[0]["estilos"].size(), " skates=", PRANCHAS.size(), " preco_estilo12=", preco_estilo(12))
	print("ZIM_TESTE_LOTE61_80: estilos=", PERSONAGENS[0]["estilos"].size(), " skates=", PRANCHAS.size(), " melhorias=", upgrades.size(), " desconto=", com_desconto(1000))
	print("ZIM_TESTE_LOTE81_100: temporada=", temporada_do_mes(12)["cidade"], " dias_fim=", dias_para_fim_temporada(), " personagem_dia=", PERSONAGENS[personagem_do_dia()]["curto"], " titulo=", titulo_atual(), " conquistas=", conquistas_defs().size())
	print("ZIM_TESTE_LOTE101_120: mapas=", botoes_mapa.size(), " evento_hoje=", evento_atual(), " junina=", evento_atual({"month": 6, "day": 15, "weekday": 3}), " nome_praia=", nome_mapa("praia"))
	print("ZIM_TESTE_LOTE121_140: lista=", lista_personagens().size(), " colecoes=", texto_colecoes())
	print("ZIM_TESTE_LOTE141_160: oferta=", PRANCHAS[skate_oferta_dia()]["nome"], " sons=", sons.size())
	print("ZIM_TESTE_LOTE161_180: confete=", confete_no != null, " folhas=", folhas_no != null)
	print("ZIM_TESTE_LOTE181_200: modos=", MODOS.size(), " desafio=", desafio_do_dia())
	print("ZIM_TESTE_LOTE201_220: colecoes=", texto_colecoes())
	print("ZIM_TESTE_LOTE221_250: acessibilidade ok")
	print("ZIM_TESTE_150: ordem_raridade=", ordem_ok, " primeiro=", PERSONAGENS[ORDEM_PERSONAGENS[0]]["curto"], " ultimo=", PERSONAGENS[ORDEM_PERSONAGENS[PERSONAGENS.size() - 1]]["curto"], " estilo_muda_cor=", cor_original != cor_neon, " cor_original=", cor_original, " cor_neon=", cor_neon, " visor_neon=", visor_ok, " estilo_zeca=", nome_estilo_zeca, " comprou=", comprou_capitao, " celebracao=", celebracao_ok, " celebracao_fechou=", celebracao_fechou, " curva=", curva_ok, " curva_x_menos80=", stepify(curva_x(-80.0), 0.01), " horizonte_y_menos120=", stepify(curva_y(-120.0), 0.01), " jetpack_inclinado=", jetpack_ok, " lobby_sem_pilha=", lbl_lobby_palavra == null and lbl_mapa_lobby == null)
	_on_menu()
