extends Spatial
# ZIM ROYALE - Etapa 2: sensacao do tiro, identidade visual, som,
# camera de ombro, HUD limpo, zona em fases e performance medida.
# Jogo original inspirado no genero battle royale, sem copiar nenhum jogo.
# Tudo gerado por codigo (inclusive os sons), leve para PC fraco (Godot 3.3 GLES2).

# ---------- identidade visual fechada (ideias 2 e 59: paleta 60/30/10) ----------
const COR_LIMA = Color(0.55, 0.95, 0.25)      # destaque ZIM (10%)
const COR_ROXO = Color(0.32, 0.16, 0.55)      # zona / marca (30%)
const COR_ROXO_ESCURO = Color(0.13, 0.08, 0.24)
const COR_CORAL = Color(1.0, 0.45, 0.35)       # perigo / loot (10%)
const COR_AREIA = Color(0.93, 0.82, 0.55)     # base (60%)
const COR_GRAMA = Color(0.28, 0.66, 0.30)
const COR_CEU = Color(0.35, 0.68, 0.95)
const COR_TEXTO = Color(0.97, 0.98, 1.0)

var jogando = false
var qualidade = 0 # 0 baixo, 1 medio, 2 alto
var nomes_qualidade = ["BAIXO", "MEDIO", "ALTO"]
var fator_particulas = 0.35

var jogador = null
var camera = null
var sol = null
var ambiente_env = null
var arma_no = null
var arma_ponta = null
var cam_yaw = 0.0
var cam_pitch = -0.32
var ombro = 1 # 1 = ombro direito, -1 = esquerdo (tecla H)
var mirando = false
var vel_y = 0.0
var vida = 100.0
var escudo = 0.0
var tem_arma = false
var municao = 0
var abates = 0
var agachado = false
var correndo = false

# movimento com perdao (ideia 21)
var coyote = 0.0
var buffer_pulo = 0.0
var estava_no_chao = true
var passo_timer = 0.0

# sensacao do tiro (ideias 1, 11-20)
var tiro_cooldown = 0.0
var espalhamento = 0.0 # bloom acumulado da rajada
var recuo = 0.0 # recuo da camera que volta sozinho
var trauma = 0.0 # tremida de tela (trauma ao quadrado)
var hitmarker_timer = 0.0
var dano_dir_timer = 0.0
var coracao_timer = 0.0
var hitstop_ate = 0 # msec; hit-stop raro, so na eliminacao (ideia 17)

var bots = []
var itens = []
var detalhes = []
var nuvens = []
var casas_pos = []

var zona_raio = 190.0
var zona_alvo = 190.0
var zona_tempo = 25.0
var zona_fase = 0
var zona_encolhendo = false
var zona_visual = null
var zona_borda = null
var tempo_partida = 0.0
var dano_bot_cooldown = 0.0
var luta_bots_timer = 6.0
var passaro_timer = 5.0

# pools de efeitos (ideia 78: nada de instanciar no meio do tiroteio)
var pool_tracantes = []
var pool_impactos = []
var pool_cascas = []
var pool_danos = [] # rotulos de dano flutuante
var dano_agrupado = {} # bot -> entrada do pool (ideia 12)
var pool_sons = []
var indice_som = 0
var sons = {}
var materiais = {} # cache de material por cor

# interface
var menu = null
var hud = null
var fim = null
var botoes_menu = []
var menu_tempo = 0.0
var rotulo_info = null
var rotulo_zona = null
var rotulo_bussola = null
var rotulo_msg = null
var rotulo_municao = null
var rotulo_vida = null
var barra_vida_fundo = null
var barra_vida = null
var barra_escudo = null
var rotulo_grafico = null
var rotulo_fim_detalhe = null
var mira_centro = null
var mira_partes = [] # 4 tracinhos da mira que abrem com o espalhamento
var hitmarker = null
var indicador_dano = null
var vinheta = [] # 4 bordas vermelhas de vida baixa
var feed_rotulos = []
var feed_tempos = []
var minimapa = null
var minimapa_timer = 0.0
var rotulo_debug = null
var msg_timer = 0.0
var modo_teste = false
var teste_tempo = 0.0
var teste_etapa = 0

# minimapa desenhado por codigo (ideia 68)
class Minimapa:
	extends Control
	var raio_zona = 190.0
	var raio_proxima = 190.0
	var pos_jogador = Vector2.ZERO
	var dir_jogador = Vector2.UP
	var casas = []
	func _draw():
		var centro = rect_size * 0.5
		var escala = (rect_size.x * 0.5 - 4.0) / 220.0
		draw_circle(centro, rect_size.x * 0.5, Color(0.05, 0.1, 0.16, 0.72))
		draw_circle(centro, 210.0 * escala, Color(0.93, 0.82, 0.55, 0.9))
		draw_circle(centro, 198.0 * escala, Color(0.28, 0.66, 0.30, 0.95))
		for c in casas:
			draw_circle(centro + c * escala, 2.5, Color(0.2, 0.2, 0.25, 0.8))
		if raio_proxima < raio_zona - 1.0:
			draw_arc(centro, raio_proxima * escala, 0, TAU, 48, Color(1, 1, 1, 0.85), 1.5)
		draw_arc(centro, raio_zona * escala, 0, TAU, 64, Color(0.62, 0.35, 1.0), 3.0)
		var p = centro + pos_jogador * escala
		draw_line(p, p + dir_jogador * 11.0, Color(0.55, 0.95, 0.25), 3.0)
		draw_circle(p, 4.0, Color(0.55, 0.95, 0.25))
		draw_arc(p, 4.0, 0, TAU, 16, Color(0.1, 0.15, 0.05), 1.5)

func _ready():
	randomize()
	modo_teste = "--zim-teste" in OS.get_cmdline_args()
	carregar_qualidade()
	gerar_sons()
	criar_mundo()
	criar_jogador()
	criar_bots()
	criar_loot()
	criar_zona()
	criar_pools()
	criar_interface()
	aplicar_qualidade()
	mostrar_menu()
	if modo_teste:
		comecar()
		tem_arma = true
		arma_no.visible = true
		municao = 99

# ---------- utilidades ----------
func mat(cor):
	var chave = cor.to_html()
	if materiais.has(chave):
		return materiais[chave]
	var m = SpatialMaterial.new()
	m.albedo_color = cor
	materiais[chave] = m
	return m

func mat_brilho(cor):
	# material que brilha sem luz extra (ideia 79: uma luz so)
	var chave = "brilho" + cor.to_html()
	if materiais.has(chave):
		return materiais[chave]
	var m = SpatialMaterial.new()
	m.albedo_color = cor
	m.flags_unshaded = true
	materiais[chave] = m
	return m

func caixa(pai, pos, tamanho, cor, colide = true, material_tipo = "pedra"):
	var mi = MeshInstance.new()
	var mesh = CubeMesh.new()
	mesh.size = tamanho
	mi.mesh = mesh
	mi.material_override = mat(cor)
	mi.translation = pos
	pai.add_child(mi)
	if colide:
		var corpo = StaticBody.new()
		corpo.translation = pos
		corpo.set_meta("material", material_tipo)
		var forma = CollisionShape.new()
		var caixa_forma = BoxShape.new()
		caixa_forma.extents = tamanho * 0.5
		forma.shape = caixa_forma
		corpo.add_child(forma)
		pai.add_child(corpo)
	return mi

func esfera(pai, pos, raio, cor):
	var mi = MeshInstance.new()
	var mesh = SphereMesh.new()
	mesh.radius = raio
	mesh.height = raio * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	mi.mesh = mesh
	mi.material_override = mat(cor)
	mi.translation = pos
	pai.add_child(mi)
	return mi

func cilindro(pai, pos, raio, altura, cor):
	var mi = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = raio
	mesh.bottom_radius = raio
	mesh.height = altura
	mesh.radial_segments = 10
	mi.mesh = mesh
	mi.material_override = mat(cor)
	mi.translation = pos
	pai.add_child(mi)
	return mi

func sombra_falsa(pai, raio):
	# sombra de contato falsa (ideia 64): disco escuro no chao, sem custo de sombra real
	var mi = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = raio
	mesh.bottom_radius = raio
	mesh.height = 0.04
	mesh.radial_segments = 14
	mi.mesh = mesh
	var m = SpatialMaterial.new()
	m.albedo_color = Color(0, 0, 0, 0.32)
	m.flags_transparent = true
	m.flags_unshaded = true
	mi.material_override = m
	mi.translation = Vector3(0, -0.78, 0)
	pai.add_child(mi)
	return mi

func pessoa(corpo_cor, calca_cor):
	var corpo = KinematicBody.new()
	var forma = CollisionShape.new()
	var capsula = CapsuleShape.new()
	capsula.radius = 0.38
	capsula.height = 0.9
	forma.shape = capsula
	forma.rotation_degrees = Vector3(90, 0, 0)
	corpo.add_child(forma)
	var tronco = MeshInstance.new()
	tronco.name = "Tronco"
	var tm = CapsuleMesh.new()
	tm.radius = 0.36
	tm.mid_height = 0.85
	tm.radial_segments = 10
	tm.rings = 4
	tronco.mesh = tm
	tronco.material_override = mat(corpo_cor)
	tronco.translation = Vector3(0, 0.15, 0)
	corpo.add_child(tronco)
	esfera(corpo, Vector3(0, 0.95, 0), 0.27, Color(0.96, 0.76, 0.58))
	caixa(corpo, Vector3(-0.18, -0.72, 0), Vector3(0.24, 0.62, 0.26), calca_cor, false)
	caixa(corpo, Vector3(0.18, -0.72, 0), Vector3(0.24, 0.62, 0.26), calca_cor, false)
	caixa(corpo, Vector3(-0.5, 0.12, 0), Vector3(0.2, 0.72, 0.22), corpo_cor, false)
	caixa(corpo, Vector3(0.5, 0.12, 0), Vector3(0.2, 0.72, 0.22), corpo_cor, false)
	sombra_falsa(corpo, 0.55)
	return corpo

# ---------- mundo ----------
func criar_mundo():
	# uma luz so: o sol (ideia 79)
	sol = DirectionalLight.new()
	sol.rotation_degrees = Vector3(-52, -35, 0)
	sol.light_energy = 1.05
	sol.light_color = Color(1.0, 0.96, 0.88)
	sol.directional_shadow_max_distance = 70.0
	add_child(sol)
	var ambiente = WorldEnvironment.new()
	var env = Environment.new()
	# ceu com gradiente (ideia 60)
	env.background_mode = Environment.BG_SKY
	var ceu_mat = ProceduralSky.new()
	ceu_mat.sky_top_color = Color(0.18, 0.45, 0.85)
	ceu_mat.sky_horizon_color = Color(0.75, 0.88, 0.98)
	ceu_mat.sky_curve = 0.12
	ceu_mat.ground_bottom_color = Color(0.1, 0.3, 0.35)
	ceu_mat.ground_horizon_color = Color(0.75, 0.88, 0.98)
	ceu_mat.sun_angle_max = 12.0
	ceu_mat.sun_curve = 0.06
	env.background_sky = ceu_mat
	env.ambient_light_color = Color(0.72, 0.82, 1.0)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_color = Color(0.75, 0.88, 0.98)
	env.fog_depth_begin = 120.0
	env.fog_depth_end = 320.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.03
	ambiente.environment = env
	ambiente_env = env
	add_child(ambiente)
	# nuvens bloco andando devagar (ideia 60)
	for i in range(14):
		var nuvem = Spatial.new()
		nuvem.translation = Vector3(rand_range(-260, 260), rand_range(48, 68), rand_range(-260, 260))
		add_child(nuvem)
		var largura = rand_range(16, 30)
		caixa(nuvem, Vector3.ZERO, Vector3(largura, 2.2, largura * 0.55), Color(1, 1, 1), false)
		caixa(nuvem, Vector3(largura * 0.3, 1.4, 0), Vector3(largura * 0.55, 2.0, largura * 0.45), Color(0.97, 0.98, 1), false)
		nuvens.append(nuvem)
	# mar, areia e grama (paleta fechada)
	caixa(self, Vector3(0, -2.4, 0), Vector3(1000, 1, 1000), Color(0.08, 0.5, 0.78), false, "agua")
	caixa(self, Vector3(0, -1.25, 0), Vector3(452, 1.5, 452), COR_AREIA, false, "areia")
	caixa(self, Vector3(0, -1, 0), Vector3(420, 2, 420), COR_GRAMA, true, "terra")
	# manchas de grama em outro tom (ideia 63: sujeira de artista)
	for i in range(26):
		var mancha = caixa(self, Vector3(rand_range(-190, 190), 0.02, rand_range(-190, 190)),
			Vector3(rand_range(9, 24), 0.05, rand_range(9, 24)),
			Color(0.24, 0.58, 0.27) if i % 2 == 0 else Color(0.34, 0.72, 0.33), false)
		mancha.rotation_degrees.y = rand_range(0, 360)
		detalhes.append(mancha)
	# pracinha central com o marco ZIM
	caixa(self, Vector3(0, 0.03, 0), Vector3(34, 0.08, 34), Color(0.62, 0.60, 0.66), false, "pedra")
	cilindro(self, Vector3(0, 3, 0), 1.2, 6, COR_ROXO)
	esfera(self, Vector3(0, 7.2, 0), 1.7, COR_LIMA)
	# casas em volta, cores dentro da paleta
	var lugares = [Vector2(-70,-60), Vector2(65,-75), Vector2(-120,20), Vector2(120,15),
		Vector2(-55,95), Vector2(70,105), Vector2(-150,-120), Vector2(150,-130),
		Vector2(-160,130), Vector2(160,140), Vector2(0,-150), Vector2(-25,160)]
	var cores = [Color(0.95,0.78,0.5), Color(0.62,0.8,0.95), Color(0.96,0.62,0.52), Color(0.72,0.9,0.62)]
	for i in range(lugares.size()):
		casas_pos.append(lugares[i])
		criar_casa(lugares[i], cores[i % cores.size()])
	# arvores e pedras com variacao de artista (ideia 63)
	var tons_verde = [Color(0.12, 0.5, 0.2), Color(0.16, 0.58, 0.24), Color(0.2, 0.64, 0.26), Color(0.1, 0.44, 0.22)]
	for i in range(110):
		var x = rand_range(-195, 195)
		var z = rand_range(-195, 195)
		if abs(x) < 24 and abs(z) < 24:
			continue
		var arvore = Spatial.new()
		arvore.translation = Vector3(x, 0, z)
		arvore.rotation_degrees.y = rand_range(0, 360)
		var escala = rand_range(0.85, 1.18)
		arvore.scale = Vector3(escala, escala * rand_range(0.9, 1.15), escala)
		add_child(arvore)
		cilindro(arvore, Vector3(0, 1.4, 0), 0.32, 2.8, Color(0.42, 0.26, 0.14))
		esfera(arvore, Vector3(0, 4.1, 0), rand_range(1.5, 2.3), tons_verde[i % tons_verde.size()])
		esfera(arvore, Vector3(0.9, 3.3, 0.4), 1.1, tons_verde[(i + 1) % tons_verde.size()])
		detalhes.append(arvore)
	for i in range(35):
		var pedra = esfera(self, Vector3(rand_range(-195,195), 0.35, rand_range(-195,195)),
			rand_range(0.7, 1.7), Color(0.55, 0.56, 0.62))
		pedra.scale.y = 0.65
		pedra.rotation_degrees = Vector3(rand_range(-12, 12), rand_range(0, 360), rand_range(-12, 12))
		detalhes.append(pedra)

func criar_casa(lugar, cor):
	var casa = Spatial.new()
	casa.translation = Vector3(lugar.x, 0, lugar.y)
	casa.rotation_degrees.y = rand_range(0, 360)
	add_child(casa)
	caixa(casa, Vector3(0, 2.1, 0), Vector3(11, 4.2, 9), cor, true, "madeira")
	var telhado1 = caixa(casa, Vector3(-2.9, 5.2, 0), Vector3(7.2, 0.35, 10.4), Color(0.72, 0.24, 0.18), false)
	telhado1.rotation_degrees.z = 28
	var telhado2 = caixa(casa, Vector3(2.9, 5.2, 0), Vector3(7.2, 0.35, 10.4), Color(0.8, 0.29, 0.2), false)
	telhado2.rotation_degrees.z = -28
	caixa(casa, Vector3(0, 1.5, 4.56), Vector3(1.7, 3, 0.15), Color(0.35, 0.2, 0.1), false)
	caixa(casa, Vector3(-3.2, 2.5, 4.56), Vector3(1.8, 1.4, 0.15), Color(0.65, 0.88, 1), false)
	caixa(casa, Vector3(3.2, 2.5, 4.56), Vector3(1.8, 1.4, 0.15), Color(0.65, 0.88, 1), false)

func criar_jogador():
	jogador = pessoa(COR_LIMA, COR_ROXO_ESCURO)
	jogador.translation = Vector3(0, 1.15, 42)
	jogador.set_meta("jogador", true)
	add_child(jogador)
	caixa(jogador, Vector3(0, 1.28, 0), Vector3(0.62, 0.22, 0.62), COR_ROXO, false)
	# arma na mao (aparece ao pegar loot); frente do modelo e +Z local
	arma_no = Spatial.new()
	arma_no.translation = Vector3(0.45, 0.28, 0.45)
	jogador.add_child(arma_no)
	caixa(arma_no, Vector3(0, 0, 0.25), Vector3(0.14, 0.2, 0.95), Color(0.13, 0.13, 0.16), false)
	caixa(arma_no, Vector3(0, -0.16, 0.05), Vector3(0.12, 0.3, 0.16), Color(0.13, 0.13, 0.16), false)
	caixa(arma_no, Vector3(0, 0.13, 0.55), Vector3(0.06, 0.1, 0.06), COR_LIMA, false)
	arma_ponta = Position3D.new()
	arma_ponta.translation = Vector3(0, 0.02, 0.78)
	arma_no.add_child(arma_ponta)
	arma_no.visible = false
	camera = Camera.new()
	camera.far = 260
	camera.fov = 70
	add_child(camera)

func criar_bots():
	var nomes = ["Rafa", "Luna", "Beto", "Mia", "Enzo", "Valen", "Theo", "Bia", "Gael", "Alice",
		"Davi", "Sofia", "Miguel", "Laura", "Arthur", "Helena", "Bernardo", "Maria", "Heitor"]
	var cores = [COR_CORAL, Color(0.2,0.45,0.95), Color(0.95,0.75,0.15),
		Color(0.65,0.3,0.9), Color(0.95,0.45,0.1), Color(0.1,0.8,0.8)]
	for i in range(nomes.size()):
		var bot = pessoa(cores[i % cores.size()], Color(0.2, 0.2, 0.24))
		var angulo = rand_range(0, TAU)
		var dist = rand_range(55, 175)
		bot.translation = Vector3(cos(angulo) * dist, 1.15, sin(angulo) * dist)
		bot.set_meta("bot", i)
		add_child(bot)
		bots.append({"corpo": bot, "nome": nomes[i], "vida": 100.0, "vivo": true,
			"cor": cores[i % cores.size()], "flash": 0.0,
			"alvo": Vector3(rand_range(-150,150), 1.15, rand_range(-150,150)), "troca": rand_range(4, 10)})

func criar_loot():
	var tipos = ["arma", "arma", "municao", "cura", "escudo"]
	for i in range(45):
		var tipo = tipos[i % tipos.size()]
		var no = Spatial.new()
		no.translation = Vector3(rand_range(-185,185), 0.55, rand_range(-185,185))
		add_child(no)
		if tipo == "arma":
			caixa(no, Vector3.ZERO, Vector3(1.25, 0.22, 0.3), Color(0.12, 0.12, 0.14), false)
			caixa(no, Vector3(0.15, -0.22, 0), Vector3(0.22, 0.42, 0.24), Color(0.12,0.12,0.14), false)
			caixa(no, Vector3(0, 0.16, 0), Vector3(0.5, 0.08, 0.12), COR_LIMA, false)
		elif tipo == "cura":
			caixa(no, Vector3.ZERO, Vector3(0.75, 0.55, 0.75), Color(0.95,0.95,0.95), false)
			caixa(no, Vector3(0, 0.29, 0), Vector3(0.55, 0.05, 0.18), Color(0.9,0.1,0.1), false)
			caixa(no, Vector3(0, 0.3, 0), Vector3(0.18, 0.05, 0.55), Color(0.9,0.1,0.1), false)
		elif tipo == "escudo":
			cilindro(no, Vector3.ZERO, 0.32, 0.8, Color(0.2, 0.65, 1))
		else:
			caixa(no, Vector3.ZERO, Vector3(0.7, 0.45, 0.5), Color(0.25, 0.45, 0.2), false)
		# anel de brilho no chao para enxergar o loot de longe
		var anel = MeshInstance.new()
		var am = CylinderMesh.new()
		am.top_radius = 0.85
		am.bottom_radius = 0.85
		am.height = 0.05
		am.radial_segments = 18
		anel.mesh = am
		var anel_mat = SpatialMaterial.new()
		anel_mat.albedo_color = Color(COR_CORAL.r, COR_CORAL.g, COR_CORAL.b, 0.4)
		anel_mat.flags_transparent = true
		anel_mat.flags_unshaded = true
		anel.material_override = anel_mat
		anel.translation = Vector3(0, -0.48, 0)
		no.add_child(anel)
		itens.append({"no": no, "tipo": tipo, "pego": false})

func criar_zona():
	# parede roxa translucida com borda brilhante (ideia 30)
	zona_visual = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 70
	mesh.radial_segments = 48
	zona_visual.mesh = mesh
	var m = SpatialMaterial.new()
	m.albedo_color = Color(0.45, 0.2, 0.95, 0.15)
	m.flags_transparent = true
	m.flags_unshaded = true
	m.params_cull_mode = SpatialMaterial.CULL_DISABLED
	zona_visual.material_override = m
	zona_visual.translation = Vector3(0, 35, 0)
	zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
	add_child(zona_visual)
	zona_borda = MeshInstance.new()
	var bm = CylinderMesh.new()
	bm.top_radius = 1.0
	bm.bottom_radius = 1.0
	bm.height = 1.6
	bm.radial_segments = 48
	zona_borda.mesh = bm
	var bmat = SpatialMaterial.new()
	bmat.albedo_color = Color(0.72, 0.42, 1.0, 0.55)
	bmat.flags_transparent = true
	bmat.flags_unshaded = true
	bmat.params_cull_mode = SpatialMaterial.CULL_DISABLED
	zona_borda.material_override = bmat
	zona_borda.translation = Vector3(0, 0.8, 0)
	zona_borda.scale = Vector3(zona_raio, 1, zona_raio)
	add_child(zona_borda)

# ---------- som sintetizado por codigo (ideias 3 e 72, sem asset externo) ----------
func amostra(duracao, valores):
	var dados = PoolByteArray()
	var total = valores.size()
	dados.resize(total)
	for i in range(total):
		var v = clamp(valores[i], -1.0, 1.0)
		dados[i] = int(128 + v * 120)
	var s = AudioStreamSample.new()
	s.format = AudioStreamSample.FORMAT_8_BITS
	s.mix_rate = 22050
	s.stereo = false
	s.data = dados
	return s

func som_tom(duracao, freq_ini, freq_fim, volume, onda = 0):
	# onda: 0 = seno, 1 = quadrada suave, 2 = serra suave
	var valores = []
	var total = int(duracao * 22050)
	var fase = 0.0
	for i in range(total):
		var t = float(i) / total
		var freq = lerp(freq_ini, freq_fim, t)
		fase += freq / 22050.0
		var v = sin(fase * TAU)
		if onda == 1:
			v = sign(v) * 0.55
		elif onda == 2:
			v = (fmod(fase, 1.0) * 2.0 - 1.0) * 0.7
		valores.append(v * volume * pow(1.0 - t, 1.6))
	return amostra(duracao, valores)

func som_ruido(duracao, volume, grave = 0.0, freq_grave = 90.0):
	var valores = []
	var total = int(duracao * 22050)
	var ultimo = 0.0
	for i in range(total):
		var t = float(i) / total
		var bruto = rand_range(-1.0, 1.0)
		ultimo = lerp(ultimo, bruto, 0.55) # suaviza um pouco o ruido
		var v = ultimo * pow(1.0 - t, 2.2)
		if grave > 0.0:
			v += sin(t * duracao * freq_grave * TAU) * grave * pow(1.0 - t, 1.5)
		valores.append(v * volume)
	return amostra(duracao, valores)

func som_notas(notas, dur_nota, volume):
	var valores = []
	for n in range(notas.size()):
		var total = int(dur_nota * 22050)
		for i in range(total):
			var t = float(i) / total
			var v = sin(float(i) / 22050.0 * notas[n] * TAU)
			v += 0.4 * sin(float(i) / 22050.0 * notas[n] * 2.0 * TAU)
			valores.append(v * volume * pow(1.0 - t, 0.8))
	return amostra(dur_nota * notas.size(), valores)

func gerar_sons():
	sons["tiro"] = som_ruido(0.16, 0.85, 0.8, 85.0)
	sons["tic"] = som_tom(0.055, 1900, 1500, 0.5, 1)
	sons["tic_cabeca"] = som_tom(0.07, 2700, 2200, 0.55, 1)
	sons["eliminacao"] = som_notas([660, 990], 0.09, 0.5)
	sons["clique"] = som_tom(0.045, 950, 800, 0.4, 1)
	sons["vazio"] = som_ruido(0.04, 0.35)
	sons["pegar"] = som_notas([523, 784], 0.07, 0.45)
	sons["passo"] = som_ruido(0.07, 0.22, 0.3, 70.0)
	sons["zona"] = som_notas([220, 220], 0.16, 0.55)
	sons["dano"] = som_tom(0.13, 170, 85, 0.6, 2)
	sons["pulo"] = som_tom(0.12, 300, 540, 0.25)
	sons["pouso"] = som_ruido(0.1, 0.4, 0.7, 65.0)
	sons["coracao"] = som_tom(0.14, 58, 48, 0.95)
	sons["impacto"] = som_ruido(0.06, 0.3)
	sons["vitoria"] = som_notas([523, 659, 784, 1046], 0.14, 0.5)
	sons["derrota"] = som_notas([392, 330, 262], 0.2, 0.45)
	sons["passaro"] = som_tom(0.16, 2400, 3100, 0.12)
	# vento ambiente em loop (ruido bem suavizado)
	var valores = []
	var total = 22050 * 2
	var atual = 0.0
	for i in range(total):
		atual = lerp(atual, rand_range(-1.0, 1.0), 0.012)
		valores.append(atual * 0.5)
	var vento = amostra(2.0, valores)
	vento.loop_mode = AudioStreamSample.LOOP_FORWARD
	vento.loop_begin = 0
	vento.loop_end = total
	sons["vento"] = vento

func criar_pools():
	# sons: 12 tocadores reusados
	for i in range(12):
		var p = AudioStreamPlayer.new()
		add_child(p)
		pool_sons.append(p)
	var vento_player = AudioStreamPlayer.new()
	vento_player.stream = sons["vento"]
	vento_player.volume_db = -24
	add_child(vento_player)
	vento_player.play()
	# tracantes (ideia 13)
	for i in range(20):
		var mi = MeshInstance.new()
		var mesh = CubeMesh.new()
		mesh.size = Vector3(0.035, 0.035, 1.0)
		mi.mesh = mesh
		mi.material_override = mat_brilho(Color(1.0, 0.85, 0.35))
		mi.visible = false
		add_child(mi)
		pool_tracantes.append({"no": mi, "tempo": 0.0})
	# impactos por material (ideia 14)
	for i in range(10):
		var p = CPUParticles.new()
		p.amount = 14
		p.lifetime = 0.38
		p.one_shot = true
		p.explosiveness = 0.92
		p.direction = Vector3(0, 1, 0)
		p.spread = 55.0
		p.gravity = Vector3(0, -9.0, 0)
		p.initial_velocity = 4.2
		p.scale_amount = 0.09
		var cubo = CubeMesh.new()
		cubo.size = Vector3(0.09, 0.09, 0.09)
		p.mesh = cubo
		p.emitting = false
		add_child(p)
		pool_impactos.append(p)
	# capsulas caindo (ideia 13)
	for i in range(14):
		var mi = MeshInstance.new()
		var mesh = CubeMesh.new()
		mesh.size = Vector3(0.045, 0.045, 0.13)
		mi.mesh = mesh
		mi.material_override = mat(Color(0.9, 0.72, 0.25))
		mi.visible = false
		add_child(mi)
		pool_cascas.append({"no": mi, "tempo": 0.0, "vel": Vector3.ZERO, "giro": Vector3.ZERO})

func tocar(nome, volume_db = 0.0, tom_base = 1.0):
	if not sons.has(nome):
		return
	var p = pool_sons[indice_som]
	indice_som = (indice_som + 1) % pool_sons.size()
	p.stream = sons[nome]
	p.volume_db = volume_db
	p.pitch_scale = tom_base * rand_range(0.95, 1.05) # variacao de tom +-5% (ideia 3)
	p.play()

# ---------- interface ----------
func rotulo(pai, texto, pos, tamanho = 22, cor = COR_TEXTO, contorno = false):
	var l = Label.new()
	l.text = texto
	l.rect_position = pos
	l.add_color_override("font_color", cor)
	var fonte = DynamicFont.new()
	fonte.size = tamanho
	l.add_font_override("font", fonte)
	if contorno:
		l.add_constant_override("outline_size", 7)
		l.add_color_override("font_outline_color", Color(0.05, 0.08, 0.05, 0.9))
	pai.add_child(l)
	return l

func ancorar(c, esq, topo, dir, base, m_esq, m_topo, m_dir, m_base):
	c.anchor_left = esq
	c.anchor_top = topo
	c.anchor_right = dir
	c.anchor_bottom = base
	c.margin_left = m_esq
	c.margin_top = m_topo
	c.margin_right = m_dir
	c.margin_bottom = m_base

func estilo_botao(cor_fundo, cor_borda):
	var s = StyleBoxFlat.new()
	s.bg_color = cor_fundo
	s.border_color = cor_borda
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.content_margin_left = 16
	s.content_margin_right = 16
	return s

func botao(pai, texto, pos, tam, cor_fundo = null, cor_texto = COR_TEXTO):
	var b = Button.new()
	b.text = texto
	b.rect_position = pos
	b.rect_size = tam
	b.rect_pivot_offset = tam * 0.5
	var fonte_b = DynamicFont.new()
	fonte_b.size = 27
	b.add_font_override("font", fonte_b)
	b.add_color_override("font_color", cor_texto)
	b.add_color_override("font_color_hover", cor_texto)
	var fundo = cor_fundo if cor_fundo != null else Color(0.1, 0.14, 0.2, 0.88)
	b.add_stylebox_override("normal", estilo_botao(fundo, COR_ROXO))
	b.add_stylebox_override("hover", estilo_botao(fundo.lightened(0.18), COR_LIMA))
	b.add_stylebox_override("pressed", estilo_botao(fundo.darkened(0.15), COR_LIMA))
	b.connect("mouse_entered", self, "_botao_hover", [b])
	b.connect("mouse_exited", self, "_botao_saiu", [b])
	pai.add_child(b)
	return b

func _botao_hover(b):
	b.rect_scale = Vector2(1.05, 1.05) # menu animado (ideia 67)
	tocar("clique", -14)

func _botao_saiu(b):
	b.rect_scale = Vector2.ONE

func criar_interface():
	var camada = CanvasLayer.new()
	add_child(camada)
	# ----- menu (a ilha 3D aparece atras, camera girando devagar) -----
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(menu)
	var fundo = ColorRect.new()
	fundo.color = Color(0.05, 0.04, 0.12, 0.55)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	menu.add_child(fundo)
	# logo ZIM com raio desenhado (ideia 65)
	var raio = Polygon2D.new()
	raio.polygon = PoolVector2Array([Vector2(408, 52), Vector2(368, 128), Vector2(398, 128),
		Vector2(372, 196), Vector2(438, 104), Vector2(404, 104), Vector2(436, 52)])
	raio.color = Color(1.0, 0.85, 0.2)
	menu.add_child(raio)
	rotulo(menu, "ZIM", Vector2(60, 38), 92, COR_LIMA, true)
	rotulo(menu, "ROYALE", Vector2(60, 128), 62, COR_TEXTO, true)
	rotulo(menu, "Ilha Final - Battle Royale contra 19 bots", Vector2(64, 202), 25, COR_TEXTO, true)
	rotulo(menu, "Pegue loot, fique dentro da zona e seja o ultimo de pe!", Vector2(64, 234), 20, Color(0.85,0.92,1), true)
	var b_jogar = botao(menu, "JOGAR", Vector2(64, 282), Vector2(340, 82), COR_LIMA, COR_ROXO_ESCURO)
	b_jogar.connect("pressed", self, "comecar")
	rotulo_grafico = rotulo(menu, "", Vector2(64, 382), 23, COR_TEXTO, true)
	var b_baixo = botao(menu, "Baixo", Vector2(64, 416), Vector2(150, 54))
	var b_medio = botao(menu, "Medio", Vector2(228, 416), Vector2(150, 54))
	var b_alto = botao(menu, "Alto", Vector2(392, 416), Vector2(150, 54))
	b_baixo.connect("pressed", self, "mudar_qualidade", [0])
	b_medio.connect("pressed", self, "mudar_qualidade", [1])
	b_alto.connect("pressed", self, "mudar_qualidade", [2])
	rotulo(menu, "WASD anda - Mouse olha - Botao direito mira - Clique atira (segure p/ rajada)", Vector2(64, 492), 19, COR_TEXTO, true)
	rotulo(menu, "Shift corre - Espaco pula - Ctrl agacha - H troca o ombro - F3 desempenho - Esc menu", Vector2(64, 520), 19, COR_TEXTO, true)
	rotulo(menu, "Etapa 2: sensacao do tiro, som, identidade visual e HUD novo.", Vector2(64, 552), 17, Color(0.8,0.88,0.98), true)
	var b_sair = botao(menu, "Sair", Vector2(64, 592), Vector2(180, 52))
	b_sair.connect("pressed", self, "sair")
	botoes_menu = [b_jogar, b_baixo, b_medio, b_alto, b_sair]
	for b in botoes_menu:
		b.set_meta("pos_base", b.rect_position)

	# ----- HUD limpo (ideias 8 e 68) -----
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_WIDE)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(hud)
	# vinheta de vida baixa (ideia 20): 4 bordas
	var bordas = [[0,0,1,0, 0,0,0,90], [0,1,1,1, 0,-90,0,0], [0,0,0,1, 0,0,90,0], [1,0,1,1, -90,0,0,0]]
	for bd in bordas:
		var v = ColorRect.new()
		v.color = Color(0.85, 0.05, 0.05, 0)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(v)
		ancorar(v, bd[0], bd[1], bd[2], bd[3], bd[4], bd[5], bd[6], bd[7])
		vinheta.append(v)
	# mira com 4 tracinhos + ponto central
	mira_centro = ColorRect.new()
	mira_centro.color = COR_LIMA
	mira_centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(mira_centro)
	ancorar(mira_centro, 0.5, 0.5, 0.5, 0.5, -2, -2, 2, 2)
	for i in range(4):
		var t = ColorRect.new()
		t.color = Color(1, 1, 1, 0.92)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(t)
		mira_partes.append(t)
	# hitmarker (ideia 11)
	hitmarker = rotulo(hud, "X", Vector2.ZERO, 30, Color(1,1,1), true)
	hitmarker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ancorar(hitmarker, 0.5, 0.5, 0.5, 0.5, -11, -22, 20, 10)
	hitmarker.visible = false
	# indicador de direcao do dano (ideia 19)
	indicador_dano = ColorRect.new()
	indicador_dano.color = Color(1, 0.2, 0.15, 0.9)
	indicador_dano.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(indicador_dano)
	indicador_dano.rect_size = Vector2(64, 10)
	indicador_dano.rect_pivot_offset = Vector2(32, 5)
	indicador_dano.visible = false
	# topo: vivos/abates, bussola, zona
	rotulo_info = rotulo(hud, "", Vector2.ZERO, 25, COR_TEXTO, true)
	ancorar(rotulo_info, 0.5, 0, 0.5, 0, -150, 14, 150, 48)
	rotulo_info.align = Label.ALIGN_CENTER
	rotulo_bussola = rotulo(hud, "", Vector2.ZERO, 20, Color(0.85, 0.92, 1), true)
	ancorar(rotulo_bussola, 0.5, 0, 0.5, 0, -90, 48, 90, 76)
	rotulo_bussola.align = Label.ALIGN_CENTER
	rotulo_zona = rotulo(hud, "", Vector2.ZERO, 22, Color(0.85, 0.7, 1), true)
	ancorar(rotulo_zona, 0, 0, 0, 0, 24, 16, 420, 48)
	rotulo_msg = rotulo(hud, "", Vector2.ZERO, 23, Color(1, 0.92, 0.45), true)
	ancorar(rotulo_msg, 0.5, 0, 0.5, 0, -320, 84, 320, 118)
	rotulo_msg.align = Label.ALIGN_CENTER
	# feed de eliminacoes (some sozinho)
	for i in range(5):
		var f = rotulo(hud, "", Vector2(24, 56 + i * 28), 19, Color(0.92, 0.95, 1), true)
		feed_rotulos.append(f)
		feed_tempos.append(0.0)
	# minimapa topo-direita
	minimapa = Minimapa.new()
	minimapa.rect_size = Vector2(154, 154)
	minimapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimapa.casas = casas_pos
	hud.add_child(minimapa)
	ancorar(minimapa, 1, 0, 1, 0, -174, 16, -20, 170)
	# vida e escudo embaixo-esquerda
	rotulo_vida = rotulo(hud, "", Vector2.ZERO, 24, COR_TEXTO, true)
	ancorar(rotulo_vida, 0, 1, 0, 1, 24, -104, 380, -74)
	barra_vida_fundo = ColorRect.new()
	barra_vida_fundo.color = Color(0.05, 0.08, 0.1, 0.75)
	barra_vida_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(barra_vida_fundo)
	ancorar(barra_vida_fundo, 0, 1, 0, 1, 24, -68, 364, -36)
	barra_escudo = ColorRect.new()
	barra_escudo.color = Color(0.25, 0.65, 1.0)
	barra_escudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(barra_escudo)
	ancorar(barra_escudo, 0, 1, 0, 1, 26, -66, 362, -54)
	barra_vida = ColorRect.new()
	barra_vida.color = COR_LIMA
	barra_vida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(barra_vida)
	ancorar(barra_vida, 0, 1, 0, 1, 26, -50, 362, -38)
	# municao grande embaixo-direita
	rotulo_municao = rotulo(hud, "", Vector2.ZERO, 40, COR_TEXTO, true)
	ancorar(rotulo_municao, 1, 1, 1, 1, -330, -96, -24, -40)
	rotulo_municao.align = Label.ALIGN_RIGHT
	# rotulos de dano flutuante (pool, ideia 12)
	for i in range(16):
		var d = rotulo(hud, "", Vector2.ZERO, 26, Color(1, 0.95, 0.6), true)
		d.visible = false
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pool_danos.append({"rotulo": d, "tempo": 0.0, "pos": Vector3.ZERO, "total": 0.0, "bot": -1})
	# medidor de desempenho F3 (ideia 80)
	rotulo_debug = rotulo(hud, "", Vector2(24, 210), 18, Color(0.6, 1, 0.7), true)
	rotulo_debug.visible = false
	hud.visible = false

	# ----- fim de partida (ideia 98: derrota leve e engracada) -----
	fim = Control.new()
	fim.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(fim)
	var fundo_fim = ColorRect.new()
	fundo_fim.color = Color(0.05, 0.04, 0.12, 0.78)
	fundo_fim.set_anchors_preset(Control.PRESET_WIDE)
	fim.add_child(fundo_fim)
	var titulo = rotulo(fim, "FIM DE PARTIDA", Vector2.ZERO, 64, COR_LIMA, true)
	titulo.name = "TituloFim"
	ancorar(titulo, 0.5, 0, 0.5, 0, -340, 170, 340, 260)
	titulo.align = Label.ALIGN_CENTER
	rotulo_fim_detalhe = rotulo(fim, "", Vector2.ZERO, 26, COR_TEXTO, true)
	ancorar(rotulo_fim_detalhe, 0.5, 0, 0.5, 0, -340, 272, 340, 360)
	rotulo_fim_detalhe.align = Label.ALIGN_CENTER
	var b_de_novo = botao(fim, "JOGAR DE NOVO", Vector2.ZERO, Vector2(360, 84), COR_LIMA, COR_ROXO_ESCURO)
	ancorar(b_de_novo, 0.5, 0, 0.5, 0, -180, 386, 180, 470)
	b_de_novo.connect("pressed", self, "reiniciar")
	var b_menu = botao(fim, "Voltar ao menu", Vector2.ZERO, Vector2(280, 58))
	ancorar(b_menu, 0.5, 0, 0.5, 0, -140, 492, 140, 550)
	b_menu.connect("pressed", self, "reiniciar")
	fim.visible = false

func mostrar_menu():
	jogando = false
	menu.visible = true
	hud.visible = false
	menu_tempo = 0.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	atualizar_rotulo_grafico()

func comecar():
	menu.visible = false
	hud.visible = true
	jogando = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	tocar("pegar", -6)
	mostrar_msg("Boa sorte, amigo! Pegue uma arma e fique na zona.")
	adicionar_feed("A partida comecou: 20 na ilha!", COR_LIMA)

func sair():
	get_tree().quit()

func reiniciar():
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func mudar_qualidade(q):
	qualidade = q
	aplicar_qualidade()
	salvar_qualidade()
	atualizar_rotulo_grafico()
	tocar("clique", -8)

func atualizar_rotulo_grafico():
	if rotulo_grafico:
		rotulo_grafico.text = "Graficos: " + nomes_qualidade[qualidade] + "  (baixo = melhor pro PC fraco)"

func aplicar_qualidade():
	# presets honestos (ideia 75): o que muda esta escrito no README
	var vp = get_viewport()
	if qualidade == 0:
		vp.msaa = Viewport.MSAA_DISABLED
		sol.shadow_enabled = false # so sombra falsa de contato
		camera.far = 230
		fator_particulas = 0.35
		ambiente_env.fog_depth_begin = 95.0
		ambiente_env.fog_depth_end = 235.0
		ambiente_env.glow_enabled = false
	elif qualidade == 1:
		vp.msaa = Viewport.MSAA_2X
		sol.shadow_enabled = true
		sol.directional_shadow_max_distance = 70.0
		camera.far = 340
		fator_particulas = 0.7
		ambiente_env.fog_depth_begin = 140.0
		ambiente_env.fog_depth_end = 345.0
		ambiente_env.glow_enabled = false
	else:
		vp.msaa = Viewport.MSAA_4X
		sol.shadow_enabled = true
		sol.directional_shadow_max_distance = 140.0
		camera.far = 650
		fator_particulas = 1.0
		ambiente_env.fog_depth_begin = 220.0
		ambiente_env.fog_depth_end = 640.0
		ambiente_env.glow_enabled = true
		ambiente_env.glow_intensity = 0.35
	var mostrar = [0.35, 0.7, 1.0][qualidade]
	for i in range(detalhes.size()):
		detalhes[i].visible = float(i) / max(1, detalhes.size()) < mostrar
	for n in nuvens:
		n.visible = qualidade > 0

func salvar_qualidade():
	var cfg = ConfigFile.new()
	cfg.set_value("graficos", "qualidade", qualidade)
	cfg.save("user://zim_royale.cfg")

func carregar_qualidade():
	var cfg = ConfigFile.new()
	if cfg.load("user://zim_royale.cfg") == OK:
		qualidade = int(cfg.get_value("graficos", "qualidade", 0))

func mostrar_msg(texto):
	rotulo_msg.text = texto
	msg_timer = 4.0

func adicionar_feed(texto, cor = COR_TEXTO):
	for i in range(feed_rotulos.size() - 1, 0, -1):
		feed_rotulos[i].text = feed_rotulos[i - 1].text
		feed_rotulos[i].add_color_override("font_color", feed_rotulos[i - 1].get_color("font_color"))
		feed_tempos[i] = feed_tempos[i - 1]
	feed_rotulos[0].text = texto
	feed_rotulos[0].add_color_override("font_color", cor)
	feed_tempos[0] = 4.5

# ---------- entrada e atualizacao ----------
func _input(evento):
	if evento is InputEventMouseMotion and jogando:
		var sens = 0.0032 if not mirando else 0.0019
		cam_yaw -= evento.relative.x * sens
		cam_pitch = clamp(cam_pitch - evento.relative.y * sens, -1.0, 0.65)
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if evento.scancode == KEY_ESCAPE and jogando:
			mostrar_menu()
		elif evento.scancode == KEY_H and jogando:
			ombro = -ombro
			mostrar_msg("Camera no ombro " + ("direito" if ombro > 0 else "esquerdo"))
			tocar("clique", -10)
		elif evento.scancode == KEY_F3:
			rotulo_debug.visible = not rotulo_debug.visible
		elif evento.scancode == KEY_SPACE and jogando:
			buffer_pulo = 0.12 # buffer de pulo (ideia 21)

func _process(delta):
	# hit-stop usa relogio real para nao travar o jogo
	if hitstop_ate > 0 and OS.get_ticks_msec() >= hitstop_ate:
		Engine.time_scale = 1.0
		hitstop_ate = 0
	for n in nuvens:
		n.translation.x += delta * 1.1
		if n.translation.x > 290:
			n.translation.x = -290
	passaro_timer -= delta
	if passaro_timer <= 0:
		passaro_timer = rand_range(6, 14)
		tocar("passaro", -20, rand_range(0.9, 1.15))
	if msg_timer > 0:
		msg_timer -= delta
		if msg_timer <= 0 and rotulo_msg:
			rotulo_msg.text = ""
	for i in range(feed_tempos.size()):
		if feed_tempos[i] > 0:
			feed_tempos[i] -= delta
			if feed_tempos[i] <= 0:
				feed_rotulos[i].text = ""
	atualizar_efeitos(delta)
	if modo_teste:
		atualizar_teste(delta)
	if not jogando:
		if menu.visible:
			menu_tempo += delta
			# botoes sobem com easing ao abrir o menu (ideia 67)
			for i in range(botoes_menu.size()):
				var b = botoes_menu[i]
				var t = clamp((menu_tempo - i * 0.07) / 0.45, 0.0, 1.0)
				var e = 1.0 - pow(1.0 - t, 3.0)
				var base = b.get_meta("pos_base")
				b.rect_position = Vector2(base.x - (1.0 - e) * 70.0, base.y)
				b.modulate.a = e
		var t2 = OS.get_ticks_msec() * 0.00008
		camera.translation = Vector3(cos(t2) * 95, 42, sin(t2) * 95)
		camera.fov = 62
		camera.look_at(Vector3(0, 2, 0), Vector3.UP)
		return
	tempo_partida += delta
	tiro_cooldown -= delta
	espalhamento = max(0.0, espalhamento - delta * 0.05)
	recuo = move_toward(recuo, 0.0, delta * 0.14)
	trauma = max(0.0, trauma - delta * 2.6)
	mirando = Input.is_mouse_button_pressed(BUTTON_RIGHT)
	if Input.is_mouse_button_pressed(BUTTON_LEFT):
		atirar()
	atualizar_camera(delta)
	atualizar_hud(delta)
	pegar_loot()
	atualizar_zona(delta)
	atualizar_bots(delta)

func _physics_process(delta):
	if not jogando:
		return
	var frente = Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var direita = Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var dir = Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir += frente
	if Input.is_key_pressed(KEY_S): dir -= frente
	if Input.is_key_pressed(KEY_D): dir += direita
	if Input.is_key_pressed(KEY_A): dir -= direita
	dir = dir.normalized()
	agachado = Input.is_key_pressed(KEY_CONTROL) or Input.is_key_pressed(KEY_C)
	correndo = Input.is_key_pressed(KEY_SHIFT) and not agachado and not mirando
	var velocidade = 8.0
	if correndo:
		velocidade = 12.5
	elif agachado:
		velocidade = 4.2
	elif mirando:
		velocidade = 5.0
	var no_chao = jogador.is_on_floor()
	if no_chao:
		coyote = 0.1
		if not estava_no_chao and vel_y < -6.0:
			# pouso com poeira e som (ideia 21)
			impacto(jogador.translation + Vector3(0, -1.05, 0), Vector3.UP, "terra")
			tocar("pouso", -8)
			trauma = min(1.0, trauma + 0.18)
	else:
		coyote -= delta
	estava_no_chao = no_chao
	buffer_pulo -= delta
	vel_y -= 24.0 * delta
	if no_chao and vel_y < 0:
		vel_y = -2.0
	if buffer_pulo > 0 and coyote > 0:
		vel_y = 8.5
		buffer_pulo = 0.0
		coyote = 0.0
		tocar("pulo", -14)
	var movimento = dir * velocidade + Vector3(0, vel_y, 0)
	jogador.move_and_slide(movimento, Vector3.UP)
	jogador.translation.x = clamp(jogador.translation.x, -208, 208)
	jogador.translation.z = clamp(jogador.translation.z, -208, 208)
	# agachar amassa o personagem um pouco
	var alvo_escala_y = 0.74 if agachado else 1.0
	jogador.scale.y = lerp(jogador.scale.y, alvo_escala_y, delta * 14.0)
	if mirando or Input.is_mouse_button_pressed(BUTTON_LEFT):
		jogador.rotation.y = cam_yaw + PI
	elif dir.length() > 0.1:
		jogador.rotation.y = atan2(dir.x, dir.z)
	# passos com som (ideia 3)
	if no_chao and dir.length() > 0.1:
		passo_timer -= delta * (1.6 if correndo else 1.0)
		if passo_timer <= 0:
			passo_timer = 0.36
			tocar("passo", -16)

func atualizar_camera(delta):
	# camera de ombro de verdade (ideia 4): mira aproxima, troca de ombro,
	# nao atravessa parede e suaviza sem atrasar a mira
	var alvo = jogador.translation + Vector3(0, 1.85, 0)
	var distancia = 3.4 if mirando else 7.2
	var direita = Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var pitch = cam_pitch + recuo
	var desloc = Vector3(sin(cam_yaw) * cos(pitch), -sin(pitch) + 0.3, cos(cam_yaw) * cos(pitch)) * distancia
	desloc += direita * (1.05 * ombro) * (0.75 if mirando else 1.0)
	var destino_cam = alvo + desloc
	# colisao da camera: encurta se tiver parede no caminho
	var espaco = get_world().direct_space_state
	var batida = espaco.intersect_ray(alvo, destino_cam, [jogador])
	if batida.has("position"):
		destino_cam = alvo + (batida["position"] - alvo) * 0.88
	camera.translation = camera.translation.linear_interpolate(destino_cam, min(1.0, delta * 22.0))
	var olhar = alvo + Vector3(-sin(cam_yaw), -sin(pitch) * 0.6, -cos(cam_yaw)) * 6.0 + direita * (1.05 * ombro)
	camera.look_at(olhar, Vector3.UP)
	# tremida com peso, sem tremer o HUD (ideia 16)
	if trauma > 0.001:
		var forca = trauma * trauma * 0.055
		camera.rotate_object_local(Vector3.RIGHT, rand_range(-forca, forca))
		camera.rotate_object_local(Vector3.UP, rand_range(-forca, forca))
	# FOV: mira estreita, corrida abre um pouco (ideias 4 e 21)
	var fov_alvo = 70.0
	if mirando:
		fov_alvo = 54.0
	elif correndo:
		fov_alvo = 74.0
	camera.fov = lerp(camera.fov, fov_alvo, delta * 10.0)

func atualizar_hud(delta):
	var vivos = 1
	for b in bots:
		if b["vivo"]: vivos += 1
	rotulo_info.text = "VIVOS %d    ABATES %d" % [vivos, abates]
	var rumo = int(fmod(rad2deg(-cam_yaw) + 360.0, 360.0))
	var letras = ["N", "NE", "L", "SE", "S", "SO", "O", "NO"]
	rotulo_bussola.text = letras[int(round(rumo / 45.0)) % 8] + "  " + str(rumo) + " graus"
	if zona_encolhendo:
		rotulo_zona.text = "ZONA ENCOLHENDO! Fase %d" % zona_fase
	else:
		rotulo_zona.text = "Zona fecha em %ds (fase %d)" % [int(ceil(max(0, zona_tempo))), zona_fase]
	rotulo_vida.text = "Vida %d    Escudo %d" % [int(max(0, vida)), int(escudo)]
	var largura = 336.0
	barra_vida.margin_right = 26 + largura * clamp(vida / 100.0, 0, 1)
	barra_vida.color = COR_LIMA if vida > 35 else COR_CORAL
	barra_escudo.margin_right = 26 + largura * clamp(escudo / 50.0, 0, 1)
	if tem_arma:
		rotulo_municao.text = str(municao)
		rotulo_municao.add_color_override("font_color", COR_CORAL if municao <= 5 else COR_TEXTO)
	else:
		rotulo_municao.text = "sem arma"
		rotulo_municao.add_color_override("font_color", Color(0.85, 0.88, 0.95))
	# mira abre com o espalhamento (ideia 15)
	var abertura = 10.0 + espalhamento * 900.0 + (0.0 if mirando else 4.0)
	var centro = get_viewport().get_visible_rect().size * 0.5
	var posicoes = [Vector2(0, -abertura - 12), Vector2(0, abertura), Vector2(-abertura - 12, 0), Vector2(abertura, 0)]
	var tamanhos = [Vector2(3, 12), Vector2(3, 12), Vector2(12, 3), Vector2(12, 3)]
	for i in range(4):
		mira_partes[i].rect_position = centro + posicoes[i] - tamanhos[i] * 0.5
		mira_partes[i].rect_size = tamanhos[i]
	hitmarker_timer -= delta
	hitmarker.visible = hitmarker_timer > 0
	if hitmarker.visible:
		var s = 1.0 + hitmarker_timer * 2.2
		hitmarker.rect_scale = Vector2(s, s)
		hitmarker.rect_pivot_offset = Vector2(11, 16)
	dano_dir_timer -= delta
	indicador_dano.visible = dano_dir_timer > 0
	# vida baixa com tensao (ideia 20)
	var alfa = 0.0
	if vida <= 32.0 and vida > 0:
		alfa = 0.16 + 0.12 * sin(OS.get_ticks_msec() * 0.008)
		coracao_timer -= delta
		if coracao_timer <= 0:
			coracao_timer = 0.85
			tocar("coracao", -6)
	for v in vinheta:
		v.color.a = alfa
	# minimapa atualiza 10x por segundo, nao todo frame
	minimapa_timer -= delta
	if minimapa_timer <= 0:
		minimapa_timer = 0.1
		minimapa.raio_zona = zona_raio
		minimapa.raio_proxima = zona_alvo
		minimapa.pos_jogador = Vector2(jogador.translation.x, jogador.translation.z)
		minimapa.dir_jogador = Vector2(-sin(cam_yaw), -cos(cam_yaw))
		minimapa.update()
	if rotulo_debug.visible:
		rotulo_debug.text = "FPS %d | desenhos %d | objetos %d | %s" % [
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_OBJECTS_IN_FRAME),
			nomes_qualidade[qualidade]]

func atualizar_efeitos(delta):
	for t in pool_tracantes:
		if t["tempo"] > 0:
			t["tempo"] -= delta
			if t["tempo"] <= 0:
				t["no"].visible = false
	for c in pool_cascas:
		if c["tempo"] > 0:
			c["tempo"] -= delta
			c["vel"].y -= 16.0 * delta
			c["no"].translation += c["vel"] * delta
			c["no"].rotation += c["giro"] * delta
			if c["no"].translation.y < 0.06:
				c["no"].translation.y = 0.06
				c["vel"].y = abs(c["vel"].y) * 0.35
			if c["tempo"] <= 0:
				c["no"].visible = false
	for d in pool_danos:
		if d["tempo"] > 0:
			d["tempo"] -= delta
			if d["tempo"] <= 0:
				d["rotulo"].visible = false
				if d["bot"] >= 0 and dano_agrupado.has(d["bot"]):
					dano_agrupado.erase(d["bot"])
				d["bot"] = -1
			elif jogando and not camera.is_position_behind(d["pos"]):
				var tela = camera.unproject_position(d["pos"])
				d["rotulo"].rect_position = tela + Vector2(-18, -70 - (0.85 - d["tempo"]) * 46.0)
				d["rotulo"].modulate.a = clamp(d["tempo"] / 0.35, 0, 1)
	for i in range(bots.size()):
		var b = bots[i]
		if b["flash"] > 0:
			b["flash"] -= delta
			if b["flash"] <= 0 and b["vivo"]:
				b["corpo"].get_node("Tronco").material_override = mat(b["cor"])
				b["corpo"].scale = Vector3.ONE

func tracante(de, ate, cor = Color(1.0, 0.85, 0.35)):
	for t in pool_tracantes:
		if t["tempo"] <= 0:
			var no = t["no"]
			no.material_override = mat_brilho(cor)
			no.visible = true
			no.translation = (de + ate) * 0.5
			no.scale = Vector3(1, 1, max(0.1, de.distance_to(ate)))
			no.look_at_from_position(no.translation, ate, Vector3.UP)
			t["tempo"] = 0.07
			return

func impacto(pos, normal, material_tipo):
	# cor e som por material (ideia 14)
	var cores = {"terra": Color(0.45, 0.32, 0.18), "areia": Color(0.9, 0.8, 0.55),
		"pedra": Color(0.75, 0.76, 0.8), "madeira": Color(0.65, 0.45, 0.25),
		"agua": Color(0.5, 0.8, 1.0), "corpo": Color(1, 1, 1)}
	for p in pool_impactos:
		if not p.emitting:
			p.amount = int(max(4, 14 * fator_particulas))
			var cubo = CubeMesh.new()
			cubo.size = Vector3(0.09, 0.09, 0.09)
			cubo.material = mat(cores.get(material_tipo, Color(0.8, 0.8, 0.8)))
			p.mesh = cubo
			p.translation = pos
			p.direction = normal
			p.restart()
			return

func capsula():
	for c in pool_cascas:
		if c["tempo"] <= 0:
			var lado = Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
			c["no"].translation = arma_ponta.global_transform.origin + lado * 0.15
			c["no"].visible = true
			c["vel"] = lado * rand_range(1.4, 2.0) + Vector3(0, rand_range(1.6, 2.4), 0)
			c["giro"] = Vector3(rand_range(-9, 9), rand_range(-9, 9), rand_range(-9, 9))
			c["tempo"] = 0.9
			return

func mostrar_dano(bot_i, dano, pos, cabeca):
	# dano flutuante agrupado: rajada soma num numero so (ideia 12)
	if dano_agrupado.has(bot_i):
		var d = dano_agrupado[bot_i]
		d["total"] += dano
		d["tempo"] = 0.85
		d["pos"] = pos
		d["rotulo"].text = str(int(round(d["total"])))
		d["rotulo"].add_color_override("font_color", Color(1, 0.82, 0.25) if cabeca else Color(1, 0.95, 0.6))
		return
	for d in pool_danos:
		if d["tempo"] <= 0:
			d["bot"] = bot_i
			d["total"] = dano
			d["tempo"] = 0.85
			d["pos"] = pos
			d["rotulo"].text = str(int(round(dano)))
			d["rotulo"].add_color_override("font_color", Color(1, 0.82, 0.25) if cabeca else Color(1, 0.95, 0.6))
			d["rotulo"].visible = true
			dano_agrupado[bot_i] = d
			return

func pegar_loot():
	for item in itens:
		if item["pego"]:
			continue
		item["no"].rotate_y(0.03)
		item["no"].translation.y = 0.55 + sin(OS.get_ticks_msec() * 0.004 + item["no"].translation.x) * 0.09
		if jogador.translation.distance_to(item["no"].translation) < 2.0:
			item["pego"] = true
			item["no"].visible = false
			tocar("pegar", -5)
			if item["tipo"] == "arma":
				tem_arma = true
				arma_no.visible = true
				municao += 30
				mostrar_msg("Pegou um fuzil! Segure o clique para rajada.")
			elif item["tipo"] == "municao":
				municao += 24
				mostrar_msg("Pegou municao (+24).")
			elif item["tipo"] == "cura":
				vida = min(100, vida + 45)
				mostrar_msg("Usou kit medico (+45 de vida).")
			elif item["tipo"] == "escudo":
				escudo = min(50, escudo + 50)
				mostrar_msg("Escudo cheio!")

# ---------- tiro ----------
func atirar():
	if tiro_cooldown > 0:
		return
	if not tem_arma:
		tiro_cooldown = 0.35
		mostrar_msg("Voce esta sem arma! Procure um fuzil no chao.")
		return
	if municao <= 0:
		tiro_cooldown = 0.35
		tocar("vazio", -4)
		mostrar_msg("Sem municao! Procure caixas verdes.")
		return
	tiro_cooldown = 0.13
	municao -= 1
	tocar("tiro", -3)
	# espalhamento: mira/agachado/parado espalha menos (ideia 15)
	var base = 0.0035 if mirando else 0.011
	if agachado:
		base *= 0.6
	var esp = base + espalhamento
	espalhamento = min(0.028, espalhamento + 0.006)
	# recuo controlavel que volta sozinho + tremida pequena (ideias 15 e 16)
	recuo = min(0.09, recuo + 0.02)
	cam_yaw += rand_range(-0.0016, 0.0016)
	trauma = min(1.0, trauma + 0.16)
	capsula()
	var origem = camera.translation
	var base_cam = camera.global_transform.basis
	var dir = (-base_cam.z + base_cam.x * rand_range(-esp, esp) + base_cam.y * rand_range(-esp, esp)).normalized()
	var destino = origem + dir * 240.0
	var espaco = get_world().direct_space_state
	var acerto = espaco.intersect_ray(origem, destino, [jogador])
	var ponto = destino
	if acerto.has("position"):
		ponto = acerto["position"]
	tracante(arma_ponta.global_transform.origin, ponto)
	# flash do cano: esfera brilhante que some rapido (ideia 13)
	impacto(arma_ponta.global_transform.origin, dir, "corpo")
	if acerto.has("collider"):
		var alvo = acerto["collider"]
		if alvo.has_meta("bot"):
			var i = int(alvo.get_meta("bot"))
			var cabeca = ponto.y - bots[i]["corpo"].translation.y > 0.72
			var dano = 34.0 * (1.8 if cabeca else 1.0)
			# pacote de impacto inteiro no mesmo instante (ideia 1)
			hitmarker_timer = 0.22
			hitmarker.add_color_override("font_color", Color(1, 0.82, 0.25) if cabeca else Color(1, 1, 1))
			tocar("tic_cabeca" if cabeca else "tic", -5)
			mostrar_dano(i, dano, ponto + Vector3(0, 0.5, 0), cabeca)
			impacto(ponto, acerto.get("normal", Vector3.UP), "corpo")
			danificar_bot(i, dano, true, dir)
		else:
			var tipo = alvo.get_meta("material") if alvo.has_meta("material") else "pedra"
			impacto(ponto, acerto.get("normal", Vector3.UP), tipo)
			tocar("impacto", -16, 0.8 if tipo == "madeira" else 1.25)

func danificar_bot(i, dano, foi_jogador, dir_tiro = Vector3.ZERO):
	var b = bots[i]
	if not b["vivo"]:
		return
	b["vida"] -= dano
	if foi_jogador:
		# bot pisca branco, amassa e leva empurraozinho (ideia 18)
		b["corpo"].get_node("Tronco").material_override = mat_brilho(Color(1, 1, 1))
		b["corpo"].scale = Vector3(1.08, 0.9, 1.08)
		b["flash"] = 0.1
		if dir_tiro.length() > 0.1:
			var empurrao = Vector3(dir_tiro.x, 0, dir_tiro.z).normalized() * 0.32
			b["corpo"].move_and_collide(empurrao)
	if b["vida"] <= 0:
		b["vivo"] = false
		b["corpo"].visible = false
		b["corpo"].set_collision_layer(0)
		b["corpo"].set_collision_mask(0)
		if foi_jogador:
			abates += 1
			hitmarker_timer = 0.35
			hitmarker.add_color_override("font_color", Color(1, 0.25, 0.2))
			tocar("eliminacao", -4)
			# hit-stop curtinho so na eliminacao (ideia 17)
			Engine.time_scale = 0.08
			hitstop_ate = OS.get_ticks_msec() + 55
			mostrar_msg("Voce eliminou " + b["nome"] + "!")
			adicionar_feed("Voce eliminou " + b["nome"], COR_LIMA)
		else:
			adicionar_feed(b["nome"] + " caiu na ilha", Color(0.85, 0.88, 0.95))
		verificar_fim()

func danificar_jogador(dano, origem = null):
	if not jogando:
		return
	if escudo > 0:
		var absorve = min(escudo, dano)
		escudo -= absorve
		dano -= absorve
	vida -= dano
	if origem != null:
		tocar("dano", -7)
		trauma = min(1.0, trauma + 0.45)
		# arco na borda apontando de onde veio (ideia 19)
		var para_origem = origem - jogador.translation
		var angulo_mundo = atan2(-para_origem.x, -para_origem.z)
		var relativo = angulo_mundo - cam_yaw
		var centro = get_viewport().get_visible_rect().size * 0.5
		var raio_tela = min(centro.x, centro.y) * 0.62
		indicador_dano.rect_position = centro + Vector2(sin(relativo), -cos(relativo)) * raio_tela - Vector2(32, 5)
		indicador_dano.rect_rotation = rad2deg(relativo)
		dano_dir_timer = 0.7
	if vida <= 0:
		fim_de_partida(false)

# ---------- zona em fases claras (ideia 30) ----------
func atualizar_zona(delta):
	var raios = [190.0, 130.0, 82.0, 48.0, 26.0, 12.0]
	var danos = [1.0, 2.0, 4.0, 7.0, 10.0, 12.0]
	if zona_encolhendo:
		zona_raio = move_toward(zona_raio, zona_alvo, delta * 2.4)
		if zona_raio <= zona_alvo + 0.01:
			zona_encolhendo = false
			zona_tempo = 30.0
			mostrar_msg("A zona parou... por enquanto.")
	else:
		zona_tempo -= delta
		if zona_tempo <= 0 and zona_fase < raios.size() - 1:
			zona_fase += 1
			zona_alvo = raios[zona_fase]
			zona_encolhendo = true
			tocar("zona", -5)
			mostrar_msg("A zona esta encolhendo! Corra para dentro!")
			adicionar_feed("Zona fase %d: dano %d/s fora dela" % [zona_fase, int(danos[zona_fase])], Color(0.85, 0.7, 1))
	zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
	zona_borda.scale = Vector3(zona_raio, 1, zona_raio)
	zona_borda.translation.y = 0.8 + 0.35 * sin(OS.get_ticks_msec() * 0.005)
	var dist_jogador = Vector2(jogador.translation.x, jogador.translation.z).length()
	if dist_jogador > zona_raio:
		danificar_jogador(delta * danos[zona_fase])
		if int(tempo_partida * 2) % 4 == 0:
			mostrar_msg("Voce esta fora da zona!")

# ---------- bots (comportamento esperto e a E3; aqui ganham tiro visivel) ----------
func atualizar_bots(delta):
	dano_bot_cooldown -= delta
	luta_bots_timer -= delta
	if luta_bots_timer <= 0:
		luta_bots_timer = rand_range(7, 13)
		var vivos = []
		for i in range(bots.size()):
			if bots[i]["vivo"]: vivos.append(i)
		if vivos.size() > 3:
			danificar_bot(vivos[randi() % vivos.size()], rand_range(35, 70), false)
	for i in range(bots.size()):
		var b = bots[i]
		if not b["vivo"]:
			continue
		var corpo = b["corpo"]
		var dist_centro = Vector2(corpo.translation.x, corpo.translation.z).length()
		if dist_centro > zona_raio:
			b["alvo"] = Vector3(rand_range(-0.5,0.5), 1.15, rand_range(-0.5,0.5)) * zona_raio * 0.7
			b["vida"] -= delta * 3.0
			if b["vida"] <= 0:
				danificar_bot(i, 999, false)
				continue
		b["troca"] -= delta
		if b["troca"] <= 0 or corpo.translation.distance_to(b["alvo"]) < 3.0:
			b["troca"] = rand_range(5, 11)
			var limite = min(zona_raio * 0.85, 180.0)
			b["alvo"] = Vector3(rand_range(-limite, limite), 1.15, rand_range(-limite, limite))
		var dir = b["alvo"] - corpo.translation
		dir.y = 0
		if dir.length() > 0.5:
			dir = dir.normalized()
			corpo.move_and_slide(dir * 5.2 + Vector3(0, -4, 0), Vector3.UP)
			corpo.rotation.y = atan2(dir.x, dir.z)
		var dist_jogador = corpo.translation.distance_to(jogador.translation)
		if dist_jogador < 34.0 and dano_bot_cooldown <= 0:
			dano_bot_cooldown = 1.4
			# tiro do bot visivel e audivel, com volume pela distancia
			var boca = corpo.translation + Vector3(0, 0.35, 0)
			var peito = jogador.translation + Vector3(0, 0.4, 0)
			var acertou = randf() < 0.55
			var destino = peito if acertou else peito + Vector3(rand_range(-2.2, 2.2), rand_range(-0.6, 1.4), rand_range(-2.2, 2.2))
			tracante(boca, destino, Color(1.0, 0.55, 0.4))
			impacto(boca, (destino - boca).normalized(), "corpo")
			tocar("tiro", clamp(-26.0 + (34.0 - dist_jogador) * 0.55, -26, -8), 0.82)
			if acertou:
				danificar_jogador(rand_range(3, 8), corpo.translation)
				mostrar_msg(b["nome"] + " esta atirando em voce!")

func verificar_fim():
	for b in bots:
		if b["vivo"]:
			return
	fim_de_partida(true)

func fim_de_partida(venceu):
	if not jogando:
		return
	jogando = false
	hud.visible = false
	fim.visible = true
	Engine.time_scale = 1.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var vivos = 1
	for b in bots:
		if b["vivo"]: vivos += 1
	var titulo = fim.get_node("TituloFim")
	var minutos = int(tempo_partida) / 60
	var segundos = int(tempo_partida) % 60
	if venceu:
		titulo.text = "VOCE VENCEU!"
		titulo.add_color_override("font_color", COR_LIMA)
		rotulo_fim_detalhe.text = "Ultimo de pe na Ilha Final!\nAbates: %d   Tempo: %d:%02d" % [abates, minutos, segundos]
		tocar("vitoria", -4)
	else:
		# derrota leve e engracada, com a posicao (ideia 98)
		var frases = ["A ilha venceu dessa vez, amigo.",
			"Voce virou enfeite da pracinha.",
			"As capivaras vao contar essa historia.",
			"Quase! O loot bom estava logo ali.",
			"Descansa, campeao. A proxima e sua."]
		titulo.text = "Voce ficou em #%d" % vivos
		titulo.add_color_override("font_color", COR_CORAL)
		rotulo_fim_detalhe.text = frases[randi() % frases.size()] + "\nAbates: %d   Tempo: %d:%02d" % [abates, minutos, segundos]
		tocar("derrota", -5)

# ---------- teste automatico headless: godot --path . -- --zim-teste ----------
func atualizar_teste(delta):
	teste_tempo += delta
	if teste_etapa == 1:
		# mantem o bot alvo parado na frente (senao ele sorteia outro destino e foge)
		bots[0]["corpo"].translation = jogador.translation + Vector3(1.05, 0, -12)
		bots[0]["alvo"] = bots[0]["corpo"].translation + Vector3(0, 0, -40)
		bots[0]["troca"] = 99.0
	if teste_etapa == 0 and teste_tempo > 0.4:
		teste_etapa = 1
		# coloca um bot na frente e mira nele
		var b = bots[0]
		b["corpo"].translation = jogador.translation + Vector3(1.05, 0, -12)
		b["alvo"] = b["corpo"].translation
		b["troca"] = 99.0
		cam_yaw = 0.0
		cam_pitch = 0.15 # mira na altura do bot
		atualizar_camera(1.0)
		print("ZIM_TESTE: atirando no bot da frente")
	elif teste_etapa == 1 and teste_tempo > 0.9:
		teste_etapa = 2
		atualizar_camera(1.0)
		for i in range(6):
			tiro_cooldown = 0.0
			espalhamento = 0.0
			atirar()
		print("ZIM_TESTE: vida do bot0=", bots[0]["vida"], " abates=", abates)
	elif teste_etapa == 2 and teste_tempo > 1.3:
		teste_etapa = 3
		danificar_jogador(12.0, jogador.translation + Vector3(6, 0, 0))
		mudar_qualidade(2)
		mudar_qualidade(0)
		rotulo_debug.visible = true
		zona_tempo = 0.01 # forca a zona a encolher
		print("ZIM_TESTE: vida jogador=", vida, " qualidade ok")
	elif teste_etapa == 3 and teste_tempo > 2.6:
		teste_etapa = 4
		var vivos = 0
		for b in bots:
			if b["vivo"]: vivos += 1
		print("ZIM_TESTE_OK vivos=", vivos, " abates=", abates, " zona_raio=", zona_raio,
			" fase=", zona_fase, " municao=", municao)
		get_tree().quit()
