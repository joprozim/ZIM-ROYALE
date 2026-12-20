extends Spatial
# ZIM ROYALE - etapa 1: fundacao jogavel
# Menu, graficos baixo/medio/alto, ilha, jogador em 3a pessoa,
# 19 bots, loot, tiro, zona segura que encolhe, vitoria/derrota.
# Jogo original inspirado no genero battle royale, sem copiar nenhum jogo.

var jogando = false
var qualidade = 0 # 0 baixo, 1 medio, 2 alto
var nomes_qualidade = ["BAIXO", "MEDIO", "ALTO"]

var jogador = null
var camera = null
var sol = null
var cam_yaw = 0.0
var cam_pitch = -0.32
var vel_y = 0.0
var vida = 100.0
var escudo = 0.0
var tem_arma = false
var municao = 0
var abates = 0

var bots = []
var itens = []
var detalhes = []

var zona_raio = 190.0
var zona_alvo = 190.0
var zona_tempo = 25.0
var zona_fase = 0
var zona_visual = null
var tempo_partida = 0.0
var dano_bot_cooldown = 0.0
var luta_bots_timer = 6.0

var menu = null
var hud = null
var fim = null
var rotulo_vida = null
var barra_vida = null
var rotulo_info = null
var rotulo_msg = null
var rotulo_grafico = null
var msg_timer = 0.0

func _ready():
	randomize()
	carregar_qualidade()
	criar_mundo()
	criar_jogador()
	criar_bots()
	criar_loot()
	criar_zona()
	criar_interface()
	aplicar_qualidade()
	mostrar_menu()

# ---------- utilidades ----------
func mat(cor):
	var m = SpatialMaterial.new()
	m.albedo_color = cor
	return m

func caixa(pai, pos, tamanho, cor, colide = true):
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
	return corpo

# ---------- mundo ----------
func criar_mundo():
	sol = DirectionalLight.new()
	sol.rotation_degrees = Vector3(-52, -35, 0)
	sol.light_energy = 1.05
	add_child(sol)
	var ambiente = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.36, 0.66, 0.92)
	env.ambient_light_color = Color(0.75, 0.85, 1.0)
	env.ambient_light_energy = 0.55
	ambiente.environment = env
	add_child(ambiente)
	# mar, areia e grama
	caixa(self, Vector3(0, -2.4, 0), Vector3(1000, 1, 1000), Color(0.05, 0.42, 0.72), false)
	caixa(self, Vector3(0, -1.25, 0), Vector3(452, 1.5, 452), Color(0.93, 0.82, 0.55), false)
	caixa(self, Vector3(0, -1, 0), Vector3(420, 2, 420), Color(0.24, 0.62, 0.28), true)
	# pracinha central
	caixa(self, Vector3(0, 0.03, 0), Vector3(34, 0.08, 34), Color(0.62, 0.62, 0.66), false)
	cilindro(self, Vector3(0, 3, 0), 1.2, 6, Color(0.85, 0.85, 0.9))
	esfera(self, Vector3(0, 7.2, 0), 1.7, Color(0.1, 0.85, 0.35))
	# casas em volta
	var lugares = [Vector2(-70,-60), Vector2(65,-75), Vector2(-120,20), Vector2(120,15),
		Vector2(-55,95), Vector2(70,105), Vector2(-150,-120), Vector2(150,-130),
		Vector2(-160,130), Vector2(160,140), Vector2(0,-150), Vector2(-25,160)]
	var cores = [Color(0.95,0.75,0.45), Color(0.65,0.8,0.95), Color(0.95,0.6,0.55), Color(0.75,0.9,0.65)]
	for i in range(lugares.size()):
		criar_casa(lugares[i], cores[i % cores.size()])
	# arvores e pedras (detalhes escondidos no grafico baixo)
	for i in range(110):
		var x = rand_range(-195, 195)
		var z = rand_range(-195, 195)
		if abs(x) < 24 and abs(z) < 24:
			continue
		var arvore = Spatial.new()
		arvore.translation = Vector3(x, 0, z)
		add_child(arvore)
		cilindro(arvore, Vector3(0, 1.4, 0), 0.32, 2.8, Color(0.42, 0.26, 0.14))
		esfera(arvore, Vector3(0, 4.1, 0), rand_range(1.5, 2.3), Color(0.12, 0.5, 0.2))
		esfera(arvore, Vector3(0.9, 3.3, 0.4), 1.1, Color(0.16, 0.58, 0.24))
		detalhes.append(arvore)
	for i in range(35):
		var pedra = esfera(self, Vector3(rand_range(-195,195), 0.35, rand_range(-195,195)),
			rand_range(0.7, 1.7), Color(0.55, 0.56, 0.6))
		pedra.scale.y = 0.65
		detalhes.append(pedra)

func criar_casa(lugar, cor):
	var casa = Spatial.new()
	casa.translation = Vector3(lugar.x, 0, lugar.y)
	casa.rotation_degrees.y = rand_range(0, 360)
	add_child(casa)
	caixa(casa, Vector3(0, 2.1, 0), Vector3(11, 4.2, 9), cor, true)
	var telhado1 = caixa(casa, Vector3(-2.9, 5.2, 0), Vector3(7.2, 0.35, 10.4), Color(0.72, 0.22, 0.16), false)
	telhado1.rotation_degrees.z = 28
	var telhado2 = caixa(casa, Vector3(2.9, 5.2, 0), Vector3(7.2, 0.35, 10.4), Color(0.8, 0.27, 0.18), false)
	telhado2.rotation_degrees.z = -28
	caixa(casa, Vector3(0, 1.5, 4.56), Vector3(1.7, 3, 0.15), Color(0.35, 0.2, 0.1), false)
	caixa(casa, Vector3(-3.2, 2.5, 4.56), Vector3(1.8, 1.4, 0.15), Color(0.65, 0.88, 1), false)
	caixa(casa, Vector3(3.2, 2.5, 4.56), Vector3(1.8, 1.4, 0.15), Color(0.65, 0.88, 1), false)

func criar_jogador():
	jogador = pessoa(Color(0.08, 0.75, 0.32), Color(0.12, 0.16, 0.32))
	jogador.translation = Vector3(0, 1.15, 42)
	jogador.set_meta("jogador", true)
	add_child(jogador)
	caixa(jogador, Vector3(0, 1.28, 0), Vector3(0.62, 0.22, 0.62), Color(0.05, 0.45, 0.2), false)
	camera = Camera.new()
	camera.far = 260
	add_child(camera)

func criar_bots():
	var nomes = ["Rafa", "Luna", "Beto", "Mia", "Enzo", "Valen", "Theo", "Bia", "Gael", "Alice",
		"Davi", "Sofia", "Miguel", "Laura", "Arthur", "Helena", "Bernardo", "Maria", "Heitor"]
	var cores = [Color(0.9,0.25,0.2), Color(0.2,0.45,0.95), Color(0.95,0.75,0.15),
		Color(0.65,0.3,0.9), Color(0.95,0.45,0.1), Color(0.1,0.8,0.8)]
	for i in range(nomes.size()):
		var bot = pessoa(cores[i % cores.size()], Color(0.2, 0.2, 0.24))
		var angulo = rand_range(0, TAU)
		var dist = rand_range(55, 175)
		bot.translation = Vector3(cos(angulo) * dist, 1.15, sin(angulo) * dist)
		bot.set_meta("bot", i)
		add_child(bot)
		bots.append({"corpo": bot, "nome": nomes[i], "vida": 100.0, "vivo": true,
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
		elif tipo == "cura":
			caixa(no, Vector3.ZERO, Vector3(0.75, 0.55, 0.75), Color(0.95,0.95,0.95), false)
			caixa(no, Vector3(0, 0.29, 0), Vector3(0.55, 0.05, 0.18), Color(0.9,0.1,0.1), false)
			caixa(no, Vector3(0, 0.3, 0), Vector3(0.18, 0.05, 0.55), Color(0.9,0.1,0.1), false)
		elif tipo == "escudo":
			cilindro(no, Vector3.ZERO, 0.32, 0.8, Color(0.2, 0.65, 1))
		else:
			caixa(no, Vector3.ZERO, Vector3(0.7, 0.45, 0.5), Color(0.25, 0.45, 0.2), false)
		itens.append({"no": no, "tipo": tipo, "pego": false})

func criar_zona():
	zona_visual = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 70
	mesh.radial_segments = 48
	zona_visual.mesh = mesh
	var m = SpatialMaterial.new()
	m.albedo_color = Color(0.25, 0.65, 1, 0.16)
	m.flags_transparent = true
	m.flags_unshaded = true
	m.params_cull_mode = SpatialMaterial.CULL_DISABLED
	zona_visual.material_override = m
	zona_visual.translation = Vector3(0, 35, 0)
	zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
	add_child(zona_visual)

# ---------- interface ----------
func rotulo(pai, texto, pos, tamanho = 22, cor = Color(1,1,1)):
	var l = Label.new()
	l.text = texto
	l.rect_position = pos
	l.add_color_override("font_color", cor)
	var fonte = DynamicFont.new()
	fonte.size = tamanho
	l.add_font_override("font", fonte)
	pai.add_child(l)
	return l

func botao(pai, texto, pos, tam):
	var b = Button.new()
	b.text = texto
	b.rect_position = pos
	b.rect_size = tam
	var fonte_b = DynamicFont.new()
	fonte_b.size = 26
	b.add_font_override("font", fonte_b)
	pai.add_child(b)
	return b

func criar_interface():
	var camada = CanvasLayer.new()
	add_child(camada)
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(menu)
	var fundo = ColorRect.new()
	fundo.color = Color(0.02, 0.08, 0.12, 0.72)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	menu.add_child(fundo)
	rotulo(menu, "ZIM ROYALE", Vector2(60, 45), 74, Color(0.25, 1, 0.45))
	rotulo(menu, "Ilha Final - Battle Royale contra 19 bots", Vector2(64, 132), 26)
	rotulo(menu, "Pegue loot, fique dentro da zona e seja o ultimo de pe!", Vector2(64, 168), 21, Color(0.85,0.92,1))
	var b_jogar = botao(menu, "JOGAR", Vector2(64, 235), Vector2(330, 78))
	b_jogar.connect("pressed", self, "comecar")
	rotulo_grafico = rotulo(menu, "", Vector2(64, 335), 24)
	var b_baixo = botao(menu, "Baixo", Vector2(64, 372), Vector2(150, 54))
	var b_medio = botao(menu, "Medio", Vector2(228, 372), Vector2(150, 54))
	var b_alto = botao(menu, "Alto", Vector2(392, 372), Vector2(150, 54))
	b_baixo.connect("pressed", self, "mudar_qualidade", [0])
	b_medio.connect("pressed", self, "mudar_qualidade", [1])
	b_alto.connect("pressed", self, "mudar_qualidade", [2])
	rotulo(menu, "WASD anda - Mouse olha - Shift corre - Espaco pula - Clique atira - Esc menu", Vector2(64, 465), 20)
	rotulo(menu, "Etapa 1: fundacao jogavel. Online e mais modos vem depois, por etapas.", Vector2(64, 500), 18, Color(0.75,0.85,0.95))
	var b_sair = botao(menu, "Sair", Vector2(64, 550), Vector2(180, 52))
	b_sair.connect("pressed", self, "sair")

	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_WIDE)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(hud)
	rotulo(hud, "+", Vector2(632, 338), 30)
	rotulo_info = rotulo(hud, "", Vector2(24, 18), 24)
	rotulo_msg = rotulo(hud, "", Vector2(24, 58), 22, Color(1, 0.92, 0.45))
	rotulo_vida = rotulo(hud, "", Vector2(24, 642), 24)
	barra_vida = ProgressBar.new()
	barra_vida.rect_position = Vector2(24, 678)
	barra_vida.rect_size = Vector2(330, 24)
	barra_vida.max_value = 150
	hud.add_child(barra_vida)
	hud.visible = false

	fim = Control.new()
	fim.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(fim)
	var fundo_fim = ColorRect.new()
	fundo_fim.color = Color(0.02, 0.05, 0.08, 0.82)
	fundo_fim.set_anchors_preset(Control.PRESET_WIDE)
	fim.add_child(fundo_fim)
	rotulo(fim, "FIM DE PARTIDA", Vector2(430, 210), 58, Color(0.25,1,0.45)).name = "TituloFim"
	var b_de_novo = botao(fim, "Jogar de novo", Vector2(500, 330), Vector2(280, 68))
	b_de_novo.connect("pressed", self, "reiniciar")
	fim.visible = false

func mostrar_menu():
	jogando = false
	menu.visible = true
	hud.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	atualizar_rotulo_grafico()

func comecar():
	menu.visible = false
	hud.visible = true
	jogando = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mostrar_msg("Boa sorte, amigo! Pegue uma arma e fique na zona.")

func sair():
	get_tree().quit()

func reiniciar():
	get_tree().reload_current_scene()

func mudar_qualidade(q):
	qualidade = q
	aplicar_qualidade()
	salvar_qualidade()
	atualizar_rotulo_grafico()

func atualizar_rotulo_grafico():
	if rotulo_grafico:
		rotulo_grafico.text = "Graficos: " + nomes_qualidade[qualidade] + "  (baixo = melhor pro PC fraco)"

func aplicar_qualidade():
	var vp = get_viewport()
	if qualidade == 0:
		vp.msaa = Viewport.MSAA_DISABLED
		sol.shadow_enabled = false
		camera.far = 190
		Engine.target_fps = 30
	elif qualidade == 1:
		vp.msaa = Viewport.MSAA_2X
		sol.shadow_enabled = true
		camera.far = 330
		Engine.target_fps = 60
	else:
		vp.msaa = Viewport.MSAA_4X
		sol.shadow_enabled = true
		camera.far = 650
		Engine.target_fps = 0
	var mostrar = [0.35, 0.7, 1.0][qualidade]
	for i in range(detalhes.size()):
		detalhes[i].visible = float(i) / max(1, detalhes.size()) < mostrar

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

# ---------- jogo ----------
func _input(evento):
	if evento is InputEventMouseMotion and jogando:
		cam_yaw -= evento.relative.x * 0.0032
		cam_pitch = clamp(cam_pitch - evento.relative.y * 0.0032, -1.0, 0.65)
	if evento is InputEventKey and evento.pressed and evento.scancode == KEY_ESCAPE and jogando:
		mostrar_menu()
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == BUTTON_LEFT and jogando:
		atirar()

func _process(delta):
	if msg_timer > 0:
		msg_timer -= delta
		if msg_timer <= 0 and rotulo_msg:
			rotulo_msg.text = ""
	if not jogando:
		var t = OS.get_ticks_msec() * 0.00008
		camera.translation = Vector3(cos(t) * 95, 42, sin(t) * 95)
		camera.look_at(Vector3(0, 2, 0), Vector3.UP)
		return
	tempo_partida += delta
	atualizar_camera()
	atualizar_hud()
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
	var velocidade = 8.0
	if Input.is_key_pressed(KEY_SHIFT):
		velocidade = 12.5
	vel_y -= 24.0 * delta
	if jogador.is_on_floor():
		vel_y = -2.0
		if Input.is_key_pressed(KEY_SPACE):
			vel_y = 8.5
	var movimento = dir * velocidade + Vector3(0, vel_y, 0)
	jogador.move_and_slide(movimento, Vector3.UP)
	jogador.translation.x = clamp(jogador.translation.x, -208, 208)
	jogador.translation.z = clamp(jogador.translation.z, -208, 208)
	if dir.length() > 0.1:
		jogador.rotation.y = atan2(dir.x, dir.z)

func atualizar_camera():
	var alvo = jogador.translation + Vector3(0, 1.8, 0)
	var distancia = 7.5
	var desloc = Vector3(sin(cam_yaw) * cos(cam_pitch), -sin(cam_pitch) + 0.28, cos(cam_yaw) * cos(cam_pitch)) * distancia
	camera.translation = alvo + desloc
	camera.look_at(alvo + Vector3(-sin(cam_yaw), 0.1, -cos(cam_yaw)) * 4.0, Vector3.UP)

func atualizar_hud():
	var vivos = 1
	for b in bots:
		if b["vivo"]: vivos += 1
	rotulo_info.text = "Vivos: %d   Abates: %d   Zona: %ds   %s" % [vivos, abates, int(max(0, zona_tempo)),
		("Arma: %d balas" % municao) if tem_arma else "Sem arma - pegue loot!"]
	rotulo_vida.text = "Vida %d   Escudo %d" % [int(max(0, vida)), int(escudo)]
	barra_vida.value = max(0, vida) + escudo

func pegar_loot():
	for item in itens:
		if item["pego"]:
			continue
		item["no"].rotate_y(0.03)
		if jogador.translation.distance_to(item["no"].translation) < 2.0:
			item["pego"] = true
			item["no"].visible = false
			if item["tipo"] == "arma":
				tem_arma = true
				municao += 30
				mostrar_msg("Pegou um fuzil! Clique para atirar.")
			elif item["tipo"] == "municao":
				municao += 24
				mostrar_msg("Pegou municao.")
			elif item["tipo"] == "cura":
				vida = min(100, vida + 45)
				mostrar_msg("Usou kit medico.")
			elif item["tipo"] == "escudo":
				escudo = min(50, escudo + 50)
				mostrar_msg("Escudo cheio!")

func atirar():
	if not tem_arma:
		mostrar_msg("Voce esta sem arma! Procure um fuzil no chao.")
		return
	if municao <= 0:
		mostrar_msg("Sem municao!")
		return
	municao -= 1
	var origem = camera.translation
	var destino = origem - camera.global_transform.basis.z * 220.0
	var espaco = get_world().direct_space_state
	var acerto = espaco.intersect_ray(origem, destino, [jogador])
	if acerto.has("collider") and acerto["collider"].has_meta("bot"):
		var i = int(acerto["collider"].get_meta("bot"))
		danificar_bot(i, 34.0, true)

func danificar_bot(i, dano, foi_jogador):
	var b = bots[i]
	if not b["vivo"]:
		return
	b["vida"] -= dano
	if b["vida"] <= 0:
		b["vivo"] = false
		b["corpo"].visible = false
		b["corpo"].set_collision_layer(0)
		b["corpo"].set_collision_mask(0)
		if foi_jogador:
			abates += 1
			mostrar_msg("Voce eliminou " + b["nome"] + "!")
		else:
			mostrar_msg(b["nome"] + " caiu na ilha.")
		verificar_fim()

func danificar_jogador(dano):
	if escudo > 0:
		var absorve = min(escudo, dano)
		escudo -= absorve
		dano -= absorve
	vida -= dano
	if vida <= 0:
		fim_de_partida(false)

func atualizar_zona(delta):
	zona_tempo -= delta
	if zona_tempo <= 0:
		zona_fase += 1
		var raios = [190.0, 130.0, 82.0, 48.0, 26.0, 12.0]
		if zona_fase < raios.size():
			zona_alvo = raios[zona_fase]
			zona_tempo = 35.0
			mostrar_msg("A zona esta encolhendo! Corra para dentro!")
		else:
			zona_tempo = 999.0
	zona_raio = move_toward(zona_raio, zona_alvo, delta * 2.2)
	zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
	var dist_jogador = Vector2(jogador.translation.x, jogador.translation.z).length()
	if dist_jogador > zona_raio:
		danificar_jogador(delta * (2.0 + zona_fase * 1.5))
		if int(tempo_partida * 2) % 4 == 0:
			mostrar_msg("Voce esta fora da zona!")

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
			if randf() < 0.55:
				danificar_jogador(rand_range(3, 8))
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
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var titulo = fim.get_node("TituloFim")
	if venceu:
		titulo.text = "VOCE VENCEU!"
	else:
		titulo.text = "Voce caiu na ilha"
