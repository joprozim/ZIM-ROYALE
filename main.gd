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
var personagens_comprados = [true, false, false, false, false, false]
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
	# Personagens originais nossos; estilos mudam cabelo/roupa/bone/cores.
	var bases = [
		{"nome": "Zeca do Trilho", "preco": 0, "camisa": Color(0.1,0.75,0.45), "calca": Color(0.15,0.25,0.65), "bone": Color(0.95,0.3,0.25), "mochila": Color(0.98,0.65,0.1), "pele": Color(0.72,0.48,0.32), "cabelo": Color(0.16,0.09,0.05), "tenis": Color(0.95,0.3,0.25), "acento": Color(1,0.85,0.2)},
		{"nome": "Lila Faroleira", "preco": 150, "camisa": Color(0.62,0.3,0.9), "calca": Color(0.12,0.12,0.2), "bone": Color(0.98,0.85,0.2), "mochila": Color(0.2,0.8,0.85), "pele": Color(0.45,0.3,0.2), "cabelo": Color(0.08,0.05,0.08), "tenis": Color(0.98,0.85,0.2), "acento": Color(0.35,0.95,0.9)},
		{"nome": "Capitao Respingo", "preco": 300, "camisa": Color(0.15,0.45,0.95), "calca": Color(0.9,0.9,0.92), "bone": Color(0.08,0.15,0.4), "mochila": Color(0.9,0.25,0.3), "pele": Color(0.88,0.65,0.48), "cabelo": Color(0.45,0.25,0.1), "tenis": Color(0.98,0.55,0.15), "acento": Color(1,1,1)},
		{"nome": "Robo de Lata", "preco": 600, "camisa": Color(0.65,0.7,0.75), "calca": Color(0.4,0.45,0.5), "bone": Color(0.85,0.2,0.2), "mochila": Color(0.3,0.85,0.4), "pele": Color(0.8,0.83,0.87), "cabelo": Color(0.25,0.3,0.35), "tenis": Color(0.85,0.2,0.2), "acento": Color(0.3,0.9,1)},
		{"nome": "Noel do Trilho", "preco": 500, "camisa": Color(0.85,0.12,0.15), "calca": Color(0.1,0.45,0.25), "bone": Color(0.85,0.12,0.15), "mochila": Color(0.45,0.28,0.14), "pele": Color(0.9,0.68,0.5), "cabelo": Color(0.95,0.95,0.95), "tenis": Color(0.15,0.15,0.18), "acento": Color(1,0.85,0.2)},
		{"nome": "Bia Grafiteira", "preco": 900, "camisa": Color(0.98,0.55,0.1), "calca": Color(0.55,0.2,0.75), "bone": Color(0.1,0.85,0.75), "mochila": Color(0.95,0.35,0.65), "pele": Color(0.55,0.36,0.24), "cabelo": Color(0.85,0.2,0.55), "tenis": Color(0.2,0.9,0.5), "acento": Color(1,1,1)},
	]
	PERSONAGENS = []
	for b in bases:
		var estilos = [
			_estilo("Original", b, {}),
			_estilo("Noite Neon", b, {"camisa": Color(0.12,0.12,0.3), "bone": Color(0.2,0.95,0.9), "mochila": Color(0.85,0.2,0.75), "acento": Color(0.2,0.95,0.9), "tenis": Color(0.2,0.95,0.9), "cabelo": Color(0.2,0.6,0.95)}),
			_estilo("Festa de Natal", b, {"camisa": Color(0.1,0.55,0.3), "calca": Color(0.85,0.12,0.15), "bone": Color(0.85,0.12,0.15), "mochila": Color(0.99,0.8,0.2), "acento": Color(1,1,1), "tenis": Color(0.85,0.12,0.15)}),
		]
		PERSONAGENS.append({"nome": b["nome"], "preco": b["preco"], "estilos": estilos})

func skin_atual_dict():
	return PERSONAGENS[personagem_atual]["estilos"][estilo_atual]

func nivel_jogador():
	return 1 + int(xp_total / 500)

var camera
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
	foto_modo = "--zim-foto" in args or "--zim-foto-lobby" in args or "--zim-foto-personagens" in args
	if "--zim-foto-lobby" in args:
		foto_tipo = "lobby"
	elif "--zim-foto-personagens" in args:
		foto_tipo = "personagens"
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
	if no is MeshInstance:
		for i in range(no.get_surface_material_count()):
			var m = no.get_surface_material(i)
			if m == null:
				continue
			var nome = m.resource_name
			var cor = null
			match nome:
				"pele": cor = skin["pele"]
				"pele_sombra": cor = skin["pele"].darkened(0.12)
				"cabelo": cor = skin.get("cabelo", Color(0.16, 0.09, 0.05))
				"camisa": cor = skin["camisa"]
				"camisa_sombra": cor = skin["camisa"].darkened(0.22)
				"calca": cor = skin["calca"]
				"calca_sombra": cor = skin["calca"].darkened(0.25)
				"bone": cor = skin["bone"]
				"bone_sombra": cor = skin["bone"].darkened(0.2)
				"mochila": cor = skin["mochila"]
				"mochila_sombra": cor = skin["mochila"].darkened(0.2)
				"mochila_clara": cor = skin["mochila"].lightened(0.18)
				"acento": cor = skin.get("acento", Color(1, 0.85, 0.2))
				"tenis": cor = skin.get("tenis", skin["bone"])
			if cor != null:
				no.set_surface_material(i, mat(cor))
	for filho in no.get_children():
		_recolorir(filho, skin)

func criar_personagem(skin):
	var cena = load("res://modelos/personagem.glb")
	var raiz = cena.instance()
	raiz.name = "Jogador"
	_recolorir(raiz, skin)
	partes["corpo"] = raiz.get_node("Jogador/corpo")
	partes["quadril"] = raiz.get_node("Jogador/corpo/quadril")
	partes["tronco"] = raiz.get_node("Jogador/corpo/quadril/tronco")
	partes["cabeca"] = raiz.get_node("Jogador/corpo/quadril/tronco/cabeca")
	for nome in ["esq", "dir"]:
		partes["ombro_" + nome] = raiz.get_node("Jogador/corpo/quadril/tronco/ombro_" + nome)
		partes["cotovelo_" + nome] = raiz.get_node("Jogador/corpo/quadril/tronco/ombro_" + nome + "/cotovelo_" + nome)
		partes["perna_" + nome] = raiz.get_node("Jogador/corpo/quadril/perna_" + nome)
		partes["joelho_" + nome] = raiz.get_node("Jogador/corpo/quadril/perna_" + nome + "/joelho_" + nome)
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
		criar_trem(lane, z - 16.0, 18.0, false)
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
		var tipos = ["ima", "tenis", "multi", "escudo", "moeda_grande"]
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
	invuln_tempo = 0.0
	no_teto = false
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

func bater(motivo):
	if estado != "correndo" or invuln_tempo > 0:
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
	if pontos > recorde:
		recorde = pontos
	salvar_save()
	lbl_fim.text = motivo + "\nPontos: " + str(pontos) + "   Moedas: " + str(moedas) + "\nRecorde: " + str(recorde) + "   Nivel: " + str(nivel_jogador())
	fim_ui.visible = true
	hud.visible = false
	# Capivara alcanca o jogador no fim.
	capivara.visible = true
	capivara.rotation_degrees.y = 180
	capivara.translation = Vector3(pos_x + 0.9, 0, 1.8)

func trocar_trilha(dir):
	if estado != "correndo":
		return
	var nova = clamp(trilha + dir, 0, 2)
	if nova != trilha:
		trilha = nova
		if no_teto:
			no_teto = false
			no_chao = false
			vel_y = 0.0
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
	# Teto de vagao SO pela rampa frontal da mesma trilha. Entrar pelo lado
	# (trocar de trilha) nao sobe: o trem bloqueia/bate como parede.
	var h = 0.0
	for item in itens:
		if item["trilha"] != trilha:
			continue
		var z = item["z"]
		if item["tipo"] == "rampa":
			# Rampa: ponta baixa longe (z=-3.5) ate ponta alta perto (z=+3.5).
			if z > -4.2 and z < 4.2:
				var t = clamp((z + 3.5) / 7.0, 0.0, 1.0)
				h = max(h, t * 3.06)
				if t > 0.85:
					no_teto = true
		elif item["tipo"] == "trem" or item["tipo"] == "trem_vindo":
			if no_teto and z - item["comp"] / 2.0 < 0.4 and z + item["comp"] / 2.0 > -0.4:
				h = max(h, 3.06)
	if h < 0.1 and pos_y < 0.1:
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
	pontos = int(distancia * 2.0 * (2.0 if mult_tempo > 0 else 1.0)) + moedas * 10
	# Deslize suave entre trilhas com inclinacao.
	var alvo_x = LANE_X[trilha]
	var antes_x = pos_x
	pos_x = lerp(pos_x, alvo_x, min(1.0, delta * 11.0))
	# Pulo / gravidade / chao (inclui teto de vagao).
	var chao = altura_chao()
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
	# Camera fixa atras, sobe um pouco quando o jogador sobe no vagao.
	camera.translation = Vector3(pos_x * 0.45, 4.5 + pos_y * 0.55, 7.4)
	camera.rotation_degrees = Vector3(-18, 0, 0)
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
		elif item["tipo"] in ["ima", "tenis", "multi", "escudo", "moeda_grande"]:
			item["no"].rotation_degrees.y += delta * 160.0
			if abs(z) < 0.9 and item["trilha"] == trilha and pos_y < 1.6 and not item["feito"]:
				item["feito"] = true
				if item["tipo"] == "ima":
					ima_tempo = 8.0
					lbl_info.text = "IMA DE MOEDAS!"
				elif item["tipo"] == "tenis":
					tenis_tempo = 8.0
					lbl_info.text = "TENIS DE PULO ALTO!"
				elif item["tipo"] == "multi":
					mult_tempo = 10.0
					lbl_info.text = "PONTOS EM DOBRO!"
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
			elif (item["tipo"] == "trem" or item["tipo"] == "trem_vindo") and mesma:
				var frente = z + item["comp"] / 2.0
				var tras = z - item["comp"] / 2.0
				# So bate quando o corpo realmente entra na trilha do trem
				# (trocar pelo lado bate na parede do vagao, nunca sobe).
				var dentro_x = abs(pos_x - LANE_X[item["trilha"]]) < 1.15
				if dentro_x and frente > -0.45 and tras < 0.45 and pos_y < 2.55 and not no_teto:
					item["feito"] = true
					bater("O trem te pegou!")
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
	lbl_moedas.text = "Moedas: " + str(moedas)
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

func botao(pai, texto, pos, tam, cor, alvo):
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
	b.connect("pressed", self, alvo)
	pai.add_child(b)
	return b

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
	# Fim de corrida.
	fim_ui = Control.new()
	fim_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(fim_ui)
	rotulo(fim_ui, "FIM DA CORRIDA", 72, Vector2(240, 90), Color(1, 0.55, 0.3), Label.ALIGN_CENTER)
	lbl_fim = rotulo(fim_ui, "", 40, Vector2(240, 210), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_fim.rect_size = Vector2(800, 220)
	botao(fim_ui, "JOGAR DE NOVO", Vector2(400, 450), Vector2(480, 92), Color(0.15, 0.75, 0.35), "_on_jogar")
	botao(fim_ui, "MENU", Vector2(520, 562), Vector2(240, 64), Color(0.35, 0.4, 0.6), "_on_menu")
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
	lbl_lobby_moedas.text = "Moedas: " + str(moedas_total)
	lbl_lobby_nivel.text = "Nivel " + str(nivel_jogador()) + "  XP " + str(xp_total)
	lbl_skin.text = PERSONAGENS[personagem_atual]["nome"] + " - " + skin_atual_dict()["estilo_nome"]
	for i in range(botoes_qualidade.size()):
		botoes_qualidade[i].modulate = Color(1.35, 1.35, 1.35) if i == qualidade else Color(0.75, 0.75, 0.85)
	if btn_natal:
		btn_natal.text = "NATAL: LIGADO" if natal else "NATAL: DESLIGADO"
	if btn_musica:
		btn_musica.text = "MUSICA: LIGADA" if musica_ligada else "MUSICA: DESLIGADA"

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
		musica_player.volume_db = -17.0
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
	rotulo(personagens_ui, "PERSONAGENS", 54, Vector2(700, 22), Color(1, 0.85, 0.25), Label.ALIGN_CENTER).rect_size = Vector2(520, 72)
	lbl_personagem_nome = rotulo(personagens_ui, "", 48, Vector2(700, 96), Color(1, 1, 1), Label.ALIGN_CENTER)
	lbl_personagem_nome.rect_size = Vector2(520, 64)
	lbl_personagem_info = rotulo(personagens_ui, "", 30, Vector2(700, 162), Color(0.8, 0.95, 1), Label.ALIGN_CENTER)
	lbl_personagem_info.rect_size = Vector2(520, 44)
	rotulo(personagens_ui, "Estilos:", 30, Vector2(700, 216))
	for i in range(3):
		var b = botao(personagens_ui, "", Vector2(700 + i * 176, 256), Vector2(164, 62), Color(0.35, 0.4, 0.75), "_on_estilo_" + str(i))
		b.add_font_override("font", fonte(21))
		botoes_estilo.append(b)
	rotulo(personagens_ui, "Escolha o personagem:", 30, Vector2(700, 338))
	for i in range(6):
		var b = botao(personagens_ui, "", Vector2(700 + (i % 3) * 176, 382 + int(i / 3) * 92), Vector2(164, 80), Color(0.5, 0.3, 0.8), "_on_personagem_" + str(i))
		b.add_font_override("font", fonte(23))
		botoes_personagem.append(b)
	btn_equipar = botao(personagens_ui, "EQUIPAR", Vector2(780, 586), Vector2(360, 76), Color(0.15, 0.75, 0.35), "_on_equipar")
	botao(personagens_ui, "VOLTAR", Vector2(36, 640), Vector2(220, 60), Color(0.35, 0.4, 0.6), "_on_menu")
	personagens_ui.visible = false

func abrir_personagens():
	estado = "personagens"
	sel_personagem = personagem_atual
	sel_estilo = estilo_atual
	menu_ui.visible = false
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
	for i in range(6):
		var d = PERSONAGENS[i]
		var texto = d["nome"].split(" ")[0]
		if personagens_comprados[i]:
			texto += " - " + ("USANDO" if i == personagem_atual else "OK")
		else:
			texto += " " + str(d["preco"]) + " moedas"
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
	sel_personagem = i
	sel_estilo = estilo_atual if i == personagem_atual else 0
	tocar("clique")
	_preview_personagem()

func selecionar_estilo(i):
	sel_estilo = i
	tocar("clique")
	_preview_personagem()

func _on_personagem_0(): selecionar_personagem(0)
func _on_personagem_1(): selecionar_personagem(1)
func _on_personagem_2(): selecionar_personagem(2)
func _on_personagem_3(): selecionar_personagem(3)
func _on_personagem_4(): selecionar_personagem(4)
func _on_personagem_5(): selecionar_personagem(5)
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
func _criar_painel(camada, titulo):
	var painel = Control.new()
	painel.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(painel)
	var fundo = ColorRect.new()
	fundo.color = Color(0.07, 0.09, 0.22, 0.88)
	fundo.rect_position = Vector2(240, 70)
	fundo.rect_size = Vector2(800, 580)
	painel.add_child(fundo)
	rotulo(painel, titulo, 50, Vector2(340, 92), Color(1, 0.85, 0.25), Label.ALIGN_CENTER).rect_size = Vector2(600, 68)
	var texto = rotulo(painel, "", 29, Vector2(300, 175), Color(1, 1, 1))
	texto.rect_size = Vector2(690, 380)
	texto.autowrap = true
	botao(painel, "VOLTAR", Vector2(530, 572), Vector2(220, 60), Color(0.35, 0.4, 0.6), "_on_menu")
	painel.visible = false
	return [painel, texto]

func criar_paineis(camada):
	var r = _criar_painel(camada, TEMPORADA["nome"].to_upper())
	passe_ui = r[0]
	lbl_passe = r[1]
	botao(passe_ui, "COMPRAR PASSE", Vector2(330, 500), Vector2(290, 62), Color(0.85, 0.15, 0.2), "_on_comprar_passe")
	botao(passe_ui, "RESGATAR", Vector2(660, 500), Vector2(290, 62), Color(0.15, 0.75, 0.35), "_on_resgatar_passe")
	r = _criar_painel(camada, "MISSOES DO DIA")
	missoes_ui = r[0]
	lbl_missoes = r[1]
	botao(missoes_ui, "RESGATAR MISSOES", Vector2(465, 500), Vector2(350, 62), Color(0.15, 0.75, 0.35), "_on_resgatar_missoes")
	r = _criar_painel(camada, "PRANCHAS / LOJA")
	loja_ui = r[0]
	lbl_loja = r[1]
	for i in range(4):
		botao(loja_ui, PRANCHAS[i]["nome"], Vector2(300 + (i % 2) * 360, 452 + int(i / 2) * 70), Vector2(340, 60), Color(0.9, 0.55, 0.1), "_on_prancha_" + str(i))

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

func atualizar_passe():
	var linhas = "Moedas: " + str(moedas_total) + "   Nivel do passe: " + str(nivel_passe()) + "/20   XP: " + str(passe_xp) + "\n"
	linhas += "Comprado so com moedas do jogo: " + str(TEMPORADA["preco"]) + " moedas.\n"
	linhas += "Status: " + ("COMPRADO" if passe_comprado else "ainda nao comprado") + "\n\n"
	for nivel in range(1, 21):
		var r = recompensa_passe(nivel)
		var desc = str(r[1]) + " moedas" if r[0] == "moedas" else str(r[0]) + " " + str(r[1])
		var marca = "OK" if nivel in passe_resgatado else ("pronto" if nivel <= nivel_passe() else "...")
		linhas += "Nv " + str(nivel) + ": " + desc + "  [" + marca + "]   "
		if nivel % 2 == 0:
			linhas += "\n"
	lbl_passe.text = linhas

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
	var linhas = "Moedas: " + str(moedas_total) + "\n\n"
	for m in missoes_de_hoje():
		var prog = min(int(missoes_progresso.get(m["id"], 0)), m["meta"])
		var marca = "resgatada" if m["id"] in missoes_resgatadas else ("pronta!" if prog >= m["meta"] else "")
		linhas += m["texto"] + ": " + str(prog) + "/" + str(m["meta"]) + "  premio " + str(m["premio"]) + " moedas " + marca + "\n\n"
	linhas += "Conquistas: recorde " + str(recorde) + ", moedas na vida " + str(moedas_coletadas_vida) + ", distancia na vida " + str(int(distancia_vida)) + " m."
	lbl_missoes.text = linhas

func resgatar_missoes():
	var ganhou = 0
	for m in missoes_de_hoje():
		if int(missoes_progresso.get(m["id"], 0)) >= m["meta"] and not m["id"] in missoes_resgatadas:
			missoes_resgatadas.append(m["id"])
			moedas_total += m["premio"]
			passe_xp += 60
			ganhou += m["premio"]
	if ganhou > 0:
		tocar("powerup")
	atualizar_missoes()
	salvar_save()
	return ganhou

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
	var linhas = "Moedas: " + str(moedas_total) + "\nPrancha equipada da uma segunda chance por corrida.\n\n"
	for i in range(PRANCHAS.size()):
		var d = PRANCHAS[i]
		var status = "EQUIPADA" if i == prancha_atual else ("comprada" if pranchas_compradas[i] else str(d["preco"]) + " moedas")
		linhas += d["nome"] + ": " + status + "\n"
	lbl_loja.text = linhas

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
func criar_sons():
	for i in range(10):
		var p = AudioStreamPlayer.new()
		add_child(p)
		tocadores.append(p)
	sons["moeda"] = tom([1320, 1760], 0.09, 0.5)
	sons["pulo"] = varredura(320, 760, 0.16, 0.45)
	sons["rolar"] = ruido(0.22, 0.35, true)
	sons["deslize"] = ruido(0.12, 0.22, true)
	sons["pouso"] = ruido(0.08, 0.3, true)
	sons["batida"] = varredura(220, 55, 0.4, 0.8)
	sons["clique"] = tom([880], 0.06, 0.4)
	sons["powerup"] = tom([660, 880, 1100, 1320], 0.22, 0.5)
	sons["trem"] = tom([392, 392, 523], 0.55, 0.65)
	# Musica NAO e gerada nem toca no menu (seguranca em PC antigo):
	# ela nasce no primeiro clique em JOGAR, ver iniciar_musica().

func gerar_musica():
	# Melodia original em do maior com sininhos; nada copiado.
	var taxa = 22050
	var dur = 12.0
	var total = int(taxa * dur)
	var dados = PoolByteArray()
	dados.resize(total)
	var melodia = [523,659,784,659, 587,698,880,698, 523,659,784,1047, 880,784,659,587,
		523,659,784,659, 587,698,880,1047, 988,880,784,659, 587,523,0,0]
	var baixo = [131, 98, 110, 98, 131, 98, 110, 131]
	for i in range(total):
		var t = float(i) / taxa
		var passo = int(t / (dur / melodia.size())) % melodia.size()
		var f = melodia[passo]
		var v = 0.0
		if f > 0:
			var local = fmod(t, dur / melodia.size()) / (dur / melodia.size())
			v += sin(TAU * f * t) * 0.32 * (1.0 - local * 0.55)
			v += sin(TAU * f * 2.0 * t) * 0.1 * (1.0 - local)
		var fb = baixo[int(t / 1.5) % baixo.size()]
		v += sin(TAU * fb * t) * 0.22
		dados[i] = int(clamp(128 + v * 105, 1, 254))
	var amostra_musica = amostra(dados)
	amostra_musica.loop_mode = AudioStreamSample.LOOP_FORWARD
	amostra_musica.loop_begin = 0
	amostra_musica.loop_end = total
	return amostra_musica

func amostra(dados):
	var s = AudioStreamSample.new()
	s.format = AudioStreamSample.FORMAT_8_BITS
	s.mix_rate = 22050
	s.stereo = false
	s.data = dados
	return s

func tom(freqs, dur, vol):
	var dados = PoolByteArray()
	var total = int(22050 * dur)
	for i in range(total):
		var f = freqs[min(freqs.size() - 1, int(float(i) / total * freqs.size()))]
		var envelope = 1.0 - float(i) / total
		var v = sin(TAU * f * float(i) / 22050.0) * vol * envelope
		dados.append(int(128 + v * 110))
	return amostra(dados)

func varredura(f0, f1, dur, vol):
	var dados = PoolByteArray()
	var total = int(22050 * dur)
	var fase = 0.0
	for i in range(total):
		var f = lerp(f0, f1, float(i) / total)
		fase += TAU * f / 22050.0
		var envelope = 1.0 - float(i) / total * 0.7
		dados.append(int(128 + sin(fase) * vol * envelope * 110))
	return amostra(dados)

func ruido(dur, vol, grave):
	var dados = PoolByteArray()
	var total = int(22050 * dur)
	var ultimo = 0.0
	for i in range(total):
		var branco = rng.randf_range(-1.0, 1.0)
		ultimo = lerp(ultimo, branco, 0.18 if grave else 0.8)
		var envelope = 1.0 - float(i) / total
		dados.append(int(128 + ultimo * vol * envelope * 120))
	return amostra(dados)

func tocar(nome):
	if not sons.has(nome):
		return
	var p = tocadores[tocador_idx]
	tocador_idx = (tocador_idx + 1) % tocadores.size()
	p.stream = sons[nome]
	p.pitch_scale = rng.randf_range(0.95, 1.06)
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
	}
	var f = File.new()
	if f.open(SAVE_PATH, File.WRITE) == OK:
		f.store_string(JSON.print(dados))
		f.close()

func carregar_save():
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
	if not personagens_comprados[personagem_atual]:
		personagem_atual = 0
		estilo_atual = 0
	sel_personagem = personagem_atual
	sel_estilo = estilo_atual

# ---------- Teste automatico ----------
func rodar_teste(delta):
	teste_tempo += delta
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
		# Trem pelo LADO: trocar de trilha para cima do vagao nao sobe, bate.
		iniciar_corrida()
		criar_trem(0, 0.0, 18.0, false)
		trocar_trilha(-1)
		teste_passo = 5
		teste_tempo = 0.0
	elif teste_passo == 5 and teste_tempo > 0.7:
		print("ZIM_TESTE_TREM_LADO: estado=", estado, " pos_y=", pos_y, " no_teto=", no_teto)
		# Rampa frontal: subir pela rampa funciona e chega ao teto.
		iniciar_corrida()
		criar_rampa(1, -6.0)
		criar_trem(1, -22.0, 18.0, false)
		teste_passo = 6
		teste_tempo = 0.0
	elif teste_passo == 6 and teste_tempo > 1.6:
		print("ZIM_TESTE_RAMPA: estado=", estado, " pos_y=", stepify(pos_y, 0.01), " no_teto=", no_teto)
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
		# Missoes: completar e resgatar.
		for m in missoes_de_hoje():
			registrar_missao(m["id"], m["meta"])
		var ganhou = resgatar_missoes()
		print("ZIM_TESTE_MISSOES: ganhou=", ganhou, " moedas=", moedas_total)
		# Prancha: equipar da segunda chance.
		escolher_prancha(1)
		iniciar_corrida()
		print("ZIM_TESTE_PRANCHA: prancha=", prancha_atual, " escudo=", escudo_ativo)
		teste_passo = 7
		teste_tempo = 0.0
	elif teste_passo == 7 and teste_tempo > 1.0:
		print("ZIM_TESTE_OK estado=", estado, " trilha=", trilha, " itens=", itens.size(), " segmentos=", segmentos.size(), " personagem=", jogador != null)
		get_tree().quit()
