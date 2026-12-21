extends Spatial
# ZIM RUNNER: Fuga nos Trilhos
# Runner 3D original na Godot 3.3 (GLES2), leve para PC fraco.
# Genero: correr em 3 trilhas desviando de trens e barreiras.
# Tudo original: personagem, nomes, cores e sons sao nossos.

const LANE_X = [-2.3, 0.0, 2.3]
const SEG_LEN = 20.0
const SEG_COUNT = 9
const SAVE_PATH = "user://zim_runner.json"

var rng = RandomNumberGenerator.new()
var mats = {}
var estado = "menu" # menu, correndo, pausado, fim
var qualidade = 0 # 0 Baixo, 1 Medio, 2 Alto
var recorde = 0
var moedas_total = 0
var personagem_atual = 0
var estilo_atual = 0
var sel_personagem = 0
var sel_estilo = 0
var personagens_comprados = [true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false] # 16 personagens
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
	{"nome": "Prancha de Madeira", "preco": 0, "cor": Color(0.75, 0.5, 0.25), "acento": Color(0.95, 0.3, 0.25)},
	{"nome": "Prancha Foguete", "preco": 400, "cor": Color(0.9, 0.25, 0.2), "acento": Color(1, 0.85, 0.2)},
	{"nome": "Prancha Gelo", "preco": 700, "cor": Color(0.55, 0.85, 1), "acento": Color(1, 1, 1)},
	{"nome": "Prancha Dourada", "preco": 1500, "cor": Color(0.99, 0.8, 0.2), "acento": Color(0.85, 0.12, 0.15)},
]
var pranchas_compradas = [true, false, false, false]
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
var upgrades = {"ima": 0, "tenis": 0, "multi": 0, "foguete": 0}
var ranking_local = [] # [{pontos, moedas, distancia, personagem}]
var ultimo_resultado = {}
var revives_corrida = 0
var voo_tempo = 0.0
var letras_coletadas = [] # palavra do dia: Z I M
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
var btn_equipar
var lbl_passe
var lbl_missoes
var lbl_loja
var foto_tipo = "corrida"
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

func _estilo(nome, base, mudancas):
	var e = base.duplicate()
	for k in mudancas:
		e[k] = mudancas[k]
	e["estilo_nome"] = nome
	return e

func montar_personagens():
	# 16 personagens originais nossos, cada um com modelo proprio em
	# modelos/personagens/ e 3 estilos (Original, Noite Neon, Festa de
	# Natal). O estilo herda o "modelo" da base (duplicate em _estilo) e
	# muda cabelo/roupa/bone/cores pelo nome do material. "curto" e o
	# nome que cabe no botao da grade 4x4.
	var bases = [
		{"nome": "Zeca do Trilho", "curto": "Zeca", "preco": 0, "modelo": "res://modelos/personagens/zeca.glb", "camisa": Color(0.1,0.75,0.45), "calca": Color(0.15,0.25,0.65), "bone": Color(0.95,0.3,0.25), "mochila": Color(0.98,0.65,0.1), "pele": Color(0.72,0.48,0.32), "cabelo": Color(0.16,0.09,0.05), "tenis": Color(0.95,0.3,0.25), "acento": Color(1,0.85,0.2)},
		{"nome": "Bia Grafiteira", "curto": "Bia", "preco": 300, "modelo": "res://modelos/personagens/bia.glb", "camisa": Color(0.98,0.55,0.1), "calca": Color(0.55,0.2,0.75), "bone": Color(0.1,0.85,0.75), "mochila": Color(0.95,0.35,0.65), "pele": Color(0.55,0.36,0.24), "cabelo": Color(0.85,0.2,0.55), "tenis": Color(0.2,0.9,0.5), "acento": Color(1,1,1)},
		{"nome": "Robo de Lata", "curto": "Robo", "preco": 600, "modelo": "res://modelos/personagens/robo.glb", "camisa": Color(0.65,0.7,0.75), "calca": Color(0.4,0.45,0.5), "bone": Color(0.85,0.2,0.2), "mochila": Color(0.3,0.85,0.4), "pele": Color(0.8,0.83,0.87), "cabelo": Color(0.25,0.3,0.35), "tenis": Color(0.85,0.2,0.2), "acento": Color(0.3,0.9,1)},
		{"nome": "Nina Ninja", "curto": "Nina", "preco": 800, "modelo": "res://modelos/personagens/nina.glb", "camisa": Color(0.12,0.12,0.28), "calca": Color(0.08,0.08,0.12), "bone": Color(0.75,0.1,0.18), "mochila": Color(0.25,0.25,0.32), "pele": Color(0.92,0.72,0.55), "cabelo": Color(0.05,0.05,0.08), "tenis": Color(0.12,0.12,0.15), "acento": Color(0.95,0.2,0.25)},
		{"nome": "Rafa Skatista", "curto": "Rafa", "preco": 500, "modelo": "res://modelos/personagens/rafa.glb", "camisa": Color(0.98,0.8,0.15), "calca": Color(0.25,0.5,0.85), "bone": Color(0.15,0.7,0.35), "mochila": Color(0.9,0.3,0.2), "pele": Color(0.62,0.42,0.28), "cabelo": Color(0.3,0.18,0.08), "tenis": Color(0.95,0.95,0.95), "acento": Color(0.9,0.25,0.2)},
		{"nome": "Capitao Respingo", "curto": "Capitao", "preco": 700, "modelo": "res://modelos/personagens/capitao.glb", "camisa": Color(0.15,0.45,0.95), "calca": Color(0.9,0.9,0.92), "bone": Color(0.08,0.15,0.4), "mochila": Color(0.9,0.25,0.3), "pele": Color(0.88,0.65,0.48), "cabelo": Color(0.45,0.25,0.1), "tenis": Color(0.98,0.55,0.15), "acento": Color(1,1,1)},
		{"nome": "Luna Astronauta", "curto": "Luna", "preco": 1500, "modelo": "res://modelos/personagens/luna.glb", "camisa": Color(0.92,0.94,0.98), "calca": Color(0.75,0.78,0.85), "bone": Color(0.85,0.9,1), "mochila": Color(0.98,0.5,0.12), "pele": Color(0.78,0.55,0.4), "cabelo": Color(0.3,0.15,0.55), "tenis": Color(0.55,0.58,0.65), "acento": Color(0.25,0.85,0.95)},
		{"nome": "Zumbi do Beco", "curto": "Zumbi", "preco": 1000, "modelo": "res://modelos/personagens/zumbi.glb", "camisa": Color(0.35,0.25,0.45), "calca": Color(0.32,0.28,0.22), "bone": Color(0.25,0.32,0.25), "mochila": Color(0.45,0.32,0.2), "pele": Color(0.55,0.7,0.5), "cabelo": Color(0.12,0.2,0.12), "tenis": Color(0.4,0.4,0.42), "acento": Color(0.65,0.95,0.3)},
		{"nome": "Rei do Trilho", "curto": "Rei", "preco": 2000, "modelo": "res://modelos/personagens/rei.glb", "camisa": Color(0.7,0.08,0.18), "calca": Color(0.35,0.15,0.55), "bone": Color(0.99,0.8,0.2), "mochila": Color(0.45,0.2,0.65), "pele": Color(0.85,0.62,0.45), "cabelo": Color(0.25,0.15,0.08), "tenis": Color(0.15,0.12,0.15), "acento": Color(0.99,0.8,0.2)},
		{"nome": "Senhor Orelha", "curto": "Orelha", "preco": 1200, "modelo": "res://modelos/personagens/coelho.glb", "camisa": Color(0.18,0.2,0.3), "calca": Color(0.3,0.32,0.38), "bone": Color(0.98,0.75,0.8), "mochila": Color(0.5,0.35,0.2), "pele": Color(0.85,0.85,0.88), "cabelo": Color(0.7,0.7,0.75), "tenis": Color(0.1,0.1,0.12), "acento": Color(0.85,0.15,0.25)},
		{"nome": "DJ Neon", "curto": "DJ Neon", "preco": 900, "modelo": "res://modelos/personagens/dj.glb", "camisa": Color(0.1,0.1,0.16), "calca": Color(0.2,0.12,0.35), "bone": Color(0.95,0.2,0.85), "mochila": Color(0.15,0.8,0.9), "pele": Color(0.45,0.3,0.2), "cabelo": Color(0.15,0.5,0.98), "tenis": Color(0.95,0.2,0.85), "acento": Color(0.2,0.95,0.9)},
		{"nome": "Lili Lutadora", "curto": "Lili", "preco": 1100, "modelo": "res://modelos/personagens/lili.glb", "camisa": Color(0.95,0.25,0.55), "calca": Color(0.4,0.15,0.6), "bone": Color(0.99,0.8,0.2), "mochila": Color(0.85,0.15,0.2), "pele": Color(0.5,0.33,0.22), "cabelo": Color(0.08,0.05,0.08), "tenis": Color(0.95,0.9,0.95), "acento": Color(0.99,0.8,0.2)},
		{"nome": "Vampiro Vini", "curto": "Vini", "preco": 1300, "modelo": "res://modelos/personagens/vampiro.glb", "camisa": Color(0.12,0.1,0.18), "calca": Color(0.1,0.1,0.14), "bone": Color(0.55,0.08,0.15), "mochila": Color(0.3,0.15,0.45), "pele": Color(0.92,0.85,0.8), "cabelo": Color(0.05,0.05,0.08), "tenis": Color(0.08,0.08,0.1), "acento": Color(0.85,0.1,0.18)},
		{"nome": "Alien Zorp", "curto": "Zorp", "preco": 1600, "modelo": "res://modelos/personagens/alien.glb", "camisa": Color(0.7,0.72,0.8), "calca": Color(0.35,0.2,0.6), "bone": Color(0.4,0.95,0.6), "mochila": Color(0.2,0.75,0.85), "pele": Color(0.35,0.85,0.45), "cabelo": Color(0.1,0.45,0.25), "tenis": Color(0.75,0.78,0.85), "acento": Color(0.95,0.95,0.25)},
		{"nome": "Bombeira Bela", "curto": "Bela", "preco": 750, "modelo": "res://modelos/personagens/bombeira.glb", "camisa": Color(0.8,0.18,0.12), "calca": Color(0.22,0.18,0.16), "bone": Color(0.98,0.75,0.15), "mochila": Color(0.6,0.62,0.65), "pele": Color(0.68,0.46,0.32), "cabelo": Color(0.35,0.2,0.1), "tenis": Color(0.12,0.12,0.12), "acento": Color(0.98,0.85,0.2)},
		{"nome": "Capivara Guarda", "curto": "Capivara", "preco": 2500, "modelo": "res://modelos/personagens/capivara_jogavel.glb", "camisa": Color(0.12,0.25,0.55), "calca": Color(0.35,0.25,0.18), "bone": Color(0.1,0.2,0.45), "mochila": Color(0.2,0.55,0.3), "pele": Color(0.55,0.38,0.25), "cabelo": Color(0.35,0.24,0.15), "tenis": Color(0.25,0.18,0.12), "acento": Color(0.99,0.8,0.2)},
	]
	PERSONAGENS = []
	for b in bases:
		var estilos = [
			_estilo("Original", b, {}),
			_estilo("Noite Neon", b, {"camisa": Color(0.12,0.12,0.3), "bone": Color(0.2,0.95,0.9), "mochila": Color(0.85,0.2,0.75), "acento": Color(0.2,0.95,0.9), "tenis": Color(0.2,0.95,0.9), "cabelo": Color(0.2,0.6,0.95)}),
			_estilo("Festa de Natal", b, {"camisa": Color(0.1,0.55,0.3), "calca": Color(0.85,0.12,0.15), "bone": Color(0.85,0.12,0.15), "mochila": Color(0.99,0.8,0.2), "acento": Color(1,1,1), "tenis": Color(0.85,0.12,0.15)}),
		]
		PERSONAGENS.append({"nome": b["nome"], "curto": b["curto"], "preco": b["preco"], "modelo": b["modelo"], "estilos": estilos})

func skin_atual_dict():
	return PERSONAGENS[personagem_atual]["estilos"][estilo_atual]

func nivel_jogador():
	return 1 + int(xp_total / 500)

func multiplicador_base():
	# Estrelas: cada conjunto de 3 missoes completado sobe +1, ate x10.
	return 1 + min(9, conjuntos_completos)

func multiplicador_atual():
	return multiplicador_base() * (2 if mult_tempo > 0 else 1)

func formatar_numero(n):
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
var camera_y = 4.5 # altura suave da camera (sobe no teto do trem)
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

func caixa(pai, pos, tam, cor, nome = ""):
	var mi = MeshInstance.new()
	var cm = CubeMesh.new()
	cm.size = tam
	mi.mesh = cm
	mi.material_override = mat(cor)
	mi.translation = pos
	if nome != "":
		mi.name = nome
	pai.add_child(mi)
	return mi

func esfera(pai, pos, raio, cor, escala = Vector3.ONE):
	var mi = MeshInstance.new()
	var sm = SphereMesh.new()
	sm.radius = raio
	sm.height = raio * 2.0
	sm.radial_segments = 12
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat(cor)
	mi.translation = pos
	mi.scale = escala
	pai.add_child(mi)
	return mi

func cilindro(pai, pos, raio, altura, cor, rot = Vector3.ZERO):
	var mi = MeshInstance.new()
	var cm = CylinderMesh.new()
	cm.top_radius = raio
	cm.bottom_radius = raio
	cm.height = altura
	cm.radial_segments = 12
	mi.mesh = cm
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
	var cm = CylinderMesh.new()
	cm.top_radius = raio_topo
	cm.bottom_radius = raio_base
	cm.height = altura
	cm.radial_segments = 14
	mi.mesh = cm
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
	foto_modo = "--zim-foto" in args or "--zim-foto-lobby" in args or "--zim-foto-personagens" in args or "--zim-foto-passe" in args or "--zim-foto-resultados" in args or "--zim-foto-missoes" in args or "--zim-foto-loja" in args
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
	montar_personagens()
	natal = OS.get_date()["month"] == 12
	carregar_save()
	if modo_seguro:
		qualidade = 0
		musica_ligada = false
	_log("save carregado; criando mundo")
	criar_mundo()
	_log("mundo criado; criando sons")
	criar_sons()
	_log("sons criados; criando menu/lobby")
	criar_ui()
	aplicar_qualidade()
	_log("menu criado; criando cenario")
	criar_segmentos()
	_log("cenario criado; carregando modelo do personagem")
	jogador = criar_personagem(skin_atual_dict())
	_log("personagem carregado; carregando capivara")
	add_child(jogador)
	jogador.translation = Vector3(0, 0, 0)
	jogador.rotation_degrees.y = 0
	capivara = criar_capivara()
	add_child(capivara)
	capivara.translation = Vector3(-1.6, 0, 1.7)
	capivara.rotation_degrees.y = 0
	_log("capivara carregada; abrindo lobby")
	atualizar_menu()
	aplicar_natal()
	_log("lobby aberto: inicializacao completa")
	call_deferred("iniciar_musica")
	if teste or (foto_modo and foto_tipo == "corrida"):
		iniciar_corrida()
	elif foto_modo and foto_tipo == "personagens":
		abrir_personagens()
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
	camera.translation = Vector3(0, 4.5, 7.4)
	camera.rotation_degrees = Vector3(-18, 0, 0)
	camera.fov = 62
	camera.far = 220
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

func criar_segmento(indice):
	var s = Spatial.new()
	# Chao de brita e laterais de grama.
	caixa(s, Vector3(0, -0.26, 0), Vector3(11, 0.5, SEG_LEN), Color(0.45, 0.42, 0.4))
	caixa(s, Vector3(-9.5, -0.32, 0), Vector3(8, 0.4, SEG_LEN), Color(0.3, 0.72, 0.35))
	caixa(s, Vector3(9.5, -0.32, 0), Vector3(8, 0.4, SEG_LEN), Color(0.27, 0.68, 0.32))
	for lane in range(3):
		var x = LANE_X[lane]
		# Dormentes.
		for d in range(10):
			caixa(s, Vector3(x, 0.03, -9.0 + d * 2.0), Vector3(1.7, 0.09, 0.42), Color(0.42, 0.28, 0.16))
		# Trilhos de metal.
		caixa(s, Vector3(x - 0.55, 0.13, 0), Vector3(0.13, 0.14, SEG_LEN), Color(0.75, 0.78, 0.82))
		caixa(s, Vector3(x + 0.55, 0.13, 0), Vector3(0.13, 0.14, SEG_LEN), Color(0.75, 0.78, 0.82))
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
			caixa(s, Vector3(bx, altura / 2.0, bz), Vector3(5.5, altura, 7), cor)
			caixa(s, Vector3(bx, altura + 0.25, bz), Vector3(6.0, 0.5, 7.5), cor.darkened(0.35))
			# Janelas acesas simples.
			for wy in range(int(altura / 1.8)):
				for wx in range(2):
					caixa(s, Vector3(bx - lado * 2.78, 1.4 + wy * 1.8, bz - 1.8 + wx * 3.4), Vector3(0.06, 0.9, 1.1), Color(0.85, 0.93, 1.0))
	criar_decor_natal(s, indice)
	# Arvores redondas simples.
	for k in range(2):
		var lado = -1 if k == 0 else 1
		var tx = lado * 7.6
		var tz = 4.0 - k * 11.0
		cilindro(s, Vector3(tx, 0.9, tz), 0.16, 1.8, Color(0.45, 0.3, 0.18))
		esfera(s, Vector3(tx, 2.5, tz), 1.15, Color(0.22, 0.62, 0.3), Vector3(1, 1.1, 1))
		esfera(s, Vector3(tx + 0.7, 2.0, tz + 0.3), 0.8, Color(0.28, 0.7, 0.34))
	return s

func _decor(no):
	no.visible = natal
	decor_natal.append(no)
	return no

func criar_decor_natal(s, indice):
	# Luzinhas coloridas entre os postes, guirlandas, pinheiros enfeitados,
	# neve nos telhados/grama, presentes e placa da estacao. Tudo original.
	var cores_luz = [Color(1,0.25,0.25), Color(1,0.85,0.25), Color(0.3,0.95,0.45), Color(0.35,0.7,1), Color(0.95,0.45,0.9)]
	for lado in [-1, 1]:
		# Fio de luzinhas com barriga (catenaria simples).
		for i in range(9):
			var t = float(i) / 8.0
			var z = -16.0 + t * 20.0
			var y = 4.85 - sin(t * PI) * 0.55
			_decor(esfera(s, Vector3(lado * 5.0, y, z), 0.11, cores_luz[(i + indice + (1 if lado > 0 else 0)) % cores_luz.size()]))
		# Guirlanda na parede do predio.
		var guirlanda = Spatial.new()
		guirlanda.translation = Vector3(lado * 8.65, 3.1, -5.0)
		s.add_child(guirlanda)
		for i in range(10):
			var ang = float(i) / 10.0 * TAU
			esfera(guirlanda, Vector3(0, sin(ang) * 0.55, cos(ang) * 0.55), 0.17, Color(0.12, 0.5, 0.25))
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
	for i in range(12):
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

func aplicar_natal():
	for no in decor_natal:
		if is_instance_valid(no):
			no.visible = natal
	if neve:
		neve.emitting = natal and not modo_seguro
		neve.amount = 0 if modo_seguro else (70 if qualidade == 0 else (140 if qualidade == 1 else 220))
	aplicar_natal_personagem()
	if lbl_natal_sub:
		lbl_natal_sub.visible = natal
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
	if no is MeshInstance:
		for i in range(no.get_surface_material_count()):
			var m = no.get_surface_material(i)
			if m != null and cores.has(m.resource_name):
				no.set_surface_material(i, mat(cores[m.resource_name]))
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
	gorro_no = raiz.find_node("gorro_mesh", true, false)
	cachecol_no = raiz.find_node("cachecol_mesh", true, false)
	bone_no = raiz.find_node("bone_mesh", true, false)
	aplicar_natal_personagem()
	# Sombra falsa simples (disco escuro achatado).
	var sombra = esfera(raiz, Vector3(0, 0.03, 0), 0.52, Color(0.1, 0.15, 0.1), Vector3(1, 0.06, 1.15))
	sombra.name = "SombraFalsa"
	partes["sombra"] = sombra
	return raiz

func aplicar_natal_personagem():
	if gorro_no:
		gorro_no.visible = natal
	if cachecol_no:
		cachecol_no.visible = natal
	if bone_no:
		bone_no.visible = not natal

func criar_capivara():
	var cena = load("res://modelos/capivara.glb")
	var raiz = cena.instance()
	raiz.name = "Capivara"
	esfera(raiz, Vector3(0, 0.03, 0), 0.62, Color(0.1, 0.15, 0.1), Vector3(1, 0.06, 1.3))
	return raiz

# ---------- Itens do caminho ----------
func novo_item(tipo, lane, z, comp = 1.0):
	var no = Spatial.new()
	no.translation = Vector3(LANE_X[lane], 0, z)
	add_child(no)
	var item = {"no": no, "tipo": tipo, "trilha": lane, "z": z, "comp": comp, "feito": false, "vel_propria": 0.0}
	itens.append(item)
	return item

func criar_moeda(lane, z, altura = 0.85):
	var item = novo_item("moeda", lane, z)
	var m = cilindro(item["no"], Vector3(0, altura, 0), 0.34, 0.09, Color(0.99, 0.8, 0.15), Vector3(90, 0, 0))
	m.name = "Disco"
	cilindro(item["no"], Vector3(0, altura, 0), 0.22, 0.11, Color(1, 0.9, 0.35), Vector3(90, 0, 0))
	if natal:
		# Enfeite de arvore dourado: tampinha e argolinha.
		cilindro(item["no"], Vector3(0, altura + 0.38, 0), 0.09, 0.12, Color(0.85, 0.15, 0.2))
		esfera(item["no"], Vector3(0, altura + 0.52, 0), 0.07, Color(1, 0.85, 0.25), Vector3(1, 1.2, 0.35))
	item["altura"] = altura
	return item

func criar_barreira_baixa(lane, z):
	var item = novo_item("baixa", lane, z)
	# Cavalete listrado para pular.
	for lado in [-0.75, 0.75]:
		caixa(item["no"], Vector3(lado, 0.35, 0), Vector3(0.12, 0.7, 0.12), Color(0.25, 0.25, 0.3))
	for i in range(4):
		var cor = Color(0.95, 0.45, 0.1) if i % 2 == 0 else Color(1, 1, 1)
		caixa(item["no"], Vector3(-0.66 + i * 0.44, 0.72, 0), Vector3(0.44, 0.3, 0.1), cor)
	caixa(item["no"], Vector3(0, 0.38, 0), Vector3(1.7, 0.14, 0.08), Color(0.95, 0.45, 0.1))
	return item

func criar_barreira_alta(lane, z):
	var item = novo_item("alta", lane, z)
	# Placa alta para rolar por baixo.
	for lado in [-0.85, 0.85]:
		caixa(item["no"], Vector3(lado, 1.05, 0), Vector3(0.14, 2.1, 0.14), Color(0.3, 0.32, 0.38))
	caixa(item["no"], Vector3(0, 1.62, 0), Vector3(1.95, 0.95, 0.12), Color(0.2, 0.55, 0.95))
	caixa(item["no"], Vector3(0, 1.62, 0.08), Vector3(1.6, 0.55, 0.05), Color(1, 1, 1))
	caixa(item["no"], Vector3(0, 1.62, 0.12), Vector3(1.2, 0.3, 0.05), Color(0.95, 0.3, 0.25))
	return item

func criar_trem(lane, z, comp, vindo):
	var tipo = "trem_vindo" if vindo else "trem"
	var item = novo_item(tipo, lane, z, comp)
	if vindo:
		item["vel_propria"] = 9.0
	var cores = [Color(0.85, 0.25, 0.2), Color(0.15, 0.5, 0.9), Color(0.15, 0.7, 0.45), Color(0.95, 0.6, 0.1)]
	var cor = cores[rng.randi() % cores.size()]
	var no = item["no"]
	# Corpo do vagao (frente em +z local, virada para o jogador).
	caixa(no, Vector3(0, 1.55, 0), Vector3(2.0, 2.5, comp), cor)
	caixa(no, Vector3(0, 2.92, 0), Vector3(1.85, 0.28, comp - 0.3), cor.darkened(0.3))
	caixa(no, Vector3(0, 0.42, 0), Vector3(1.9, 0.5, comp - 0.4), Color(0.16, 0.16, 0.2))
	# Frente: janela, farois e faixa.
	caixa(no, Vector3(0, 2.15, comp / 2.0 + 0.03), Vector3(1.55, 0.8, 0.08), Color(0.65, 0.85, 1.0))
	caixa(no, Vector3(0, 1.25, comp / 2.0 + 0.03), Vector3(1.9, 0.35, 0.08), Color(1, 1, 1))
	for lado in [-0.62, 0.62]:
		esfera(no, Vector3(lado, 0.85, comp / 2.0 + 0.08), 0.17, Color(1, 0.95, 0.55))
	# Janelas laterais e rodas.
	var n_jan = int(comp / 3.0)
	for i in range(n_jan):
		var jz = -comp / 2.0 + 2.0 + i * 3.0
		for lado in [-1.02, 1.02]:
			caixa(no, Vector3(lado, 2.0, jz), Vector3(0.06, 0.75, 1.5), Color(0.75, 0.9, 1.0))
	if natal:
		caixa(no, Vector3(0, 3.12, 0), Vector3(1.9, 0.14, comp - 0.2), Color(0.97, 0.99, 1))
		for i in range(10):
			var ang = float(i) / 10.0 * TAU
			esfera(no, Vector3(cos(ang) * 0.5, 1.95 + sin(ang) * 0.5, comp / 2.0 + 0.12), 0.15, Color(0.12, 0.5, 0.25))
		esfera(no, Vector3(0, 1.38, comp / 2.0 + 0.14), 0.16, Color(0.9, 0.15, 0.2), Vector3(1.3, 0.7, 0.7))
		var cores_luz = [Color(1,0.25,0.25), Color(1,0.85,0.25), Color(0.3,0.95,0.45), Color(0.35,0.7,1)]
		for i in range(int(comp / 1.6)):
			for lado in [-1.04, 1.04]:
				esfera(no, Vector3(lado, 2.72, -comp / 2.0 + 1.0 + i * 1.6), 0.09, cores_luz[i % cores_luz.size()])
	for rz in [-comp / 2.0 + 1.6, comp / 2.0 - 1.6]:
		for lado in [-0.62, 0.62]:
			cilindro(no, Vector3(lado, 0.34, rz), 0.34, 0.16, Color(0.1, 0.1, 0.12), Vector3(0, 0, 90))
	return item

func criar_rampa(lane, z):
	var item = novo_item("rampa", lane, z, 7.0)
	# Rampa de madeira que sobe ate o teto do vagao (3.05).
	for i in range(7):
		var h = 0.45 + i * 0.43
		caixa(item["no"], Vector3(0, h / 2.0, 3.0 - i * 1.0), Vector3(1.8, h, 1.05), Color(0.65, 0.45, 0.25))
	for lado in [-0.95, 0.95]:
		caixa(item["no"], Vector3(lado, 1.0, 0), Vector3(0.1, 0.12, 7.4), Color(0.95, 0.75, 0.15)).rotation_degrees.x = -23
	return item

func criar_obstaculo_natal(lane, z, tipo):
	var item = novo_item("baixa", lane, z)
	if tipo == "presentes":
		caixa(item["no"], Vector3(0, 0.32, 0), Vector3(1.15, 0.64, 0.8), Color(0.85, 0.15, 0.2))
		caixa(item["no"], Vector3(0, 0.34, 0), Vector3(1.19, 0.66, 0.18), Color(1, 0.85, 0.25))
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
		caixa(item["no"], Vector3(0, 0.95, 0), Vector3(0.85, 0.7, 0.85), Color(0.62, 0.3, 0.95))
		caixa(item["no"], Vector3(0, 1.34, 0), Vector3(0.92, 0.14, 0.92), Color(0.98, 0.75, 0.15))
		caixa(item["no"], Vector3(0, 0.95, 0.44), Vector3(0.2, 0.55, 0.04), Color(1, 0.9, 0.35))
		esfera(item["no"], Vector3(0, 1.5, 0), 0.17, Color(1, 0.85, 0.25))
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
	elif tipo.begins_with("letra_"):
		caixa(item["no"], Vector3(0, 1.05, 0), Vector3(0.78, 0.78, 0.14), Color(0.12, 0.65, 0.95))
		caixa(item["no"], Vector3(0, 1.05, 0.09), Vector3(0.62, 0.62, 0.04), Color(1, 1, 1))
		# Letra desenhada com barrinhas (Z, I ou M).
		var letra = tipo.right(6)
		var cor_l = Color(0.85, 0.15, 0.2)
		if letra == "Z":
			caixa(item["no"], Vector3(0, 1.28, 0.13), Vector3(0.44, 0.11, 0.03), cor_l)
			caixa(item["no"], Vector3(0, 0.82, 0.13), Vector3(0.44, 0.11, 0.03), cor_l)
			caixa(item["no"], Vector3(0, 1.05, 0.13), Vector3(0.12, 0.55, 0.03), cor_l).rotation_degrees.z = 38
		elif letra == "I":
			caixa(item["no"], Vector3(0, 1.05, 0.13), Vector3(0.14, 0.56, 0.03), cor_l)
			caixa(item["no"], Vector3(0, 1.3, 0.13), Vector3(0.4, 0.11, 0.03), cor_l)
			caixa(item["no"], Vector3(0, 0.8, 0.13), Vector3(0.4, 0.11, 0.03), cor_l)
		else:
			for lado in [-0.2, 0.2]:
				caixa(item["no"], Vector3(lado, 1.05, 0.13), Vector3(0.12, 0.56, 0.03), cor_l)
			caixa(item["no"], Vector3(-0.1, 1.16, 0.13), Vector3(0.11, 0.36, 0.03), cor_l).rotation_degrees.z = -32
			caixa(item["no"], Vector3(0.1, 1.16, 0.13), Vector3(0.11, 0.36, 0.03), cor_l).rotation_degrees.z = 32
	elif tipo == "ima":
		esfera(item["no"], Vector3(0, 1.0, 0), 0.42, Color(0.9, 0.2, 0.25), Vector3(1, 1, 0.55))
		caixa(item["no"], Vector3(-0.24, 0.62, 0), Vector3(0.24, 0.4, 0.3), Color(0.92, 0.92, 0.95))
		caixa(item["no"], Vector3(0.24, 0.62, 0), Vector3(0.24, 0.4, 0.3), Color(0.92, 0.92, 0.95))
	else:
		caixa(item["no"], Vector3(0, 0.95, 0), Vector3(0.3, 0.22, 0.62), Color(0.2, 0.9, 0.45))
		caixa(item["no"], Vector3(0, 0.8, 0), Vector3(0.34, 0.1, 0.7), Color(1, 1, 1))
		esfera(item["no"], Vector3(0, 1.35, 0), 0.16, Color(0.98, 0.85, 0.2))
	return item

func gerar_trecho(z):
	# Gera um padrao justo: sempre sobra pelo menos uma trilha livre.
	var sorteio = rng.randf()
	if sorteio < 0.16:
		# Trem parado com rampa (correr no teto) + moedas em cima.
		var lane = rng.randi() % 3
		criar_rampa(lane, z)
		# Frente do trem encostada no topo da rampa (sem vao para cair dentro).
		criar_trem(lane, z - 12.5, 18.0, false)
		for i in range(6):
			criar_moeda(lane, z - 10.0 - i * 2.4, 3.9)
		for i in range(5):
			criar_moeda((lane + 1) % 3, z - i * 2.0)
	elif sorteio < 0.3 and distancia > 250:
		# Trem vindo de frente numa trilha, moedas em outra.
		var lane = rng.randi() % 3
		criar_trem(lane, z - 25.0, 16.0, true)
		for i in range(6):
			criar_moeda((lane + 2) % 3, z - i * 2.0)
	elif sorteio < 0.42:
		# Power-up numa trilha + moedas em outra.
		var tipos = ["ima", "tenis", "multi", "escudo", "moeda_grande", "foguete", "caixa"]
		criar_powerup(rng.randi() % 3, z, tipos[rng.randi() % tipos.size()])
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
					criar_barreira_baixa(lane, z)
				elif r < 0.62:
					criar_barreira_alta(lane, z)
				elif natal and r < 0.82:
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
		# Chave rara e letras da palavra do dia (Z-I-M).
		if rng.randf() < 0.035:
			criar_powerup(rng.randi() % 3, z - 13.0, "chave")
		if rng.randf() < 0.09:
			var faltam = []
			for letra in ["Z", "I", "M"]:
				if not letra in letras_coletadas:
					faltam.append(letra)
			if faltam.size() > 0:
				criar_powerup(rng.randi() % 3, z - 16.0, "letra_" + faltam[rng.randi() % faltam.size()])

func limpar_itens():
	for item in itens:
		item["no"].queue_free()
	itens.clear()

# ---------- Fluxo do jogo ----------
func iniciar_corrida():
	limpar_itens()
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
	revives_corrida = 0
	invuln_tempo = 0.0
	no_teto = false
	camera_y = 4.5
	altura_atual = 0.0
	pulos_corrida = 0
	rolamentos_corrida = 0
	escudo_ativo = prancha_atual >= 0 # prancha equipada = segunda chance
	if prancha_no:
		prancha_no.visible = escudo_ativo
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
	hud.visible = true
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
		item["no"].queue_free()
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
	var sorteio = rng.randf()
	var premio = ""
	if sorteio < 0.4:
		var q = rng.randi_range(120, 350)
		moedas_total += q
		premio = str(q) + " moedas"
	elif sorteio < 0.62:
		chaves += 1
		premio = "1 chave"
	elif sorteio < 0.8:
		var q2 = rng.randi_range(400, 700)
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
	if estado != "correndo" or invuln_tempo > 0 or voo_tempo > 0:
		return
	if escudo_ativo:
		# Segunda chance da prancha/escudo: quebra a prancha e segue.
		escudo_ativo = false
		invuln_tempo = 2.0
		if prancha_no:
			prancha_no.visible = false
		lbl_info.text = "A PRANCHA TE SALVOU!"
		tocar("powerup")
		return
	estado = "fim"
	tocar("batida")
	# Foto das missoes antes, para mostrar o que progrediu na corrida.
	var antes = {}
	for m in missoes_de_hoje():
		antes[m["id"]] = int(missoes_progresso.get(m["id"], 0))
	moedas_total += moedas
	moedas_coletadas_vida += moedas
	distancia_vida += distancia
	var xp_ganho = int(distancia / 10.0) + moedas * 2
	xp_total += xp_ganho
	passe_xp += xp_ganho
	registrar_missao("moedas", moedas)
	registrar_missao("distancia", int(distancia))
	registrar_missao("pulos", pulos_corrida)
	registrar_missao("rolamentos", rolamentos_corrida)
	registrar_missao("partidas", 1)
	verificar_conquistas()
	var novo_recorde = pontos > recorde
	if novo_recorde:
		recorde = pontos
	# Ranking local das 5 melhores corridas.
	ranking_local.append({"pontos": pontos, "moedas": moedas, "distancia": int(distancia), "personagem": PERSONAGENS[personagem_atual]["curto"]})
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
	fim_ui.visible = true
	hud.visible = false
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
		# No teto, trocar de trilha NAO derruba: se houver outro trem ao
		# lado, o jogador passa de teto para teto; se nao houver, ele cai
		# ao lado do trem (nunca dentro do vagao). Ver altura_chao().
		tocar("deslize")

func pular():
	if estado != "correndo":
		return
	if no_chao:
		vel_y = 10.5 if tenis_tempo > 0 else 8.6
		no_chao = false
		pulos_corrida += 1
		rolando = 0.0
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
	tocar("rolar")

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var k = event.scancode
		if k == KEY_F3:
			f3_ligado = not f3_ligado
			lbl_f3.visible = f3_ligado
		if estado == "correndo":
			if k == KEY_LEFT or k == KEY_A:
				trocar_trilha(-1)
			elif k == KEY_RIGHT or k == KEY_D:
				trocar_trilha(1)
			elif k == KEY_SPACE or k == KEY_W or k == KEY_UP:
				pular()
			elif k == KEY_S or k == KEY_DOWN:
				rolar()
			elif k == KEY_ESCAPE or k == KEY_P:
				pausar(true)
		elif estado == "pausado":
			if k == KEY_ESCAPE or k == KEY_P or k == KEY_SPACE:
				pausar(false)
		elif estado == "menu" or estado == "fim":
			if k == KEY_SPACE or k == KEY_ENTER:
				iniciar_corrida()
	if event is InputEventScreenTouch:
		if event.pressed:
			toque_inicio = event.position
		elif estado == "correndo":
			var d = event.position - toque_inicio
			if d.length() > 40:
				if abs(d.x) > abs(d.y):
					trocar_trilha(1 if d.x > 0 else -1)
				elif d.y < 0:
					pular()
				else:
					rolar()
			else:
				pular()

func pausar(ligar):
	if ligar and estado == "correndo":
		estado = "pausado"
		pausa_ui.visible = true
	elif not ligar and estado == "pausado":
		estado = "correndo"
		pausa_ui.visible = false

func altura_chao():
	# Chao sob o jogador. Regras do trem:
	# - Do chao, so sobe pela rampa frontal da mesma trilha.
	# - Ja no teto (ou caindo de altura de teto), qualquer trem embaixo
	#   sustenta: rampa->teto sem vao e teto->teto trocando de trilha.
	# - Quem esta no chao ao lado nunca e levantado para o teto.
	var h = 0.0
	var em_altura_de_teto = no_teto or pos_y > 2.45
	for item in itens:
		var z = item["z"]
		if item["tipo"] == "rampa":
			if item["trilha"] != trilha:
				continue
			# Rampa: ponta baixa longe (z=-3.5) ate ponta alta perto (z=+3.5).
			# Apoio estendido um pouco alem do topo para a transicao ao
			# teto do trem ser solida mesmo com FPS baixo/frame longo.
			if z > -4.2 and z < 5.2:
				var t = clamp((z + 3.5) / 7.0, 0.0, 1.0)
				h = max(h, t * 3.06)
				if t > 0.8:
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
					h = max(h, 3.06)
					no_teto = true
	if h < 0.1 and pos_y < 1.0:
		no_teto = false
	return h

func _process(delta):
	anim_t += delta
	# Nuvens andam devagar sempre.
	for n in nuvens:
		n.translation.x += delta * 0.7
		if n.translation.x > 55:
			n.translation.x = -55
	if foto_modo and foto_tipo != "corrida":
		foto_tempo += delta
		if foto_tempo > 1.2:
			var img = get_viewport().get_texture().get_data()
			if img:
				img.flip_y()
				img.save_png("/tmp/zim_runner_foto.png")
			print("ZIM_FOTO_OK")
			get_tree().quit()
	if estado in ["menu", "fim", "personagens", "passe", "missoes", "loja"]:
		if teste:
			rodar_teste(delta)
		animar_personagem(delta, false)
		if estado == "personagens":
			jogador.rotation_degrees.y = sin(anim_t * 0.9) * 28.0
			camera.translation = Vector3(-0.2, 2.3, 6.4)
			camera.rotation_degrees = Vector3(-9, 0, 0)
			return
		if estado == "menu":
			jogador.rotation_degrees.y = sin(anim_t * 0.7) * 18
		else:
			jogador.rotation_degrees.y = 180
		camera.translation = Vector3(sin(anim_t * 0.35) * 1.6, 2.6, 7.2)
		camera.rotation_degrees = Vector3(-10, sin(anim_t * 0.35) * -8, 0)
		return
	if estado == "pausado":
		return
	# --- Correndo ---
	tempo_corrida += delta
	velocidade = min(11.0 + tempo_corrida * 0.14, 24.0)
	distancia += velocidade * delta
	pontos = int(distancia * 2.0 * multiplicador_atual()) + moedas * 10 * multiplicador_base()
	# Deslize suave entre trilhas com inclinacao.
	var alvo_x = LANE_X[trilha]
	var antes_x = pos_x
	pos_x = lerp(pos_x, alvo_x, min(1.0, delta * 11.0))
	# Pulo / gravidade / chao (inclui teto de vagao).
	var chao = altura_chao()
	if voo_tempo > 0:
		chao = max(chao, 4.4) # foguete: voa por cima de tudo
	altura_atual = chao
	if pos_y > chao + 0.02 and vel_y <= 0.0:
		no_chao = false # saiu da beirada do teto/rampa: esta caindo
	if not no_chao or pos_y > chao + 0.02:
		vel_y -= 24.0 * delta
		pos_y += vel_y * delta
		if pos_y <= chao:
			pos_y = chao
			vel_y = 0.0
			no_chao = true
			tocar("pouso")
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
	jogador.rotation_degrees.y = 180
	jogador.rotation_degrees.z = clamp((antes_x - pos_x) * 55.0, -26, 26)
	animar_personagem(delta, true)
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
	var camera_alvo_y = 4.5 + clamp(chao, 0.0, 3.06) * 0.55
	camera_y = lerp(camera_y, camera_alvo_y, min(1.0, delta * 3.2))
	camera.translation = Vector3(pos_x * 0.45, camera_y, 7.4)
	camera.rotation_degrees = Vector3(-18.0 - (camera_y - 4.5) * 1.2, 0, 0)
	# Segmentos reciclam.
	for s in segmentos:
		s.translation.z += velocidade * delta
		if s.translation.z > 30.0:
			s.translation.z -= SEG_LEN * SEG_COUNT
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
		item["no"].translation.z = item["z"]
		var z = item["z"]
		if item["tipo"] == "moeda":
			item["no"].rotation_degrees.y += delta * 260.0
			var coletar = false
			if ima_tempo > 0 and abs(z) < 7.0 and abs(LANE_X[item["trilha"]] - pos_x) < 4.6:
				item["no"].translation.x = lerp(item["no"].translation.x, pos_x, delta * 9.0)
				item["no"].translation.y = lerp(item["no"].translation.y, pos_y, delta * 9.0)
				if abs(z) < 1.2:
					coletar = true
			elif abs(z) < 0.85 and item["trilha"] == trilha and abs(pos_y + 0.9 - item["altura"]) < 1.25:
				coletar = true
			if coletar and not item["feito"]:
				item["feito"] = true
				moedas += 1
				tocar("moeda")
				remover.append(item)
		elif item["tipo"] in ["ima", "tenis", "multi", "escudo", "moeda_grande", "caixa", "chave", "foguete"] or item["tipo"].begins_with("letra_"):
			item["no"].rotation_degrees.y += delta * 160.0
			if abs(z) < 0.9 and item["trilha"] == trilha and pos_y < 1.6 and not item["feito"]:
				item["feito"] = true
				if item["tipo"] == "ima":
					ima_tempo = 8.0 + 2.0 * int(upgrades.get("ima", 0))
					lbl_info.text = "IMA DE MOEDAS!"
				elif item["tipo"] == "tenis":
					tenis_tempo = 8.0 + 2.0 * int(upgrades.get("tenis", 0))
					lbl_info.text = "TENIS DE PULO ALTO!"
				elif item["tipo"] == "multi":
					mult_tempo = 10.0 + 2.0 * int(upgrades.get("multi", 0))
					lbl_info.text = "PONTOS EM DOBRO! x" + str(multiplicador_atual())
				elif item["tipo"] == "foguete":
					voo_tempo = 4.0 + 1.0 * int(upgrades.get("foguete", 0))
					invuln_tempo = max(invuln_tempo, voo_tempo)
					lbl_info.text = "FOGUETE! VOA!"
				elif item["tipo"] == "caixa":
					lbl_info.text = "CAIXA MISTERIOSA: " + abrir_caixa()
				elif item["tipo"] == "chave":
					chaves += 1
					lbl_info.text = "CHAVE! Total: " + str(chaves)
				elif item["tipo"].begins_with("letra_"):
					var letra = item["tipo"].right(6)
					if not letra in letras_coletadas:
						letras_coletadas.append(letra)
					if letras_coletadas.size() >= 3:
						letras_coletadas = []
						moedas_total += 250
						lbl_info.text = "PALAVRA ZIM COMPLETA! +250 moedas e " + abrir_caixa()
					else:
						lbl_info.text = "LETRA " + letra + "! Faltam " + str(3 - letras_coletadas.size())
				elif item["tipo"] == "escudo":
					escudo_ativo = true
					if prancha_no:
						prancha_no.visible = true
					lbl_info.text = "ESCUDO: SEGUNDA CHANCE!"
				else:
					moedas += 10
					lbl_info.text = "MOEDA GRANDE +10!"
				tocar("powerup")
				remover.append(item)
		elif not item["feito"]:
			var mesma = item["trilha"] == trilha
			if item["tipo"] == "baixa" and mesma and abs(z) < 0.55 and pos_y < 0.85:
				item["feito"] = true
				bater("Voce tropecou no cavalete!")
			elif item["tipo"] == "alta" and mesma and abs(z) < 0.55 and rolando <= 0 and pos_y < 1.15:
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
				if contato_x and frente > -0.45 and tras < 0.45 and pos_y < 2.55 and not no_teto:
					item["feito"] = true
					bater("O trem te pegou!" if mesma else "Voce bateu na lateral do trem!")
				if item["tipo"] == "trem_vindo" and not item.get("avisou", false) and z > -55.0:
					item["avisou"] = true
					tocar("trem")
					lbl_info.text = "TREM VINDO!"
		if z - item["comp"] > 16.0:
			remover.append(item)
	for item in remover:
		if item in itens:
			itens.erase(item)
			item["no"].queue_free()
	# HUD.
	lbl_pontos.text = str(pontos)
	lbl_moedas.text = "Moedas: " + str(moedas) + "   x" + str(multiplicador_atual()) + "  Estrelas " + str(estrelas_total)
	if lbl_info.text != "" and tempo_corrida > 0:
		pass
	if f3_ligado:
		lbl_f3.text = "FPS " + str(Engine.get_frames_per_second()) + "  vel " + str(int(velocidade * 3.6)) + " km/h  itens " + str(itens.size())
	if teste:
		rodar_teste(delta)
	if foto_modo and estado == "correndo":
		foto_tempo += delta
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
	if not correndo:
		if estilos_desbloqueados.get("emote_dancinha", false) and estado == "menu":
			# Dancinha do passe: bracos para cima balancando e pulinhos.
			var balanco = sin(anim_t * 7.0)
			partes["ombro_esq"].rotation_degrees = Vector3(-140 + balanco * 25, 0, 30)
			partes["ombro_dir"].rotation_degrees = Vector3(-140 - balanco * 25, 0, -30)
			partes["cotovelo_esq"].rotation_degrees.x = -35
			partes["cotovelo_dir"].rotation_degrees.x = -35
			partes["perna_esq"].rotation_degrees.x = balanco * 18
			partes["perna_dir"].rotation_degrees.x = -balanco * 18
			partes["joelho_esq"].rotation_degrees.x = 22
			partes["joelho_dir"].rotation_degrees.x = 22
			partes["quadril"].translation.y = QUADRIL_Y + abs(sin(anim_t * 7.0)) * 0.1
			partes["tronco"].rotation_degrees.y = balanco * 16
			return
		# Menu: acena e respira.
		partes["ombro_dir"].rotation_degrees = Vector3(0, 0, -150 + sin(anim_t * 6.0) * 22)
		partes["cotovelo_dir"].rotation_degrees.x = -18
		partes["ombro_esq"].rotation_degrees = Vector3(sin(anim_t * 1.8) * 6, 0, 10)
		partes["perna_esq"].rotation_degrees.x = 0
		partes["perna_dir"].rotation_degrees.x = 0
		partes["joelho_esq"].rotation_degrees.x = 4
		partes["joelho_dir"].rotation_degrees.x = 4
		partes["quadril"].translation.y = QUADRIL_Y + sin(anim_t * 2.2) * 0.02
		return
	if not no_chao:
		# Pulo: pernas dobradas, bracos para cima.
		partes["perna_esq"].rotation_degrees.x = -55
		partes["perna_dir"].rotation_degrees.x = 28
		partes["joelho_esq"].rotation_degrees.x = 85
		partes["joelho_dir"].rotation_degrees.x = 35
		partes["ombro_esq"].rotation_degrees = Vector3(-120, 0, 24)
		partes["ombro_dir"].rotation_degrees = Vector3(-95, 0, -24)
		partes["cotovelo_esq"].rotation_degrees.x = -30
		partes["cotovelo_dir"].rotation_degrees.x = -45
		return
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
	l.align = alinhamento
	l.rect_position = pos
	l.rect_size = Vector2(900, tamanho + 24)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l

func botao(pai, texto, pos, tam, cor, alvo, binds = []):
	var b = Button.new()
	b.text = texto
	b.rect_position = pos
	b.rect_size = tam
	b.add_font_override("font", fonte(30))
	b.add_color_override("font_color", Color(1, 1, 1))
	for estado_nome in ["normal", "hover", "pressed"]:
		var sb = StyleBoxFlat.new()
		sb.bg_color = cor if estado_nome == "normal" else cor.lightened(0.18)
		sb.corner_radius_top_left = 16
		sb.corner_radius_top_right = 16
		sb.corner_radius_bottom_left = 16
		sb.corner_radius_bottom_right = 16
		sb.border_width_bottom = 5
		sb.border_color = cor.darkened(0.4)
		b.add_stylebox_override(estado_nome, sb)
	b.connect("pressed", self, alvo, binds)
	pai.add_child(b)
	return b

func painel_redondo(pai, pos, tam, cor, raio = 22):
	var painel = Panel.new()
	painel.rect_position = pos
	painel.rect_size = tam
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb = StyleBoxFlat.new()
	sb.bg_color = cor
	sb.corner_radius_top_left = raio
	sb.corner_radius_top_right = raio
	sb.corner_radius_bottom_left = raio
	sb.corner_radius_bottom_right = raio
	sb.border_width_bottom = 5
	sb.border_color = cor.darkened(0.35)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	painel.add_stylebox_override("panel", sb)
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
	hud.visible = false
	# Lobby completo: moedas, recorde, nivel, personagem em destaque.
	menu_ui = Control.new()
	menu_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(menu_ui)
	# Barra de cima com moedas e nivel (sempre visiveis no lobby).
	var barra = ColorRect.new()
	barra.color = Color(0.08, 0.1, 0.22, 0.72)
	barra.rect_position = Vector2(0, 0)
	barra.rect_size = Vector2(1280, 64)
	menu_ui.add_child(barra)
	lbl_lobby_moedas = rotulo(menu_ui, "", 36, Vector2(28, 8), Color(1, 0.85, 0.25))
	lbl_lobby_nivel = rotulo(menu_ui, "", 32, Vector2(760, 12), Color(0.75, 0.95, 1), Label.ALIGN_CENTER)
	lbl_lobby_nivel.rect_size = Vector2(490, 52)
	lbl_lobby_estrelas = rotulo(menu_ui, "", 30, Vector2(330, 12), Color(1, 0.85, 0.25), Label.ALIGN_CENTER)
	lbl_lobby_estrelas.rect_size = Vector2(430, 52)
	rotulo(menu_ui, "ZIM RUNNER", 92, Vector2(190, 70), Color(0.55, 0.95, 0.3), Label.ALIGN_CENTER)
	lbl_natal_sub = rotulo(menu_ui, "Especial de Natal nos Trilhos", 42, Vector2(340, 172), Color(1, 0.45, 0.4), Label.ALIGN_CENTER)
	lbl_menu_info = rotulo(menu_ui, "", 32, Vector2(240, 228), Color(1, 1, 1), Label.ALIGN_CENTER)
	botao(menu_ui, "JOGAR", Vector2(440, 452), Vector2(400, 96), Color(0.15, 0.75, 0.35), "_on_jogar")
	# Botoes grandes do lobby.
	botao(menu_ui, "PERSONAGENS", Vector2(36, 300), Vector2(270, 74), Color(0.6, 0.35, 0.85), "_on_personagens")
	botao(menu_ui, "PASSE DE NATAL", Vector2(36, 388), Vector2(270, 74), Color(0.85, 0.15, 0.2), "_on_passe")
	botao(menu_ui, "MISSOES", Vector2(974, 300), Vector2(270, 74), Color(0.15, 0.55, 0.85), "_on_missoes")
	botao(menu_ui, "PRANCHAS / LOJA", Vector2(974, 388), Vector2(270, 74), Color(0.9, 0.55, 0.1), "_on_loja")
	rotulo(menu_ui, "Graficos:", 28, Vector2(300, 574))
	var nomes_q = ["Baixo", "Medio", "Alto"]
	for i in range(3):
		var b = botao(menu_ui, nomes_q[i], Vector2(450 + i * 150, 564), Vector2(138, 56), Color(0.35, 0.4, 0.6), "_on_qualidade_" + str(i))
		botoes_qualidade.append(b)
	btn_natal = botao(menu_ui, "NATAL: LIGADO", Vector2(36, 640), Vector2(270, 56), Color(0.1, 0.5, 0.3), "_on_natal")
	btn_musica = botao(menu_ui, "MUSICA: LIGADA", Vector2(974, 640), Vector2(270, 56), Color(0.45, 0.3, 0.7), "_on_musica")
	lbl_skin = rotulo(menu_ui, "", 30, Vector2(340, 640), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_skin.rect_size = Vector2(600, 52)
	criar_tela_personagens(camada)
	criar_paineis(camada)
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
	lbl_resultado_ranking = rotulo(fim_ui, "", 24, Vector2(548, 446), Color(0.85, 0.9, 1))
	lbl_resultado_ranking.rect_size = Vector2(660, 104)
	btn_continuar_chave = botao(fim_ui, "CONTINUAR (1 CHAVE)", Vector2(548, 548), Vector2(330, 58), Color(0.85, 0.55, 0.1), "_on_continuar_chave")
	botao(fim_ui, "JOGAR DE NOVO", Vector2(894, 548), Vector2(302, 58), Color(0.15, 0.75, 0.35), "_on_jogar")
	botao(fim_ui, "LOBBY", Vector2(548, 616), Vector2(200, 52), Color(0.35, 0.4, 0.6), "_on_menu")
	botao(fim_ui, "PERSONAGENS", Vector2(764, 616), Vector2(432, 52), Color(0.6, 0.35, 0.85), "_on_personagens_resultado")
	fim_ui.visible = false
	# Pausa.
	pausa_ui = Control.new()
	pausa_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(pausa_ui)
	rotulo(pausa_ui, "PAUSADO", 72, Vector2(340, 200), Color(1, 1, 1), Label.ALIGN_CENTER)
	botao(pausa_ui, "CONTINUAR", Vector2(470, 330), Vector2(340, 80), Color(0.15, 0.75, 0.35), "_on_continuar")
	botao(pausa_ui, "MENU", Vector2(520, 432), Vector2(240, 64), Color(0.35, 0.4, 0.6), "_on_menu")
	pausa_ui.visible = false

func atualizar_menu():
	lbl_menu_info.text = "Recorde: " + str(recorde)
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
	lbl_resultado_detalhes.text = str(r["motivo"]) + "\nMoedas da corrida: +" + str(r["moedas"]) + "    Recorde: " + formatar_numero(int(r["recorde"])) + "\nDistancia: " + formatar_numero(int(r["distancia"])) + " m    Multiplicador: x" + str(r["multiplicador"]) + "    XP +" + str(r["xp"])
	var mis = r.get("missoes", [])
	if mis.size() == 0:
		lbl_resultado_missoes.text = "Missoes: jogue mais um pouquinho para progredir!"
	else:
		lbl_resultado_missoes.text = "Missoes progredidas:\n" + PoolStringArray(mis).join("\n")
	var linhas = ["Suas melhores corridas:"]
	for i in range(ranking_local.size()):
		var item = ranking_local[i]
		linhas.append(str(i + 1) + ". " + formatar_numero(int(item["pontos"])) + " pts - " + str(item["personagem"]) + " (" + formatar_numero(int(item["distancia"])) + " m)")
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
	if prancha_atual < 0:
		prancha_no = null
		return
	var dados = PRANCHAS[prancha_atual]
	prancha_no = Spatial.new()
	prancha_no.name = "Prancha"
	jogador.add_child(prancha_no)
	esfera(prancha_no, Vector3(0, 0.07, 0), 0.34, dados["cor"], Vector3(0.85, 0.22, 1.9))
	esfera(prancha_no, Vector3(0, 0.1, -0.55), 0.2, dados["acento"], Vector3(0.9, 0.3, 1.1))
	for px in [-0.16, 0.16]:
		for pz in [-0.42, 0.42]:
			cilindro(prancha_no, Vector3(px, 0.02, pz), 0.07, 0.06, Color(0.15, 0.15, 0.2), Vector3(0, 0, 90))
	prancha_no.visible = estado == "correndo" and escudo_ativo

func iniciar_musica():
	if musica_player == null and musica_ligada and not modo_seguro and not teste:
		_log("gerando musica depois do menu abrir")
		musica_player = AudioStreamPlayer.new()
		musica_player.stream = gerar_musica()
		musica_player.volume_db = -14.0
		add_child(musica_player)
		musica_player.play()

func _on_jogar():
	tocar("clique")
	iniciar_musica()
	iniciar_corrida()

func _voltar_lobby():
	estado = "menu"
	personagens_ui.visible = false
	passe_ui.visible = false
	missoes_ui.visible = false
	loja_ui.visible = false
	fim_ui.visible = false
	pausa_ui.visible = false
	hud.visible = false
	menu_ui.visible = true
	limpar_itens()
	jogador.translation = Vector3.ZERO
	jogador.scale = Vector3.ONE
	jogador.rotation_degrees.y = 0
	if prancha_no:
		prancha_no.visible = false
	capivara.visible = true
	capivara.rotation_degrees.y = 0
	capivara.translation = Vector3(-1.6, 0, 1.7)
	atualizar_menu()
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
			musica_player.play()
		else:
			musica_player.stop()
	atualizar_menu()
	salvar_save()

# ---------- Tela de personagens (original nossa) ----------
func criar_tela_personagens(camada):
	personagens_ui = Control.new()
	personagens_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(personagens_ui)
	var fundo = ColorRect.new()
	fundo.color = Color(0.08, 0.1, 0.24, 0.82)
	fundo.rect_position = Vector2(640, 0)
	fundo.rect_size = Vector2(640, 720)
	personagens_ui.add_child(fundo)
	# Painel direito (x 640..1280): titulo/nome/info, 3 estilos e grade
	# 4x4 dos 16 personagens; preview grande continua a esquerda.
	rotulo(personagens_ui, "PERSONAGENS", 48, Vector2(664, 14), Color(1, 0.85, 0.25), Label.ALIGN_CENTER).rect_size = Vector2(600, 60)
	lbl_personagem_nome = rotulo(personagens_ui, "", 42, Vector2(664, 76), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_personagem_nome.rect_size = Vector2(600, 54)
	lbl_personagem_info = rotulo(personagens_ui, "", 26, Vector2(664, 132), Color(0.8, 0.95, 1), Label.ALIGN_CENTER)
	lbl_personagem_info.rect_size = Vector2(600, 38)
	for i in range(3):
		var b = botao(personagens_ui, "", Vector2(664 + i * 204, 178), Vector2(196, 52), Color(0.35, 0.4, 0.75), "_on_estilo_" + str(i))
		b.add_font_override("font", fonte(20))
		b.clip_text = true
		botoes_estilo.append(b)
	rotulo(personagens_ui, "Escolha o personagem:", 26, Vector2(664, 240))
	for i in range(PERSONAGENS.size()):
		var b = botao(personagens_ui, "", Vector2(664 + (i % 4) * 152, 282 + int(i / 4) * 78), Vector2(144, 70), Color(0.5, 0.3, 0.8), "selecionar_personagem", [i])
		b.add_font_override("font", fonte(20))
		b.clip_text = true
		botoes_personagem.append(b)
	btn_equipar = botao(personagens_ui, "EQUIPAR", Vector2(780, 600), Vector2(360, 68), Color(0.15, 0.75, 0.35), "_on_equipar")
	botao(personagens_ui, "VOLTAR", Vector2(36, 640), Vector2(220, 60), Color(0.35, 0.4, 0.6), "_on_menu")
	personagens_ui.visible = false

func abrir_personagens():
	estado = "personagens"
	sel_personagem = personagem_atual
	sel_estilo = estilo_atual
	menu_ui.visible = false
	fim_ui.visible = false
	personagens_ui.visible = true
	capivara.visible = false
	jogador.translation = Vector3(-1.75, 0, 0.4)
	jogador.scale = Vector3.ONE * 1.28
	atualizar_tela_personagens()

func _on_personagens():
	tocar("clique")
	abrir_personagens()

func estilo_liberado(p, e):
	return e == 0 or estilos_desbloqueados.get(str(p) + "_" + str(e), false)

func preco_estilo(e):
	return 0 if e == 0 else (120 if e == 1 else 250)

func atualizar_tela_personagens():
	var dados = PERSONAGENS[sel_personagem]
	lbl_personagem_nome.text = dados["nome"]
	var info = "Moedas: " + str(moedas_total)
	if not personagens_comprados[sel_personagem]:
		info += "   Preco: " + str(dados["preco"]) + " moedas"
	elif sel_personagem == personagem_atual and sel_estilo == estilo_atual:
		info += "   Equipado"
	lbl_personagem_info.text = info
	for i in range(min(PERSONAGENS.size(), botoes_personagem.size())):
		var d = PERSONAGENS[i]
		var texto = d.get("curto", d["nome"].split(" ")[0]) + "\n"
		if personagens_comprados[i]:
			texto += "USANDO" if i == personagem_atual else "OK"
		else:
			texto += str(d["preco"]) + " moedas"
		botoes_personagem[i].text = texto
		botoes_personagem[i].modulate = Color(1.3, 1.3, 1.3) if i == sel_personagem else Color(0.8, 0.8, 0.9)
	for i in range(3):
		var nome_estilo = dados["estilos"][i]["estilo_nome"]
		if estilo_liberado(sel_personagem, i):
			botoes_estilo[i].text = nome_estilo
		else:
			botoes_estilo[i].text = nome_estilo + " " + str(preco_estilo(i))
		botoes_estilo[i].modulate = Color(1.3, 1.3, 1.3) if i == sel_estilo else Color(0.8, 0.8, 0.9)
	if not personagens_comprados[sel_personagem]:
		btn_equipar.text = "COMPRAR: " + str(dados["preco"]) + " MOEDAS"
	elif not estilo_liberado(sel_personagem, sel_estilo):
		btn_equipar.text = "COMPRAR ESTILO: " + str(preco_estilo(sel_estilo))
	elif sel_personagem == personagem_atual and sel_estilo == estilo_atual:
		btn_equipar.text = "EQUIPADO"
	else:
		btn_equipar.text = "EQUIPAR"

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
	tocar("clique")
	_preview_personagem()

func selecionar_estilo(i):
	sel_estilo = i
	tocar("clique")
	_preview_personagem()

# Botoes da grade 4x4 chamam selecionar_personagem(i) via binds.
func _on_estilo_0(): selecionar_estilo(0)
func _on_estilo_1(): selecionar_estilo(1)
func _on_estilo_2(): selecionar_estilo(2)

func equipar_selecionado():
	# Compra com moedas do jogo se precisar; nunca dinheiro real.
	if not personagens_comprados[sel_personagem]:
		var preco = PERSONAGENS[sel_personagem]["preco"]
		if moedas_total < preco:
			tocar("batida")
			return false
		moedas_total -= preco
		personagens_comprados[sel_personagem] = true
	if not estilo_liberado(sel_personagem, sel_estilo):
		var preco_e = preco_estilo(sel_estilo)
		if moedas_total < preco_e:
			tocar("batida")
			atualizar_tela_personagens()
			return false
		moedas_total -= preco_e
		estilos_desbloqueados[str(sel_personagem) + "_" + str(sel_estilo)] = true
	personagem_atual = sel_personagem
	estilo_atual = sel_estilo
	trocar_personagem()
	tocar("powerup")
	atualizar_tela_personagens()
	salvar_save()
	return true

func _on_equipar():
	equipar_selecionado()

# ---------- Paineis: passe, missoes, loja ----------
func _criar_painel(camada, titulo, cor_titulo = Color(1, 0.85, 0.25)):
	# Painel grande arredondado que cabe em 1280x720 (e escala p/ 1024x768).
	var painel = Control.new()
	painel.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(painel)
	painel_redondo(painel, Vector2(56, 30), Vector2(1168, 660), Color(0.08, 0.1, 0.28, 0.95), 30)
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
	rotulo(loja_ui, "Pranchas (segunda chance):", 30, Vector2(110, 162), Color(1, 0.85, 0.4))
	for i in range(4):
		var b = botao(loja_ui, "", Vector2(110 + i * 272, 204), Vector2(256, 104), Color(0.85, 0.5, 0.12), "_on_prancha_" + str(i))
		b.add_font_override("font", fonte(25))
		cartoes_loja.append(b)
	rotulo(loja_ui, "Melhorias (power-up dura mais):", 30, Vector2(110, 330), Color(1, 0.85, 0.4))
	var ups = [["ima", "IMA"], ["tenis", "TENIS"], ["multi", "PONTOS x2"], ["foguete", "FOGUETE"]]
	for i in range(4):
		var b2 = botao(loja_ui, "", Vector2(110 + i * 272, 372), Vector2(256, 104), Color(0.2, 0.55, 0.85), "_on_upgrade", [ups[i][0]])
		b2.add_font_override("font", fonte(25))
		cartoes_loja.append(b2)
	botao(loja_ui, "CAIXA MISTERIOSA: 300", Vector2(110, 506), Vector2(400, 64), Color(0.62, 0.3, 0.95), "_on_comprar_caixa")
	botao(loja_ui, "CHAVE: 500 MOEDAS", Vector2(550, 506), Vector2(320, 64), Color(0.85, 0.62, 0.1), "_on_comprar_chave")
	botao(loja_ui, "VOLTAR", Vector2(910, 506), Vector2(260, 64), Color(0.35, 0.4, 0.6), "_on_menu")
	lbl_loja = rotulo(loja_ui, "", 27, Vector2(110, 586), Color(0.85, 0.98, 0.85), Label.ALIGN_CENTER)
	lbl_loja.rect_size = Vector2(1060, 44)

func _abrir_painel(painel, nome_estado):
	estado = nome_estado
	menu_ui.visible = false
	painel.visible = true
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
		17: ["personagem", 4], 18: ["moedas", 600], 19: ["estilo", "3_2"], 20: ["prancha", 3],
	}
	return tabela.get(nivel, ["moedas", 100])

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
			return [PRANCHAS[int(r[1])]["nome"], "P", Color(0.9, 0.55, 0.1)]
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
	lbl_passe_cabecalho.text = "Moedas: " + formatar_numero(moedas_total) + "    Nivel " + str(nivel) + "/20    XP " + str(passe_xp) + "    " + ("PASSE COMPRADO" if passe_comprado else "Passe: " + str(TEMPORADA["preco"]) + " moedas do jogo")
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
		var pronto = passe_comprado and nivel_cartao <= nivel and not resgatado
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
		var estado_texto = "RESGATADO" if resgatado else ("PRONTO!" if pronto else ("Nv " + str(nivel_cartao) if passe_comprado else "NO PASSE"))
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
	if not passe_comprado:
		tocar("batida")
		return 0
	var resgatados = 0
	for nivel in range(1, nivel_passe() + 1):
		if nivel in passe_resgatado:
			continue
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

func registrar_missao(id, quanto):
	missoes_de_hoje()
	missoes_progresso[id] = int(missoes_progresso.get(id, 0)) + quanto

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
	lbl_missoes.text = "Palavra do dia Z-I-M: " + ("completa!" if letras_coletadas.size() == 0 else str(letras_coletadas.size()) + "/3 letras") + "  Colete as letras na pista para ganhar moedas e caixa.\nConquistas: recorde " + formatar_numero(recorde) + ", moedas na vida " + formatar_numero(moedas_coletadas_vida) + ", distancia na vida " + formatar_numero(int(distancia_vida)) + " m."
	btn_caixa_dia.text = "CAIXA DO DIA (pega!)" if caixa_dia_resgatada != missoes_dia else "CAIXA DO DIA: PEGOU"
	btn_caixa_dia.modulate = Color(1, 1, 1) if caixa_dia_resgatada != missoes_dia else Color(0.6, 0.6, 0.65)

func resgatar_missoes():
	var ganhou = 0
	var estrelas_ganhas = 0
	for m in missoes_de_hoje():
		if int(missoes_progresso.get(m["id"], 0)) >= m["meta"] and not m["id"] in missoes_resgatadas:
			missoes_resgatadas.append(m["id"])
			moedas_total += m["premio"]
			passe_xp += 60
			estrelas_total += 1
			estrelas_ganhas += 1
			ganhou += m["premio"]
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

func verificar_conquistas():
	var defs = [
		["recorde_1000", recorde >= 1000, 100], ["recorde_3000", recorde >= 3000, 250],
		["moedas_500", moedas_coletadas_vida >= 500, 150], ["moedas_2000", moedas_coletadas_vida >= 2000, 400],
		["distancia_10000", distancia_vida >= 10000, 300],
	]
	for d in defs:
		if d[1] and not d[0] in conquistas_resgatadas:
			conquistas_resgatadas.append(d[0])
			moedas_total += d[2]

func atualizar_loja():
	lbl_loja_cabecalho.text = "Moedas: " + formatar_numero(moedas_total) + "    Chaves: " + str(chaves) + "    Estrelas: " + str(estrelas_total) + "    Multiplicador: x" + str(multiplicador_base())
	for i in range(PRANCHAS.size()):
		var d = PRANCHAS[i]
		var status = "EQUIPADA" if i == prancha_atual else ("comprada - equipar" if pranchas_compradas[i] else str(d["preco"]) + " moedas")
		cartoes_loja[i].text = d["nome"] + "\n" + status
		cartoes_loja[i].modulate = Color(1.25, 1.25, 1.25) if i == prancha_atual else Color(1, 1, 1)
	var ups = [["ima", "IMA DE MOEDAS"], ["tenis", "TENIS DE PULO"], ["multi", "PONTOS x2"], ["foguete", "FOGUETE"]]
	for i in range(4):
		var nivel_up = int(upgrades.get(ups[i][0], 0))
		var preco_up = preco_upgrade(nivel_up)
		cartoes_loja[4 + i].text = ups[i][1] + " Nv " + str(nivel_up) + "/5\n" + ("MAXIMO" if nivel_up >= 5 else "Melhorar: " + str(preco_up) + " moedas")

func preco_upgrade(nivel_up):
	return 200 + nivel_up * 200

func comprar_upgrade(tipo):
	var nivel_up = int(upgrades.get(tipo, 0))
	if nivel_up >= 5 or moedas_total < preco_upgrade(nivel_up):
		tocar("batida")
		return false
	moedas_total -= preco_upgrade(nivel_up)
	upgrades[tipo] = nivel_up + 1
	tocar("powerup")
	atualizar_loja()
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

func aplicar_qualidade():
	# Presets honestos: Baixo sem sombra real, pensado para o notebook fraco.
	if sol:
		sol.shadow_enabled = qualidade >= 1 and not modo_seguro
		sol.directional_shadow_max_distance = 70.0 if qualidade == 1 else 120.0
	get_viewport().msaa = Viewport.MSAA_DISABLED if (qualidade == 0 or modo_seguro) else (Viewport.MSAA_2X if qualidade == 1 else Viewport.MSAA_4X)

# ---------- Sons sintetizados por codigo ----------
# Qualidade: 16 bits (sem chiado de 8 bits), envelopes com ataque e
# decaimento suaves (sem clique no comeco/fim), osciladores com fase
# continua, harmonicos baixos, ruido bem filtrado e volumes equilibrados.
const TAXA_SOM = 22050

func criar_sons():
	for i in range(10):
		var p = AudioStreamPlayer.new()
		p.volume_db = -5.0
		add_child(p)
		tocadores.append(p)
	sons["moeda"] = tom([1318.5, 1975.5], 0.16, 0.5)
	sons["pulo"] = varredura(330, 740, 0.18, 0.5)
	sons["rolar"] = ruido(0.26, 0.42)
	sons["deslize"] = ruido(0.14, 0.28)
	sons["pouso"] = ruido(0.1, 0.36)
	sons["batida"] = batida_som()
	sons["clique"] = tom([740], 0.09, 0.34)
	sons["powerup"] = tom([659.3, 880.0, 1108.7, 1318.5], 0.42, 0.58)
	sons["trem"] = buzina_trem()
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
	if not sons.has(nome):
		return
	var p = tocadores[tocador_idx]
	tocador_idx = (tocador_idx + 1) % tocadores.size()
	p.stream = sons[nome]
	p.pitch_scale = rng.randf_range(0.98, 1.03)
	p.play()

# ---------- Salvar ----------
func salvar_save():
	if teste or foto_modo:
		return
	var dados = {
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
		"ranking_local": ranking_local, "letras_coletadas": letras_coletadas,
		"caixa_dia_resgatada": caixa_dia_resgatada, "conjunto_bonus_dia": conjunto_bonus_dia,
	}
	var f = File.new()
	if f.open(SAVE_PATH, File.WRITE) == OK:
		f.store_string(JSON.print(dados))
		f.close()

func carregar_save():
	# Save antigo tinha 6 personagens; completa ate o total atual (16)
	# com false, mantendo os comprados ja salvos nas posicoes deles.
	var total_personagens = PERSONAGENS.size() if PERSONAGENS.size() > 0 else 16
	personagens_comprados.resize(total_personagens)
	for i in range(total_personagens):
		personagens_comprados[i] = personagens_comprados[i] == true # null do resize vira false
	var f = File.new()
	if f.file_exists(SAVE_PATH) and f.open(SAVE_PATH, File.READ) == OK:
		var resultado = JSON.parse(f.get_as_text())
		f.close()
		if resultado.error == OK and typeof(resultado.result) == TYPE_DICTIONARY:
			var d = resultado.result
			recorde = int(d.get("recorde", 0))
			moedas_total = int(d.get("moedas_total", 0))
			qualidade = clamp(int(d.get("qualidade", 0)), 0, 2)
			# Migracao do save antigo (skins) para personagens.
			personagem_atual = clamp(int(d.get("personagem_atual", d.get("skin_atual", 0))), 0, PERSONAGENS.size() - 1)
			estilo_atual = clamp(int(d.get("estilo_atual", 0)), 0, 2)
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
			if typeof(pranchas) == TYPE_ARRAY:
				for i in range(min(pranchas.size(), pranchas_compradas.size())):
					pranchas_compradas[i] = bool(pranchas[i])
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
			if typeof(d.get("letras_coletadas", [])) == TYPE_ARRAY:
				letras_coletadas = d["letras_coletadas"]
			caixa_dia_resgatada = str(d.get("caixa_dia_resgatada", ""))
			conjunto_bonus_dia = str(d.get("conjunto_bonus_dia", ""))
	personagens_comprados[0] = true # Zeca e gratis, sempre liberado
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
		pos_y = 3.06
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
		print("ZIM_TESTE_OK estado=", estado, " trilha=", trilha, " itens=", itens.size(), " segmentos=", segmentos.size(), " personagem=", jogador != null)
		get_tree().quit()
