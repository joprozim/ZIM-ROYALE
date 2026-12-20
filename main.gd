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
var skin_atual = 0
var skins_compradas = [true, false, false, false]
var SKINS = [
	{"nome": "Zeca do Trilho", "preco": 0, "camisa": Color(0.1, 0.75, 0.45), "calca": Color(0.15, 0.25, 0.65), "bone": Color(0.95, 0.3, 0.25), "mochila": Color(0.98, 0.65, 0.1), "pele": Color(0.72, 0.48, 0.32)},
	{"nome": "Lila Faroleira", "preco": 150, "camisa": Color(0.62, 0.3, 0.9), "calca": Color(0.12, 0.12, 0.2), "bone": Color(0.98, 0.85, 0.2), "mochila": Color(0.2, 0.8, 0.85), "pele": Color(0.45, 0.3, 0.2)},
	{"nome": "Capitao Respingo", "preco": 300, "camisa": Color(0.15, 0.45, 0.95), "calca": Color(0.9, 0.9, 0.92), "bone": Color(0.08, 0.15, 0.4), "mochila": Color(0.9, 0.25, 0.3), "pele": Color(0.88, 0.65, 0.48)},
	{"nome": "Robo de Lata", "preco": 600, "camisa": Color(0.65, 0.7, 0.75), "calca": Color(0.4, 0.45, 0.5), "bone": Color(0.85, 0.2, 0.2), "mochila": Color(0.3, 0.85, 0.4), "pele": Color(0.8, 0.83, 0.87)},
]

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

func _ready():
	rng.randomize()
	var args = OS.get_cmdline_args()
	teste = "--zim-teste" in args
	foto_modo = "--zim-foto" in args
	carregar_save()
	criar_mundo()
	criar_sons()
	criar_ui()
	aplicar_qualidade()
	criar_segmentos()
	jogador = criar_personagem(SKINS[skin_atual])
	add_child(jogador)
	jogador.translation = Vector3(0, 0, 0)
	jogador.rotation_degrees.y = 180
	capivara = criar_capivara()
	add_child(capivara)
	capivara.translation = Vector3(0.9, 0, 2.6)
	capivara.rotation_degrees.y = 180
	atualizar_menu()
	if teste or foto_modo:
		iniciar_corrida()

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
	# Arvores redondas simples.
	for k in range(2):
		var lado = -1 if k == 0 else 1
		var tx = lado * 7.6
		var tz = 4.0 - k * 11.0
		cilindro(s, Vector3(tx, 0.9, tz), 0.16, 1.8, Color(0.45, 0.3, 0.18))
		esfera(s, Vector3(tx, 2.5, tz), 1.15, Color(0.22, 0.62, 0.3), Vector3(1, 1.1, 1))
		esfera(s, Vector3(tx + 0.7, 2.0, tz + 0.3), 0.8, Color(0.28, 0.7, 0.34))
	return s

# ---------- Personagem original modelado por codigo ----------
func criar_personagem(skin):
	var raiz = Spatial.new()
	raiz.name = "Jogador"
	var corpo = Spatial.new()
	corpo.name = "Corpo"
	raiz.add_child(corpo)
	partes["corpo"] = corpo
	# Quadril e tronco (camisa) com barriga leve.
	var quadril = Spatial.new()
	quadril.translation = Vector3(0, 0.98, 0)
	corpo.add_child(quadril)
	partes["quadril"] = quadril
	caixa(quadril, Vector3(0, 0.02, 0), Vector3(0.46, 0.3, 0.3), skin["calca"])
	var tronco = Spatial.new()
	tronco.translation = Vector3(0, 0.14, 0)
	quadril.add_child(tronco)
	partes["tronco"] = tronco
	esfera(tronco, Vector3(0, 0.34, 0), 0.34, skin["camisa"], Vector3(1.05, 1.25, 0.78))
	caixa(tronco, Vector3(0, 0.1, 0), Vector3(0.52, 0.34, 0.34), skin["camisa"])
	# Faixa da camisa.
	caixa(tronco, Vector3(0, 0.34, -0.245), Vector3(0.5, 0.14, 0.05), Color(1, 1, 1))
	# Mochila nas costas (lado +z local, virado para a camera).
	var mochila = Spatial.new()
	mochila.translation = Vector3(0, 0.36, 0.3)
	tronco.add_child(mochila)
	esfera(mochila, Vector3.ZERO, 0.3, skin["mochila"], Vector3(0.95, 1.2, 0.62))
	caixa(mochila, Vector3(0, -0.05, 0.18), Vector3(0.36, 0.3, 0.1), skin["mochila"].darkened(0.25))
	esfera(mochila, Vector3(0, 0.3, 0.05), 0.13, Color(0.2, 0.85, 0.5), Vector3(1, 0.7, 1))
	# Cabeca com rosto, cabelo e bone.
	var cabeca = Spatial.new()
	cabeca.translation = Vector3(0, 0.88, 0)
	tronco.add_child(cabeca)
	partes["cabeca"] = cabeca
	esfera(cabeca, Vector3(0, 0.12, 0), 0.27, skin["pele"], Vector3(0.95, 1.05, 0.95))
	# Orelhas e nariz.
	esfera(cabeca, Vector3(-0.26, 0.1, 0), 0.08, skin["pele"])
	esfera(cabeca, Vector3(0.26, 0.1, 0), 0.08, skin["pele"])
	esfera(cabeca, Vector3(0, 0.06, -0.26), 0.07, skin["pele"].darkened(0.08))
	# Olhos (frente -z local).
	esfera(cabeca, Vector3(-0.1, 0.16, -0.235), 0.045, Color(0.08, 0.08, 0.12))
	esfera(cabeca, Vector3(0.1, 0.16, -0.235), 0.045, Color(0.08, 0.08, 0.12))
	caixa(cabeca, Vector3(0, -0.05, -0.245), Vector3(0.16, 0.04, 0.03), Color(0.55, 0.25, 0.2))
	# Bone com aba para tras (estilo corredor) e botao.
	esfera(cabeca, Vector3(0, 0.3, 0.02), 0.28, skin["bone"], Vector3(1, 0.62, 1))
	caixa(cabeca, Vector3(0, 0.3, 0.36), Vector3(0.42, 0.05, 0.34), skin["bone"].darkened(0.15))
	esfera(cabeca, Vector3(0, 0.46, 0.02), 0.07, Color(1, 1, 1))
	# Bracos articulados: ombro -> braco -> cotovelo -> antebraco + mao.
	for lado in [-1, 1]:
		var nome = "esq" if lado < 0 else "dir"
		var ombro = Spatial.new()
		ombro.translation = Vector3(lado * 0.34, 0.58, 0)
		tronco.add_child(ombro)
		partes["ombro_" + nome] = ombro
		esfera(ombro, Vector3.ZERO, 0.14, skin["camisa"])
		cilindro(ombro, Vector3(lado * 0.03, -0.2, 0), 0.1, 0.42, skin["pele"])
		var cotovelo = Spatial.new()
		cotovelo.translation = Vector3(lado * 0.05, -0.42, 0)
		ombro.add_child(cotovelo)
		partes["cotovelo_" + nome] = cotovelo
		cilindro(cotovelo, Vector3(0, -0.17, 0), 0.09, 0.38, skin["pele"])
		esfera(cotovelo, Vector3(0, -0.4, 0), 0.11, skin["pele"], Vector3(0.9, 1.1, 0.9))
	# Pernas articuladas: quadril -> coxa -> joelho -> canela + tenis.
	for lado in [-1, 1]:
		var nome = "esq" if lado < 0 else "dir"
		var perna = Spatial.new()
		perna.translation = Vector3(lado * 0.16, -0.08, 0)
		quadril.add_child(perna)
		partes["perna_" + nome] = perna
		cilindro(perna, Vector3(0, -0.22, 0), 0.13, 0.46, skin["calca"])
		var joelho = Spatial.new()
		joelho.translation = Vector3(0, -0.46, 0)
		perna.add_child(joelho)
		partes["joelho_" + nome] = joelho
		cilindro(joelho, Vector3(0, -0.2, 0), 0.1, 0.42, skin["pele"])
		# Tenis colorido com sola branca e bico.
		caixa(joelho, Vector3(0, -0.46, -0.07), Vector3(0.2, 0.13, 0.42), skin["bone"])
		caixa(joelho, Vector3(0, -0.54, -0.07), Vector3(0.22, 0.06, 0.46), Color(1, 1, 1))
		esfera(joelho, Vector3(0, -0.46, -0.28), 0.1, skin["bone"].lightened(0.2), Vector3(1, 0.7, 1))
	# Sombra falsa simples (disco escuro achatado).
	var sombra = esfera(raiz, Vector3(0, 0.03, 0), 0.5, Color(0.1, 0.15, 0.1), Vector3(1, 0.06, 1))
	sombra.name = "SombraFalsa"
	partes["sombra"] = sombra
	return raiz

func criar_capivara():
	# Guarda da estacao original: capivara de chapeu que persegue no comeco.
	var raiz = Spatial.new()
	var marrom = Color(0.55, 0.38, 0.24)
	var marrom2 = Color(0.45, 0.3, 0.19)
	esfera(raiz, Vector3(0, 0.62, 0), 0.55, marrom, Vector3(0.95, 0.85, 1.35))
	esfera(raiz, Vector3(0, 0.78, -0.72), 0.34, marrom, Vector3(0.9, 0.85, 1.05))
	caixa(raiz, Vector3(0, 0.62, -1.02), Vector3(0.42, 0.34, 0.3), marrom2)
	esfera(raiz, Vector3(-0.16, 0.92, -0.85), 0.06, Color(0.08, 0.08, 0.1))
	esfera(raiz, Vector3(0.16, 0.92, -0.85), 0.06, Color(0.08, 0.08, 0.1))
	esfera(raiz, Vector3(-0.24, 1.08, -0.55), 0.1, marrom2)
	esfera(raiz, Vector3(0.24, 1.08, -0.55), 0.1, marrom2)
	# Chapeu de guarda e colete.
	cilindro(raiz, Vector3(0, 1.12, -0.62), 0.34, 0.06, Color(0.15, 0.3, 0.7))
	cilindro(raiz, Vector3(0, 1.24, -0.62), 0.24, 0.2, Color(0.15, 0.3, 0.7))
	esfera(raiz, Vector3(0, 0.66, 0.05), 0.57, Color(0.98, 0.75, 0.15), Vector3(0.98, 0.8, 0.7))
	for px in [-0.32, 0.32]:
		for pz in [-0.42, 0.45]:
			cilindro(raiz, Vector3(px, 0.22, pz), 0.11, 0.45, marrom2)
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

func criar_powerup(lane, z, tipo):
	var item = novo_item(tipo, lane, z)
	if tipo == "ima":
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
	else:
		# Barreiras em 1 ou 2 trilhas + fileira/arco de moedas.
		var livre = rng.randi() % 3
		for lane in range(3):
			if lane == livre:
				continue
			if rng.randf() < 0.72:
				if rng.randf() < 0.5:
					criar_barreira_baixa(lane, z)
				else:
					criar_barreira_alta(lane, z)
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
	proximo_spawn_z = -55.0
	jogador.translation = Vector3.ZERO
	jogador.rotation_degrees = Vector3(0, 180, 0)
	capivara.visible = true
	capivara.translation = Vector3(0.9, 0, 2.6)
	menu_ui.visible = false
	fim_ui.visible = false
	pausa_ui.visible = false
	hud.visible = true
	for i in range(8):
		criar_moeda(1, -14.0 - i * 2.2)
	tocar("clique")

func bater(motivo):
	if estado != "correndo":
		return
	estado = "fim"
	tocar("batida")
	moedas_total += moedas
	if pontos > recorde:
		recorde = pontos
	salvar_save()
	lbl_fim.text = motivo + "\nPontos: " + str(pontos) + "   Moedas: " + str(moedas) + "\nRecorde: " + str(recorde)
	fim_ui.visible = true
	hud.visible = false
	# Capivara alcanca o jogador no fim.
	capivara.visible = true
	capivara.translation = Vector3(pos_x + 0.9, 0, 1.8)

func trocar_trilha(dir):
	if estado != "correndo":
		return
	var nova = clamp(trilha + dir, 0, 2)
	if nova != trilha:
		trilha = nova
		tocar("deslize")

func pular():
	if estado != "correndo":
		return
	if no_chao:
		vel_y = 10.5 if tenis_tempo > 0 else 8.6
		no_chao = false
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
	# Teto de vagao e rampa definem o chao quando o jogador esta sobre eles.
	var h = 0.0
	for item in itens:
		if item["trilha"] != trilha:
			continue
		var z = item["z"]
		if item["tipo"] == "trem" or item["tipo"] == "trem_vindo":
			if z - item["comp"] / 2.0 < 0.4 and z + item["comp"] / 2.0 > -0.4:
				h = max(h, 3.06)
		elif item["tipo"] == "rampa":
			# Rampa ocupa z de +3.5 (baixo) ate -3.5 (alto).
			if z > -4.2 and z < 4.2:
				var t = clamp((3.5 - z) / 7.0, 0.0, 1.0)
				h = max(h, t * 3.06)
	return h

func _process(delta):
	anim_t += delta
	# Nuvens andam devagar sempre.
	for n in nuvens:
		n.translation.x += delta * 0.7
		if n.translation.x > 55:
			n.translation.x = -55
	if estado == "menu" or estado == "fim":
		animar_personagem(delta, false)
		jogador.rotation_degrees.y = 180 + sin(anim_t * 0.7) * 18
		camera.translation = Vector3(sin(anim_t * 0.35) * 1.6, 2.6, 7.2)
		camera.rotation_degrees = Vector3(-10, sin(anim_t * 0.35) * -8, 0)
		return
	if estado == "pausado":
		return
	# --- Correndo ---
	tempo_corrida += delta
	velocidade = min(11.0 + tempo_corrida * 0.14, 24.0)
	distancia += velocidade * delta
	pontos = int(distancia * 2.0) + moedas * 10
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
		elif item["tipo"] == "ima" or item["tipo"] == "tenis":
			item["no"].rotation_degrees.y += delta * 160.0
			if abs(z) < 0.9 and item["trilha"] == trilha and pos_y < 1.6 and not item["feito"]:
				item["feito"] = true
				if item["tipo"] == "ima":
					ima_tempo = 8.0
					lbl_info.text = "IMA DE MOEDAS!"
				else:
					tenis_tempo = 8.0
					lbl_info.text = "TENIS DE PULO ALTO!"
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
				if frente > -0.45 and tras < 0.45 and pos_y < 2.55:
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
	if foto_modo:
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
		corpo.rotation_degrees.x = -72
		corpo.translation.y = -0.35
		partes["perna_esq"].rotation_degrees.x = -95
		partes["perna_dir"].rotation_degrees.x = -80
		partes["joelho_esq"].rotation_degrees.x = 110
		partes["joelho_dir"].rotation_degrees.x = 95
		partes["ombro_esq"].rotation_degrees.x = 55
		partes["ombro_dir"].rotation_degrees.x = 55
		return
	corpo.rotation_degrees.x = 8 if correndo else 0
	corpo.translation.y = 0
	if not correndo:
		# Menu: acena e respira.
		partes["ombro_dir"].rotation_degrees = Vector3(0, 0, -150 + sin(anim_t * 6.0) * 22)
		partes["cotovelo_dir"].rotation_degrees.x = -18
		partes["ombro_esq"].rotation_degrees = Vector3(sin(anim_t * 1.8) * 6, 0, 10)
		partes["perna_esq"].rotation_degrees.x = 0
		partes["perna_dir"].rotation_degrees.x = 0
		partes["joelho_esq"].rotation_degrees.x = 4
		partes["joelho_dir"].rotation_degrees.x = 4
		partes["quadril"].translation.y = 0.98 + sin(anim_t * 2.2) * 0.02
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
	partes["quadril"].translation.y = 0.98 + abs(cos(f)) * 0.09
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
	# Menu.
	menu_ui = Control.new()
	menu_ui.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(menu_ui)
	rotulo(menu_ui, "ZIM RUNNER", 92, Vector2(190, 36), Color(0.55, 0.95, 0.3), Label.ALIGN_CENTER)
	rotulo(menu_ui, "Fuga nos Trilhos", 44, Vector2(340, 140), Color(1, 0.85, 0.25), Label.ALIGN_CENTER)
	lbl_menu_info = rotulo(menu_ui, "", 32, Vector2(240, 205), Color(1, 1, 1), Label.ALIGN_CENTER)
	botao(menu_ui, "JOGAR", Vector2(440, 470), Vector2(400, 96), Color(0.15, 0.75, 0.35), "_on_jogar")
	rotulo(menu_ui, "Graficos:", 28, Vector2(300, 592))
	var nomes_q = ["Baixo", "Medio", "Alto"]
	for i in range(3):
		var b = botao(menu_ui, nomes_q[i], Vector2(450 + i * 150, 582), Vector2(138, 56), Color(0.35, 0.4, 0.6), "_on_qualidade_" + str(i))
		botoes_qualidade.append(b)
	lbl_skin = rotulo(menu_ui, "", 30, Vector2(190, 648), Color(1, 1, 1), Label.ALIGN_CENTER)
	botao(menu_ui, "<", Vector2(330, 642), Vector2(64, 56), Color(0.6, 0.35, 0.85), "_on_skin_ant")
	botao(menu_ui, ">", Vector2(886, 642), Vector2(64, 56), Color(0.6, 0.35, 0.85), "_on_skin_prox")
	botao(menu_ui, "COMPRAR / USAR", Vector2(520, 642), Vector2(240, 56), Color(0.9, 0.55, 0.1), "_on_skin_comprar")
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
	lbl_menu_info.text = "Recorde: " + str(recorde) + "    Moedas: " + str(moedas_total)
	var skin = SKINS[skin_atual]
	var estado_skin = "usando" if skin_atual == skin_em_uso() else ("comprada" if skins_compradas[skin_atual] else str(skin["preco"]) + " moedas")
	lbl_skin.text = skin["nome"] + " (" + estado_skin + ")"
	for i in range(botoes_qualidade.size()):
		botoes_qualidade[i].modulate = Color(1.35, 1.35, 1.35) if i == qualidade else Color(0.75, 0.75, 0.85)

var _skin_em_uso = 0
func skin_em_uso():
	return _skin_em_uso

func trocar_personagem():
	var pos = jogador.translation
	var rot = jogador.rotation_degrees
	jogador.queue_free()
	jogador = criar_personagem(SKINS[skin_atual])
	add_child(jogador)
	jogador.translation = pos
	jogador.rotation_degrees = rot
	_skin_em_uso = skin_atual

func _on_jogar():
	tocar("clique")
	iniciar_corrida()

func _on_menu():
	estado = "menu"
	fim_ui.visible = false
	pausa_ui.visible = false
	hud.visible = false
	menu_ui.visible = true
	limpar_itens()
	jogador.translation = Vector3.ZERO
	capivara.visible = true
	capivara.translation = Vector3(0.9, 0, 2.6)
	atualizar_menu()
	salvar_save()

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

func _on_skin_ant():
	skin_atual = (skin_atual + SKINS.size() - 1) % SKINS.size()
	tocar("clique")
	if skins_compradas[skin_atual]:
		trocar_personagem()
	atualizar_menu()

func _on_skin_prox():
	skin_atual = (skin_atual + 1) % SKINS.size()
	tocar("clique")
	if skins_compradas[skin_atual]:
		trocar_personagem()
	atualizar_menu()

func _on_skin_comprar():
	if skins_compradas[skin_atual]:
		trocar_personagem()
	elif moedas_total >= SKINS[skin_atual]["preco"]:
		moedas_total -= SKINS[skin_atual]["preco"]
		skins_compradas[skin_atual] = true
		trocar_personagem()
		tocar("powerup")
	else:
		tocar("batida")
	atualizar_menu()
	salvar_save()

func aplicar_qualidade():
	# Presets honestos: Baixo sem sombra real, pensado para o notebook fraco.
	if sol:
		sol.shadow_enabled = qualidade >= 1
		sol.directional_shadow_max_distance = 70.0 if qualidade == 1 else 120.0
	get_viewport().msaa = Viewport.MSAA_DISABLED if qualidade == 0 else (Viewport.MSAA_2X if qualidade == 1 else Viewport.MSAA_4X)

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
		"skin_atual": skin_atual, "skins_compradas": skins_compradas,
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
			skin_atual = clamp(int(d.get("skin_atual", 0)), 0, SKINS.size() - 1)
			var compradas = d.get("skins_compradas", [true, false, false, false])
			if typeof(compradas) == TYPE_ARRAY and compradas.size() == SKINS.size():
				skins_compradas = compradas
	_skin_em_uso = skin_atual if skins_compradas[skin_atual] else 0
	skin_atual = _skin_em_uso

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
		# Forca uma batida para testar o fim e o reinicio.
		criar_barreira_baixa(trilha, -0.4)
		teste_passo = 4
	elif teste_passo == 4 and estado == "fim":
		print("ZIM_TESTE: bateu pontos=", pontos, " moedas=", moedas)
		iniciar_corrida()
		teste_passo = 5
		teste_tempo = 0.0
	elif teste_passo == 5 and teste_tempo > 1.2:
		print("ZIM_TESTE_OK estado=", estado, " trilha=", trilha, " itens=", itens.size(), " segmentos=", segmentos.size(), " personagem=", jogador != null)
		get_tree().quit()
