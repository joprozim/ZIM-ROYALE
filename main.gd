extends Spatial
# ZIM ROYALE - Etapa 7: LAN 2-4 jogadores com host autoritativo (94-96),
# sobre E1-E6 (lobby/Zins, armas, buggy, modos, tela dividida).
# Online mundial NAO existe: e rede local (mesmo Wi-Fi), sem servidor central.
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
# ---- Etapa 3 ----
var lugares = [] # POIs nomeados (ideias 6 e 25)
var lugar_atual = ""
var telhados = [] # telhado some quando entra na casa (ideia 7)
var portas = []
var baus = []
var mortos_anim = []
var espumas = []
var guarda_chuva = null
var caindo = false
var velocidade_queda = 0.0
var dificuldade = 1 # 0 Treino, 1 Normal, 2 Lenda (ideia 41)
var nomes_dificuldade = ["TREINO", "NORMAL", "LENDA"]
var rotulo_dificuldade = null
var top5_avisado = false
var ultimo_tiro_pos = Vector3.ZERO
var ultimo_tiro_tempo = -99.0
var confete = null
var vitoria_danca = false
var grama_multimesh = null
# acessibilidade e controles (ideias 83 e 84)
var sens_mult = 1.0
var inverter_y = false
var mira_alternar = false
var reduzir_tremida = false
var hud_escala = 1.0
var indice_cor_mira = 0
var cores_mira = [Color(0.55,0.95,0.25), Color(0.2,0.9,1), Color(1,0.85,0.2), Color(1,0.4,0.75)]
var botoes_config = {}
# resolucao dinamica (ideia 76)
var escala_resolucao = 1.0
var fps_timer = 0.0
var fps_baixo_tempo = 0.0
# comando de entrada separado da simulacao (ideia 93): jogador, bot e
# futuro jogador remoto preenchem o mesmo dicionario
var comando_jogador = {"mover": Vector3.ZERO, "pular": false, "atirar": false, "mirar": false, "correr": false, "agachar": false}
var rotulo_lugar = null
var rotulo_coleta = null
var coleta_timer = 0.0
var modo_teste = false
var teste_tempo = 0.0
var teste_etapa = 0
# ---- Etapa 4: armas, raridades e acessorios (43-45, 50) ----
# dano/intervalo/pente/recarga/espalhamento/recuo/zoom por arma original
var ARMAS = {
 "piu": {"nome":"Pistola Piu","dano":13.0,"intervalo":0.21,"pente":12,"recarga":1.0,"esp":0.012,"recuo":0.012,"zoom":0.0,"municao":"leve","cor":Color(0.25,0.7,0.95),"auto":false,"alcance":150.0},
 "ligeirinha": {"nome":"Sub Ligeirinha","dano":9.0,"intervalo":0.075,"pente":28,"recarga":1.4,"esp":0.02,"recuo":0.009,"zoom":0.0,"municao":"leve","cor":Color(0.95,0.55,0.15),"auto":true,"alcance":130.0},
 "zim1": {"nome":"Fuzil ZIM-1","dano":19.0,"intervalo":0.13,"pente":24,"recarga":1.7,"esp":0.008,"recuo":0.02,"zoom":4.0,"municao":"pesada","cor":Color(0.55,0.95,0.25),"auto":true,"alcance":220.0},
 "trovao": {"nome":"Escopeta Trovao Curto","dano":9.0,"intervalo":0.85,"pente":5,"recarga":2.3,"esp":0.045,"recuo":0.055,"zoom":0.0,"municao":"cartucho","cor":Color(0.95,0.3,0.25),"auto":false,"alcance":55.0,"balins":7},
 "olho": {"nome":"Rifle Olho Roxo","dano":62.0,"intervalo":1.35,"pente":4,"recarga":2.6,"esp":0.0015,"recuo":0.07,"zoom":18.0,"municao":"pesada","cor":Color(0.62,0.35,1.0),"auto":false,"alcance":320.0},
 "arco": {"nome":"Arco de Bambu","dano":42.0,"intervalo":0.75,"pente":1,"recarga":0.55,"esp":0.002,"recuo":0.006,"zoom":6.0,"municao":"flecha","cor":Color(0.75,0.6,0.3),"auto":false,"alcance":200.0,"projetil":true}}
var RARIDADES = [
 {"nome":"Comum","cor":Color(0.72,0.74,0.78),"dano":1.0,"esp":1.0,"pente":0,"recarga":1.0},
 {"nome":"Boa","cor":Color(0.3,0.9,0.4),"dano":1.08,"esp":0.88,"pente":2,"recarga":0.95},
 {"nome":"Rara","cor":Color(0.25,0.6,1.0),"dano":1.16,"esp":0.76,"pente":4,"recarga":0.9},
 {"nome":"Epica","cor":Color(0.72,0.35,1.0),"dano":1.26,"esp":0.64,"pente":6,"recarga":0.84},
 {"nome":"Lenda ZIM","cor":Color(1.0,0.8,0.15),"dano":1.4,"esp":0.5,"pente":10,"recarga":0.75}]
var MUNICOES = {"leve":{"nome":"Leve","cor":Color(0.4,0.85,1)},"pesada":{"nome":"Pesada","cor":Color(1,0.75,0.3)},
 "cartucho":{"nome":"Cartucho","cor":Color(1,0.35,0.3)},"flecha":{"nome":"Flecha","cor":Color(0.7,0.95,0.4)}}
var ACESSORIOS = {"mira":"Mira Simples","cano":"Cano Longo","pente":"Pente Grande","abafador":"Abafador de Lata"}
var armas_jogador = [] # ate 3 armas: {id, raridade, acessorios, pente}
var arma_atual = -1
var reserva = {"leve":0,"pesada":0,"cartucho":0,"flecha":0}
var recarregando = 0.0
var recarga_total = 1.0
var recarga_som2 = false
var flechas = []
# granadas (46), cura/escudo com tempo (47), movimento (48)
var GRANADAS = {"explosiva":"Granada Estouro","fumaca":"Fumaca Roxa","pimenta":"Granada Pimenta","gosma":"Granada Gosma"}
var granadas_inv = {"explosiva":1,"fumaca":1,"pimenta":0,"gosma":0}
var granada_atual = "explosiva"
var granadas_voando = []
var fumacas = []
var gosmas = []
var pimenta_timer = 0.0
var curas_inv = {"bandagem":1,"kit":0,"suco":1,"escudo_cheio":0}
var usando_item = ""
var uso_timer = 0.0
var uso_total = 1.0
var molas_inv = 0
var molas = []
var tem_skate = false
var no_skate = false
var tirolesas = []
var na_tirolesa = null
# rio (29) e eventos de mapa (31)
var rio_x = 33.0
var no_rio = false
var respingo_timer = 0.0
var evento_drop_timer = 48.0
var evento_sino_timer = 70.0
var drop = null
var revelados_ate = 0.0
var sino_pos = Vector3(16, 16, -20)
# anuncio com legenda (74) e legenda de sons (85)
var rotulo_anuncio = null
var anuncio_timer = 0.0
var rotulo_legenda = null
var legenda_timer = 0.0
var legendas_ligadas = true
var rotulo_arma = null
var rotulo_inventario = null
var barra_uso = null
var barra_uso_fundo = null
var pimenta_tela = null
# tutorial (86), treino de tiro (88) e toque (87)
var modo_especial = "" # "", "tutorial" ou "treino"
var tutorial_passo = 0
var alvos = []
var rotulo_objetivo = null
var toque_modo = 0 # 0 auto, 1 ligado, 2 desligado
var toque_ui = null
var toque_mover = Vector2.ZERO
var toque_atirar = false
var toque_mirar = false
var toque_pular = false
var toque_id_mover = -1
var toque_id_olhar = -1
var toque_olhar_ultimo = Vector2.ZERO
var toque_base = null
var atirar_anterior = false
var acessorios_guardados = []
# ---- Etapa 5: lobby, Zins, Trilha, loja, skins, emotes, missoes (10, 51-58, 69) ----
# Economia 100% gratis: Zins so nascem jogando; nada de dinheiro real,
# caixa aleatoria ou escassez falsa. Precos fixos e loja permanente.
var SKINS = [
	{"id":"padrao","nome":"Aventureiro da Ilha","preco":0,"corpo":Color(0.55,0.95,0.25),"calca":Color(0.13,0.08,0.24),"chapeu":"bone","cor_chapeu":Color(0.32,0.16,0.55),"desc":"O visual classico do ZIM."},
	{"id":"pescador","nome":"Pescador de Rio","preco":150,"corpo":Color(0.95,0.8,0.3),"calca":Color(0.15,0.4,0.55),"chapeu":"palha","cor_chapeu":Color(0.93,0.82,0.55),"desc":"Conhece cada respingo do Rio do Respingo."},
	{"id":"festa","nome":"Festa Junina","preco":200,"corpo":Color(0.95,0.35,0.3),"calca":Color(0.2,0.35,0.85),"chapeu":"palha","cor_chapeu":Color(0.85,0.65,0.3),"desc":"Quadrilha na pracinha da Vila Barro Alto."},
	{"id":"exploradora","nome":"Exploradora do Cerrado","preco":250,"corpo":Color(0.45,0.6,0.25),"calca":Color(0.55,0.42,0.25),"chapeu":"bone","cor_chapeu":Color(0.35,0.45,0.2),"desc":"Mata Fechada nao guarda segredo dela."},
	{"id":"robo","nome":"Robo de Lata","preco":300,"corpo":Color(0.72,0.76,0.82),"calca":Color(0.4,0.44,0.52),"chapeu":"antena","cor_chapeu":Color(1,0.45,0.35),"desc":"Montado com latas do Porto das Latas."},
	{"id":"pirata","nome":"Pirata de Lago","preco":350,"corpo":Color(0.25,0.2,0.35),"calca":Color(0.15,0.12,0.2),"chapeu":"pirata","cor_chapeu":Color(0.1,0.1,0.14),"desc":"Capitao do S.S. ZIM encalhado."},
	{"id":"astronauta","nome":"Astronauta de Papelao","preco":500,"corpo":Color(0.95,0.95,0.97),"calca":Color(0.85,0.82,0.78),"chapeu":"capacete","cor_chapeu":Color(0.55,0.85,1),"desc":"A caixa era grande. O sonho, maior."}]
var EMOTES = [
	{"id":"acenar","nome":"Acenar","preco":0,"desc":"Oi, amigo!"},
	{"id":"sentar","nome":"Sentar e descansar","preco":80,"desc":"Pausa merecida na pracinha."},
	{"id":"coracao","nome":"Mostrar coracao","preco":120,"desc":"Carinho sem gastar um Zin."},
	{"id":"danca","nome":"Danca de 2 tempos","preco":180,"desc":"Dois pulinhos e um giro, com som."}]
var progresso = {}
var lobby_personagem = null
var lobby_pos = Vector3(26, 1.15, 64)
var painel_e5 = null
var painel_titulo = null
var painel_conteudo = null
var painel_msg = null
var rotulo_lobby_info = null
var rotulo_fim_recompensa = null
var recompensa_partida = {"zins":0,"xp":0,"posicao":0}
var recompensa_anim = 0.0
var recompensa_dada = false
var skin_preview = ""
var emote_atual = ""
var emote_tempo = 0.0
var emote_no = null # personagem fazendo o emote (jogador ou lobby)
var coracao_no = null
var roda_emotes = null
var fonte_titulo_dados = null
# ---- Etapa 6: buggy, modos, evento por data, desafio do dia, tela dividida ----
# (49, 89-92, 97) Tudo original e leve: fisica simples, sem servidor.
var MODOS_E6 = {
	"corrida":{"nome":"Corrida da Zona","desc":"Mapa menor, zona rapida, loot ja bom. Partida de uns 4 minutos."},
	"escopeta":{"nome":"So Escopeta","desc":"Todo mundo de Escopeta Trovao Curto. Chegue perto!"},
	"arco":{"nome":"So Arco","desc":"Todo mundo de Arco de Bambu, silencioso. Flecha cai com a gravidade."},
	"zumbis":{"nome":"Zumbis de Lata","desc":"Ondas de robos de lata na Vila Barro Alto. Sobreviva as 5 ondas!"},
	"desafio":{"nome":"Desafio do Dia","desc":"Mesmo loot, bots e queda para todo mundo hoje. Bata seu recorde!"},
	"dividida":{"nome":"Tela Dividida (2 jogadores)","desc":"Amigo no mesmo teclado: setas andam/viram, Enter atira, / pula."},
	"lan":{"nome":"Rede LAN","desc":"2 a 4 humanos no mesmo Wi-Fi, bots completam."}}
var modo_partida = "" # "", corrida, escopeta, arco, zumbis, desafio, dividida
var zona_velocidade = 2.4
var zona_intervalo = 30.0
var semente_desafio = 0
var evento_atual = {}
var evento_no = null
var rotulo_evento = null
var buggies = []
var buggy_jogador = null # dict do buggy que o jogador esta dirigindo
var motor_player = null
var zumbis = []
var onda_zumbi = 0
var zumbis_abates = 0
var ondas_completas = 0
var proxima_onda_timer = 0.0
var jogador2 = null
var camera2 = null
var tela_dividida_no = null
var rotulo_p2 = null
var p2_vida = 100.0
var p2_yaw = 0.0
var p2_tiro_cd = 0.0
var p2_vel_y = 0.0
var invulneravel_ate = 0.0
# ---- Etapa 7: LAN 2-4 jogadores, host autoritativo (94-96) ----
# Um PC hospeda (ele manda em dano/zona/loot/bots); os outros entram pelo IP
# na MESMA rede Wi-Fi/cabo. Sem servidor central = sem online mundial.
const REDE_PORTA = 24567
const REDE_VERSAO = "E7-1"
const REDE_MAX_HUMANOS = 4
var rede_modo = "" # "", "host" ou "cliente"
var rede_peer = null
var rede_meu_id = 1
var rede_nome = "Jogador"
var rede_sala = {} # id -> {nome, skin} (host e a fonte da verdade)
var rede_remotos = {} # id -> corpo/vida/alvo de interpolacao (outros humanos)
var rede_partida = false # partida LAN comecou
var rede_morto = false # morri na LAN: assisto ate o host declarar o fim
var rede_posicao_final = 0
var rede_estado_timer = 0.0
var rede_mundo_timer = 0.0
var rede_bot_tiro_timer = 0.0
var rede_painel = null
var rede_status = null
var rede_campo_nome = null
var rede_campo_ip = null
var rede_botao_comecar = null
var rede_teste_modo = "" # "", "host" ou "cliente" (--zim-rede-teste-*)
var rede_teste_tempo = 0.0
var rede_teste_flags = {}

# icones desenhados por codigo no mesmo estilo (ideia 69): contorno grosso,
# 2 cores, nada de emoji solto. Tipos: moeda, coracao, escudo, bala, bau,
# granada, estrela, trofeu.
class Icone:
	extends Control
	var tipo = "moeda"
	func _init(t = "moeda"):
		tipo = t
		mouse_filter = MOUSE_FILTER_IGNORE
	func _draw():
		var c = rect_size * 0.5
		var r = min(rect_size.x, rect_size.y) * 0.42
		var escuro = Color(0.08, 0.1, 0.14)
		if tipo == "moeda":
			draw_circle(c, r, escuro)
			draw_circle(c, r * 0.86, Color(1, 0.8, 0.2))
			draw_circle(c, r * 0.55, Color(1, 0.9, 0.4))
			draw_arc(c, r * 0.55, 0, TAU, 20, escuro, 2.0)
		elif tipo == "coracao":
			draw_circle(c + Vector2(-r * 0.42, -r * 0.3), r * 0.52, escuro)
			draw_circle(c + Vector2(r * 0.42, -r * 0.3), r * 0.52, escuro)
			draw_colored_polygon(PoolVector2Array([c + Vector2(-r * 0.95, -r * 0.1),
				c + Vector2(r * 0.95, -r * 0.1), c + Vector2(0, r * 1.0)]), escuro)
			draw_circle(c + Vector2(-r * 0.42, -r * 0.3), r * 0.4, Color(1, 0.3, 0.4))
			draw_circle(c + Vector2(r * 0.42, -r * 0.3), r * 0.4, Color(1, 0.3, 0.4))
			draw_colored_polygon(PoolVector2Array([c + Vector2(-r * 0.8, -r * 0.05),
				c + Vector2(r * 0.8, -r * 0.05), c + Vector2(0, r * 0.85)]), Color(1, 0.3, 0.4))
		elif tipo == "escudo":
			var pts = PoolVector2Array([c + Vector2(-r * 0.8, -r * 0.9), c + Vector2(r * 0.8, -r * 0.9),
				c + Vector2(r * 0.8, r * 0.1), c + Vector2(0, r * 1.0), c + Vector2(-r * 0.8, r * 0.1)])
			draw_colored_polygon(pts, escuro)
			var pts2 = PoolVector2Array()
			for p in pts:
				pts2.append(c + (p - c) * 0.8)
			draw_colored_polygon(pts2, Color(0.25, 0.65, 1.0))
		elif tipo == "bala":
			draw_rect(Rect2(c + Vector2(-r * 0.35, -r * 0.1), Vector2(r * 0.7, r * 1.0)), escuro)
			draw_colored_polygon(PoolVector2Array([c + Vector2(-r * 0.35, -r * 0.1),
				c + Vector2(r * 0.35, -r * 0.1), c + Vector2(0, -r * 1.0)]), escuro)
			draw_rect(Rect2(c + Vector2(-r * 0.24, 0), Vector2(r * 0.48, r * 0.78)), Color(1, 0.8, 0.2))
		elif tipo == "bau":
			draw_rect(Rect2(c + Vector2(-r, -r * 0.2), Vector2(r * 2, r * 1.1)), escuro)
			draw_rect(Rect2(c + Vector2(-r * 0.88, -r * 0.08), Vector2(r * 1.76, r * 0.86)), Color(0.72, 0.5, 0.3))
			draw_arc(c + Vector2(0, -r * 0.2), r * 0.92, PI, TAU, 16, escuro, r * 0.34)
			draw_rect(Rect2(c + Vector2(-r * 0.18, -r * 0.25), Vector2(r * 0.36, r * 0.5)), Color(1, 0.85, 0.25))
		elif tipo == "granada":
			draw_circle(c + Vector2(0, r * 0.25), r * 0.75, escuro)
			draw_circle(c + Vector2(0, r * 0.25), r * 0.62, Color(0.3, 0.55, 0.3))
			draw_rect(Rect2(c + Vector2(-r * 0.2, -r * 0.95), Vector2(r * 0.4, r * 0.45)), escuro)
			draw_arc(c + Vector2(r * 0.45, -r * 0.8), r * 0.3, 0, TAU, 14, Color(0.8, 0.85, 0.9), 2.5)
		elif tipo == "estrela":
			var pts = PoolVector2Array()
			for i in range(10):
				var ang = -PI / 2.0 + i * PI / 5.0
				var rr = r if i % 2 == 0 else r * 0.48
				pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
			draw_colored_polygon(pts, escuro)
			var pts2 = PoolVector2Array()
			for p in pts:
				pts2.append(c + (p - c) * 0.82)
			draw_colored_polygon(pts2, Color(1, 0.85, 0.25))
		elif tipo == "trofeu":
			draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.95), Vector2(r * 1.1, r * 1.05)), escuro)
			draw_rect(Rect2(c + Vector2(-r * 0.44, -r * 0.84), Vector2(r * 0.88, r * 0.84)), Color(1, 0.8, 0.2))
			draw_arc(c + Vector2(-r * 0.72, -r * 0.55), r * 0.3, PI * 0.5, PI * 1.5, 12, escuro, 3.0)
			draw_arc(c + Vector2(r * 0.72, -r * 0.55), r * 0.3, -PI * 0.5, PI * 0.5, 12, escuro, 3.0)
			draw_rect(Rect2(c + Vector2(-r * 0.14, r * 0.1), Vector2(r * 0.28, r * 0.45)), escuro)
			draw_rect(Rect2(c + Vector2(-r * 0.5, r * 0.55), Vector2(r, r * 0.3)), escuro)

# minimapa desenhado por codigo (ideia 68)
class Minimapa:
	extends Control
	var raio_zona = 190.0
	var raio_proxima = 190.0
	var pos_jogador = Vector2.ZERO
	var dir_jogador = Vector2.UP
	var casas = []
	var pois = []
	var revelados = []
	func _draw():
		var centro = rect_size * 0.5
		var escala = (rect_size.x * 0.5 - 4.0) / 220.0
		draw_circle(centro, rect_size.x * 0.5, Color(0.05, 0.1, 0.16, 0.72))
		draw_circle(centro, 210.0 * escala, Color(0.93, 0.82, 0.55, 0.9))
		draw_circle(centro, 198.0 * escala, Color(0.28, 0.66, 0.30, 0.95))
		for c in casas:
			draw_circle(centro + c * escala, 2.5, Color(0.2, 0.2, 0.25, 0.8))
		for poi in pois:
			draw_circle(centro + poi[0] * escala, 4.0, poi[1])
			draw_arc(centro + poi[0] * escala, 4.0, 0, TAU, 12, Color(0.08,0.1,0.08), 1.2)
		if raio_proxima < raio_zona - 1.0:
			draw_arc(centro, raio_proxima * escala, 0, TAU, 48, Color(1, 1, 1, 0.85), 1.5)
		draw_arc(centro, raio_zona * escala, 0, TAU, 64, Color(0.62, 0.35, 1.0), 3.0)
		for r in revelados:
			draw_circle(centro + r * escala, 3.5, Color(1,0.3,0.25))
			draw_arc(centro + r * escala, 6.0, 0, TAU, 16, Color(1,0.3,0.25,0.8), 1.5)
		var p = centro + pos_jogador * escala
		draw_line(p, p + dir_jogador * 11.0, Color(0.55, 0.95, 0.25), 3.0)
		draw_circle(p, 4.0, Color(0.55, 0.95, 0.25))
		draw_arc(p, 4.0, 0, TAU, 16, Color(0.1, 0.15, 0.05), 1.5)

func _ready():
	randomize()
	modo_teste = "--zim-teste" in OS.get_cmdline_args()
	for arg in OS.get_cmdline_args():
		if arg == "--zim-rede-teste-host":
			rede_teste_modo = "host"
		elif arg.begins_with("--zim-rede-teste-cliente"):
			rede_teste_modo = "cliente"
	get_tree().connect("network_peer_connected", self, "_rede_peer_conectou")
	get_tree().connect("network_peer_disconnected", self, "_rede_peer_saiu")
	get_tree().connect("connected_to_server", self, "_rede_conectei")
	get_tree().connect("connection_failed", self, "_rede_falhou")
	get_tree().connect("server_disconnected", self, "_rede_host_caiu")
	if modo_teste:
		# teste usa save separado e comeca do zero, sem tocar no progresso real
		var dir_teste = Directory.new()
		dir_teste.remove(caminho_progresso())
		dir_teste.remove(caminho_progresso() + ".bak")
	carregar_progresso()
	carregar_config()
	gerar_sons()
	criar_mundo()
	criar_rio_e_tirolesas()
	criar_jogador()
	criar_grama_multimesh()
	criar_bots()
	criar_loot()
	criar_zona()
	criar_buggies()
	criar_evento_data()
	criar_pools()
	criar_interface()
	criar_lobby()
	aplicar_skin(jogador, progresso["skin_equipada"])
	aplicar_qualidade()
	mostrar_menu()
	if modo_teste:
		comecar()
		dar_arma("zim1", 2, [])
		reserva["pesada"] = 99
		sincronizar_municao()
	if rede_teste_modo != "":
		Engine.target_fps = 20 # duas instancias no mesmo PC de teste
	if rede_teste_modo == "host":
		rede_nome = "HostTeste"
		rede_hospedar()
	elif rede_teste_modo == "cliente":
		rede_nome = "ClienteTeste"
		rede_entrar("127.0.0.1")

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
	var cabeca = esfera(corpo, Vector3(0, 0.95, 0), 0.27, Color(0.96, 0.76, 0.58))
	cabeca.name = "Cabeca"
	caixa(corpo, Vector3(-0.18, -0.72, 0), Vector3(0.24, 0.62, 0.26), calca_cor, false).name = "PernaE"
	caixa(corpo, Vector3(0.18, -0.72, 0), Vector3(0.24, 0.62, 0.26), calca_cor, false).name = "PernaD"
	caixa(corpo, Vector3(-0.5, 0.12, 0), Vector3(0.2, 0.72, 0.22), corpo_cor, false).name = "BracoE"
	caixa(corpo, Vector3(0.5, 0.12, 0), Vector3(0.2, 0.72, 0.22), corpo_cor, false).name = "BracoD"
	sombra_falsa(corpo, 0.55)
	return corpo

func textura_procedural(tipo):
	# textura pequena 128px desenhada por codigo, material compartilhado (62/81)
	var chave = "tex_" + tipo
	if materiais.has(chave):
		return materiais[chave]
	var img = Image.new()
	img.create(128, 128, false, Image.FORMAT_RGB8)
	img.lock()
	for y in range(128):
		for x in range(128):
			var c = Color(1,1,1)
			if tipo == "telhado":
				c = Color(0.78,0.3,0.22) if int(y/16)%2==0 else Color(0.68,0.24,0.18)
				if x % 32 < 3: c = c.darkened(0.25)
			elif tipo == "tabua":
				c = Color(0.72,0.52,0.32) if int(x/21)%2==0 else Color(0.64,0.45,0.27)
				if x % 21 < 2: c = c.darkened(0.3)
			elif tipo == "pedra":
				var n = sin(x*0.7)*cos(y*0.6)
				c = Color(0.55,0.5,0.62).lightened(n*0.12)
				if (x+y) % 37 < 2: c = c.darkened(0.2)
			else: # grama xadrez suave
				c = Color(0.3,0.68,0.32) if (int(x/16)+int(y/16))%2==0 else Color(0.27,0.63,0.3)
			img.set_pixel(x,y,c)
	img.unlock()
	var tex = ImageTexture.new()
	tex.create_from_image(img)
	tex.flags = Texture.FLAG_REPEAT | Texture.FLAG_FILTER
	var m = SpatialMaterial.new()
	m.albedo_texture = tex
	m.uv1_scale = Vector3(3,3,3)
	materiais[chave] = m
	return m

func caixa_tex(pai, pos, tamanho, tipo, colide = true, material_tipo = "madeira"):
	var mi = caixa(pai, pos, tamanho, Color(1,1,1), colide, material_tipo)
	mi.material_override = textura_procedural(tipo)
	return mi

func placa(pai, pos, texto, cor = COR_TEXTO, tamanho = 64):
	# placa com nome no mundo (25/32): Godot 3.3 nao tem Label3D, entao
	# desenhamos o texto num Viewport pequeno e colamos num Sprite3D
	var vp = Viewport.new()
	vp.size = Vector2(640, 110)
	vp.transparent_bg = true
	vp.render_target_update_mode = Viewport.UPDATE_WHEN_VISIBLE
	pai.add_child(vp)
	var l = Label.new()
	l.text = texto
	l.align = Label.ALIGN_CENTER
	l.valign = Label.VALIGN_CENTER
	l.rect_size = vp.size
	l.add_font_override("font", fonte_jogo(min(tamanho, 58)))
	l.add_color_override("font_color", cor)
	l.add_constant_override("outline_size", 10)
	l.add_color_override("font_outline_color", Color(0.06,0.08,0.12))
	vp.add_child(l)
	var sprite = Sprite3D.new()
	sprite.texture = vp.get_texture()
	sprite.billboard = SpatialMaterial.BILLBOARD_ENABLED
	sprite.pixel_size = 0.022
	sprite.shaded = false
	sprite.transparent = true
	sprite.translation = pos
	pai.add_child(sprite)
	return sprite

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
	caixa_tex(self, Vector3(0, -1, 0), Vector3(420, 2, 420), "grama", true, "terra")
	# agua bonita e barata (61): anel de espuma que pulsa + faixa clara
	for i in range(2):
		var esp = MeshInstance.new()
		var em = CylinderMesh.new()
		em.top_radius = 1.0; em.bottom_radius = 1.0; em.height = 0.12; em.radial_segments = 40
		esp.mesh = em
		var emat = SpatialMaterial.new()
		emat.albedo_color = Color(1,1,1, 0.35 if i==0 else 0.18)
		emat.flags_transparent = true; emat.flags_unshaded = true
		emat.params_cull_mode = SpatialMaterial.CULL_DISABLED
		esp.material_override = emat
		esp.translation = Vector3(0, -0.55, 0)
		var base_escala = 228.0 + i * 14.0
		esp.scale = Vector3(base_escala, 1, base_escala)
		esp.set_meta("base", base_escala)
		add_child(esp)
		espumas.append(esp)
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
		criar_casa(lugares[i], cores[i % cores.size()], i)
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

	criar_lugares()
	criar_cobertura()
	criar_detalhes_historia()

func criar_rio_e_tirolesas():
	# rio raso que desacelera e faz barulho (29): faixa em x=33, pontes seguras
	for seg in range(16):
		var z = -200.0 + seg * 26.0
		var agua = caixa(self, Vector3(rio_x, 0.06, z + 13.0), Vector3(11, 0.14, 26.5),
			Color(0.15, 0.62, 0.92), false, "agua")
		agua.material_override = mat_brilho(Color(0.2, 0.68, 0.95))
		caixa(self, Vector3(rio_x - 7.2, 0.03, z + 13.0), Vector3(3.4, 0.08, 26.5), COR_AREIA, false, "areia")
		caixa(self, Vector3(rio_x + 7.2, 0.03, z + 13.0), Vector3(3.4, 0.08, 26.5), COR_AREIA, false, "areia")
		if seg % 2 == 0: # pedrinhas e espuma no rio
			esfera(self, Vector3(rio_x + rand_range(-4,4), 0.16, z + rand_range(3,23)), rand_range(0.4,0.8), Color(0.6,0.62,0.66))
	for ponte_z in [0.0, -112.0, 118.0]: # pontes de tabua: rota segura e silenciosa
		caixa_tex(self, Vector3(rio_x, 0.32, ponte_z), Vector3(17, 0.35, 4.2), "tabua", true)
		caixa_tex(self, Vector3(rio_x, 1.0, ponte_z - 2.0), Vector3(17, 0.9, 0.22), "tabua", true)
		caixa_tex(self, Vector3(rio_x, 1.0, ponte_z + 2.0), Vector3(17, 0.9, 0.22), "tabua", true)
	placa(self, Vector3(rio_x - 9, 2.6, 8), "Rio do Respingo", Color(0.65,0.9,1), 44)
	# tirolesas entre pontos altos (48): chegue perto da ponta e aperte E
	criar_tirolesa(Vector3(16,15.4,-20), Vector3(-34,8.2,34))
	criar_tirolesa(Vector3(-34,8.2,34), Vector3(122,10.5,-118))
	criar_tirolesa(Vector3(142,7.6,96), Vector3(16,15.4,-20))

func criar_tirolesa(de, ate):
	var meio = (de + ate) * 0.5
	var cabo = caixa(self, meio, Vector3(0.07, 0.07, de.distance_to(ate)), Color(0.15,0.15,0.18), false)
	cabo.look_at_from_position(meio, ate, Vector3.UP)
	for ponta in [de, ate]:
		cilindro(self, ponta + Vector3(0,-0.7,0), 0.16, 1.6, Color(0.45,0.3,0.16))
		esfera(self, ponta, 0.32, COR_LIMA)
	tirolesas.append({"de": de, "ate": ate})

func criar_lugares():
	# 5 lugares com nome e personalidade (ideias 6 e 25); loot melhor = mais perigoso
	lugares = [
		{"nome": "FAROL DO ZIM", "pos": Vector2(16,-20), "raio": 30.0, "qualidade": 3, "cor": COR_LIMA},
		{"nome": "VILA BARRO ALTO", "pos": Vector2(-78,-62), "raio": 42.0, "qualidade": 2, "cor": Color(0.95,0.7,0.4)},
		{"nome": "PORTO DAS LATAS", "pos": Vector2(142,96), "raio": 40.0, "qualidade": 3, "cor": COR_CORAL},
		{"nome": "MATA FECHADA", "pos": Vector2(-142,84), "raio": 44.0, "qualidade": 1, "cor": Color(0.2,0.75,0.35)},
		{"nome": "PEDREIRA ROXA", "pos": Vector2(132,-124), "raio": 42.0, "qualidade": 2, "cor": Color(0.72,0.42,1)}]
	for lug in lugares:
		placa(self, Vector3(lug["pos"].x, 9.5, lug["pos"].y), lug["nome"], lug["cor"], 72)
	# Farol do Zim: torre alta com rampas (verticalidade, ideia 27)
	var farol = Spatial.new(); farol.translation = Vector3(16,0,-20); add_child(farol)
	cilindro(farol, Vector3(0,7,0), 3.2, 14, Color(0.95,0.93,0.88))
	cilindro(farol, Vector3(0,10.5,0), 3.35, 2.2, COR_CORAL)
	cilindro(farol, Vector3(0,14.6,0), 2.0, 1.6, COR_ROXO)
	esfera(farol, Vector3(0,16.2,0), 1.15, Color(1,0.9,0.35))
	caixa(farol, Vector3(0,0.6,0), Vector3(8.5,1.2,8.5), Color(0.6,0.6,0.66), true, "pedra")
	for i in range(4): # plataformas em espiral para subir
		var ang = i * PI * 0.5
		caixa_tex(farol, Vector3(cos(ang)*4.6, 2.6+i*3.1, sin(ang)*4.6), Vector3(3.4,0.35,3.4), "tabua", true)
	# Porto das Latas: conteineres empilhados
	var cores_cont = [COR_CORAL, Color(0.2,0.55,0.9), Color(0.25,0.75,0.4), Color(0.95,0.75,0.2), COR_ROXO]
	for i in range(9):
		var cx = 142 + (i%3-1)*15.0 + rand_range(-2,2)
		var cz = 96 + (int(i/3)-1)*13.0
		var cont = caixa(self, Vector3(cx, 1.6, cz), Vector3(11,3.2,4.6), cores_cont[i%5], true, "pedra")
		cont.rotation_degrees.y = rand_range(-14,14)
		if i % 3 == 0:
			var cima = caixa(self, Vector3(cx, 4.8, cz), Vector3(11,3.2,4.6), cores_cont[(i+2)%5], true, "pedra")
			cima.rotation_degrees.y = cont.rotation_degrees.y
		caixa(self, Vector3(cx-7,0.8,cz+4), Vector3(2.2,1.6,2.2), Color(0.7,0.52,0.3), true, "madeira") # caixa p/ subir
	# Pedreira Roxa: degraus de pedra roxa (tiro longo, altura)
	for i in range(5):
		caixa_tex(self, Vector3(132-i*3.0, 0.9+i*1.7, -124), Vector3(26-i*3.4, 1.8+i*3.4, 30-i*3.6), "pedra", true, "pedra")
	for i in range(7):
		var rocha = esfera(self, Vector3(118+rand_range(-14,26), 1.0, -140+rand_range(0,32)), rand_range(1.4,2.6), Color(0.5,0.36,0.72))
		rocha.scale.y = 0.7
	# Mata Fechada: arvores densas, loot fraco e seguro
	for i in range(42):
		var arv = Spatial.new()
		arv.translation = Vector3(-142+rand_range(-38,38), 0, 84+rand_range(-38,38))
		arv.rotation_degrees.y = rand_range(0,360)
		add_child(arv)
		cilindro(arv, Vector3(0,1.8,0), 0.36, 3.6, Color(0.36,0.22,0.12))
		esfera(arv, Vector3(0,5.2,0), rand_range(2.0,2.9), Color(0.1,0.46,0.2))
		detalhes.append(arv)
	# Vila Barro Alto: cercas e fardos entre as casas
	for i in range(10):
		var cerca = caixa_tex(self, Vector3(-78+rand_range(-34,34), 0.65, -62+rand_range(-30,30)), Vector3(6,1.3,0.25), "tabua", true)
		cerca.rotation_degrees.y = rand_range(0,360)
	# torre de madeira de 2 andares (27) entre vila e centro
	var torre = Spatial.new(); torre.translation = Vector3(-34,0,34); add_child(torre)
	for sx in [-1,1]:
		for sz in [-1,1]:
			caixa_tex(torre, Vector3(sx*2.2,3.4,sz*2.2), Vector3(0.45,6.8,0.45), "tabua", true)
	caixa_tex(torre, Vector3(0,3.5,0), Vector3(6,0.35,6), "tabua", true)
	caixa_tex(torre, Vector3(0,7.0,0), Vector3(6.4,0.35,6.4), "tabua", true)
	caixa_tex(torre, Vector3(0,7.9,-3.0), Vector3(6.4,1.4,0.25), "tabua", true)
	var rampa = caixa_tex(torre, Vector3(0,1.75,6.2), Vector3(3.2,0.3,7.5), "tabua", true)
	rampa.rotation_degrees.x = -26
	var rampa2 = caixa_tex(torre, Vector3(6.2,5.25,0), Vector3(7.5,0.3,3.2), "tabua", true)
	rampa2.rotation_degrees.z = 26

func criar_cobertura():
	# cobertura a cada ~25m na rotacao (28): pedra, fardo, tronco, cerca, carro quebrado
	var pontos = []
	for gx in range(-175, 176, 50):
		for gz in range(-175, 176, 50):
			pontos.append(Vector2(gx+rand_range(-14,14), gz+rand_range(-14,14)))
	for i in range(pontos.size()):
		var pnt = pontos[i]
		if pnt.length() < 26: continue
		var tipo = i % 5
		if tipo == 0:
			var pedra = esfera(self, Vector3(pnt.x,0.8,pnt.y), rand_range(1.2,1.9), Color(0.55,0.56,0.62))
			pedra.scale.y = 0.72
			caixa(self, Vector3(pnt.x,0.7,pnt.y), Vector3(2.4,1.4,2.4), Color(0,0,0,0), true, "pedra").visible = false
		elif tipo == 1:
			var fardo = cilindro(self, Vector3(pnt.x,0.9,pnt.y), 0.95, 1.7, Color(0.9,0.76,0.4))
			fardo.rotation_degrees = Vector3(90, rand_range(0,360), 0)
			caixa(self, Vector3(pnt.x,0.8,pnt.y), Vector3(2.0,1.6,2.0), Color(0,0,0,0), true, "madeira").visible = false
		elif tipo == 2:
			var tronco = cilindro(self, Vector3(pnt.x,0.55,pnt.y), 0.55, 5.5, Color(0.42,0.26,0.14))
			tronco.rotation_degrees = Vector3(0, rand_range(0,360), 90)
			caixa(self, Vector3(pnt.x,0.55,pnt.y), Vector3(3.4,1.1,1.4), Color(0,0,0,0), true, "madeira").visible = false
		elif tipo == 3:
			var cerca = caixa_tex(self, Vector3(pnt.x,0.7,pnt.y), Vector3(5.5,1.4,0.28), "tabua", true)
			cerca.rotation_degrees.y = rand_range(0,360)
		else: # carro quebrado original, bloco com rodas
			var carro = Spatial.new(); carro.translation = Vector3(pnt.x,0,pnt.y)
			carro.rotation_degrees.y = rand_range(0,360); add_child(carro)
			caixa(carro, Vector3(0,0.75,0), Vector3(4.4,1.1,2.0), [COR_CORAL,Color(0.3,0.55,0.9),Color(0.9,0.8,0.3)][i%3], true, "pedra")
			caixa(carro, Vector3(-0.2,1.65,0), Vector3(2.2,0.8,1.8), Color(0.16,0.2,0.28), false)
			for sx in [-1.5,1.5]:
				for sz in [-0.95,0.95]:
					var roda = cilindro(carro, Vector3(sx,0.42,sz), 0.42, 0.3, Color(0.1,0.1,0.12))
					roda.rotation_degrees.x = 90

func criar_detalhes_historia():
	# detalhe que conta historia (32), tudo original
	var fog = Spatial.new(); fog.translation = Vector3(-96,0,38); add_child(fog)
	for i in range(6):
		var ang = i * TAU / 6.0
		esfera(fog, Vector3(cos(ang)*1.1,0.25,sin(ang)*1.1), 0.38, Color(0.5,0.5,0.55))
	cilindro(fog, Vector3(0,0.18,0), 0.7, 0.3, Color(0.16,0.14,0.13))
	placa(self, Vector3(-96,2.2,38), "nao alimente as capivaras", Color(1,0.92,0.6), 40)
	# barco encalhado perto do porto
	var barco = Spatial.new(); barco.translation = Vector3(178,0.4,58); barco.rotation_degrees = Vector3(6,38,9); add_child(barco)
	caixa_tex(barco, Vector3(0,0.7,0), Vector3(9,1.5,3.2), "tabua", true)
	caixa(barco, Vector3(4.6,1.1,0), Vector3(1.6,1.8,2.2), Color(0.6,0.42,0.24), false)
	cilindro(barco, Vector3(0,3.6,0), 0.16, 5.5, Color(0.45,0.3,0.16))
	placa(self, Vector3(178,4.6,58), "S.S. ZIM (encalhou)", Color(0.85,0.95,1), 40)
	placa(self, Vector3(20,3.4,-8), "ZIM!", COR_LIMA, 96) # grafite da marca
	placa(self, Vector3(-30,2.6,-96), "quem cair aqui paga o lanche", Color(1,0.85,0.7), 36)

func criar_grama_multimesh():
	# grama em MultiMesh: centenas de tufos, 1 desenho so (77); so Medio/Alto
	grama_multimesh = MultiMeshInstance.new()
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.color_format = MultiMesh.COLOR_8BIT
	var cone = CylinderMesh.new()
	cone.top_radius = 0.02; cone.bottom_radius = 0.3; cone.height = 0.75; cone.radial_segments = 5
	mm.mesh = cone
	mm.instance_count = 500
	for i in range(500):
		var pos = Vector3(rand_range(-200,200), 0.35, rand_range(-200,200))
		var esc = rand_range(0.8,1.5)
		var base = Basis(Vector3.UP, rand_range(0,TAU)).scaled(Vector3(esc,esc,esc))
		mm.set_instance_transform(i, Transform(base, pos))
		mm.set_instance_color(i, Color(0.22,0.62,0.26).lightened(rand_range(0,0.18)))
	grama_multimesh.multimesh = mm
	grama_multimesh.material_override = mat(Color(1,1,1))
	add_child(grama_multimesh)

func criar_casa(lugar, cor, indice = 0):
	# casa com interior simples, 3 plantas reutilizaveis (ideias 7 e 33)
	var casa = Spatial.new()
	casa.translation = Vector3(lugar.x, 0, lugar.y)
	casa.rotation_degrees.y = float(indice * 47 % 360)
	add_child(casa)
	var planta = indice % 3
	caixa_tex(casa, Vector3(0,0.12,0), Vector3(11,0.25,9), "tabua", true) # piso
	# paredes com vao de porta (frente) e janelas para pular
	caixa(casa, Vector3(-3.6,2.1,4.4), Vector3(3.8,4.2,0.35), cor, true, "madeira")
	caixa(casa, Vector3(3.6,2.1,4.4), Vector3(3.8,4.2,0.35), cor, true, "madeira")
	caixa(casa, Vector3(0,3.6,4.4), Vector3(3.4,1.2,0.35), cor, true, "madeira") # verga da porta
	caixa(casa, Vector3(0,2.1,-4.4), Vector3(11,4.2,0.35), cor, true, "madeira")
	for lado in [-1,1]: # laterais com janela baixa (da para pular)
		caixa(casa, Vector3(lado*5.4,0.55,0), Vector3(0.35,1.1,9), cor, true, "madeira")
		caixa(casa, Vector3(lado*5.4,3.35,0), Vector3(0.35,1.7,9), cor, true, "madeira")
		caixa(casa, Vector3(lado*5.4,2.1,-3.1), Vector3(0.35,1.5,2.8), cor, true, "madeira")
		caixa(casa, Vector3(lado*5.4,2.1,3.1), Vector3(0.35,1.5,2.8), cor, true, "madeira")
		caixa(casa, Vector3(lado*5.45,2.1,0), Vector3(0.1,1.5,3.4), Color(0.65,0.88,1,0.55), false)
	# porta que abre quando alguem chega perto
	var porta = Spatial.new(); porta.translation = Vector3(-1.55,0,4.4); casa.add_child(porta)
	caixa_tex(porta, Vector3(0.8,1.5,0), Vector3(1.6,3.0,0.14), "tabua", false)
	portas.append({"no": porta, "casa": casa, "aberta": 0.0})
	# telhado em grupo proprio: some quando o jogador esta dentro (7)
	var telhado = Spatial.new(); casa.add_child(telhado)
	var t1 = caixa_tex(telhado, Vector3(-2.9,5.2,0), Vector3(7.2,0.35,10.4), "telhado", false)
	t1.rotation_degrees.z = 28
	var t2 = caixa_tex(telhado, Vector3(2.9,5.2,0), Vector3(7.2,0.35,10.4), "telhado", false)
	t2.rotation_degrees.z = -28
	telhados.append({"no": telhado, "casa": casa})
	# moveis bloco como cobertura, muda por planta
	if planta == 0: # quarto + sala
		caixa(casa, Vector3(-3.4,0.65,-2.6), Vector3(3.4,0.9,1.8), Color(0.35,0.55,0.9), true, "madeira") # cama
		caixa(casa, Vector3(2.8,0.75,1.6), Vector3(2.6,1.1,1.4), Color(0.62,0.44,0.26), true, "madeira") # mesa
		caixa(casa, Vector3(0.6,2.1,-1.2), Vector3(0.3,4.2,5.2), cor.darkened(0.12), true, "madeira") # divisoria
	elif planta == 1: # cozinha + caixas
		caixa(casa, Vector3(-3.8,0.85,-3.4), Vector3(3.2,1.5,1.4), Color(0.85,0.85,0.88), true, "pedra")
		caixa(casa, Vector3(3.6,0.8,-2.4), Vector3(1.7,1.6,1.7), Color(0.7,0.52,0.3), true, "madeira")
		caixa(casa, Vector3(3.6,2.3,-2.4), Vector3(1.4,1.4,1.4), Color(0.76,0.58,0.34), true, "madeira")
		caixa(casa, Vector3(0,0.7,2.2), Vector3(3.0,1.0,1.2), Color(0.5,0.36,0.2), true, "madeira")
	else: # sala aberta com sofa e estante
		caixa(casa, Vector3(-2.6,0.7,-2.8), Vector3(4.2,1.2,1.6), Color(0.62,0.3,0.72), true, "madeira")
		caixa(casa, Vector3(4.4,1.5,0.8), Vector3(1.0,3.0,4.4), Color(0.55,0.38,0.22), true, "madeira")
		caixa(casa, Vector3(1.4,0.55,1.8), Vector3(2.2,0.9,1.2), Color(0.66,0.48,0.3), true, "madeira")
	# caixas do lado de fora para subir no telhado (27)
	caixa(casa, Vector3(6.8,0.8,-3.4), Vector3(1.8,1.6,1.8), Color(0.7,0.52,0.3), true, "madeira")
	caixa(casa, Vector3(6.8,2.3,-3.4), Vector3(1.5,1.4,1.5), Color(0.76,0.58,0.34), true, "madeira")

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
	# guarda-chuva colorido da queda inicial (26)
	guarda_chuva = Spatial.new()
	guarda_chuva.translation = Vector3(0, 2.5, 0)
	jogador.add_child(guarda_chuva)
	var copa = cilindro(guarda_chuva, Vector3.ZERO, 1.7, 0.35, COR_CORAL)
	copa.scale = Vector3(1, 1, 1)
	cilindro(guarda_chuva, Vector3(0,-0.8,0), 0.05, 1.7, Color(0.2,0.2,0.24))
	guarda_chuva.visible = false
	camera = Camera.new()
	camera.far = 260
	camera.fov = 70
	add_child(camera)

func criar_bots():
	# nomes brasileiros originais + personalidade que combina com a cor (37/38)
	var nomes = ["LunaDoMorro","SeuZeOficial","BiaSemFreio","RafaDaLaje","MiaCapivara",
		"EnzoPeDePano","ValenDoFarol","TheoSemMedo","GaelDaMata","AliceNoLoot",
		"DaviPeQuente","SofiaDoPorto","MiguelZica","LauraDaZona","ArthurBolado",
		"HelenaFirme","BetoDaPedreira","MariaFumaca","HeitorLigeiro"]
	var personalidades = ["agressivo","medroso","cacador","lootador"]
	var cores = [COR_CORAL, Color(0.2,0.45,0.95), Color(0.95,0.75,0.15),
		Color(0.65,0.3,0.9), Color(0.95,0.45,0.1), Color(0.1,0.8,0.8)]
	for i in range(nomes.size()):
		var pers = personalidades[i % personalidades.size()]
		var bot = pessoa(cores[i % cores.size()], Color(0.2, 0.2, 0.24))
		# arminha visivel na mao do bot
		var arma_bot = caixa(bot, Vector3(0.48,0.28,0.5), Vector3(0.12,0.16,0.8), Color(0.13,0.13,0.16), false)
		arma_bot.name = "ArmaBot"
		# nasce perto de um lugar nomeado, pesado pela qualidade do loot
		var lug = lugares[randi() % lugares.size()]
		bot.translation = Vector3(lug["pos"].x + rand_range(-24,24), 1.15, lug["pos"].y + rand_range(-24,24))
		bot.translation.x = clamp(bot.translation.x, -195, 195)
		bot.translation.z = clamp(bot.translation.z, -195, 195)
		bot.set_meta("bot", i)
		add_child(bot)
		bots.append({"corpo": bot, "nome": nomes[i], "vida": 100.0, "vivo": true,
			"cor": cores[i % cores.size()], "flash": 0.0, "personalidade": pers,
			"estado": "lootear", "alvo": bot.translation, "troca": rand_range(2,6),
			"pensar": float(i % 10) * 0.03, # pensar em turnos (42)
			"reacao": 0.0, "viu_jogador": false, "ultima_pos": Vector3.ZERO, "perdeu_tempo": 0.0,
			"erro_mira": 3.2, "rajada": 0, "pausa_tiro": 0.0, "tiro_timer": 0.0,
			"alvo_bot": -1, "cura_timer": 0.0, "vel_y": 0.0, "arma_id": ["piu","ligeirinha","zim1"][i % 3],
			"raridade": 0, "escudo_bot": 0.0, "granadas_bot": 1, "agacha_tempo": 0.0, "pimenta": 0.0, "lento_ate": 0.0,
			"comando": {"mover": Vector3.ZERO, "atirar": false}, "buggy_bot": null, "atropelo_ate": 0.0})

func params_dificuldade():
	# dificuldade transparente: muda atraso/erro/rajada, nunca vida escondida (41)
	if dificuldade == 0:
		return {"reacao": [0.5,0.85], "erro": 4.2, "rajada": [2,4], "pausa": [0.9,1.5], "dano": [2.0,5.0], "acerto": 0.34}
	elif dificuldade == 2:
		return {"reacao": [0.2,0.38], "erro": 2.0, "rajada": [5,8], "pausa": [0.45,0.8], "dano": [4.0,9.0], "acerto": 0.62}
	return {"reacao": [0.3,0.6], "erro": 3.2, "rajada": [3,6], "pausa": [0.65,1.1], "dano": [3.0,7.0], "acerto": 0.48}

func criar_item(tipo, pos, dados = {}):
	var no = Spatial.new()
	no.translation = pos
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
	elif tipo == "caixa": # caixa do eliminado (23)
		caixa_tex(no, Vector3.ZERO, Vector3(1.0,0.7,1.0), "tabua", false)
		caixa(no, Vector3(0,0.42,0), Vector3(1.06,0.14,1.06), COR_LIMA, false)
	else:
		caixa(no, Vector3.ZERO, Vector3(0.7, 0.45, 0.5), Color(0.25, 0.45, 0.2), false)
	# visuais E4: cada item novo tem desenho proprio, sem copiar ninguem
	if tipo == "acessorio":
		caixa(no, Vector3.ZERO, Vector3(0.55,0.35,0.55), Color(0.95,0.75,0.2), false)
		cilindro(no, Vector3(0,0.35,0), 0.14, 0.4, Color(0.15,0.15,0.18))
	elif tipo == "granada":
		esfera(no, Vector3.ZERO, 0.34, {"explosiva":Color(0.3,0.55,0.25),"fumaca":COR_ROXO,"pimenta":Color(0.95,0.25,0.15),"gosma":Color(0.4,0.95,0.35)}.get(dados.get("granada","explosiva"), Color(0.3,0.55,0.25)))
		caixa(no, Vector3(0,0.38,0), Vector3(0.16,0.22,0.16), Color(0.8,0.8,0.85), false)
	elif tipo in ["bandagem","kit"]:
		caixa(no, Vector3.ZERO, Vector3(0.75,0.5,0.75), Color(0.95,0.95,0.95), false)
		caixa(no, Vector3(0,0.27,0), Vector3(0.55,0.05,0.18), Color(0.9,0.1,0.1), false)
		caixa(no, Vector3(0,0.28,0), Vector3(0.18,0.05,0.55), Color(0.9,0.1,0.1), false)
		if tipo == "kit":
			caixa(no, Vector3(0,-0.1,0), Vector3(0.85,0.18,0.85), Color(0.9,0.25,0.2), false)
	elif tipo in ["suco","escudo_cheio"]:
		cilindro(no, Vector3.ZERO, 0.3, 0.85, Color(0.2,0.65,1) if tipo=="suco" else Color(0.15,0.4,1))
		esfera(no, Vector3(0,0.55,0), 0.2, Color(0.75,0.92,1))
	elif tipo == "mola":
		cilindro(no, Vector3(0,-0.2,0), 0.62, 0.22, COR_CORAL)
		cilindro(no, Vector3(0,0.15,0), 0.45, 0.5, Color(0.85,0.85,0.9))
		cilindro(no, Vector3(0,0.5,0), 0.62, 0.22, COR_LIMA)
	elif tipo == "skate":
		caixa(no, Vector3.ZERO, Vector3(1.5,0.12,0.5), Color(0.75,0.5,0.28), false)
		for sx in [-0.5,0.5]:
			var roda = cilindro(no, Vector3(sx,-0.22,0), 0.17, 0.42, Color(0.12,0.12,0.14))
			roda.rotation_degrees.x = 90
	elif tipo == "arma" and dados.has("arma"):
		# cor da arma + detalhe da raridade no corpo do item (43/44)
		caixa(no, Vector3(0,0.2,0), Vector3(0.7,0.1,0.36), ARMAS[dados["arma"]]["cor"], false)
		caixa(no, Vector3(-0.45,0.2,0), Vector3(0.22,0.22,0.4), RARIDADES[dados.get("raridade",0)]["cor"], false)
	var anel = MeshInstance.new()
	var am = CylinderMesh.new()
	am.top_radius = 0.85; am.bottom_radius = 0.85; am.height = 0.05; am.radial_segments = 18
	anel.mesh = am
	var anel_mat = SpatialMaterial.new()
	var cor_anel = COR_CORAL
	if tipo == "arma":
		cor_anel = RARIDADES[dados.get("raridade",0)]["cor"]
	elif tipo in ["bandagem","kit"]:
		cor_anel = Color(0.95,0.4,0.4)
	elif tipo in ["suco","escudo_cheio"]:
		cor_anel = Color(0.3,0.7,1)
	anel_mat.albedo_color = Color(cor_anel.r, cor_anel.g, cor_anel.b, 0.45)
	anel_mat.flags_transparent = true; anel_mat.flags_unshaded = true
	anel.material_override = anel_mat
	anel.translation = Vector3(0, -0.48, 0)
	no.add_child(anel)
	itens.append({"no": no, "tipo": tipo, "dados": dados, "pego": false, "voando": 0.0, "base_y": pos.y})

func arma_aleatoria(qualidade):
	if modo_partida == "escopeta":
		return {"arma":"trovao", "raridade":2}
	if modo_partida == "arco":
		return {"arma":"arco", "raridade":2}
	# lugar rico = arma melhor e raridade maior; Lenda ZIM so caixa/drop/farol (44)
	var ids = ["piu","ligeirinha","zim1","trovao","olho","arco"]
	var pesos = {1:[5,3,2,1,0,2], 2:[3,4,4,2,1,2], 3:[1,3,5,3,3,1]}
	var lista = pesos.get(qualidade, pesos[2])
	var soma = 0
	for w in lista: soma += w
	var sorteio = randi() % soma
	var id = "piu"
	for i in range(ids.size()):
		sorteio -= lista[i]
		if sorteio < 0:
			id = ids[i]; break
	var r = randf()
	var raridade = 0
	if qualidade == 1:
		raridade = 1 if r > 0.82 else 0
	elif qualidade == 2:
		raridade = 2 if r > 0.9 else (1 if r > 0.55 else 0)
	else:
		raridade = 4 if r > 0.96 else (3 if r > 0.8 else (2 if r > 0.45 else 1))
	return {"arma": id, "raridade": raridade}

func criar_loot():
	# loot proporcional ao risco (6/25) + conteudo E4 espalhado com sentido
	var tabelas = {1: ["bandagem","municao","suco","bandagem","granada"],
		2: ["arma","municao","bandagem","suco","acessorio","granada"],
		3: ["arma","escudo_cheio","arma","kit","acessorio","granada"]}
	for lug in lugares:
		var qtd = 6 + lug["qualidade"] * 4
		for i in range(qtd):
			var tipos = tabelas[lug["qualidade"]]
			var tipo = tipos[randi() % tipos.size()]
			var pos = Vector3(lug["pos"].x + rand_range(-26,26), 0.55, lug["pos"].y + rand_range(-26,26))
			criar_item_loot(tipo, pos, lug["qualidade"])
	for i in range(18):
		criar_item_loot(["arma","municao","bandagem","suco","granada","acessorio"][i % 6],
			Vector3(rand_range(-185,185), 0.55, rand_range(-185,185)), 2)
	for i in range(casas_pos.size()):
		criar_item_loot(["arma","bandagem","suco","municao"][i % 4],
			Vector3(casas_pos[i].x + rand_range(-2,2), 0.8, casas_pos[i].y + rand_range(-2,2)), 2)
	# itens de movimento em pontos que fazem sentido (48)
	criar_item("mola", Vector3(8, 0.55, -34))
	criar_item("mola", Vector3(-44, 0.55, 44))
	criar_item("skate", Vector3(96, 0.55, 70))
	criar_item("skate", Vector3(-70, 0.55, -88))
	# baus nos lugares ricos: tampa gira e sai luz (22)
	for lug in lugares:
		if lug["qualidade"] < 2: continue
		var bau = Spatial.new()
		bau.translation = Vector3(lug["pos"].x + rand_range(-8,8), 0, lug["pos"].y + rand_range(-8,8))
		bau.rotation_degrees.y = rand_range(0,360)
		add_child(bau)
		caixa_tex(bau, Vector3(0,0.5,0), Vector3(1.7,1.0,1.15), "tabua", true)
		caixa(bau, Vector3(0,0.5,0.6), Vector3(0.35,0.45,0.1), Color(0.95,0.8,0.25), false)
		var tampa = Spatial.new(); tampa.translation = Vector3(0,1.0,-0.55); bau.add_child(tampa)
		caixa_tex(tampa, Vector3(0,0.22,0.55), Vector3(1.7,0.45,1.15), "tabua", false)
		var luz = esfera(bau, Vector3(0,1.25,0), 0.5, Color(1,0.9,0.4))
		luz.material_override = mat_brilho(Color(1,0.9,0.4))
		luz.visible = false
		baus.append({"no": bau, "tampa": tampa, "luz": luz, "aberto": false, "anim": 0.0})

func criar_item_loot(tipo, pos, qualidade):
	if tipo == "arma":
		criar_item("arma", pos, arma_aleatoria(qualidade))
	elif tipo == "acessorio":
		var ids = ACESSORIOS.keys()
		criar_item("acessorio", pos, {"acessorio": ids[randi() % ids.size()]})
	elif tipo == "granada":
		var ids = GRANADAS.keys()
		criar_item("granada", pos, {"granada": ids[randi() % ids.size()]})
	elif tipo == "municao":
		var ids = MUNICOES.keys()
		criar_item("municao", pos, {"municao": ids[randi() % ids.size()]})
	else:
		criar_item(tipo, pos)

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
	sons["zim"] = som_tom(0.42, 150, 62, 0.95, 2) # exagero-assinatura: "ZIM!" grave (100)
	sons["bau"] = som_notas([392, 587, 784], 0.1, 0.5)
	sons["top5"] = som_notas([330, 330, 494], 0.13, 0.55)
	sons["queda"] = som_ruido(0.5, 0.3)
	sons["porta"] = som_tom(0.16, 190, 130, 0.3, 2)
	# sons E4 sintetizados (sem arquivo externo)
	sons["recarga1"] = som_ruido(0.07, 0.4, 0.3, 140.0)
	sons["recarga2"] = som_ruido(0.07, 0.5, 0.4, 110.0)
	sons["explosao"] = som_ruido(0.65, 1.0, 1.0, 55.0)
	sons["apito_granada"] = som_tom(0.5, 1500, 900, 0.35)
	sons["fumaca"] = som_ruido(0.8, 0.35)
	sons["tosse"] = som_ruido(0.22, 0.55, 0.5, 180.0)
	sons["gosma"] = som_tom(0.4, 240, 70, 0.6, 2)
	sons["respingo"] = som_ruido(0.16, 0.45)
	sons["sino"] = som_notas([880, 880, 660], 0.35, 0.55)
	sons["drop"] = som_notas([523, 659, 784], 0.13, 0.5)
	sons["mola"] = som_tom(0.3, 180, 720, 0.55)
	sons["skate"] = som_ruido(0.22, 0.3, 0.25, 90.0)
	sons["cura"] = som_tom(0.35, 520, 780, 0.3)
	sons["suco"] = som_tom(0.3, 380, 620, 0.35)
	sons["arco"] = som_tom(0.18, 900, 300, 0.35, 2)
	sons["escopeta"] = som_ruido(0.32, 1.0, 1.0, 65.0)
	sons["rifle"] = som_ruido(0.4, 1.0, 0.9, 75.0)
	# voz robotica do anuncio (74): silabas formantes sintetizadas, sem TTS externo
	sons["buzina"] = som_notas([392, 392], 0.14, 0.55)
	sons["zumbi"] = som_tom(0.55, 130, 70, 0.5, 2)
	sons["onda"] = som_notas([262, 262, 392], 0.16, 0.55)
	sons["motor"] = som_tom(0.5, 72, 72, 0.5, 2)
	sons["motor"].loop_mode = AudioStreamSample.LOOP_FORWARD
	sons["motor"].loop_begin = 0
	sons["motor"].loop_end = int(0.5 * 22050)
	sons["voz"] = som_notas([210, 300, 240, 340, 260, 310], 0.11, 0.42)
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

func tocar_distancia(nome, pos, tom_base = 1.0):
	# mixagem por importancia (73): perto alto, longe abafado e mais grave
	var dist = jogador.translation.distance_to(pos) if jogador else 0.0
	var volume = clamp(-4.0 - dist * 0.32, -34.0, -2.0)
	var tom = tom_base * clamp(1.05 - dist * 0.004, 0.72, 1.05)
	tocar(nome, volume, tom)

# ---------- interface ----------
func fonte_jogo(tamanho):
	# fonte propria com cara de jogo (ideia 66): Lilita One, licenca OFL,
	# arquivo em fontes/ com a licenca junto (ver CREDITOS no README)
	if fonte_titulo_dados == null:
		fonte_titulo_dados = DynamicFontData.new()
		fonte_titulo_dados.font_path = "res://fontes/LilitaOne-Regular.ttf"
	var fonte = DynamicFont.new()
	fonte.font_data = fonte_titulo_dados
	fonte.size = tamanho
	return fonte

func rotulo(pai, texto, pos, tamanho = 22, cor = COR_TEXTO, contorno = false):
	var l = Label.new()
	l.text = texto
	l.rect_position = pos
	l.add_color_override("font_color", cor)
	l.add_font_override("font", fonte_jogo(tamanho))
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
	b.add_font_override("font", fonte_jogo(27))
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
	b_jogar.connect("pressed", self, "comecar_normal")
	rotulo_grafico = rotulo(menu, "", Vector2(64, 382), 23, COR_TEXTO, true)
	var b_baixo = botao(menu, "Baixo", Vector2(64, 416), Vector2(150, 54))
	var b_medio = botao(menu, "Medio", Vector2(228, 416), Vector2(150, 54))
	var b_alto = botao(menu, "Alto", Vector2(392, 416), Vector2(150, 54))
	b_baixo.connect("pressed", self, "mudar_qualidade", [0])
	b_medio.connect("pressed", self, "mudar_qualidade", [1])
	b_alto.connect("pressed", self, "mudar_qualidade", [2])
	# lobby que e o jogo (10): Zins/nivel visiveis + loja/trilha/missoes/perfil
	var icone_moeda = Icone.new("moeda")
	icone_moeda.rect_position = Vector2(64, 478)
	icone_moeda.rect_size = Vector2(34, 34)
	menu.add_child(icone_moeda)
	rotulo_lobby_info = rotulo(menu, "", Vector2(106, 478), 24, Color(1, 0.88, 0.4), true)
	var b_loja = botao(menu, "LOJA", Vector2(64, 520), Vector2(128, 54))
	var b_trilha = botao(menu, "TRILHA ZIM", Vector2(202, 520), Vector2(168, 54))
	var b_missoes = botao(menu, "MISSOES", Vector2(380, 520), Vector2(150, 54))
	var b_perfil = botao(menu, "PERFIL", Vector2(540, 520), Vector2(128, 54))
	b_loja.connect("pressed", self, "abrir_painel_e5", ["loja"])
	b_trilha.connect("pressed", self, "abrir_painel_e5", ["trilha"])
	b_missoes.connect("pressed", self, "abrir_painel_e5", ["missoes"])
	b_perfil.connect("pressed", self, "abrir_painel_e5", ["perfil"])
	rotulo(menu, "WASD anda - Mouse olha - Botao direito mira - Clique atira - B emotes", Vector2(64, 578), 17, Color(0.8,0.88,0.98), true)
	var b_tutorial = botao(menu, "TUTORIAL", Vector2(262, 592), Vector2(220, 52))
	b_tutorial.connect("pressed", self, "comecar_especial", ["tutorial"])
	var b_treino_tiro = botao(menu, "TREINO DE TIRO", Vector2(498, 592), Vector2(260, 52))
	b_treino_tiro.connect("pressed", self, "comecar_especial", ["treino"])
	# dificuldade escolhivel e transparente (41)
	rotulo_dificuldade = rotulo(menu, "", Vector2(700, 64), 24, COR_TEXTO, true)
	var b_treino = botao(menu, "Treino", Vector2(700, 100), Vector2(150, 52))
	var b_normal = botao(menu, "Normal", Vector2(864, 100), Vector2(150, 52))
	var b_lenda = botao(menu, "Lenda", Vector2(1028, 100), Vector2(150, 52))
	b_treino.connect("pressed", self, "mudar_dificuldade", [0])
	b_normal.connect("pressed", self, "mudar_dificuldade", [1])
	b_lenda.connect("pressed", self, "mudar_dificuldade", [2])
	rotulo(menu, "Muda atraso e erro da mira dos bots. Vida deles nao muda escondida.", Vector2(700, 160), 16, Color(0.85,0.92,1), true)
	# controles do seu jeito + tela confortavel (83/84)
	rotulo(menu, "CONTROLES E CONFORTO", Vector2(700, 196), 24, COR_LIMA, true)
	var opcoes = [["sens", "Sensibilidade do mouse"], ["inverter", "Inverter eixo Y"],
		["mira", "Mira: segurar/alternar"], ["tremida", "Reduzir tremida e flash"],
		["hud", "Tamanho do HUD"], ["cormira", "Cor da mira"]]
	for i in range(opcoes.size()):
		var y = 234 + i * 58
		rotulo(menu, opcoes[i][1], Vector2(700, y + 10), 19, COR_TEXTO, true)
		var b = botao(menu, "", Vector2(1010, y), Vector2(168, 48))
		b.connect("pressed", self, "alternar_config", [opcoes[i][0]])
		botoes_config[opcoes[i][0]] = b
	for extra in [["legenda", "Legenda de sons"], ["toque", "Botoes de toque"]]:
		var y2 = 234 + opcoes.size() * 58
		rotulo(menu, extra[1], Vector2(700, y2 + 10), 19, COR_TEXTO, true)
		var be = botao(menu, "", Vector2(1010, y2), Vector2(168, 48))
		be.connect("pressed", self, "alternar_config", [extra[0]])
		botoes_config[extra[0]] = be
		opcoes.append(extra)
	var b_modos = botao(menu, "MODOS", Vector2(262, 640), Vector2(220, 52), COR_ROXO)
	b_modos.connect("pressed", self, "abrir_painel_e5", ["modos"])
	var b_rede = botao(menu, "REDE LAN", Vector2(498, 640), Vector2(220, 52), COR_CORAL)
	b_rede.connect("pressed", self, "abrir_painel_rede")
	rotulo_evento = rotulo(menu, "", Vector2(734, 650), 19, Color(1, 0.88, 0.4), true)
	var b_sair = botao(menu, "Sair", Vector2(64, 592), Vector2(180, 52))
	b_sair.connect("pressed", self, "sair")
	botoes_menu = [b_jogar, b_baixo, b_medio, b_alto, b_sair, b_treino, b_normal, b_lenda, b_tutorial, b_treino_tiro,
		b_loja, b_trilha, b_missoes, b_perfil, b_modos, b_rede]
	criar_painel_e5(camada)
	criar_painel_rede(camada)
	criar_roda_emotes(camada)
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
	for lug in lugares:
		minimapa.pois.append([lug["pos"], lug["cor"]])
	hud.add_child(minimapa)
	ancorar(minimapa, 1, 0, 1, 0, -174, 16, -20, 170)
	# vida e escudo embaixo-esquerda, com icones desenhados (69)
	var icone_coracao = Icone.new("coracao")
	icone_coracao.rect_size = Vector2(30, 30)
	hud.add_child(icone_coracao)
	ancorar(icone_coracao, 0, 1, 0, 1, 366, -70, 396, -40)
	var icone_escudo = Icone.new("escudo")
	icone_escudo.rect_size = Vector2(28, 28)
	hud.add_child(icone_escudo)
	ancorar(icone_escudo, 0, 1, 0, 1, 400, -69, 428, -41)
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
	rotulo_lugar = rotulo(hud, "", Vector2.ZERO, 34, COR_LIMA, true)
	ancorar(rotulo_lugar, 0.5, 0, 0.5, 0, -320, 128, 320, 176)
	rotulo_lugar.align = Label.ALIGN_CENTER
	rotulo_coleta = rotulo(hud, "", Vector2.ZERO, 30, Color(1, 0.92, 0.45), true)
	ancorar(rotulo_coleta, 0.5, 1, 0.5, 1, -360, -190, 360, -146)
	rotulo_coleta.align = Label.ALIGN_CENTER
	rotulo_debug = rotulo(hud, "", Vector2(24, 210), 18, Color(0.6, 1, 0.7), true)
	rotulo_debug.visible = false
	rotulo_arma = rotulo(hud, "", Vector2.ZERO, 24, COR_TEXTO, true)
	ancorar(rotulo_arma, 1, 1, 1, 1, -430, -140, -24, -104)
	rotulo_arma.align = Label.ALIGN_RIGHT
	rotulo_inventario = rotulo(hud, "", Vector2.ZERO, 18, Color(0.88,0.94,1), true)
	ancorar(rotulo_inventario, 1, 1, 1, 1, -560, -36, -24, -8)
	rotulo_inventario.align = Label.ALIGN_RIGHT
	rotulo_anuncio = rotulo(hud, "", Vector2.ZERO, 30, Color(1,0.92,0.45), true)
	ancorar(rotulo_anuncio, 0.5, 0, 0.5, 0, -420, 178, 420, 222)
	rotulo_anuncio.align = Label.ALIGN_CENTER
	rotulo_legenda = rotulo(hud, "", Vector2.ZERO, 21, Color(0.8,0.95,1), true)
	ancorar(rotulo_legenda, 0.5, 1, 0.5, 1, -420, -150, 420, -118)
	rotulo_legenda.align = Label.ALIGN_CENTER
	rotulo_objetivo = rotulo(hud, "", Vector2.ZERO, 25, COR_LIMA, true)
	ancorar(rotulo_objetivo, 0.5, 0, 0.5, 0, -460, 224, 460, 266)
	rotulo_objetivo.align = Label.ALIGN_CENTER
	barra_uso_fundo = ColorRect.new()
	barra_uso_fundo.color = Color(0.05,0.08,0.1,0.8)
	barra_uso_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(barra_uso_fundo)
	ancorar(barra_uso_fundo, 0.5, 1, 0.5, 1, -130, -252, 130, -228)
	barra_uso = ColorRect.new()
	barra_uso.color = COR_LIMA
	barra_uso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(barra_uso)
	ancorar(barra_uso, 0.5, 1, 0.5, 1, -128, -250, -128, -230)
	barra_uso_fundo.visible = false
	barra_uso.visible = false
	pimenta_tela = ColorRect.new()
	pimenta_tela.color = Color(0.95,0.25,0.1,0)
	pimenta_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(pimenta_tela)
	pimenta_tela.set_anchors_preset(Control.PRESET_WIDE)
	criar_toque_ui(camada)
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
	ancorar(rotulo_fim_detalhe, 0.5, 0, 0.5, 0, -340, 262, 340, 336)
	rotulo_fim_detalhe.align = Label.ALIGN_CENTER
	# conta animada de Zins/XP da partida (51)
	var icone_moeda_fim = Icone.new("moeda")
	icone_moeda_fim.rect_size = Vector2(36, 36)
	fim.add_child(icone_moeda_fim)
	ancorar(icone_moeda_fim, 0.5, 0, 0.5, 0, -196, 338, -160, 374)
	rotulo_fim_recompensa = rotulo(fim, "", Vector2.ZERO, 28, Color(1, 0.88, 0.4), true)
	ancorar(rotulo_fim_recompensa, 0.5, 0, 0.5, 0, -150, 338, 340, 380)
	rotulo_fim_recompensa.align = Label.ALIGN_LEFT
	var b_de_novo = botao(fim, "JOGAR DE NOVO", Vector2.ZERO, Vector2(360, 84), COR_LIMA, COR_ROXO_ESCURO)
	ancorar(b_de_novo, 0.5, 0, 0.5, 0, -180, 386, 180, 470)
	b_de_novo.connect("pressed", self, "reiniciar")
	var b_menu = botao(fim, "Voltar ao menu", Vector2.ZERO, Vector2(280, 58))
	ancorar(b_menu, 0.5, 0, 0.5, 0, -140, 492, 140, 550)
	b_menu.connect("pressed", self, "reiniciar")
	fim.visible = false

func mostrar_menu():
	jogando = false
	if tela_dividida_no:
		tela_dividida_no.visible = false
	if rotulo_p2:
		rotulo_p2.visible = false
	if jogador2:
		jogador2.visible = false
	menu.visible = true
	hud.visible = false
	if painel_e5:
		painel_e5.visible = false
	if roda_emotes:
		roda_emotes.visible = false
	salvar_progresso()
	atualizar_lobby_info()
	atualizar_toque_ui()
	menu_tempo = 0.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	atualizar_rotulo_grafico()
	atualizar_rotulos_config()
	aplicar_conforto()
	if rotulo_evento:
		rotulo_evento.text = ("Evento de hoje: " + evento_atual["nome"]) if not evento_atual.empty() else ""

func comecar():
	menu.visible = false
	if painel_e5:
		painel_e5.visible = false
	hud.visible = true
	jogando = true
	recompensa_dada = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	tocar("pegar", -6)
	if not modo_teste:
		# queda inicial: 4 pontos possiveis, guarda-chuva aberto, WASD guia (26)
		var pontos = [Vector2(-90,-40), Vector2(90,-80), Vector2(-70,110), Vector2(110,80)]
		var ponto = pontos[randi() % pontos.size()]
		var desvio = Vector2(rand_range(-18,18), rand_range(-18,18))
		if modo_partida == "desafio":
			var rng_q = RandomNumberGenerator.new()
			rng_q.seed = semente_desafio
			ponto = pontos[rng_q.randi() % pontos.size()]
			desvio = Vector2(rng_q.randf_range(-18,18), rng_q.randf_range(-18,18))
		jogador.translation = Vector3(ponto.x + desvio.x, 46, ponto.y + desvio.y)
		caindo = true
		velocidade_queda = -3.0
		guarda_chuva.visible = true
		tocar("queda", -12)
		mostrar_msg("Caindo! Use WASD para guiar o guarda-chuva.")
	else:
		mostrar_msg("Boa sorte, amigo! Pegue uma arma e fique na zona.")
	adicionar_feed("A partida comecou: 20 na ilha! Dificuldade " + nomes_dificuldade[dificuldade], COR_LIMA)
	if modo_especial == "":
		anunciar("Bem-vindo a Ilha Final!")

func sair():
	get_tree().quit()

func reiniciar():
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func mudar_qualidade(q):
	qualidade = q
	aplicar_qualidade()
	salvar_config()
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
	if grama_multimesh:
		grama_multimesh.visible = qualidade > 0

func salvar_config():
	var cfg = ConfigFile.new()
	cfg.set_value("graficos", "qualidade", qualidade)
	cfg.set_value("jogo", "dificuldade", dificuldade)
	cfg.set_value("controles", "sens", sens_mult)
	cfg.set_value("controles", "inverter_y", inverter_y)
	cfg.set_value("controles", "mira_alternar", mira_alternar)
	cfg.set_value("conforto", "reduzir_tremida", reduzir_tremida)
	cfg.set_value("conforto", "hud_escala", hud_escala)
	cfg.set_value("conforto", "cor_mira", indice_cor_mira)
	cfg.set_value("conforto", "legendas", legendas_ligadas)
	cfg.set_value("controles", "toque", toque_modo)
	cfg.save("user://zim_royale.cfg")

func carregar_config():
	var cfg = ConfigFile.new()
	if cfg.load("user://zim_royale.cfg") == OK:
		qualidade = int(cfg.get_value("graficos", "qualidade", 0))
		dificuldade = int(cfg.get_value("jogo", "dificuldade", 1))
		sens_mult = float(cfg.get_value("controles", "sens", 1.0))
		inverter_y = bool(cfg.get_value("controles", "inverter_y", false))
		mira_alternar = bool(cfg.get_value("controles", "mira_alternar", false))
		reduzir_tremida = bool(cfg.get_value("conforto", "reduzir_tremida", false))
		hud_escala = float(cfg.get_value("conforto", "hud_escala", 1.0))
		indice_cor_mira = int(cfg.get_value("conforto", "cor_mira", 0))
		legendas_ligadas = bool(cfg.get_value("conforto", "legendas", true))
		toque_modo = int(cfg.get_value("controles", "toque", 0))

func mudar_dificuldade(d):
	dificuldade = d
	salvar_config()
	atualizar_rotulos_config()
	tocar("clique", -8)

func alternar_config(chave):
	if chave == "sens":
		sens_mult = 0.7 if sens_mult >= 1.35 else sens_mult + 0.3
	elif chave == "inverter":
		inverter_y = not inverter_y
	elif chave == "mira":
		mira_alternar = not mira_alternar
	elif chave == "tremida":
		reduzir_tremida = not reduzir_tremida
	elif chave == "hud":
		hud_escala = 0.85 if hud_escala >= 1.2 else hud_escala + 0.15
		aplicar_conforto()
	elif chave == "legenda":
		legendas_ligadas = not legendas_ligadas
	elif chave == "toque":
		toque_modo = (toque_modo + 1) % 3
		atualizar_toque_ui()
	elif chave == "cormira":
		indice_cor_mira = (indice_cor_mira + 1) % cores_mira.size()
		aplicar_conforto()
	salvar_config()
	atualizar_rotulos_config()
	tocar("clique", -8)

func aplicar_conforto():
	if mira_centro:
		mira_centro.color = cores_mira[indice_cor_mira]
	if hud:
		hud.rect_pivot_offset = get_viewport().get_visible_rect().size * 0.5
		hud.rect_scale = Vector2(hud_escala, hud_escala)

func atualizar_rotulos_config():
	if rotulo_dificuldade:
		rotulo_dificuldade.text = "Bots: " + nomes_dificuldade[dificuldade]
	if botoes_config.empty():
		return
	botoes_config["sens"].text = "%.1fx" % sens_mult
	botoes_config["inverter"].text = "LIGADO" if inverter_y else "desligado"
	botoes_config["mira"].text = "alternar" if mira_alternar else "segurar"
	botoes_config["tremida"].text = "reduzida" if reduzir_tremida else "normal"
	botoes_config["hud"].text = "%d%%" % int(hud_escala * 100)
	botoes_config["cormira"].text = ["verde","azul","amarela","rosa"][indice_cor_mira]
	if botoes_config.has("legenda"):
		botoes_config["legenda"].text = "LIGADA" if legendas_ligadas else "desligada"
	if botoes_config.has("toque"):
		botoes_config["toque"].text = ["auto","ligado","desligado"][toque_modo]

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

# ---------- Etapa 4: armas, itens e eventos ----------
func tamanho_pente(arma):
	var base = ARMAS[arma["id"]]["pente"] + RARIDADES[arma["raridade"]]["pente"]
	if "pente" in arma["acessorios"]:
		base = int(base * 1.6)
	return base

func sincronizar_municao():
	tem_arma = arma_atual >= 0
	municao = armas_jogador[arma_atual]["pente"] if tem_arma else 0
	arma_no.visible = tem_arma

func dar_arma(id, raridade, acessorios):
	# ate 3 armas nos slots 1/2/3 (50); a quarta troca a atual
	var nova = {"id": id, "raridade": raridade, "acessorios": acessorios.duplicate(), "pente": 0}
	nova["pente"] = tamanho_pente(nova)
	if armas_jogador.size() < 3:
		armas_jogador.append(nova)
		arma_atual = armas_jogador.size() - 1
	else:
		armas_jogador[arma_atual] = nova
	for ac in acessorios_guardados:
		if not ac in nova["acessorios"]:
			nova["acessorios"].append(ac)
	acessorios_guardados = []
	nova["pente"] = tamanho_pente(nova)
	reserva[ARMAS[id]["municao"]] += 12
	reconstruir_arma_visual()
	sincronizar_municao()
	return nova

func trocar_arma(indice):
	if indice < 0 or indice >= armas_jogador.size() or indice == arma_atual:
		return
	arma_atual = indice
	recarregando = 0.0
	usando_item = ""
	tocar("recarga1", -10, 1.3)
	reconstruir_arma_visual()
	sincronizar_municao()
	var a = armas_jogador[arma_atual]
	mostrar_msg(ARMAS[a["id"]]["nome"] + " (" + RARIDADES[a["raridade"]]["nome"] + ")")

func reconstruir_arma_visual():
	# acessorios visiveis na arma da mao (45) + cor da raridade
	for filho in arma_no.get_children():
		if filho != arma_ponta:
			filho.queue_free()
	if arma_atual < 0:
		return
	var a = armas_jogador[arma_atual]
	var def = ARMAS[a["id"]]
	var cor_rar = RARIDADES[a["raridade"]]["cor"]
	var comprimento = 0.95
	if a["id"] == "olho": comprimento = 1.35
	elif a["id"] == "piu": comprimento = 0.55
	elif a["id"] == "trovao": comprimento = 0.85
	if "cano" in a["acessorios"]: comprimento += 0.35
	if a["id"] == "arco":
		var arco = cilindro(arma_no, Vector3(0, 0.1, 0.35), 0.05, 1.25, Color(0.72,0.55,0.3))
		arco.rotation_degrees.z = 12
		caixa(arma_no, Vector3(0, 0.1, 0.3), Vector3(0.03, 1.2, 0.03), Color(0.9,0.9,0.9), false)
	else:
		caixa(arma_no, Vector3(0, 0, comprimento * 0.28), Vector3(0.14, 0.2, comprimento), Color(0.13,0.13,0.16), false)
		caixa(arma_no, Vector3(0, 0.12, comprimento * 0.28), Vector3(0.15, 0.05, comprimento * 0.8), def["cor"], false)
		caixa(arma_no, Vector3(0, -0.18, 0.05), Vector3(0.12, 0.32, 0.16), Color(0.13,0.13,0.16), false)
		caixa(arma_no, Vector3(0, 0.02, -0.08), Vector3(0.17, 0.17, 0.2), cor_rar, false)
	if "mira" in a["acessorios"]:
		cilindro(arma_no, Vector3(0, 0.24, 0.32), 0.07, 0.3, Color(0.1,0.1,0.12)).rotation_degrees.x = 90
		esfera(arma_no, Vector3(0, 0.24, 0.48), 0.055, Color(0.5,0.9,1))
	if "pente" in a["acessorios"]:
		caixa(arma_no, Vector3(0, -0.34, 0.18), Vector3(0.13, 0.34, 0.18), Color(0.85,0.7,0.25), false)
	if "abafador" in a["acessorios"]:
		var lata = cilindro(arma_no, Vector3(0, 0, comprimento * 0.28 + comprimento * 0.5 + 0.14), 0.11, 0.34, Color(0.75,0.78,0.82))
		lata.rotation_degrees.x = 90
	arma_ponta.translation = Vector3(0, 0.02, comprimento * 0.78 + 0.15)

func comecar_recarga():
	if arma_atual < 0 or recarregando > 0:
		return
	var a = armas_jogador[arma_atual]
	var def = ARMAS[a["id"]]
	var falta = tamanho_pente(a) - a["pente"]
	if falta <= 0:
		return
	if reserva[def["municao"]] <= 0:
		tocar("vazio", -4)
		mostrar_msg("Sem municao " + MUNICOES[def["municao"]]["nome"] + " na reserva!")
		return
	usando_item = ""
	recarga_total = def["recarga"] * RARIDADES[a["raridade"]]["recarga"]
	recarregando = recarga_total
	recarga_som2 = false
	tocar("recarga1", -6) # recarga com som em 2 tempos (50)
	legenda_som("[recarregando]", jogador.translation)

func atualizar_recarga(delta):
	if recarregando <= 0:
		return
	recarregando -= delta
	if not recarga_som2 and recarregando < recarga_total * 0.45:
		recarga_som2 = true
		tocar("recarga2", -6)
	if recarregando <= 0:
		var a = armas_jogador[arma_atual]
		var tipo = ARMAS[a["id"]]["municao"]
		var falta = tamanho_pente(a) - a["pente"]
		var pegou = min(falta, reserva[tipo])
		a["pente"] += pegou
		reserva[tipo] -= pegou
		sincronizar_municao()
		mostrar_msg("Recarregou! " + str(a["pente"]) + " no pente.")

func anunciar(texto):
	# anuncio com voz robotica sintetizada + legenda grande (74)
	rotulo_anuncio.text = texto
	anuncio_timer = 3.2
	tocar("voz", -7, rand_range(0.92, 1.05))

func legenda_som(texto, pos):
	# legenda de sons importantes com direcao (85)
	if not legendas_ligadas:
		return
	var para = pos - jogador.translation
	var dir_texto = ""
	if para.length() > 4.0:
		var angulo = atan2(-para.x, -para.z) - cam_yaw
		var rel = fmod(angulo + PI, TAU) - PI
		if abs(rel) < PI * 0.25: dir_texto = " a frente"
		elif abs(rel) > PI * 0.75: dir_texto = " atras"
		elif rel > 0: dir_texto = " a esquerda"
		else: dir_texto = " a direita"
	rotulo_legenda.text = texto.replace("]", dir_texto + "]")
	legenda_timer = 2.2

func usar_cura(tipo):
	# cura/escudo com tempo e barulho; atirar cancela (47)
	if usando_item != "" or curas_inv.get(tipo, 0) <= 0:
		if curas_inv.get(tipo, 0) <= 0:
			mostrar_msg("Voce nao tem esse item. Procure no loot!")
		return
	if tipo in ["bandagem","kit"] and vida >= 100.0:
		mostrar_msg("Vida ja esta cheia.")
		return
	if tipo in ["suco","escudo_cheio"] and escudo >= 50.0:
		mostrar_msg("Escudo ja esta cheio.")
		return
	usando_item = tipo
	uso_total = {"bandagem":3.0,"kit":6.0,"suco":2.0,"escudo_cheio":4.0}[tipo]
	uso_timer = uso_total
	recarregando = 0.0
	tocar("suco" if tipo in ["suco","escudo_cheio"] else "cura", -8)
	legenda_som("[usando item]", jogador.translation)
	ultimo_tiro_pos = jogador.translation # barulho entrega posicao
	ultimo_tiro_tempo = tempo_partida

func atualizar_uso_item(delta):
	if usando_item == "":
		return
	uso_timer -= delta
	if int(uso_timer * 2) != int((uso_timer + delta) * 2):
		tocar("cura", -16, rand_range(0.9, 1.1))
	if uso_timer <= 0:
		var tipo = usando_item
		usando_item = ""
		curas_inv[tipo] -= 1
		var antes = vida + escudo
		if tipo == "bandagem": vida = min(100.0, vida + 25.0)
		elif tipo == "kit": vida = 100.0
		elif tipo == "suco": escudo = min(50.0, escudo + 25.0)
		elif tipo == "escudo_cheio": escudo = 50.0
		if modo_especial == "":
			var curado = int(vida + escudo - antes)
			progresso["cura_total"] = int(progresso["cura_total"]) + curado
			registrar_evento_missao("cura", curado)
		tocar("pegar", -6)
		if rede_modo == "cliente" and rede_partida:
			rpc_id(1, "_rede_pedido_cura", tipo)
		mostrar_msg("Pronto! " + {"bandagem":"Bandagem +25","kit":"Kit: vida cheia","suco":"Suco ZIM: escudo +25","escudo_cheio":"Escudo cheio!"}[tipo])
		if modo_especial == "tutorial" and tutorial_passo == 3:
			avancar_tutorial()

func jogar_granada():
	if granadas_inv.get(granada_atual, 0) <= 0:
		tocar("vazio", -6)
		mostrar_msg("Sem " + GRANADAS[granada_atual] + "! Q troca o tipo.")
		return
	granadas_inv[granada_atual] -= 1
	usando_item = ""
	var tipo = granada_atual
	if rede_modo == "cliente" and rede_partida:
		var frente_p = Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
		rpc_id(1, "_rede_pedido_granada", tipo, jogador.translation + Vector3(0, 1.6, 0),
			frente_p * 17.0 + Vector3(0, 8.5 + max(0.0, -cam_pitch) * 9.0, 0))
	var no = esfera(self, jogador.translation + Vector3(0, 1.6, 0),
		0.3, {"explosiva":Color(0.3,0.55,0.25),"fumaca":COR_ROXO,"pimenta":Color(0.95,0.25,0.15),"gosma":Color(0.4,0.95,0.35)}[tipo])
	var frente = Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var vel = frente * 17.0 + Vector3(0, 8.5 + max(0.0, -cam_pitch) * 9.0, 0)
	granadas_voando.append({"no": no, "tipo": tipo, "vel": vel, "tempo": 1.6, "dono": "jogador", "dono_id": rede_meu_id, "dono_nome": rede_nome})
	if rede_modo == "host" and rede_partida:
		rpc("_rede_granada_visual", tipo, no.translation, vel)
	tocar("pulo", -12, 0.7)
	if tipo == "explosiva":
		tocar("apito_granada", -10) # aviso sonoro antes de estourar (46)
		legenda_som("[granada apitando]", jogador.translation)

func explodir_granada(g):
	var pos = g["no"].translation
	g["no"].visible = false
	if rede_modo == "cliente" and rede_partida:
		g["dono"] = "visual" # dano de granada e do host (95); aqui so efeito
	if g["tipo"] == "explosiva":
		tocar_distancia("explosao", pos)
		legenda_som("[explosao]", pos)
		impacto(pos, Vector3.UP, "terra")
		impacto(pos + Vector3(0,0.6,0), Vector3.UP, "corpo")
		if jogador.translation.distance_to(pos) < 7.0:
			danificar_jogador(38.0 * (1.0 - jogador.translation.distance_to(pos) / 8.0), pos)
			trauma = min(1.0, trauma + 0.5)
		for i in range(bots.size()):
			if bots[i]["vivo"] and bots[i]["corpo"].translation.distance_to(pos) < 7.5:
				danificar_bot(i, 55.0, g["dono"] == "jogador", (bots[i]["corpo"].translation - pos).normalized())
		for zi in range(zumbis.size()):
			if zumbis[zi]["vivo"] and zumbis[zi]["corpo"].translation.distance_to(pos) < 7.5:
				danificar_zumbi(zi, 70.0, g["dono"] == "jogador", (zumbis[zi]["corpo"].translation - pos).normalized())
		for bg in buggies:
			if bg["vida"] > 0 and bg["no"].translation.distance_to(pos) < 8.0:
				danificar_buggy(bg, 60.0)
		if rede_modo == "host" and rede_partida:
			for id in rede_remotos:
				var r = rede_remotos[id]
				if r["vivo"] and r["corpo"].translation.distance_to(pos) < 7.0:
					danificar_remoto(id, 38.0 * (1.0 - r["corpo"].translation.distance_to(pos) / 8.0),
						int(g.get("dono_id", 1)), str(g.get("dono_nome", rede_nome)))
	elif g["tipo"] == "fumaca":
		tocar_distancia("fumaca", pos)
		legenda_som("[fumaca roxa]", pos)
		var nuvem = esfera(self, pos + Vector3(0, 1.6, 0), 4.2, COR_ROXO)
		var m = SpatialMaterial.new()
		m.albedo_color = Color(0.45, 0.25, 0.85, 0.55)
		m.flags_transparent = true
		nuvem.material_override = m
		fumacas.append({"no": nuvem, "tempo": 9.0})
	elif g["tipo"] == "pimenta":
		tocar_distancia("tosse", pos)
		legenda_som("[pimenta no ar]", pos)
		if jogador.translation.distance_to(pos) < 8.0 and rede_modo != "cliente":
			pimenta_timer = 2.0
			tocar("tosse", -5)
			mostrar_msg("Pimenta nos olhos! Visao turva por 2s.")
		for b in bots:
			if rede_modo != "cliente" and b["vivo"] and b["corpo"].translation.distance_to(pos) < 8.0:
				b["pimenta"] = 3.0
				b["erro_mira"] = 6.0
	else: # gosma gruda e desacelera
		tocar_distancia("gosma", pos)
		legenda_som("[gosma no chao]", pos)
		var mancha = cilindro(self, Vector3(pos.x, 0.12, pos.z), 3.6, 0.18, Color(0.4,0.95,0.35))
		gosmas.append({"no": mancha, "tempo": 10.0})

func atualizar_granadas(delta):
	for g in granadas_voando:
		if g["tempo"] <= 0:
			continue
		g["tempo"] -= delta
		g["vel"].y -= 22.0 * delta
		g["no"].translation += g["vel"] * delta
		g["no"].rotation += Vector3(4, 3, 0) * delta
		if g["no"].translation.y < 0.35:
			g["no"].translation.y = 0.35
			g["vel"].y = abs(g["vel"].y) * 0.42
			g["vel"].x *= 0.75; g["vel"].z *= 0.75
		if g["tempo"] <= 0:
			explodir_granada(g)
	for f in fumacas:
		f["tempo"] -= delta
		if f["tempo"] <= 0:
			f["no"].visible = false
		elif f["tempo"] < 2.0:
			f["no"].scale = Vector3.ONE * (f["tempo"] / 2.0)
	for gm in gosmas:
		gm["tempo"] -= delta
		if gm["tempo"] <= 0:
			gm["no"].visible = false

func linha_bloqueada_por_fumaca(de, ate):
	# fumaca roxa bloqueia a visao dos bots (46)
	for f in fumacas:
		if f["tempo"] <= 0:
			continue
		var centro = f["no"].translation
		var ab = ate - de
		var t = clamp((centro - de).dot(ab) / max(0.01, ab.length_squared()), 0.0, 1.0)
		if de.linear_interpolate(ate, t).distance_to(centro) < 4.0:
			return true
	return false

func usar_mola():
	if molas_inv <= 0:
		mostrar_msg("Sem Mola de Circo. Ache uma no loot!")
		return
	molas_inv -= 1
	var base = cilindro(self, jogador.translation + Vector3(0, -0.95, 0), 0.85, 0.3, COR_CORAL)
	var topo = cilindro(self, jogador.translation + Vector3(0, -0.68, 0), 0.85, 0.2, COR_LIMA)
	molas.append({"no": topo, "base": base, "tempo": 25.0})

func usar_tirolesa():
	if na_tirolesa != null:
		return
	for t in tirolesas:
		for ponta in ["de", "ate"]:
			if jogador.translation.distance_to(t[ponta]) < 4.5:
				var destino = t["ate"] if ponta == "de" else t["de"]
				na_tirolesa = {"de": jogador.translation, "ate": destino + Vector3(0,-1.4,0), "t": 0.0,
					"duracao": jogador.translation.distance_to(destino) / 21.0}
				tocar("queda", -10, 1.4)
				mostrar_msg("Tirolesa! Segura firme...")
				return
	mostrar_msg("Nenhuma tirolesa por perto. Pontas verdes no farol, torre e porto.")

func atualizar_eventos(delta):
	# caixa de suprimento de paraquedas com fumaca colorida (31)
	if rede_modo == "cliente" and rede_partida:
		if drop != null and drop["caindo"]:
			drop["no"].translation.y -= delta * 4.5
			if drop["no"].translation.y <= 0.9:
				drop["no"].translation.y = 0.9
				drop["caindo"] = false
				drop["paraquedas"].visible = false
		return # timers e loot do drop sao do host (95)
	evento_drop_timer -= delta
	evento_sino_timer -= delta
	if evento_drop_timer <= 0 and modo_especial == "":
		evento_drop_timer = rand_range(55, 80)
		disparar_drop()
	if evento_sino_timer <= 0 and modo_especial == "":
		evento_sino_timer = rand_range(70, 95)
		tocar_sino()
	if drop != null and drop["caindo"]:
		drop["no"].translation.y -= delta * 4.5
		drop["paraquedas"].rotation_degrees.z = sin(OS.get_ticks_msec() * 0.004) * 9.0
		if drop["no"].translation.y <= 0.9:
			drop["no"].translation.y = 0.9
			drop["caindo"] = false
			drop["paraquedas"].visible = false
			tocar_distancia("pouso", drop["no"].translation)
			var base = drop["no"].translation
			var dados = arma_aleatoria(3)
			criar_item("arma", base + Vector3(1.8, 0.4, 0), dados)
			criar_item("acessorio", base + Vector3(-1.8, 0.4, 0.6),
				{"acessorio": ACESSORIOS.keys()[randi() % ACESSORIOS.size()]})
			criar_item("kit", base + Vector3(0, 0.4, 1.9))
			criar_item("escudo_cheio", base + Vector3(0, 0.4, -1.9))
			if rede_modo == "host" and rede_partida:
				for k in range(itens.size() - 4, itens.size()):
					rpc("_rede_criar_item", itens[k]["tipo"], itens[k]["no"].translation, itens[k]["dados"])
			anunciar("Caixa de suprimento no chao!")
			legenda_som("[caixa de suprimento]", base)

func disparar_drop(pos_forcada = null):
	var limite = min(zona_raio * 0.7, 130.0)
	var pos = pos_forcada if pos_forcada != null else Vector3(rand_range(-limite, limite), 55, rand_range(-limite, limite))
	if rede_modo == "host" and rede_partida and pos_forcada == null:
		rpc("_rede_drop", pos)
	var no = Spatial.new()
	no.translation = pos
	add_child(no)
	caixa_tex(no, Vector3.ZERO, Vector3(2.0, 1.5, 2.0), "tabua", false)
	caixa(no, Vector3(0, 0.82, 0), Vector3(2.1, 0.22, 2.1), COR_LIMA, false)
	var paraquedas = cilindro(no, Vector3(0, 3.2, 0), 2.6, 0.5, COR_CORAL)
	var fumaca_no = esfera(no, Vector3(0, 1.6, 0), 0.55, Color(1, 0.55, 0.2))
	fumaca_no.material_override = mat_brilho(Color(1, 0.55, 0.2))
	drop = {"no": no, "paraquedas": paraquedas, "caindo": true}
	tocar("drop", -6)
	anunciar("Caixa de suprimento caindo! Olhe a fumaca laranja.")
	legenda_som("[caixa caindo]", pos)
	adicionar_feed("Caixa de suprimento caindo na ilha!", Color(1, 0.75, 0.35))

func tocar_sino(veio_da_rede = false):
	if rede_modo == "host" and rede_partida and not veio_da_rede:
		rpc("_rede_sino")
	# sino do farol revela quem esta perto dele por 3s no minimapa (31)
	tocar("sino", -5)
	anunciar("O sino do Farol do Zim tocou!")
	legenda_som("[sino do farol]", sino_pos)
	revelados_ate = tempo_partida + 3.0
	var perto = 0
	for b in bots:
		if b["vivo"] and b["corpo"].translation.distance_to(Vector3(16,1,-20)) < 55.0:
			perto += 1
	adicionar_feed("Sino: %d rival(is) perto do farol!" % perto, COR_LIMA)

# ---------- Etapa 5: lobby, Zins, Trilha, loja, skins, emotes, missoes ----------
func caminho_progresso():
	return "user://zim_progresso_teste.json" if modo_teste else "user://zim_progresso.json"

func progresso_padrao():
	return {"zins":0,"xp":0,"trilha_pontos":0,"trilha_resgatados":[],
		"partidas":0,"vitorias":0,"top5":0,"abates_total":0,"dano_total":0,
		"baus_total":0,"cura_total":0,"skins":["padrao"],"skin_equipada":"padrao",
		"emotes":["acenar"],"missoes_data":"","missoes":[],"semana":"","missao_semanal":{},
		"conquistas":[],"entradas_rio":0,"recorde_desafio":0,"ondas_max":0}

func carregar_progresso():
	# progresso salvo com backup (58): se o arquivo principal corromper,
	# recupera do .bak; se os dois falharem, comeca do zero sem travar
	progresso = progresso_padrao()
	for caminho in [caminho_progresso(), caminho_progresso() + ".bak"]:
		var f = File.new()
		if f.file_exists(caminho) and f.open(caminho, File.READ) == OK:
			var dados = JSON.parse(f.get_as_text()).result
			f.close()
			if typeof(dados) == TYPE_DICTIONARY and dados.has("zins"):
				for chave in dados.keys():
					progresso[chave] = dados[chave]
				break
	garantir_missoes()

func salvar_progresso():
	# grava backup do arquivo atual antes de sobrescrever (58)
	var caminho = caminho_progresso()
	var f = File.new()
	if f.file_exists(caminho) and f.open(caminho, File.READ) == OK:
		var antigo = f.get_as_text()
		f.close()
		var dados_antigos = JSON.parse(antigo).result
		if typeof(dados_antigos) == TYPE_DICTIONARY and dados_antigos.has("zins"):
			var fb = File.new()
			if fb.open(caminho + ".bak", File.WRITE) == OK:
				fb.store_string(antigo)
				fb.close()
	if f.open(caminho, File.WRITE) == OK:
		f.store_string(to_json(progresso))
		f.close()

func nivel_conta():
	return 1 + int(progresso["xp"]) / 200

func titulo_conta():
	var titulos = [[1,"Novato da Ilha"],[3,"Catador de Loot"],[5,"Amigo das Capivaras"],
		[8,"Guardiao da Pracinha"],[12,"Terror da Pedreira"],[16,"Lenda do Farol"]]
	var atual = titulos[0][1]
	for t in titulos:
		if nivel_conta() >= t[0]:
			atual = t[1]
	return atual

func atualizar_lobby_info():
	if rotulo_lobby_info:
		rotulo_lobby_info.text = "%d Zins   Nv %d - %s" % [int(progresso["zins"]), nivel_conta(), titulo_conta()]

func skin_por_id(id):
	for s in SKINS:
		if s["id"] == id:
			return s
	return SKINS[0]

func emote_por_id(id):
	for e in EMOTES:
		if e["id"] == id:
			return e
	return EMOTES[0]

func aplicar_skin(personagem, id):
	# skins originais da ilha (55): so cor/forma, mesma caixa de colisao
	if personagem == null:
		return
	var s = skin_por_id(id)
	personagem.get_node("Tronco").material_override = mat(s["corpo"])
	personagem.get_node("BracoE").material_override = mat(s["corpo"])
	personagem.get_node("BracoD").material_override = mat(s["corpo"])
	personagem.get_node("PernaE").material_override = mat(s["calca"])
	personagem.get_node("PernaD").material_override = mat(s["calca"])
	personagem.get_node("Cabeca").material_override = mat(Color(0.72,0.76,0.82) if id == "robo" else Color(0.96,0.76,0.58))
	var antigo = personagem.get_node_or_null("ChapeuSkin")
	if antigo:
		antigo.queue_free()
	var chapeu = Spatial.new()
	chapeu.name = "ChapeuSkin"
	personagem.add_child(chapeu)
	if s["chapeu"] == "bone":
		cilindro(chapeu, Vector3(0, 1.2, 0), 0.3, 0.18, s["cor_chapeu"])
		caixa(chapeu, Vector3(0, 1.13, 0.38), Vector3(0.44, 0.06, 0.34), s["cor_chapeu"], false)
	elif s["chapeu"] == "palha":
		cilindro(chapeu, Vector3(0, 1.16, 0), 0.52, 0.07, s["cor_chapeu"])
		cilindro(chapeu, Vector3(0, 1.3, 0), 0.3, 0.24, s["cor_chapeu"].darkened(0.12))
	elif s["chapeu"] == "antena":
		cilindro(chapeu, Vector3(0, 1.45, 0), 0.035, 0.5, Color(0.4,0.44,0.52))
		esfera(chapeu, Vector3(0, 1.74, 0), 0.11, s["cor_chapeu"])
		caixa(chapeu, Vector3(-0.3, 0.95, 0), Vector3(0.1, 0.24, 0.24), Color(0.4,0.44,0.52), false)
		caixa(chapeu, Vector3(0.3, 0.95, 0), Vector3(0.1, 0.24, 0.24), Color(0.4,0.44,0.52), false)
	elif s["chapeu"] == "pirata":
		caixa(chapeu, Vector3(0, 1.22, 0), Vector3(0.78, 0.1, 0.6), s["cor_chapeu"], false)
		caixa(chapeu, Vector3(0, 1.36, 0), Vector3(0.5, 0.22, 0.44), s["cor_chapeu"], false)
		esfera(chapeu, Vector3(0, 1.36, 0.24), 0.09, Color(0.95,0.95,0.9))
	elif s["chapeu"] == "capacete":
		var vidro = esfera(chapeu, Vector3(0, 0.98, 0), 0.4, s["cor_chapeu"])
		var m = SpatialMaterial.new()
		m.albedo_color = Color(0.55, 0.85, 1, 0.35)
		m.flags_transparent = true
		vidro.material_override = m
		cilindro(chapeu, Vector3(0, 0.62, 0), 0.34, 0.14, Color(0.85,0.82,0.78))

func criar_lobby():
	# lobby que e o jogo (10): personagem visivel num palquinho da ilha,
	# girando devagar, com a skin equipada; a camera do menu olha pra ele
	var palco = cilindro(self, lobby_pos + Vector3(0, -1.0, 0), 2.6, 0.35, COR_ROXO)
	palco.name = "PalcoLobby"
	cilindro(self, lobby_pos + Vector3(0, -0.8, 0), 2.2, 0.12, COR_LIMA)
	lobby_personagem = pessoa(COR_LIMA, COR_ROXO_ESCURO)
	lobby_personagem.translation = lobby_pos
	lobby_personagem.set_collision_layer(0)
	lobby_personagem.set_collision_mask(0)
	add_child(lobby_personagem)
	aplicar_skin(lobby_personagem, progresso["skin_equipada"])
	atualizar_lobby_info()

# ----- missoes diarias/semanais e conquista secreta (57) -----
func pool_missoes():
	return [
		{"id":"abates3","texto":"Elimine 3 bots","tipo":"abates","meta":3,"zins":60},
		{"id":"baus2","texto":"Abra 2 baus","tipo":"baus","meta":2,"zins":50},
		{"id":"top5","texto":"Fique no TOP 5","tipo":"top5","meta":1,"zins":80},
		{"id":"cura100","texto":"Cure 100 de vida/escudo","tipo":"cura","meta":100,"zins":50},
		{"id":"partidas2","texto":"Jogue 2 partidas","tipo":"partidas","meta":2,"zins":40},
		{"id":"dano300","texto":"Cause 300 de dano","tipo":"dano","meta":300,"zins":60}]

func garantir_missoes():
	# 3 diarias sorteadas pela data (mesmas o dia todo) + 1 semanal simples;
	# sem punicao por perder o dia: amanha sorteia outras, sem divida
	var hoje = OS.get_date()
	var chave_dia = "%04d-%02d-%02d" % [hoje["year"], hoje["month"], hoje["day"]]
	if progresso["missoes_data"] != chave_dia:
		var pool = pool_missoes()
		var semente = hoje["year"] * 372 + hoje["month"] * 31 + hoje["day"]
		progresso["missoes"] = []
		for i in range(3):
			var m = pool[(semente + i * 2) % pool.size()].duplicate()
			m["progresso"] = 0
			m["resgatada"] = false
			progresso["missoes"].append(m)
		progresso["missoes_data"] = chave_dia
	var semana = "%04d-S%02d" % [hoje["year"], int(hoje["day"]) / 7 + hoje["month"] * 5]
	if progresso["semana"] != semana:
		progresso["missao_semanal"] = {"id":"semana_abates","texto":"Semana: elimine 15 bots",
			"tipo":"abates","meta":15,"zins":200,"progresso":0,"resgatada":false}
		progresso["semana"] = semana

func registrar_evento_missao(tipo, qtd):
	if modo_especial != "":
		return
	garantir_missoes()
	var mudou = false
	for m in progresso["missoes"]:
		if m["tipo"] == tipo and not m["resgatada"]:
			m["progresso"] = min(m["meta"], int(m["progresso"]) + qtd)
			mudou = true
	var ms = progresso["missao_semanal"]
	if typeof(ms) == TYPE_DICTIONARY and ms.get("tipo", "") == tipo and not ms.get("resgatada", false):
		ms["progresso"] = min(ms["meta"], int(ms["progresso"]) + qtd)
		mudou = true
	# sem gravar a cada tiro: o progresso vai pro disco no fim da partida,
	# ao voltar pro menu e em toda compra/resgate
	return mudou

func resgatar_missao(missao):
	if int(missao["progresso"]) >= int(missao["meta"]) and not missao["resgatada"]:
		missao["resgatada"] = true
		progresso["zins"] = int(progresso["zins"]) + int(missao["zins"])
		salvar_progresso()
		atualizar_lobby_info()
		tocar("bau", -6)
		return true
	return false

func verificar_conquista_secreta():
	# conquista secreta engracada (57): "Pescador de Respingo"
	if "pescador_respingo" in progresso["conquistas"]:
		return
	if int(progresso["entradas_rio"]) >= 5:
		progresso["conquistas"].append("pescador_respingo")
		progresso["zins"] = int(progresso["zins"]) + 100
		salvar_progresso()
		atualizar_lobby_info()
		mostrar_msg("Conquista secreta: Pescador de Respingo! +100 Zins")
		tocar("vitoria", -10)

# ----- Trilha ZIM: passe gratis que nao expira (53) -----
func recompensa_trilha(nivel):
	# 30 niveis, recompensa visivel; skins/emotes da trilha tambem estao na
	# loja pelo preco normal, entao ninguem fica refem de prazo
	var especiais = {3:["skin","festa"], 6:["emote","sentar"], 10:["skin","pescador"],
		14:["emote","coracao"], 18:["skin","exploradora"], 22:["emote","danca"],
		26:["skin","robo"], 30:["skin","astronauta"]}
	if especiais.has(nivel):
		return especiais[nivel]
	return ["zins", 40 + nivel * 5]

func texto_recompensa_trilha(nivel):
	var r = recompensa_trilha(nivel)
	if r[0] == "zins":
		return "%d Zins" % r[1]
	if r[0] == "skin":
		return "Skin " + skin_por_id(r[1])["nome"]
	return "Emote " + emote_por_id(r[1])["nome"]

func nivel_trilha():
	return min(30, int(progresso["trilha_pontos"]) / 100)

func resgatar_trilha(nivel):
	if nivel > nivel_trilha() or nivel in progresso["trilha_resgatados"]:
		return false
	var r = recompensa_trilha(nivel)
	if r[0] == "zins":
		progresso["zins"] = int(progresso["zins"]) + int(r[1])
	elif r[0] == "skin" and not (r[1] in progresso["skins"]):
		progresso["skins"].append(r[1])
	elif r[0] == "emote" and not (r[1] in progresso["emotes"]):
		progresso["emotes"].append(r[1])
	progresso["trilha_resgatados"].append(nivel)
	salvar_progresso()
	atualizar_lobby_info()
	tocar("bau", -6)
	return true

# ----- loja so com Zins, sem armadilha (54) -----
func comprar_skin(id):
	var s = skin_por_id(id)
	if id in progresso["skins"]:
		return equipar_skin(id)
	if int(progresso["zins"]) < int(s["preco"]):
		return false
	progresso["zins"] = int(progresso["zins"]) - int(s["preco"])
	progresso["skins"].append(id)
	salvar_progresso()
	atualizar_lobby_info()
	tocar("bau", -6)
	return equipar_skin(id)

func equipar_skin(id):
	if not (id in progresso["skins"]):
		return false
	progresso["skin_equipada"] = id
	skin_preview = ""
	aplicar_skin(jogador, id)
	aplicar_skin(lobby_personagem, id)
	salvar_progresso()
	atualizar_lobby_info()
	return true

func comprar_emote(id):
	var e = emote_por_id(id)
	if id in progresso["emotes"]:
		return true
	if int(progresso["zins"]) < int(e["preco"]):
		return false
	progresso["zins"] = int(progresso["zins"]) - int(e["preco"])
	progresso["emotes"].append(id)
	salvar_progresso()
	atualizar_lobby_info()
	tocar("bau", -6)
	return true

# ----- emotes simples e originais (56), roda na tecla B -----
func criar_roda_emotes(camada):
	roda_emotes = Control.new()
	roda_emotes.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(roda_emotes)
	var fundo = ColorRect.new()
	fundo.color = Color(0.05, 0.04, 0.12, 0.55)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	roda_emotes.add_child(fundo)
	var titulo = rotulo(roda_emotes, "EMOTES  (B fecha)", Vector2.ZERO, 34, COR_LIMA, true)
	ancorar(titulo, 0.5, 0.5, 0.5, 0.5, -170, -190, 170, -140)
	titulo.align = Label.ALIGN_CENTER
	for i in range(EMOTES.size()):
		var e = EMOTES[i]
		var b = botao(roda_emotes, "%d  %s" % [i + 1, e["nome"]], Vector2.ZERO, Vector2(320, 60))
		ancorar(b, 0.5, 0.5, 0.5, 0.5, -160, -120 + i * 74, 160, -60 + i * 74)
		b.connect("pressed", self, "_emote_roda", [e["id"]])
	roda_emotes.visible = false

func _emote_roda(id):
	roda_emotes.visible = false
	if jogando:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	fazer_emote(id, jogador)

func fazer_emote(id, personagem):
	if not (id in progresso["emotes"]):
		mostrar_msg("Emote bloqueado: pegue na Loja ou na Trilha ZIM (so com Zins jogando).")
		return false
	emote_atual = id
	emote_tempo = 2.4
	emote_no = personagem
	if id == "danca":
		tocar("bau", -10, 1.3)
	elif id == "coracao":
		tocar("pegar", -10, 1.4)
		if coracao_no == null:
			coracao_no = Spatial.new()
			esfera(coracao_no, Vector3(-0.16, 0.12, 0), 0.17, Color(1, 0.3, 0.45))
			esfera(coracao_no, Vector3(0.16, 0.12, 0), 0.17, Color(1, 0.3, 0.45))
			var ponta = caixa(coracao_no, Vector3(0, -0.14, 0), Vector3(0.34, 0.34, 0.18), Color(1, 0.3, 0.45), false)
			ponta.rotation_degrees.z = 45
			add_child(coracao_no)
		coracao_no.visible = true
	else:
		tocar("clique", -12)
	return true

func atualizar_emote(delta):
	if emote_atual == "" or emote_no == null:
		return
	emote_tempo -= delta
	var t = OS.get_ticks_msec() * 0.001
	var braco_d = emote_no.get_node("BracoD")
	var braco_e = emote_no.get_node("BracoE")
	if emote_atual == "acenar":
		braco_d.rotation_degrees.z = -150.0 + sin(t * 10.0) * 28.0
	elif emote_atual == "danca":
		# danca de 2 tempos: dois pulinhos e um giro
		emote_no.rotation.y += delta * 5.2
		var base_y = lobby_pos.y if emote_no == lobby_personagem else jogador.translation.y
		if emote_no == lobby_personagem:
			emote_no.translation.y = base_y + abs(sin(t * 7.0)) * 0.4
		braco_d.rotation_degrees.z = -120.0 + sin(t * 7.0) * 40.0
		braco_e.rotation_degrees.z = 120.0 - sin(t * 7.0) * 40.0
	elif emote_atual == "sentar":
		braco_d.rotation_degrees.x = -35.0
		braco_e.rotation_degrees.x = -35.0
		if emote_no == lobby_personagem:
			emote_no.translation.y = lobby_pos.y - 0.45
	elif emote_atual == "coracao":
		braco_d.rotation_degrees.z = -55.0
		braco_e.rotation_degrees.z = 55.0
		if coracao_no:
			coracao_no.translation = emote_no.translation + Vector3(0, 2.1 + sin(t * 4.0) * 0.12, 0)
			coracao_no.rotation.y += delta * 2.4
	if emote_tempo <= 0:
		braco_d.rotation = Vector3.ZERO
		braco_e.rotation = Vector3.ZERO
		if emote_no == lobby_personagem:
			emote_no.translation.y = lobby_pos.y
		if coracao_no:
			coracao_no.visible = false
		emote_atual = ""
		emote_no = null

# ----- paineis do lobby: loja / trilha / missoes / perfil -----
func criar_painel_e5(camada):
	painel_e5 = Control.new()
	painel_e5.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(painel_e5)
	var fundo = ColorRect.new()
	fundo.color = Color(0.04, 0.03, 0.1, 0.88)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	painel_e5.add_child(fundo)
	painel_titulo = rotulo(painel_e5, "", Vector2(70, 34), 46, COR_LIMA, true)
	painel_msg = rotulo(painel_e5, "", Vector2(70, 92), 21, Color(0.88, 0.94, 1), true)
	var rolagem = ScrollContainer.new()
	rolagem.rect_position = Vector2(70, 132)
	rolagem.rect_size = Vector2(1140, 500)
	painel_e5.add_child(rolagem)
	painel_conteudo = VBoxContainer.new()
	painel_conteudo.rect_min_size = Vector2(1120, 0)
	painel_conteudo.add_constant_override("separation", 10)
	rolagem.add_child(painel_conteudo)
	var b_fechar = botao(painel_e5, "VOLTAR", Vector2(70, 648), Vector2(200, 56), COR_LIMA, COR_ROXO_ESCURO)
	b_fechar.connect("pressed", self, "fechar_painel_e5")
	painel_e5.visible = false

func fechar_painel_e5():
	painel_e5.visible = false
	# desfaz a experimentacao da loja e volta pra skin equipada
	if skin_preview != "":
		skin_preview = ""
		aplicar_skin(lobby_personagem, progresso["skin_equipada"])
	atualizar_lobby_info()
	tocar("clique", -10)

func linha_painel(texto, tamanho = 24, cor = COR_TEXTO):
	var l = rotulo(painel_conteudo, texto, Vector2.ZERO, tamanho, cor, true)
	l.rect_min_size = Vector2(1120, tamanho + 12)
	return l

func botao_painel(texto, funcao, arg):
	var b = botao(painel_conteudo, texto, Vector2.ZERO, Vector2(1120, 58))
	b.rect_min_size = Vector2(1120, 58)
	b.align = Button.ALIGN_LEFT
	b.connect("pressed", self, funcao, [arg])
	return b

func abrir_painel_e5(qual):
	garantir_missoes()
	for filho in painel_conteudo.get_children():
		filho.queue_free()
	painel_e5.visible = true
	tocar("clique", -8)
	if qual == "loja":
		painel_titulo.text = "LOJA  -  %d Zins" % int(progresso["zins"])
		painel_msg.text = "Loja permanente, preco fixo, sem caixa aleatoria e sem dinheiro real. Clique numa skin para experimentar no personagem do lobby."
		linha_painel("SKINS DA ILHA (so visual, nenhuma da vantagem)", 26, COR_LIMA)
		for s in SKINS:
			var estado = "EQUIPADA" if progresso["skin_equipada"] == s["id"] else ("sua - clique p/ equipar" if s["id"] in progresso["skins"] else "%d Zins" % int(s["preco"]))
			botao_painel("%s  -  %s  |  %s" % [s["nome"], estado, s["desc"]], "_loja_skin", s["id"])
		linha_painel("EMOTES (tecla B na partida)", 26, COR_LIMA)
		for e in EMOTES:
			var estado_e = "seu - clique p/ testar no lobby" if e["id"] in progresso["emotes"] else "%d Zins" % int(e["preco"])
			botao_painel("%s  -  %s  |  %s" % [e["nome"], estado_e, e["desc"]], "_loja_emote", e["id"])
	elif qual == "trilha":
		painel_titulo.text = "TRILHA ZIM  -  nivel %d de 30" % nivel_trilha()
		painel_msg.text = "Passe 100%% gratis e sem prazo: nao expira, nao apaga, continue quando quiser. Cada nivel = 100 pontos (XP das partidas). Voce tem %d pontos." % int(progresso["trilha_pontos"])
		for nivel in range(1, 31):
			var estado = "RESGATADO" if nivel in progresso["trilha_resgatados"] else ("clique p/ resgatar" if nivel <= nivel_trilha() else "faltam %d pontos" % (nivel * 100 - int(progresso["trilha_pontos"])))
			botao_painel("Nivel %d  -  %s  |  %s" % [nivel, texto_recompensa_trilha(nivel), estado], "_trilha_resgatar", nivel)
	elif qual == "missoes":
		painel_titulo.text = "MISSOES"
		painel_msg.text = "3 missoes por dia + 1 da semana. Perdeu um dia? Sem divida e sem punicao: amanha tem outras."
		for i in range(progresso["missoes"].size()):
			var m = progresso["missoes"][i]
			var estado = "RESGATADA" if m["resgatada"] else ("clique p/ resgatar +%d Zins" % int(m["zins"]) if int(m["progresso"]) >= int(m["meta"]) else "em andamento")
			botao_painel("%s  -  %d/%d  |  +%d Zins  |  %s" % [m["texto"], int(m["progresso"]), int(m["meta"]), int(m["zins"]), estado], "_missao_resgatar", i)
		var ms = progresso["missao_semanal"]
		if typeof(ms) == TYPE_DICTIONARY and not ms.empty():
			var estado_s = "RESGATADA" if ms["resgatada"] else ("clique p/ resgatar +%d Zins" % int(ms["zins"]) if int(ms["progresso"]) >= int(ms["meta"]) else "em andamento")
			botao_painel("%s  -  %d/%d  |  +%d Zins  |  %s" % [ms["texto"], int(ms["progresso"]), int(ms["meta"]), int(ms["zins"]), estado_s], "_missao_semanal_resgatar", 0)
		if "pescador_respingo" in progresso["conquistas"]:
			linha_painel("Conquista secreta: Pescador de Respingo (entrou no rio 5 vezes) - +100 Zins ja pagos", 22, Color(1, 0.88, 0.4))
		else:
			linha_painel("Conquista secreta: ???  (dica: tem a ver com agua...)", 22, Color(0.75, 0.8, 0.9))
	elif qual == "modos":
		painel_titulo.text = "MODOS DE JOGO"
		painel_msg.text = "Variedade com o mesmo mapa, recompensa em Zins igual a partida normal (mais bonus de modo). %s Recorde do Desafio do Dia: %d pontos." % [
			("Evento de hoje: " + evento_atual["nome"] + " - " + evento_atual["desc"]) if not evento_atual.empty() else "Hoje nao tem evento de data; volte no Natal, Festa Junina, Noite Roxa ou aniversario do ZIM (19/12).",
			int(progresso.get("recorde_desafio", 0))]
		for id_modo in ["corrida", "escopeta", "arco", "zumbis", "desafio", "dividida"]:
			botao_painel("%s  |  %s" % [MODOS_E6[id_modo]["nome"], MODOS_E6[id_modo]["desc"]], "comecar_modo", id_modo)
		linha_painel("Buggy de Praia: ache um na pracinha, no porto ou na vila. E entra/sai, WASD dirige, Espaco freia, X buzina.", 22, COR_LIMA)
	elif qual == "perfil":
		painel_titulo.text = "PERFIL"
		painel_msg.text = "Seu progresso fica salvo neste PC, com copia de seguranca automatica."
		linha_painel("Nivel %d - %s   |   %d Zins   |   Skin: %s" % [nivel_conta(), titulo_conta(), int(progresso["zins"]), skin_por_id(progresso["skin_equipada"])["nome"]], 28, COR_LIMA)
		linha_painel("Partidas: %d   Vitorias: %d   TOP 5: %d" % [int(progresso["partidas"]), int(progresso["vitorias"]), int(progresso["top5"])])
		linha_painel("Abates no total: %d   Dano no total: %d" % [int(progresso["abates_total"]), int(progresso["dano_total"])])
		linha_painel("Baus abertos: %d   Cura usada: %d" % [int(progresso["baus_total"]), int(progresso["cura_total"])])
		linha_painel("Skins suas: %d de %d   Emotes seus: %d de %d" % [progresso["skins"].size(), SKINS.size(), progresso["emotes"].size(), EMOTES.size()])
		linha_painel("Trilha ZIM: nivel %d de 30 (%d pontos, nunca expira)" % [nivel_trilha(), int(progresso["trilha_pontos"])])

func _loja_skin(id):
	# primeiro clique experimenta no personagem; se ja e sua, equipa;
	# se nao e, o segundo clique (ja experimentando) compra
	if id in progresso["skins"]:
		equipar_skin(id)
		painel_msg.text = "Skin equipada: " + skin_por_id(id)["nome"]
	elif skin_preview == id:
		if comprar_skin(id):
			painel_msg.text = "Comprou e equipou: " + skin_por_id(id)["nome"] + "  |  Saldo: %d Zins" % int(progresso["zins"])
		else:
			painel_msg.text = "Zins insuficientes: faltam %d. Jogue partidas e missoes para ganhar mais (sem dinheiro real, nunca)." % (int(skin_por_id(id)["preco"]) - int(progresso["zins"]))
			tocar("vazio", -8)
	else:
		skin_preview = id
		aplicar_skin(lobby_personagem, id)
		fazer_emote("acenar", lobby_personagem)
		painel_msg.text = "Experimentando %s no personagem. Clique de novo para comprar por %d Zins (saldo %d)." % [skin_por_id(id)["nome"], int(skin_por_id(id)["preco"]), int(progresso["zins"])]
	var msg_guardada = painel_msg.text
	abrir_painel_e5("loja")
	if msg_guardada != "":
		painel_msg.text = msg_guardada

func _loja_emote(id):
	if id in progresso["emotes"]:
		fazer_emote(id, lobby_personagem)
		painel_msg.text = "Testando o emote no personagem do lobby. Na partida, aperte B."
	elif comprar_emote(id):
		fazer_emote(id, lobby_personagem)
		painel_msg.text = "Comprou o emote %s! Saldo: %d Zins. Na partida, aperte B." % [emote_por_id(id)["nome"], int(progresso["zins"])]
	else:
		painel_msg.text = "Zins insuficientes: faltam %d. Jogue partidas e missoes para ganhar mais." % (int(emote_por_id(id)["preco"]) - int(progresso["zins"]))
		tocar("vazio", -8)
	var msg_guardada = painel_msg.text
	abrir_painel_e5("loja")
	if msg_guardada != "":
		painel_msg.text = msg_guardada

func _trilha_resgatar(nivel):
	if resgatar_trilha(nivel):
		painel_msg.text = "Resgatou o nivel %d: %s" % [nivel, texto_recompensa_trilha(nivel)]
	var msg_guardada = painel_msg.text
	abrir_painel_e5("trilha")
	if msg_guardada != "":
		painel_msg.text = msg_guardada

func _missao_resgatar(i):
	if resgatar_missao(progresso["missoes"][i]):
		painel_msg.text = "Missao resgatada! Saldo: %d Zins" % int(progresso["zins"])
	var msg_guardada = painel_msg.text
	abrir_painel_e5("missoes")
	if msg_guardada != "":
		painel_msg.text = msg_guardada

func _missao_semanal_resgatar(_i):
	if resgatar_missao(progresso["missao_semanal"]):
		painel_msg.text = "Missao da semana resgatada! Saldo: %d Zins" % int(progresso["zins"])
	var msg_guardada = painel_msg.text
	abrir_painel_e5("missoes")
	if msg_guardada != "":
		painel_msg.text = msg_guardada

# ----- recompensa da partida: toda partida rende algo (51/52) -----
func premiar_partida(posicao):
	# tabela clara: participacao + abates + posicao; XP vira nivel e Trilha
	var bonus_pos = 0
	if posicao == 1:
		bonus_pos = 150
	elif posicao <= 5:
		bonus_pos = 70
	elif posicao <= 10:
		bonus_pos = 35
	else:
		bonus_pos = max(0, 20 - posicao)
	var zins = 20 + abates * 15 + bonus_pos
	var xp = 30 + abates * 20 + bonus_pos
	progresso["zins"] = int(progresso["zins"]) + zins
	progresso["xp"] = int(progresso["xp"]) + xp
	progresso["trilha_pontos"] = int(progresso["trilha_pontos"]) + xp
	progresso["partidas"] = int(progresso["partidas"]) + 1
	if posicao == 1:
		progresso["vitorias"] = int(progresso["vitorias"]) + 1
	if posicao <= 5:
		progresso["top5"] = int(progresso["top5"]) + 1
	progresso["abates_total"] = int(progresso["abates_total"]) + abates
	salvar_progresso()
	atualizar_lobby_info()
	recompensa_partida = {"zins":zins, "xp":xp, "posicao":posicao}
	recompensa_anim = 0.0
	return recompensa_partida

# ---------- tutorial, treino e toque (86-88) ----------
func criar_alvo(pos, movel = false):
	var no = Spatial.new()
	no.translation = pos
	add_child(no)
	cilindro(no, Vector3(0,-0.9,0), 0.14, 1.8, Color(0.45,0.3,0.16))
	var disco = cilindro(no, Vector3(0,0.35,0), 0.85, 0.18, Color(0.95,0.95,0.95))
	disco.rotation_degrees.x = 90
	var meio = cilindro(no, Vector3(0,0.35,0.12), 0.45, 0.1, COR_CORAL)
	meio.rotation_degrees.x = 90
	var centro = cilindro(no, Vector3(0,0.35,0.2), 0.2, 0.1, COR_LIMA)
	centro.rotation_degrees.x = 90
	var corpo = StaticBody.new()
	corpo.translation = Vector3(0, 0.35, 0)
	var forma = CollisionShape.new()
	var esfera_forma = SphereShape.new()
	esfera_forma.radius = 0.95
	forma.shape = esfera_forma
	corpo.add_child(forma)
	no.add_child(corpo)
	corpo.set_meta("alvo", alvos.size())
	alvos.append({"no": no, "corpo": corpo, "movel": movel, "base": pos, "caido": false, "tempo": 0.0})
	return alvos.size() - 1

func comecar_especial(modo):
	modo_partida = ""
	modo_especial = modo
	comecar()
	caindo = false
	guarda_chuva.visible = false
	for b in bots: # ilha vazia no tutorial/treino
		b["corpo"].visible = false
		b["corpo"].set_collision_layer(0)
		b["corpo"].set_collision_mask(0)
	jogador.translation = Vector3(0, 1.15, 42)
	cam_yaw = 0.0
	cam_pitch = -0.18
	zona_raio = 400.0
	zona_visual.visible = false
	zona_borda.visible = false
	dar_arma("zim1", 1, [])
	reserva["pesada"] = 200
	reserva["leve"] = 200
	if modo == "tutorial":
		tutorial_passo = 0
		criar_alvo(Vector3(4, 1.1, 18))
		criar_item("bandagem", Vector3(-4, 0.55, 26))
		mostrar_objetivo_tutorial()
		anunciar("Tutorial! Sem pressa, amigo.")
	else:
		# treino de tiro: alvos que se mexem e armas para testar (88)
		for i in range(6):
			criar_alvo(Vector3(-15 + i * 6, 1.1, 14 - (i % 3) * 7), i % 2 == 0)
		criar_item("arma", Vector3(-6, 0.55, 34), {"arma":"trovao","raridade":2})
		criar_item("arma", Vector3(0, 0.55, 34), {"arma":"olho","raridade":3})
		criar_item("arma", Vector3(6, 0.55, 34), {"arma":"arco","raridade":2})
		rotulo_objetivo.text = "TREINO DE TIRO: acerte os alvos! 1/2/3 troca de arma. Esc sai."
		anunciar("Treino de tiro! Mostra essa mira.")

func mostrar_objetivo_tutorial():
	var textos = [
		"1/5 Ande com WASD ate a pracinha (marco roxo).",
		"2/5 Mire com o botao direito e atire no alvo (clique).",
		"3/5 Pegue a bandagem no chao, perto de voce.",
		"4/5 Use a bandagem com a tecla 4 (leva 3 segundos).",
		"5/5 A zona roxa encolhe na partida: fique sempre dentro dela!",
		"TUTORIAL COMPLETO! Voce ja sabe o basico. Esc volta ao menu."]
	rotulo_objetivo.text = textos[min(tutorial_passo, textos.size() - 1)]

func avancar_tutorial():
	tutorial_passo += 1
	tocar("eliminacao", -6)
	mostrar_objetivo_tutorial()
	if tutorial_passo >= 5:
		anunciar("Tutorial completo! Boa partida, amigo.")

func atualizar_especial(delta):
	for alvo in alvos:
		if alvo["caido"]:
			alvo["tempo"] += delta
			alvo["no"].rotation_degrees.x = min(85.0, alvo["tempo"] * 300.0)
			if modo_especial == "treino" and alvo["tempo"] > 2.2:
				alvo["caido"] = false
				alvo["tempo"] = 0.0
				alvo["no"].rotation_degrees.x = 0.0
		elif alvo["movel"]:
			alvo["no"].translation.x = alvo["base"].x + sin(OS.get_ticks_msec() * 0.0016 + alvo["base"].z) * 3.2
	if modo_especial == "tutorial":
		if tutorial_passo == 0 and Vector2(jogador.translation.x, jogador.translation.z).length() < 15.0:
			avancar_tutorial()
		elif tutorial_passo == 4:
			# mostra a zona encolhendo de verdade por alguns segundos
			zona_visual.visible = true
			zona_borda.visible = true
			zona_raio = max(60.0, zona_raio - delta * 22.0) if zona_raio < 390.0 else 170.0
			zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
			zona_borda.scale = Vector3(zona_raio, 1, zona_raio)
			if zona_raio <= 62.0:
				avancar_tutorial()

func criar_toque_ui(camada):
	# botoes grandes longe das bordas, pensando no celular desde ja (87)
	toque_ui = Control.new()
	toque_ui.set_anchors_preset(Control.PRESET_WIDE)
	toque_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(toque_ui)
	toque_base = ColorRect.new()
	toque_base.color = Color(1,1,1,0.14)
	toque_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toque_ui.add_child(toque_base)
	ancorar(toque_base, 0, 1, 0, 1, 46, -246, 206, -86)
	var botoes = [["ATIRAR", -196, -246, 150, 110], ["MIRAR", -196, -126, 150, 86],
		["PULAR", -356, -246, 140, 96], ["USAR", -356, -140, 140, 80]]
	for bt in botoes:
		var b = Button.new()
		b.text = bt[0]
		var fonte = DynamicFont.new()
		fonte.size = 24
		b.add_font_override("font", fonte)
		b.add_stylebox_override("normal", estilo_botao(Color(0.1,0.14,0.2,0.55), COR_LIMA))
		b.add_stylebox_override("pressed", estilo_botao(Color(0.55,0.95,0.25,0.7), COR_LIMA))
		toque_ui.add_child(b)
		ancorar(b, 1, 1, 1, 1, bt[1], bt[2], bt[1] + bt[3], bt[2] + bt[4])
		b.connect("button_down", self, "_toque_botao", [bt[0], true])
		b.connect("button_up", self, "_toque_botao", [bt[0], false])
	atualizar_toque_ui()

func _toque_botao(nome, apertado):
	if nome == "ATIRAR":
		toque_atirar = apertado
	elif nome == "MIRAR":
		if apertado:
			toque_mirar = not toque_mirar
	elif nome == "PULAR":
		if apertado:
			buffer_pulo = 0.12
	elif nome == "USAR":
		if apertado:
			usar_tirolesa()

func atualizar_toque_ui():
	if toque_ui == null:
		return
	var mostrar = toque_modo == 1 or (toque_modo == 0 and OS.has_touchscreen_ui_hint())
	toque_ui.visible = mostrar and jogando

# ---------- entrada e atualizacao ----------
func _input(evento):
	if evento is InputEventMouseMotion and jogando:
		var sens = (0.0032 if not mirando else 0.0019) * sens_mult
		cam_yaw -= evento.relative.x * sens
		var dy = evento.relative.y * (-1.0 if inverter_y else 1.0)
		cam_pitch = clamp(cam_pitch - dy * sens, -1.0, 0.65)
	if evento is InputEventMouseButton and jogando and mira_alternar:
		if evento.button_index == BUTTON_RIGHT and evento.pressed:
			mirando = not mirando
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if roda_emotes and roda_emotes.visible:
			if evento.scancode in [KEY_1, KEY_2, KEY_3, KEY_4]:
				_emote_roda(EMOTES[evento.scancode - KEY_1]["id"])
			elif evento.scancode in [KEY_B, KEY_ESCAPE]:
				roda_emotes.visible = false
				if jogando:
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			return
		if painel_e5 and painel_e5.visible and evento.scancode == KEY_ESCAPE:
			fechar_painel_e5()
			return
		if evento.scancode == KEY_B and jogando and not caindo:
			roda_emotes.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif evento.scancode == KEY_ESCAPE and jogando:
			if modo_especial != "":
				reiniciar()
			else:
				mostrar_menu()
		elif evento.scancode == KEY_H and jogando:
			ombro = -ombro
			mostrar_msg("Camera no ombro " + ("direito" if ombro > 0 else "esquerdo"))
			tocar("clique", -10)
		elif evento.scancode == KEY_F3:
			rotulo_debug.visible = not rotulo_debug.visible
		elif evento.scancode == KEY_SPACE and jogando:
			buffer_pulo = 0.12 # buffer de pulo (ideia 21)
		elif jogando and evento.scancode in [KEY_1, KEY_2, KEY_3]:
			trocar_arma(evento.scancode - KEY_1)
		elif jogando and evento.scancode == KEY_R:
			comecar_recarga()
		elif jogando and evento.scancode == KEY_G and not caindo:
			jogar_granada()
		elif jogando and evento.scancode == KEY_Q:
			var ids = GRANADAS.keys()
			granada_atual = ids[(ids.find(granada_atual) + 1) % ids.size()]
			mostrar_msg("Granada: " + GRANADAS[granada_atual] + " (x" + str(granadas_inv[granada_atual]) + ") - G joga")
			tocar("clique", -10)
		elif jogando and evento.scancode == KEY_4:
			usar_cura("bandagem")
		elif jogando and evento.scancode == KEY_5:
			usar_cura("kit")
		elif jogando and evento.scancode == KEY_6:
			usar_cura("suco")
		elif jogando and evento.scancode == KEY_7:
			usar_cura("escudo_cheio")
		elif jogando and evento.scancode == KEY_F:
			usar_mola()
		elif jogando and evento.scancode == KEY_V:
			if tem_skate:
				no_skate = not no_skate
				mostrar_msg("Skate de Madeira " + ("ligado: rapido e barulhento, sem atirar!" if no_skate else "guardado."))
				tocar("skate", -8)
			else:
				mostrar_msg("Voce ainda nao tem o Skate de Madeira.")
		elif jogando and evento.scancode == KEY_X and buggy_jogador != null:
			buzinar_buggy()
		elif jogando and evento.scancode == KEY_E:
			if not alternar_buggy():
				usar_tirolesa()
	# toque: metade esquerda move (joystick), direita olha (87)
	if jogando and toque_ui != null and toque_ui.visible:
		if evento is InputEventScreenTouch:
			var largura = get_viewport().get_visible_rect().size.x
			if evento.pressed:
				if evento.position.x < largura * 0.42 and toque_id_mover == -1:
					toque_id_mover = evento.index
				elif toque_id_olhar == -1:
					toque_id_olhar = evento.index
					toque_olhar_ultimo = evento.position
			else:
				if evento.index == toque_id_mover:
					toque_id_mover = -1
					toque_mover = Vector2.ZERO
				if evento.index == toque_id_olhar:
					toque_id_olhar = -1
		elif evento is InputEventScreenDrag:
			if evento.index == toque_id_mover:
				var centro = Vector2(126, get_viewport().get_visible_rect().size.y - 166)
				toque_mover = ((evento.position - centro) / 70.0).clamped(1.0)
			elif evento.index == toque_id_olhar:
				var delta_toque = evento.position - toque_olhar_ultimo
				toque_olhar_ultimo = evento.position
				cam_yaw -= delta_toque.x * 0.006 * sens_mult
				cam_pitch = clamp(cam_pitch - delta_toque.y * 0.006 * sens_mult, -1.0, 0.65)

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
	atualizar_emote(delta)
	if fim.visible and recompensa_partida["zins"] > 0 and recompensa_anim < 1.0:
		# conta animada moeda a moeda na tela de fim (51)
		recompensa_anim = min(1.0, recompensa_anim + delta / 1.2)
		var mostrado = int(recompensa_partida["zins"] * recompensa_anim)
		rotulo_fim_recompensa.text = "+%d Zins   +%d XP (Nv %d - %s)" % [mostrado,
			int(recompensa_partida["xp"] * recompensa_anim), nivel_conta(), titulo_conta()]
		if recompensa_anim >= 1.0:
			tocar("bau", -12)
	atualizar_rede(delta)
	if modo_teste:
		atualizar_teste(delta)
	if not jogando:
		if vitoria_danca and fim.visible:
			jogador.rotation.y += delta * 3.4
			jogador.translation.y = 1.15 + abs(sin(OS.get_ticks_msec() * 0.008)) * 0.55
			camera.translation = jogador.translation + Vector3(cos(OS.get_ticks_msec()*0.0006)*7.0, 2.6, sin(OS.get_ticks_msec()*0.0006)*7.0)
			camera.look_at(jogador.translation + Vector3(0,0.6,0), Vector3.UP)
			return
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
		# lobby (10): camera em arco lento em volta do personagem no palquinho,
		# com a ilha ao fundo; personagem gira devagar (para se estiver de emote)
		var t2 = OS.get_ticks_msec() * 0.00012
		if lobby_personagem and emote_no != lobby_personagem:
			lobby_personagem.rotation.y += delta * 0.45
		camera.translation = lobby_pos + Vector3(sin(t2) * 7.5, 2.4, cos(t2) * 7.5)
		camera.fov = 55
		camera.look_at(lobby_pos + Vector3(0, 0.7, 0), Vector3.UP)
		return
	tempo_partida += delta
	tiro_cooldown -= delta
	espalhamento = max(0.0, espalhamento - delta * 0.05)
	recuo = move_toward(recuo, 0.0, delta * 0.14)
	trauma = max(0.0, trauma - delta * 2.6)
	if not mira_alternar:
		mirando = Input.is_mouse_button_pressed(BUTTON_RIGHT) or toque_mirar
	comando_jogador["mirar"] = mirando
	comando_jogador["atirar"] = Input.is_mouse_button_pressed(BUTTON_LEFT) or toque_atirar
	atualizar_recarga(delta)
	atualizar_uso_item(delta)
	atualizar_granadas(delta)
	atualizar_flechas(delta)
	atualizar_eventos(delta)
	atualizar_especial(delta)
	if anuncio_timer > 0:
		anuncio_timer -= delta
		if anuncio_timer <= 0:
			rotulo_anuncio.text = ""
	if legenda_timer > 0:
		legenda_timer -= delta
		if legenda_timer <= 0:
			rotulo_legenda.text = ""
	if pimenta_timer > 0:
		pimenta_timer -= delta
		pimenta_tela.color.a = 0.32 * clamp(pimenta_timer, 0.0, 1.0) * (0.75 + 0.25 * sin(OS.get_ticks_msec() * 0.02))
	else:
		pimenta_tela.color.a = 0.0
	atualizar_toque_ui()
	if comando_jogador["atirar"] and not caindo and not rede_morto:
		var automatica = arma_atual >= 0 and ARMAS[armas_jogador[arma_atual]["id"]]["auto"]
		if automatica or not atirar_anterior:
			atirar()
	atirar_anterior = comando_jogador["atirar"]
	atualizar_camera(delta)
	atualizar_hud(delta)
	atualizar_mundo_e3(delta)
	pegar_loot()
	atualizar_zona(delta)
	atualizar_bots(delta)
	atualizar_buggies(delta)
	atualizar_zumbis(delta)
	atualizar_camera2(delta)

func _physics_process(delta):
	if not jogando or rede_morto:
		return
	var frente = Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var direita = Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var dir = Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir += frente
	if Input.is_key_pressed(KEY_S): dir -= frente
	if Input.is_key_pressed(KEY_D): dir += direita
	if Input.is_key_pressed(KEY_A): dir -= direita
	if toque_mover.length() > 0.12:
		dir += direita * toque_mover.x - frente * toque_mover.y
	dir = dir.normalized()
	comando_jogador["mover"] = dir
	if buggy_jogador != null:
		var acel = (1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0)
		var giro = (1.0 if Input.is_key_pressed(KEY_A) else 0.0) - (1.0 if Input.is_key_pressed(KEY_D) else 0.0)
		dirigir_buggy(delta, acel, giro, Input.is_key_pressed(KEY_SPACE))
		atualizar_jogador2(delta)
		return
	atualizar_jogador2(delta)
	if na_tirolesa != null:
		na_tirolesa["t"] += delta / max(0.4, na_tirolesa["duracao"])
		var tt = min(1.0, na_tirolesa["t"])
		var pos_t = na_tirolesa["de"].linear_interpolate(na_tirolesa["ate"], tt)
		pos_t.y -= sin(tt * PI) * 1.6 # barriga do cabo
		jogador.translation = pos_t
		vel_y = 0.0
		if tt >= 1.0:
			na_tirolesa = null
			tocar("pouso", -10)
			mostrar_msg("Chegou! Desce da tirolesa, campeao.")
		return
	comando_jogador["correr"] = Input.is_key_pressed(KEY_SHIFT)
	comando_jogador["agachar"] = Input.is_key_pressed(KEY_CONTROL) or Input.is_key_pressed(KEY_C)
	if caindo:
		# queda guiada pelo guarda-chuva (26)
		velocidade_queda = move_toward(velocidade_queda, -7.5, delta * 3.0)
		jogador.move_and_slide(dir * 11.0 + Vector3(0, velocidade_queda, 0), Vector3.UP)
		jogador.rotation.y = cam_yaw + PI
		guarda_chuva.rotation_degrees.z = sin(OS.get_ticks_msec() * 0.004) * 7.0
		if jogador.is_on_floor() or jogador.translation.y <= 1.2:
			caindo = false
			guarda_chuva.visible = false
			impacto(jogador.translation + Vector3(0,-1.05,0), Vector3.UP, "terra")
			tocar("pouso", -6)
			mostrar_msg("Pousou! Pegue loot e fique na Mare Roxa.")
		return
	agachado = Input.is_key_pressed(KEY_CONTROL) or Input.is_key_pressed(KEY_C)
	correndo = Input.is_key_pressed(KEY_SHIFT) and not agachado and not mirando
	var velocidade = 8.0
	if correndo:
		velocidade = 12.5
	elif agachado:
		velocidade = 4.2
	elif mirando:
		velocidade = 5.0
	if no_skate:
		velocidade = 15.5 # skate: rapido, barulhento, nao atira (48)
	# rio raso desacelera e respinga (29); ponte nao molha
	var estava_rio = no_rio
	no_rio = abs(jogador.translation.x - rio_x) < 5.5 and jogador.translation.y < 1.7
	if no_rio and not estava_rio and modo_especial == "":
		progresso["entradas_rio"] = int(progresso["entradas_rio"]) + 1
		verificar_conquista_secreta()
	if no_rio:
		velocidade *= 0.52
		respingo_timer -= delta
		if dir.length() > 0.1 and respingo_timer <= 0:
			respingo_timer = 0.34
			tocar("respingo", -12)
			impacto(jogador.translation + Vector3(0,-0.95,0), Vector3.UP, "agua")
			legenda_som("[respingo no rio]", jogador.translation)
			ultimo_tiro_pos = jogador.translation # bot perto ouve o respingo
			ultimo_tiro_tempo = tempo_partida
	elif estava_rio:
		tocar("respingo", -14, 0.8)
	for gm in gosmas: # gosma desacelera quem pisa (46)
		if gm["tempo"] > 0 and Vector2(jogador.translation.x, jogador.translation.z).distance_to(
				Vector2(gm["no"].translation.x, gm["no"].translation.z)) < 3.6:
			velocidade *= 0.45
	for mola in molas:
		mola["tempo"] -= delta
		if mola["tempo"] <= 0:
			mola["no"].visible = false
			mola["base"].visible = false
		elif jogador.is_on_floor() and Vector2(jogador.translation.x, jogador.translation.z).distance_to(
				Vector2(mola["no"].translation.x, mola["no"].translation.z)) < 1.1:
			vel_y = 17.0 # Mola de Circo: pulo alto (48)
			buffer_pulo = 0.0
			tocar("mola", -6)
			legenda_som("[mola de circo]", jogador.translation)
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
			tocar("skate" if no_skate else "passo", -13 if no_skate else -16)
			if no_skate:
				ultimo_tiro_pos = jogador.translation
				ultimo_tiro_tempo = tempo_partida

func atualizar_mundo_e3(delta):
	# espuma da agua pulsando (61)
	for esp in espumas:
		var base = esp.get_meta("base")
		var esc = base + sin(OS.get_ticks_msec() * 0.0012 + base) * 2.2
		esp.scale = Vector3(esc, 1, esc)
	# telhado some dentro de casa; porta abre ao chegar perto (7/33)
	for t in telhados:
		var local = t["casa"].to_local(jogador.translation)
		t["no"].visible = not (abs(local.x) < 5.6 and abs(local.z) < 4.7 and local.y < 4.4)
	for porta in portas:
		var perto = porta["casa"].to_local(jogador.translation).distance_to(Vector3(0,1,4.4)) < 3.2
		var alvo_aberta = 1.0 if perto else 0.0
		if perto and porta["aberta"] < 0.05:
			tocar("porta", -18)
		porta["aberta"] = move_toward(porta["aberta"], alvo_aberta, delta * 3.2)
		porta["no"].rotation_degrees.y = -95.0 * porta["aberta"]
	# corpo do eliminado cai, gira e some (23)
	for m in mortos_anim:
		m["tempo"] += delta
		m["corpo"].rotation_degrees.x = min(88.0, m["tempo"] * 260.0)
		if m["tempo"] > 0.75:
			m["corpo"].translation.y -= delta * 1.6
		if m["tempo"] > 1.35:
			m["corpo"].visible = false
	# lugar nomeado atual (25): placa grande no HUD ao entrar
	var achou = ""
	for lug in lugares:
		if Vector2(jogador.translation.x, jogador.translation.z).distance_to(lug["pos"]) < lug["raio"]:
			achou = lug["nome"]
			break
	if achou != lugar_atual:
		lugar_atual = achou
		if achou != "":
			rotulo_lugar.text = achou
			rotulo_lugar.modulate.a = 1.0
	if rotulo_lugar.modulate.a > 0:
		rotulo_lugar.modulate.a = max(0.0, rotulo_lugar.modulate.a - delta * 0.28)
	if coleta_timer > 0:
		coleta_timer -= delta
		if coleta_timer <= 0:
			rotulo_coleta.text = ""
	atualizar_resolucao_dinamica(delta)

func atualizar_resolucao_dinamica(delta):
	# resolucao dinamica automatica (76): mantem liso sem o jogador mexer
	fps_timer += delta
	if fps_timer < 1.0:
		return
	fps_timer = 0.0
	var fps = Engine.get_frames_per_second()
	if fps < 45 and fps > 0:
		fps_baixo_tempo += 1.0
	else:
		fps_baixo_tempo = 0.0
	var nova = escala_resolucao
	if fps_baixo_tempo >= 3.0 and escala_resolucao > 0.6:
		nova = max(0.6, escala_resolucao - 0.05)
		fps_baixo_tempo = 0.0
	elif fps > 58 and escala_resolucao < 1.0:
		nova = min(1.0, escala_resolucao + 0.05)
	if nova != escala_resolucao:
		aplicar_escala_resolucao(nova)

func aplicar_escala_resolucao(nova):
	# Godot 3.3: renderiza internamente menor e estica para a janela (76)
	escala_resolucao = nova
	var base = Vector2(1280, 720) * escala_resolucao
	get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_VIEWPORT,
		SceneTree.STRETCH_ASPECT_EXPAND, base)

func atualizar_camera(delta):
	# camera de ombro de verdade (ideia 4): mira aproxima, troca de ombro,
	# nao atravessa parede e suaviza sem atrasar a mira
	var alvo = jogador.translation + Vector3(0, 1.85, 0)
	var distancia = 3.4 if mirando else 7.2
	if buggy_jogador != null:
		alvo = buggy_jogador["no"].translation + Vector3(0, 1.6, 0)
		distancia = 11.0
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
		var forca = trauma * trauma * 0.055 * (0.3 if reduzir_tremida else 1.0)
		camera.rotate_object_local(Vector3.RIGHT, rand_range(-forca, forca))
		camera.rotate_object_local(Vector3.UP, rand_range(-forca, forca))
	# FOV: mira estreita, corrida abre um pouco (ideias 4 e 21)
	var fov_alvo = 70.0
	if mirando:
		fov_alvo = 54.0
		if arma_atual >= 0:
			fov_alvo -= ARMAS[armas_jogador[arma_atual]["id"]]["zoom"]
			if "mira" in armas_jogador[arma_atual]["acessorios"]:
				fov_alvo -= 7.0
	elif correndo:
		fov_alvo = 74.0
	camera.fov = lerp(camera.fov, fov_alvo, delta * 10.0)

func atualizar_hud(delta):
	var vivos = vivos_total()
	if modo_partida == "zumbis":
		var z_vivos = 0
		for z in zumbis:
			if z["vivo"]: z_vivos += 1
		rotulo_info.text = "ONDA %d/5    ZUMBIS %d    ABATES %d" % [max(1, onda_zumbi), z_vivos, zumbis_abates]
	elif modo_partida != "":
		rotulo_info.text = "%s   VIVOS %d    ABATES %d" % [MODOS_E6[modo_partida]["nome"].to_upper(), vivos, abates]
	else:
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
		var a = armas_jogador[arma_atual]
		var def = ARMAS[a["id"]]
		rotulo_municao.text = "%d / %d" % [a["pente"], reserva[def["municao"]]]
		rotulo_municao.add_color_override("font_color", COR_CORAL if a["pente"] <= 3 else COR_TEXTO)
		var extras = ""
		if not a["acessorios"].empty():
			var nomes_ac = []
			for ac in a["acessorios"]: nomes_ac.append(ACESSORIOS[ac])
			extras = "  [" + PoolStringArray(nomes_ac).join(", ") + "]"
		rotulo_arma.text = "%d. %s - %s%s" % [arma_atual + 1, def["nome"], RARIDADES[a["raridade"]]["nome"], extras]
		rotulo_arma.add_color_override("font_color", RARIDADES[a["raridade"]]["cor"])
	else:
		rotulo_municao.text = "sem arma"
		rotulo_municao.add_color_override("font_color", Color(0.85, 0.88, 0.95))
		rotulo_arma.text = "pegue uma arma no chao"
		rotulo_arma.add_color_override("font_color", Color(0.85,0.88,0.95))
	rotulo_inventario.text = "G %s x%d | 4 Bandagem x%d  5 Kit x%d  6 Suco x%d  7 Escudo x%d | F Mola x%d%s%s" % [
		GRANADAS[granada_atual], granadas_inv[granada_atual], curas_inv["bandagem"], curas_inv["kit"],
		curas_inv["suco"], curas_inv["escudo_cheio"], molas_inv, "  V Skate" if tem_skate else "",
		("  |  BUGGY %d km/h - E sai, X buzina" % int(abs(buggy_jogador["vel"]) * 3.6)) if buggy_jogador != null else ("  |  E entra no Buggy" if buggy_perto() != null else "")]
	# barra circular virou barra clara de uso/recarga (47/50)
	var progresso_uso = -1.0
	if usando_item != "":
		progresso_uso = 1.0 - uso_timer / uso_total
	elif recarregando > 0:
		progresso_uso = 1.0 - recarregando / recarga_total
	barra_uso_fundo.visible = progresso_uso >= 0.0
	barra_uso.visible = progresso_uso >= 0.0
	if progresso_uso >= 0.0:
		barra_uso.margin_right = -128 + 256 * clamp(progresso_uso, 0.0, 1.0)
		barra_uso.color = Color(0.4,0.95,0.5) if usando_item != "" else Color(1,0.8,0.3)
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
		minimapa.revelados = []
		if tempo_partida < revelados_ate:
			for b in bots:
				if b["vivo"] and b["corpo"].translation.distance_to(Vector3(16,1,-20)) < 55.0:
					minimapa.revelados.append(Vector2(b["corpo"].translation.x, b["corpo"].translation.z))
		minimapa.update()
	if rotulo_debug.visible:
		rotulo_debug.text = "FPS %d | desenhos %d | objetos %d | %s | resolucao %d%%" % [
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_OBJECTS_IN_FRAME),
			nomes_qualidade[qualidade], int(escala_resolucao * 100)]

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

func aplicar_item(tipo, dados = {}):
	tocar("pegar", -5)
	var nome_mostrar = tipo
	if tipo == "arma":
		var dados_arma = dados if dados.has("arma") else arma_aleatoria(2)
		# troca so se a nova for melhor ou houver slot livre; senao vira municao
		var nova_forca = ARMAS[dados_arma["arma"]]["dano"] * RARIDADES[dados_arma["raridade"]]["dano"]
		var atual_forca = 0.0
		if arma_atual >= 0:
			var atual = armas_jogador[arma_atual]
			atual_forca = ARMAS[atual["id"]]["dano"] * RARIDADES[atual["raridade"]]["dano"]
		if armas_jogador.size() < 3 or nova_forca >= atual_forca:
			dar_arma(dados_arma["arma"], dados_arma["raridade"], [])
			nome_mostrar = ARMAS[dados_arma["arma"]]["nome"] + " (" + RARIDADES[dados_arma["raridade"]]["nome"] + ")"
			mostrar_msg("Pegou " + nome_mostrar + "! 1/2/3 troca, R recarrega.")
			if dados_arma["raridade"] >= 3:
				tocar("bau", -6)
		else:
			reserva[ARMAS[dados_arma["arma"]]["municao"]] += 16
			nome_mostrar = "Municao da " + ARMAS[dados_arma["arma"]]["nome"] + " +16"
	elif tipo == "acessorio":
		var ac = dados.get("acessorio", "mira")
		nome_mostrar = ACESSORIOS[ac]
		if arma_atual >= 0 and not ac in armas_jogador[arma_atual]["acessorios"]:
			armas_jogador[arma_atual]["acessorios"].append(ac)
			if ac == "pente":
				armas_jogador[arma_atual]["pente"] = tamanho_pente(armas_jogador[arma_atual])
				sincronizar_municao()
			reconstruir_arma_visual()
			mostrar_msg(nome_mostrar + " instalado e visivel na arma!")
		else:
			if not ac in acessorios_guardados:
				acessorios_guardados.append(ac)
			mostrar_msg(nome_mostrar + " guardado: instala na proxima arma nova.")
	elif tipo == "granada":
		var g = dados.get("granada", "explosiva")
		granadas_inv[g] += 1
		granada_atual = g
		nome_mostrar = GRANADAS[g] + " (G joga, Q troca)"
	elif tipo in ["bandagem","kit","suco","escudo_cheio"]:
		curas_inv[tipo] += 1
		nome_mostrar = {"bandagem":"Bandagem (tecla 4, 3s)","kit":"Kit Medico (tecla 5, 6s)",
			"suco":"Suco ZIM escudo (tecla 6)","escudo_cheio":"Escudo Cheio (tecla 7)"}[tipo]
		if modo_especial == "tutorial" and tutorial_passo == 2 and tipo == "bandagem":
			vida = 65.0
			avancar_tutorial()
	elif tipo == "mola":
		molas_inv += 1
		nome_mostrar = "Mola de Circo (tecla F coloca no chao)"
	elif tipo == "skate":
		tem_skate = true
		nome_mostrar = "Skate de Madeira (tecla V liga/desliga)"
	elif tipo == "municao":
		var tipo_mun = dados.get("municao", "pesada")
		reserva[tipo_mun] += 24
		nome_mostrar = "Municao " + MUNICOES[tipo_mun]["nome"] + " +24"
	elif tipo == "cura":
		curas_inv["bandagem"] += 1
		nome_mostrar = "Bandagem (tecla 4)"
	elif tipo == "escudo":
		curas_inv["suco"] += 1
		nome_mostrar = "Suco ZIM (tecla 6)"
	elif tipo == "caixa":
		reserva["pesada"] += 18
		reserva["leve"] += 18
		curas_inv["bandagem"] += 1
		granadas_inv["explosiva"] += 1
		nome_mostrar = "Caixa do eliminado: municao, bandagem e granada"
	rotulo_coleta.text = "+ " + nome_mostrar
	coleta_timer = 1.9

func pegar_loot():
	if rede_modo == "cliente" and rede_partida and not rede_morto:
		# cliente nao pega sozinho: pede e o host confere a distancia (95)
		for i in range(itens.size()):
			var it = itens[i]
			if it["pego"]:
				continue
			it["no"].rotate_y(0.03)
			it["no"].translation.y = it["base_y"] + sin(OS.get_ticks_msec() * 0.004 + it["no"].translation.x) * 0.09
			if jogador.translation.distance_to(it["no"].translation) < 2.6 and tempo_partida > it.get("pedido_ate", 0.0):
				it["pedido_ate"] = tempo_partida + 0.6
				rpc_id(1, "_rede_pedido_loot", i)
		for j in range(baus.size()):
			if not baus[j]["aberto"] and jogador.translation.distance_to(baus[j]["no"].translation) < 2.8:
				if tempo_partida > baus[j].get("pedido_ate", 0.0):
					baus[j]["pedido_ate"] = tempo_partida + 0.8
					rpc_id(1, "_rede_pedido_bau", j)
			if baus[j]["aberto"] and baus[j]["anim"] < 1.0:
				baus[j]["anim"] = min(1.0, baus[j]["anim"] + 0.03)
				baus[j]["tampa"].rotation_degrees.x = -105.0 * baus[j]["anim"]
				baus[j]["luz"].visible = baus[j]["anim"] < 0.9
		return
	for item in itens:
		if item["pego"]:
			continue
		if item["voando"] > 0:
			# item voa pra voce encolhendo (22)
			item["voando"] += 0.045
			var alvo = jogador.translation + Vector3(0, 0.4, 0)
			item["no"].translation = item["no"].translation.linear_interpolate(alvo, min(1.0, item["voando"] * 1.6))
			var esc = max(0.05, 1.0 - item["voando"])
			item["no"].scale = Vector3(esc, esc, esc)
			if item["voando"] >= 0.62:
				item["pego"] = true
				item["no"].visible = false
				aplicar_item(item["tipo"], item.get("dados", {}))
				if rede_modo == "host" and rede_partida:
					rpc("_rede_item_pego", itens.find(item))
			continue
		item["no"].rotate_y(0.03)
		item["no"].translation.y = item["base_y"] + sin(OS.get_ticks_msec() * 0.004 + item["no"].translation.x) * 0.09
		if jogador.translation.distance_to(item["no"].translation) < 2.4:
			item["voando"] = 0.01
	# baus: chega perto, tampa gira, luz sai, loot aparece (22)
	for bau in baus:
		if bau["aberto"]:
			if bau["anim"] < 1.0:
				bau["anim"] = min(1.0, bau["anim"] + 0.03)
				bau["tampa"].rotation_degrees.x = -105.0 * bau["anim"]
				bau["luz"].visible = bau["anim"] < 0.9
				var esc = 1.0 + bau["anim"] * 1.6
				bau["luz"].scale = Vector3(esc, esc, esc)
			continue
		if jogador.translation.distance_to(bau["no"].translation) < 2.6:
			bau["aberto"] = true
			tocar("bau", -4)
			if modo_especial == "":
				progresso["baus_total"] = int(progresso["baus_total"]) + 1
				registrar_evento_missao("baus", 1)
			mostrar_msg("Bau aberto! Loot bom pra voce.")
			var base = bau["no"].translation
			criar_item("arma", base + Vector3(1.6, 0.55, 0.8), arma_aleatoria(3))
			criar_item("acessorio", base + Vector3(-1.6, 0.55, 0.8),
				{"acessorio": ACESSORIOS.keys()[randi() % ACESSORIOS.size()]})
			criar_item("kit", base + Vector3(0, 0.55, 1.9))
			if rede_modo == "host" and rede_partida:
				rpc("_rede_bau_aberto", baus.find(bau))
				for k in range(itens.size() - 3, itens.size()):
					rpc("_rede_criar_item", itens[k]["tipo"], itens[k]["no"].translation, itens[k]["dados"])

# ---------- tiro ----------
func atirar():
	if tiro_cooldown > 0 or recarregando > 0 or na_tirolesa != null:
		return
	if buggy_jogador != null:
		tiro_cooldown = 0.3
		mostrar_msg("Maos no volante! E sai do Buggy para atirar.")
		return
	if no_skate:
		tiro_cooldown = 0.3
		mostrar_msg("No skate nao da para atirar! V guarda o skate.")
		return
	if arma_atual < 0:
		tiro_cooldown = 0.35
		mostrar_msg("Voce esta sem arma! Procure loot no chao.")
		return
	var a = armas_jogador[arma_atual]
	var def = ARMAS[a["id"]]
	if a["pente"] <= 0:
		tiro_cooldown = 0.32
		tocar("vazio", -4) # arma vazia faz "clic" e tenta recarregar (50)
		legenda_som("[clic: sem municao]", jogador.translation)
		comecar_recarga()
		return
	usando_item = "" # atirar cancela cura/escudo (47)
	tiro_cooldown = def["intervalo"]
	a["pente"] -= 1
	sincronizar_municao()
	var abafado = "abafador" in a["acessorios"]
	var som_arma = {"trovao":"escopeta","olho":"rifle","arco":"arco"}.get(a["id"], "tiro")
	tocar(som_arma, -13 if abafado else -3, 0.75 if abafado else 1.0)
	if not abafado and a["id"] != "arco": # arco e silencioso; abafador entrega menos (45)
		ultimo_tiro_pos = jogador.translation
		ultimo_tiro_tempo = tempo_partida
	var base = def["esp"] * RARIDADES[a["raridade"]]["esp"] * (0.45 if mirando else 1.0)
	if agachado:
		base *= 0.6
	if "cano" in a["acessorios"]:
		base *= 0.55
	var esp = base + espalhamento
	espalhamento = min(0.03, espalhamento + def["esp"] * 0.55)
	recuo = min(0.1, recuo + def["recuo"])
	cam_yaw += rand_range(-0.0016, 0.0016) * (def["recuo"] * 50.0)
	trauma = min(1.0, trauma + def["recuo"] * 6.0)
	if a["id"] != "arco":
		capsula()
	var origem = camera.translation
	var base_cam = camera.global_transform.basis
	if def.get("projetil", false):
		# flecha de verdade: voa e cai com a gravidade (43)
		var dir_flecha = (-base_cam.z + base_cam.x * rand_range(-esp, esp) + base_cam.y * rand_range(-esp, esp)).normalized()
		var no = caixa(self, arma_ponta.global_transform.origin, Vector3(0.05,0.05,0.85), Color(0.72,0.55,0.3), false)
		no.look_at_from_position(no.translation, no.translation + dir_flecha, Vector3.UP)
		flechas.append({"no": no, "vel": dir_flecha * 46.0, "dano": def["dano"] * RARIDADES[a["raridade"]]["dano"], "tempo": 3.0})
		if rede_modo == "cliente" and rede_partida:
			rpc_id(1, "_rede_pedido_tiro", origem, dir_flecha, a["id"], a["raridade"])
		elif rede_modo == "host" and rede_partida:
			rpc_unreliable("_rede_tracante", arma_ponta.global_transform.origin,
				arma_ponta.global_transform.origin + dir_flecha * 60.0, RARIDADES[a["raridade"]]["cor"])
		return
	if rede_modo == "cliente" and rede_partida:
		var dir_pedido = (-base_cam.z + base_cam.x * rand_range(-esp, esp) + base_cam.y * rand_range(-esp, esp)).normalized()
		rpc_id(1, "_rede_pedido_tiro", origem, dir_pedido, a["id"], a["raridade"])
	var balins = int(def.get("balins", 1))
	for balim in range(balins):
		var dir = (-base_cam.z + base_cam.x * rand_range(-esp, esp) + base_cam.y * rand_range(-esp, esp)).normalized()
		var destino = origem + dir * def["alcance"]
		var espaco = get_world().direct_space_state
		var acerto = espaco.intersect_ray(origem, destino, [jogador])
		var ponto = destino
		if acerto.has("position"):
			ponto = acerto["position"]
		tracante(arma_ponta.global_transform.origin, ponto, RARIDADES[a["raridade"]]["cor"])
		if rede_modo == "host" and rede_partida and balim == 0:
			rpc_unreliable("_rede_tracante", arma_ponta.global_transform.origin, ponto, RARIDADES[a["raridade"]]["cor"])
		if balim == 0:
			impacto(arma_ponta.global_transform.origin, dir, "corpo")
		if acerto.has("collider"):
			var alvo = acerto["collider"]
			var dist = origem.distance_to(ponto)
			var queda_dano = clamp(1.15 - dist / max(40.0, def["alcance"]), 0.35, 1.0)
			if abafado and dist > 45.0:
				queda_dano *= 0.8 # abafador: dano longe menor (45)
			if alvo.has_meta("bot"):
				var i = int(alvo.get_meta("bot"))
				if modo_especial != "" and not bots[i]["corpo"].visible:
					continue
				var cabeca = ponto.y - bots[i]["corpo"].translation.y > 0.72
				var dano = def["dano"] * RARIDADES[a["raridade"]]["dano"] * queda_dano * (1.8 if cabeca else 1.0)
				hitmarker_timer = 0.22
				hitmarker.add_color_override("font_color", Color(1, 0.82, 0.25) if cabeca else Color(1, 1, 1))
				tocar("tic_cabeca" if cabeca else "tic", -5)
				mostrar_dano(i, dano, ponto + Vector3(0, 0.5, 0), cabeca)
				impacto(ponto, acerto.get("normal", Vector3.UP), "corpo")
				danificar_bot(i, dano, true, dir)
			elif alvo.has_meta("remoto"):
				var rid = int(alvo.get_meta("remoto"))
				if rede_modo == "host" and rede_partida and rede_remotos.has(rid):
					var cabeca_r = ponto.y - rede_remotos[rid]["corpo"].translation.y > 0.72
					var dano_r = def["dano"] * RARIDADES[a["raridade"]]["dano"] * queda_dano * (1.8 if cabeca_r else 1.0)
					hitmarker_timer = 0.22
					hitmarker.add_color_override("font_color", Color(1, 0.82, 0.25) if cabeca_r else Color(1, 1, 1))
					tocar("tic_cabeca" if cabeca_r else "tic", -5)
					mostrar_dano(2000 + rid % 900, dano_r, ponto + Vector3(0, 0.5, 0), cabeca_r)
					impacto(ponto, acerto.get("normal", Vector3.UP), "corpo")
					danificar_remoto(rid, dano_r, 1, rede_nome)
			elif alvo.has_meta("zumbi"):
				var zi = int(alvo.get_meta("zumbi"))
				var cabeca_z = ponto.y - zumbis[zi]["corpo"].translation.y > 0.72
				var dano_z = def["dano"] * RARIDADES[a["raridade"]]["dano"] * queda_dano * (1.8 if cabeca_z else 1.0)
				hitmarker_timer = 0.22
				tocar("tic_cabeca" if cabeca_z else "tic", -5)
				mostrar_dano(1000 + zi, dano_z, ponto + Vector3(0, 0.5, 0), cabeca_z)
				impacto(ponto, acerto.get("normal", Vector3.UP), "corpo")
				danificar_zumbi(zi, dano_z, true, dir)
			elif alvo.has_meta("buggy"):
				danificar_buggy(buggies[int(alvo.get_meta("buggy"))], def["dano"] * 0.8)
				impacto(ponto, acerto.get("normal", Vector3.UP), "pedra")
				tocar("impacto", -12, 0.7)
			elif alvo.has_meta("alvo"):
				acertar_alvo(int(alvo.get_meta("alvo")), def["dano"], ponto)
			else:
				var tipo = alvo.get_meta("material") if alvo.has_meta("material") else "pedra"
				impacto(ponto, acerto.get("normal", Vector3.UP), tipo)
				tocar("impacto", -16, 0.8 if tipo == "madeira" else 1.25)

func acertar_alvo(indice, dano, ponto):
	if indice < 0 or indice >= alvos.size() or alvos[indice]["caido"]:
		return
	alvos[indice]["caido"] = true
	alvos[indice]["tempo"] = 0.0
	hitmarker_timer = 0.25
	tocar("tic_cabeca", -5)
	impacto(ponto, Vector3.UP, "madeira")
	rotulo_coleta.text = "ALVO! Dano " + str(int(dano))
	coleta_timer = 1.4
	if modo_especial == "tutorial" and tutorial_passo == 1:
		avancar_tutorial()

func atualizar_flechas(delta):
	for f in flechas:
		if f["tempo"] <= 0:
			continue
		f["tempo"] -= delta
		var de = f["no"].translation
		f["vel"].y -= 13.0 * delta
		var ate = de + f["vel"] * delta
		var espaco = get_world().direct_space_state
		var acerto = espaco.intersect_ray(de, ate, [jogador])
		f["no"].translation = ate
		if f["vel"].length() > 1.0:
			f["no"].look_at_from_position(ate, ate + f["vel"].normalized(), Vector3.UP)
		if acerto.has("collider"):
			f["tempo"] = 0.0
			f["no"].visible = false
			var alvo = acerto["collider"]
			if alvo.has_meta("bot"):
				var i = int(alvo.get_meta("bot"))
				var cabeca = acerto["position"].y - bots[i]["corpo"].translation.y > 0.72
				hitmarker_timer = 0.22
				mostrar_dano(i, f["dano"] * (1.8 if cabeca else 1.0), acerto["position"] + Vector3(0,0.5,0), cabeca)
				danificar_bot(i, f["dano"] * (1.8 if cabeca else 1.0), true, f["vel"].normalized())
			elif alvo.has_meta("remoto"):
				var rid2 = int(alvo.get_meta("remoto"))
				if rede_modo == "host" and rede_partida and rede_remotos.has(rid2):
					hitmarker_timer = 0.22
					mostrar_dano(2000 + rid2 % 900, f["dano"], acerto["position"] + Vector3(0,0.5,0), false)
					danificar_remoto(rid2, f["dano"], 1, rede_nome)
			elif alvo.has_meta("zumbi"):
				var zi2 = int(alvo.get_meta("zumbi"))
				hitmarker_timer = 0.22
				mostrar_dano(1000 + zi2, f["dano"], acerto["position"] + Vector3(0,0.5,0), false)
				danificar_zumbi(zi2, f["dano"], true, f["vel"].normalized())
			elif alvo.has_meta("alvo"):
				acertar_alvo(int(alvo.get_meta("alvo")), f["dano"], acerto["position"])
			else:
				impacto(acerto["position"], acerto.get("normal", Vector3.UP), "madeira")
		elif f["tempo"] <= 0:
			f["no"].visible = false

func danificar_bot(i, dano, foi_jogador, dir_tiro = Vector3.ZERO):
	if rede_modo == "cliente" and rede_partida:
		return # dano em bot so o host aplica (95)
	var b = bots[i]
	if not b["vivo"]:
		return
	if b.get("escudo_bot", 0.0) > 0:
		var absorve = min(b["escudo_bot"], dano)
		b["escudo_bot"] -= absorve
		dano -= absorve
	b["vida"] -= dano
	if foi_jogador and modo_especial == "":
		progresso["dano_total"] = int(progresso["dano_total"]) + int(dano)
		registrar_evento_missao("dano", int(dano))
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
		b["corpo"].set_collision_layer(0)
		b["corpo"].set_collision_mask(0)
		# cai girando e some em particulas da cor dele; caixa de loot fica (23)
		mortos_anim.append({"corpo": b["corpo"], "tempo": 0.0, "cor": b["cor"]})
		impacto(b["corpo"].translation + Vector3(0,0.4,0), Vector3.UP, "corpo")
		criar_item("caixa", Vector3(b["corpo"].translation.x, 0.55, b["corpo"].translation.z))
		if rede_modo == "host" and rede_partida:
			rpc("_rede_criar_item", "caixa", Vector3(b["corpo"].translation.x, 0.55, b["corpo"].translation.z), {})
		if foi_jogador:
			abates += 1
			registrar_evento_missao("abates", 1)
			hitmarker_timer = 0.35
			hitmarker.add_color_override("font_color", Color(1, 0.25, 0.2))
			tocar("eliminacao", -4)
			tocar("zim", -3) # assinatura do jogo (100)
			# hit-stop curtinho so na eliminacao (ideia 17)
			Engine.time_scale = 0.08
			hitstop_ate = OS.get_ticks_msec() + 55
			rotulo_coleta.text = "VOCE ELIMINOU " + b["nome"] + "!"
			coleta_timer = 2.2
			mostrar_msg("ZIM! Caixa de loot dele ficou no chao.")
			adicionar_feed("Voce eliminou " + b["nome"], COR_LIMA)
		else:
			adicionar_feed(b["nome"] + " caiu na ilha", Color(0.85, 0.88, 0.95))
			tocar_distancia("eliminacao", b["corpo"].translation, 0.8) # som abafado longe (38/73)
		checar_top5()
		verificar_fim()

func danificar_jogador(dano, origem = null):
	if not jogando or tempo_partida < invulneravel_ate or rede_morto:
		return
	if rede_modo == "cliente" and rede_partida:
		# vida e do host (95): aqui so tremida/som/indicador; o numero
		# de verdade chega em _rede_minha_vida
		if origem != null:
			tocar("dano", -7)
			trauma = min(1.0, trauma + 0.45)
			var para_o = origem - jogador.translation
			var rel = atan2(-para_o.x, -para_o.z) - cam_yaw
			var centro_t = get_viewport().get_visible_rect().size * 0.5
			var raio_t = min(centro_t.x, centro_t.y) * 0.62
			indicador_dano.rect_position = centro_t + Vector2(sin(rel), -cos(rel)) * raio_t - Vector2(32, 5)
			indicador_dano.rect_rotation = rad2deg(rel)
			dano_dir_timer = 0.7
		return
	if buggy_jogador != null and origem != null:
		# a lataria do Buggy segura parte do tiro (49), mas ele quebra
		danificar_buggy(buggy_jogador, dano * 0.55)
		dano *= 0.45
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
		if rede_partida:
			rede_morrer_local(vivos_total()) # assiste; host segue simulando
		elif modo_partida == "dividida" and jogador2 != null and p2_vida > 0:
			vida = 100.0
			escudo = 0.0
			invulneravel_ate = tempo_partida + 3.0
			jogador.translation = jogador2.translation + Vector3(2.5, 0.2, 0)
			mostrar_msg("Jogador 1 voltou perto do amigo! (tela dividida)")
			tocar("bau", -6)
		else:
			fim_de_partida(false)

# ---------- zona em fases claras (ideia 30) ----------
func atualizar_zona(delta):
	if modo_partida == "zumbis":
		return # nas ondas quem aperta e o zumbi, nao a Mare Roxa
	if rede_modo == "cliente" and rede_partida:
		# zona e do host: aqui so o visual acompanha o estado recebido (95)
		zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
		zona_borda.scale = Vector3(zona_raio, 1, zona_raio)
		zona_borda.translation.y = 0.8 + 0.35 * sin(OS.get_ticks_msec() * 0.005)
		if Vector2(jogador.translation.x, jogador.translation.z).length() > zona_raio:
			if int(tempo_partida * 2) % 4 == 0:
				mostrar_msg("Voce esta fora da zona!")
		return
	var raios = [190.0, 130.0, 82.0, 48.0, 26.0, 12.0]
	var danos = [1.0, 2.0, 4.0, 7.0, 10.0, 12.0]
	if zona_encolhendo:
		zona_raio = move_toward(zona_raio, zona_alvo, delta * zona_velocidade)
		if zona_raio <= zona_alvo + 0.01:
			zona_encolhendo = false
			zona_tempo = zona_intervalo
			mostrar_msg("A zona parou... por enquanto.")
	else:
		zona_tempo -= delta
		if zona_tempo <= 0 and zona_fase < raios.size() - 1:
			zona_fase += 1
			zona_alvo = raios[zona_fase]
			zona_encolhendo = true
			tocar("zona", -5)
			anunciar("A zona esta fechando!")
			legenda_som("[zona fechando]", jogador.translation)
			mostrar_msg("A zona esta encolhendo! Corra para dentro!")
			adicionar_feed("Zona fase %d: dano %d/s fora dela" % [zona_fase, int(danos[zona_fase])], Color(0.85, 0.7, 1))
	zona_visual.scale = Vector3(zona_raio, 1, zona_raio)
	zona_borda.scale = Vector3(zona_raio, 1, zona_raio)
	zona_borda.translation.y = 0.8 + 0.35 * sin(OS.get_ticks_msec() * 0.005)
	var dist_jogador = Vector2(jogador.translation.x, jogador.translation.z).length()
	if dist_jogador > zona_raio and not rede_morto:
		danificar_jogador(delta * danos[zona_fase])
		if int(tempo_partida * 2) % 4 == 0:
			mostrar_msg("Voce esta fora da zona!")
	if rede_modo == "host" and rede_partida:
		for id in rede_remotos:
			var r = rede_remotos[id]
			if r["vivo"] and Vector2(r["corpo"].translation.x, r["corpo"].translation.z).length() > zona_raio:
				danificar_remoto(id, delta * danos[zona_fase], 0, "a Mare Roxa")

# ---------- bots humanos (ideias 5 e 34-42) ----------
func bot_enxerga(b, alvo_pos):
	# percepcao honesta (35): cone de 100 graus + linha de visao de verdade
	var corpo = b["corpo"]
	var olho = corpo.translation + Vector3(0, 0.9, 0)
	var para = alvo_pos - olho
	var dist = para.length()
	if dist > 65.0:
		return false
	var frente = Vector3(sin(corpo.rotation.y), 0, cos(corpo.rotation.y))
	var dir_plana = Vector3(para.x, 0, para.z).normalized()
	if dist > 7.0 and frente.dot(dir_plana) < 0.64: # fora do cone (~100 graus)
		return false
	var espaco = get_world().direct_space_state
	if linha_bloqueada_por_fumaca(olho, alvo_pos):
		return false
	var batida = espaco.intersect_ray(olho, alvo_pos, [corpo])
	if batida.has("position") and olho.distance_to(batida["position"]) < dist - 1.2:
		return false # parede no meio: nao ve
	return true

func bot_pensar(i):
	# decisao em turnos (42): roda a cada 0,15-0,3s, longe 1x/s
	var b = bots[i]
	var corpo = b["corpo"]
	var dist_jogador = corpo.translation.distance_to(jogador.translation)
	b["pensar"] = 1.0 if dist_jogador > 120.0 else rand_range(0.15, 0.3)
	var params = params_dificuldade()
	# percepcao do jogador com atraso humano (5/36)
	if bot_enxerga(b, jogador.translation + Vector3(0, 0.4, 0)):
		if not b["viu_jogador"]:
			b["reacao"] = rand_range(params["reacao"][0], params["reacao"][1])
			if b["personalidade"] == "agressivo": b["reacao"] *= 0.7
			if b["personalidade"] == "medroso": b["reacao"] *= 1.3
		b["viu_jogador"] = true
		b["ultima_pos"] = jogador.translation
		b["perdeu_tempo"] = 0.0
	else:
		b["perdeu_tempo"] += b["pensar"]
		if b["perdeu_tempo"] > 2.0:
			b["viu_jogador"] = false # perdeu atras da parede: vai a ultima posicao (35)
	# ouve tiro a 60m e passo a 12m (35)
	var ouviu = false
	if tempo_partida - ultimo_tiro_tempo < 1.2 and corpo.translation.distance_to(ultimo_tiro_pos) < 60.0:
		ouviu = true
	if dist_jogador < 12.0 and (correndo or not jogador.is_on_floor()):
		ouviu = true
	# bot esperto com item (40): pega arma melhor/escudo/cura do chao perto
	for item in itens:
		if item["pego"] or item["voando"] > 0:
			continue
		if corpo.translation.distance_to(item["no"].translation) > 3.2:
			continue
		if item["tipo"] == "arma":
			var dados = item.get("dados", {})
			var forca_nova = ARMAS.get(dados.get("arma","piu"), ARMAS["piu"])["dano"] * RARIDADES[dados.get("raridade",0)]["dano"]
			var forca_atual = ARMAS[b["arma_id"]]["dano"] * RARIDADES[b["raridade"]]["dano"]
			if forca_nova > forca_atual:
				b["arma_id"] = dados.get("arma", "piu")
				b["raridade"] = dados.get("raridade", 0)
				var visual_bot = corpo.get_node_or_null("ArmaBot")
				if visual_bot:
					visual_bot.material_override = mat(RARIDADES[b["raridade"]]["cor"])
					visual_bot.scale = Vector3(1, 1, 1.5 if b["arma_id"] == "olho" else 1.0)
				item["pego"] = true
				item["no"].visible = false
				tocar_distancia("pegar", corpo.translation, 0.85)
				break
		elif item["tipo"] in ["suco","escudo_cheio","escudo"] and b["escudo_bot"] < 25.0:
			b["escudo_bot"] = 50.0 if item["tipo"] == "escudo_cheio" else min(50.0, b["escudo_bot"] + 25.0)
			item["pego"] = true
			item["no"].visible = false
			tocar_distancia("suco", corpo.translation, 0.85)
			break
		elif item["tipo"] == "granada":
			b["granadas_bot"] += 1
			item["pego"] = true
			item["no"].visible = false
			break
	# granada rara: jogador escondido atras de cobertura ou bem perto (40/46)
	if b["viu_jogador"] and b["granadas_bot"] > 0 and dist_jogador > 10.0 and dist_jogador < 34.0 and randf() < 0.012:
		b["granadas_bot"] -= 1
		var no_g = esfera(self, corpo.translation + Vector3(0,1.6,0), 0.3, Color(0.3,0.55,0.25))
		var dir_g = (jogador.translation - corpo.translation)
		dir_g.y = 0
		var vel_g = dir_g.normalized() * min(20.0, dist_jogador * 0.72) + Vector3(0, 8.0, 0)
		granadas_voando.append({"no": no_g, "tipo": "explosiva", "vel": vel_g, "tempo": 1.7, "dono": "bot"})
		tocar_distancia("apito_granada", corpo.translation)
		legenda_som("[granada vindo]", corpo.translation)
	# vida baixa: medroso cura cedo, outros curam escondido (34/37)
	var limite_cura = 55.0 if b["personalidade"] == "medroso" else 32.0
	if b["vida"] < limite_cura and b["cura_timer"] <= 0 and not b["viu_jogador"]:
		b["estado"] = "curar"
		b["cura_timer"] = 3.0
		return
	# estados da partida (34)
	var dist_centro = Vector2(corpo.translation.x, corpo.translation.z).length()
	if dist_centro > zona_raio * 0.92:
		b["estado"] = "fugir_zona"
		# bot esperto pega Buggy livre perto para fugir da zona (49)
		if b.get("buggy_bot", null) == null and modo_partida != "zumbis":
			for bg in buggies:
				if bg["motorista"] == "" and bg["vida"] > 40.0 and corpo.translation.distance_to(bg["no"].translation) < 16.0 and randf() < 0.5:
					bg["motorista"] = "bot%d" % i
					b["buggy_bot"] = bg
					corpo.set_collision_layer(0)
					corpo.set_collision_mask(0)
					adicionar_feed(b["nome"] + " pegou um Buggy de Praia!", Color(1, 0.8, 0.4))
					break
		b["alvo"] = Vector3(rand_range(-0.4,0.4), 1.15, rand_range(-0.4,0.4)) * zona_raio
	elif b["viu_jogador"]:
		b["estado"] = "combater"
	elif ouviu and b["personalidade"] in ["agressivo", "cacador"]:
		b["estado"] = "cacar_som"
		b["alvo"] = ultimo_tiro_pos if tempo_partida - ultimo_tiro_tempo < 1.2 else jogador.translation
	elif b["perdeu_tempo"] <= 2.5 and b["ultima_pos"] != Vector3.ZERO and b["estado"] == "combater":
		b["estado"] = "cacar_som"
		b["alvo"] = b["ultima_pos"]
	else:
		# procura outro bot perto para brigar (39) ou segue looteando/rotacionando
		b["alvo_bot"] = -1
		var melhor = 42.0
		for j in range(bots.size()):
			if j != i and bots[j]["vivo"]:
				var d = corpo.translation.distance_to(bots[j]["corpo"].translation)
				if d < melhor:
					melhor = d; b["alvo_bot"] = j
		if b["alvo_bot"] >= 0 and b["personalidade"] != "medroso":
			b["estado"] = "combater_bot"
		elif b["estado"] in ["combater", "combater_bot", "cacar_som", "curar"]:
			b["estado"] = "rotacionar"
			b["troca"] = 0.0
	if b["estado"] in ["lootear", "rotacionar"]:
		b["troca"] -= b["pensar"]
		if b["troca"] <= 0 or corpo.translation.distance_to(b["alvo"]) < 3.5:
			b["troca"] = rand_range(7, 13) if b["personalidade"] == "lootador" else rand_range(4, 9)
			if b["personalidade"] == "lootador" and randf() < 0.65:
				var lug = lugares[randi() % lugares.size()]
				b["alvo"] = Vector3(lug["pos"].x + rand_range(-20,20), 1.15, lug["pos"].y + rand_range(-20,20))
			elif b["personalidade"] == "cacador" and randf() < 0.5:
				b["alvo"] = Vector3(16 + rand_range(-14,14), 1.15, -20 + rand_range(-14,14)) # fica alto no farol
			else:
				var limite = min(zona_raio * 0.85, 180.0)
				b["alvo"] = Vector3(rand_range(-limite, limite), 1.15, rand_range(-limite, limite))

func bot_atirar(i, alvo_pos, eh_jogador):
	var b = bots[i]
	var corpo = b["corpo"]
	var params = params_dificuldade()
	var boca = corpo.translation + Vector3(0, 0.35, 0)
	var peito = alvo_pos + Vector3(0, 0.4, 0)
	# mira humana (36): erro inicial grande que encolhe; piora se voce se mexe
	var erro = b["erro_mira"]
	if eh_jogador and (correndo or not jogador.is_on_floor() or agachado):
		erro *= 1.7
	var desvio = Vector3(rand_range(-erro, erro), rand_range(-erro*0.35, erro*0.5), rand_range(-erro, erro))
	var destino = peito + desvio
	tracante(boca, destino, RARIDADES[b["raridade"]]["cor"])
	if rede_modo == "host" and rede_partida:
		rpc_unreliable("_rede_tracante", boca, destino, RARIDADES[b["raridade"]]["cor"])
	if eh_jogador and corpo.translation.distance_to(jogador.translation) < 70.0:
		legenda_som("[tiro]", corpo.translation)
	impacto(boca, (destino - boca).normalized(), "corpo")
	tocar_distancia("tiro", corpo.translation, 0.82)
	ultimo_tiro_pos = corpo.translation
	ultimo_tiro_tempo = tempo_partida
	b["erro_mira"] = max(0.55, b["erro_mira"] * 0.78) # corrige a mira aos poucos
	if desvio.length() < 1.15 and randf() < params["acerto"] + 0.35:
		if eh_jogador:
			# dano pela arma/raridade do bot, dentro do teto da dificuldade (40/43)
			var dano_arma = ARMAS[b["arma_id"]]["dano"] * RARIDADES[b["raridade"]]["dano"] * 0.32
			dano_arma = clamp(dano_arma, params["dano"][0], params["dano"][1] + 2.0)
			danificar_jogador(rand_range(dano_arma * 0.7, dano_arma), corpo.translation)
			mostrar_msg(b["nome"] + " esta atirando em voce!")
		elif b["alvo_bot"] >= 0:
			danificar_bot(b["alvo_bot"], rand_range(9, 20), false)

func atualizar_bots(delta):
	if rede_modo == "cliente" and rede_partida:
		return # bots sao do host; aqui eles sao bonecos sincronizados (95)
	if modo_partida == "zumbis":
		return # bots escondidos nas ondas: economiza CPU (42)
	luta_bots_timer -= delta
	if luta_bots_timer <= 0:
		# longe de voce, a partida anda com resolucao simplificada (39)
		luta_bots_timer = rand_range(8, 14)
		var longe = []
		for i in range(bots.size()):
			if bots[i]["vivo"] and bots[i]["corpo"].translation.distance_to(jogador.translation) > 110.0:
				longe.append(i)
		if longe.size() > 2:
			var vitima = longe[randi() % longe.size()]
			var agressor = longe[randi() % longe.size()]
			if agressor != vitima:
				adicionar_feed(bots[agressor]["nome"] + " x " + bots[vitima]["nome"] + " longe daqui", Color(0.8,0.85,0.95))
				danificar_bot(vitima, rand_range(30, 65), false)
	for i in range(bots.size()):
		var b = bots[i]
		if not b["vivo"]:
			continue
		var corpo = b["corpo"]
		b["pensar"] -= delta
		if b["pensar"] <= 0:
			bot_pensar(i)
		b["reacao"] = max(0.0, b["reacao"] - delta)
		if b["pimenta"] > 0:
			b["pimenta"] -= delta
		b["pausa_tiro"] -= delta
		b["tiro_timer"] -= delta
		# dano da zona
		var dist_centro = Vector2(corpo.translation.x, corpo.translation.z).length()
		if dist_centro > zona_raio:
			b["vida"] -= delta * 3.0
			if b["vida"] <= 0:
				danificar_bot(i, 999, false)
				continue
		# cura escondido (34)
		if b["estado"] == "curar":
			if int(b["cura_timer"] * 2) != int((b["cura_timer"] - delta) * 2):
				tocar_distancia("cura", corpo.translation, 0.9)
			b["cura_timer"] -= delta
			b["vida"] = min(100.0, b["vida"] + delta * 16.0)
			if b["cura_timer"] <= 0:
				b["estado"] = "rotacionar"; b["troca"] = 0.0
			continue
		if b.get("buggy_bot", null) != null:
			continue # dirigindo: atualizar_buggies move o bot junto (49)
		# destino conforme o estado; comando igual ao do jogador (93)
		var destino = b["alvo"]
		var velocidade = 5.2
		if b["estado"] == "fugir_zona":
			velocidade = 7.4
		elif b["estado"] == "combater":
			destino = jogador.translation
			velocidade = 6.4 if b["personalidade"] == "agressivo" else 4.6
			var d = corpo.translation.distance_to(jogador.translation)
			var distancia_ideal = 26.0 if b["personalidade"] == "cacador" else 15.0
			if d < distancia_ideal:
				destino = corpo.translation + (corpo.translation - jogador.translation).normalized() * 8.0
		elif b["estado"] == "combater_bot" and b["alvo_bot"] >= 0 and bots[b["alvo_bot"]]["vivo"]:
			destino = bots[b["alvo_bot"]]["corpo"].translation
			velocidade = 6.0
		var dir = destino - corpo.translation
		dir.y = 0
		b["comando"]["mover"] = dir.normalized() if dir.length() > 2.2 else Vector3.ZERO
		b["comando"]["atirar"] = false
		# agacha atras de cobertura e espreita subindo/descendo (40)
		var quer_agachar = b["estado"] == "combater" and b["pausa_tiro"] > 0.25
		b["agacha_tempo"] += delta
		var escala_alvo = 0.72 if quer_agachar and sin(b["agacha_tempo"] * 2.4) > -0.2 else 1.0
		corpo.scale.y = lerp(corpo.scale.y, escala_alvo, min(1.0, delta * 8.0))
		if abs(corpo.translation.x - rio_x) < 5.5:
			velocidade *= 0.55 # rio tambem atrasa bot (29)
		for gm in gosmas:
			if gm["tempo"] > 0 and Vector2(corpo.translation.x, corpo.translation.z).distance_to(
					Vector2(gm["no"].translation.x, gm["no"].translation.z)) < 3.6:
				velocidade *= 0.45
		if b["comando"]["mover"].length() > 0.1:
			var passo = b["comando"]["mover"] * velocidade
			corpo.move_and_slide(passo + Vector3(0, -6, 0), Vector3.UP)
			corpo.rotation.y = lerp_angle(corpo.rotation.y, atan2(passo.x, passo.z), min(1.0, delta * 7.0))
		elif b["estado"] == "combater":
			var para = jogador.translation - corpo.translation
			corpo.rotation.y = lerp_angle(corpo.rotation.y, atan2(para.x, para.z), min(1.0, delta * 9.0))
		# tiro em rajadas curtas com pausa, so depois da reacao (5/36)
		var alvo_tiro = null
		var eh_jogador = false
		if b["estado"] == "combater" and b["viu_jogador"] and b["reacao"] <= 0:
			alvo_tiro = jogador.translation; eh_jogador = true
		elif b["estado"] == "combater_bot" and b["alvo_bot"] >= 0 and bots[b["alvo_bot"]]["vivo"]:
			var outro = bots[b["alvo_bot"]]["corpo"]
			if corpo.translation.distance_to(outro.translation) < 40.0 and bot_enxerga(b, outro.translation):
				alvo_tiro = outro.translation
		if alvo_tiro != null and b["pausa_tiro"] <= 0 and b["tiro_timer"] <= 0:
			var params = params_dificuldade()
			if b["rajada"] <= 0:
				b["rajada"] = int(rand_range(params["rajada"][0], params["rajada"][1] + 1))
				b["erro_mira"] = params["erro"] * rand_range(0.85, 1.2)
			b["comando"]["atirar"] = true
			bot_atirar(i, alvo_tiro, eh_jogador)
			b["rajada"] -= 1
			b["tiro_timer"] = max(0.11, ARMAS[b["arma_id"]]["intervalo"])
			if b["rajada"] <= 0:
				b["pausa_tiro"] = rand_range(params["pausa"][0], params["pausa"][1])

func vivos_total():
	var v = 0
	if rede_partida:
		if not rede_morto: v += 1
		for id in rede_remotos:
			if rede_remotos[id]["vivo"]: v += 1
	else:
		v = 1
	for b in bots:
		if b["vivo"]: v += 1
	return v

func checar_top5():
	if modo_partida == "zumbis":
		return
	# climax nos ultimos 5 (24): aviso, som tenso e zona acelera
	if top5_avisado or not jogando:
		return
	if vivos_total() <= 5:
		top5_avisado = true
		tocar("top5", -3)
		anunciar("Restam 5!")
		rotulo_coleta.text = "TOP 5! A Mare Roxa aperta..."
		coleta_timer = 2.6
		adicionar_feed("TOP 5: so os brabos sobraram", COR_CORAL)
		if not zona_encolhendo:
			zona_tempo = min(zona_tempo, 8.0)

func verificar_fim():
	if modo_partida == "zumbis":
		return # vitoria das ondas e tratada em danificar_zumbi
	if rede_partida:
		rede_verificar_fim() # so o host declara o vencedor (95)
		return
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
	if tela_dividida_no:
		tela_dividida_no.visible = false
	if rotulo_p2:
		rotulo_p2.visible = false
	Engine.time_scale = 1.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var vivos = vivos_total()
	if rede_posicao_final > 0:
		vivos = rede_posicao_final
	var titulo = fim.get_node("TituloFim")
	var minutos = int(tempo_partida) / 60
	var segundos = int(tempo_partida) % 60
	# recompensa da partida (51/52): so partida de verdade, uma vez so
	if modo_especial == "" and not recompensa_dada:
		recompensa_dada = true
		if modo_partida == "zumbis":
			premiar_zumbis(venceu)
		else:
			premiar_partida(1 if venceu else vivos)
			if modo_partida != "" and modo_partida != "lan":
				# bonus de modo: variedade tambem rende, sem exagero (89/90/92/97)
				progresso["zins"] = int(progresso["zins"]) + 20
				recompensa_partida["zins"] = int(recompensa_partida["zins"]) + 20
				salvar_progresso()
			if modo_partida == "desafio":
				var pontos = abates * 100 + (500 if venceu else max(0, 220 - vivos * 10))
				if pontos > int(progresso.get("recorde_desafio", 0)):
					progresso["recorde_desafio"] = pontos
					salvar_progresso()
				rotulo_fim_detalhe.text += "\nDesafio do Dia: %d pontos (recorde %d)" % [pontos, int(progresso["recorde_desafio"])]
		registrar_evento_missao("partidas", 1)
		if venceu or vivos <= 5:
			registrar_evento_missao("top5", 1)
		rotulo_fim_recompensa.text = "+0 Zins"
	else:
		recompensa_partida = {"zins":0,"xp":0,"posicao":0}
		rotulo_fim_recompensa.text = ""
	if venceu:
		titulo.text = "VOCE VENCEU!"
		titulo.add_color_override("font_color", COR_LIMA)
		rotulo_fim_detalhe.text = "Ultimo de pe na Ilha Final!\nAbates: %d   Tempo: %d:%02d" % [abates, minutos, segundos]
		tocar("vitoria", -4)
		tocar("zim", -5)
		vitoria_danca = true
		if confete == null:
			confete = CPUParticles.new()
			confete.amount = 140
			confete.lifetime = 2.4
			confete.one_shot = false
			confete.direction = Vector3(0,1,0)
			confete.spread = 42.0
			confete.gravity = Vector3(0,-5.5,0)
			confete.initial_velocity = 8.5
			confete.scale_amount = 0.11
			var cubinho = CubeMesh.new()
			cubinho.size = Vector3(0.11,0.11,0.11)
			cubinho.material = mat_brilho(COR_LIMA)
			confete.mesh = cubinho
			add_child(confete)
		confete.translation = jogador.translation + Vector3(0, 2.2, 0)
		confete.emitting = true
		# foto da vitoria salva (99), se o aparelho deixar
		if not modo_teste:
			var img = get_viewport().get_texture().get_data()
			if img:
				img.flip_y()
				img.save_png("user://zim_vitoria.png")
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
	if modo_partida == "zumbis":
		titulo.text = "ILHA SALVA!" if venceu else "Os Zumbis de Lata venceram..."
		titulo.add_color_override("font_color", COR_LIMA if venceu else COR_CORAL)
		rotulo_fim_detalhe.text = "Ondas completas: %d/5   Zumbis desmontados: %d\nTempo: %d:%02d" % [ondas_completas, zumbis_abates, minutos, segundos]

# ---------- Etapa 6: buggy, modos, evento, desafio, tela dividida (49, 89-92, 97) ----------
func comecar_normal():
	modo_partida = ""
	zona_velocidade = 2.4
	zona_intervalo = 30.0
	comecar()
	if not evento_atual.empty():
		mostrar_msg("Evento de hoje: " + evento_atual["nome"] + "! " + evento_atual["desc"])

func comecar_modo(modo):
	# modos extras com o mesmo mapa (89/90/92/97); zumbis e cooperativo (90)
	modo_partida = modo
	modo_especial = ""
	zona_velocidade = 2.4
	zona_intervalo = 30.0
	if modo == "desafio":
		var hoje = OS.get_date()
		semente_desafio = int(hoje["year"]) * 10000 + int(hoje["month"]) * 100 + int(hoje["day"])
		aplicar_semente_desafio(semente_desafio)
	comecar()
	aplicar_modo()
	anunciar(MODOS_E6[modo]["nome"] + "!")
	adicionar_feed(MODOS_E6[modo]["nome"] + ": " + MODOS_E6[modo]["desc"], COR_LIMA)

func aplicar_modo():
	if modo_partida == "corrida":
		# mapa menor e zona rapida: partida de uns 4 minutos (89)
		zona_raio = 110.0
		zona_alvo = 110.0
		zona_fase = 1
		zona_tempo = 5.0
		zona_encolhendo = false
		zona_velocidade = 4.2
		zona_intervalo = 14.0
		dar_arma("zim1", 2, [])
		reserva["pesada"] += 90
		escudo = 25.0
		for b in bots:
			b["raridade"] = max(b["raridade"], 1)
		mostrar_msg("Corrida da Zona: loot ja bom, Mare Roxa com pressa!")
	elif modo_partida in ["escopeta", "arco"]:
		# todo mundo com a mesma arma, inclusive loot do chao (90)
		var arma_modo = "trovao" if modo_partida == "escopeta" else "arco"
		for item in itens:
			if item["tipo"] == "arma":
				item["dados"] = {"arma": arma_modo, "raridade": 2}
		for b in bots:
			b["arma_id"] = arma_modo
			b["raridade"] = 1
		dar_arma(arma_modo, 2, [])
		reserva["cartucho"] += 60
		reserva["flecha"] += 60
		mostrar_msg(MODOS_E6[modo_partida]["desc"])
	elif modo_partida == "zumbis":
		caindo = false
		guarda_chuva.visible = false
		for b in bots: # sem rivais: o inimigo e a lata (90)
			b["vivo"] = false
			b["corpo"].visible = false
			b["corpo"].set_collision_layer(0)
			b["corpo"].set_collision_mask(0)
		jogador.translation = Vector3(-78, 1.15, -38)
		cam_yaw = 0.0
		zona_raio = 400.0
		zona_visual.visible = false
		zona_borda.visible = false
		dar_arma("zim1", 1, [])
		reserva["pesada"] += 160
		reserva["leve"] += 80
		onda_zumbi = 0
		zumbis_abates = 0
		ondas_completas = 0
		proxima_onda_timer = 1.2
		mostrar_msg("Zumbis de Lata vindo para a Vila Barro Alto! Defenda a pracinha.")
	elif modo_partida == "desafio":
		mostrar_msg("Desafio do Dia: mesmo loot e bots para todo mundo hoje. Recorde: %d pontos." % int(progresso.get("recorde_desafio", 0)))
	elif modo_partida == "dividida":
		preparar_tela_dividida()
		mostrar_msg("Tela dividida: Jogador 2 usa setas + Enter (atira) + / (pula).")

func aplicar_semente_desafio(semente):
	# mesma semente = mesmo loot, bots e baus para comparar recorde (92)
	semente_desafio = semente
	var rng = RandomNumberGenerator.new()
	rng.seed = semente
	for item in itens:
		if item["pego"]:
			continue
		var lug = lugares[rng.randi() % lugares.size()]
		var pos = Vector3(lug["pos"].x + rng.randf_range(-26, 26), item["base_y"],
			lug["pos"].y + rng.randf_range(-26, 26))
		pos.x = clamp(pos.x, -200, 200)
		pos.z = clamp(pos.z, -200, 200)
		item["no"].translation = pos
		if item["tipo"] == "arma":
			var ids_arma = ["piu","ligeirinha","zim1","trovao","olho","arco"]
			item["dados"] = {"arma": ids_arma[rng.randi() % ids_arma.size()],
				"raridade": rng.randi() % 4}
	for b in bots:
		var lug2 = lugares[rng.randi() % lugares.size()]
		b["corpo"].translation = Vector3(
			clamp(lug2["pos"].x + rng.randf_range(-24, 24), -195, 195), 1.15,
			clamp(lug2["pos"].y + rng.randf_range(-24, 24), -195, 195))
		b["alvo"] = b["corpo"].translation
	for bau in baus:
		var lug3 = lugares[rng.randi() % lugares.size()]
		bau["no"].translation = Vector3(lug3["pos"].x + rng.randf_range(-8, 8), 0,
			lug3["pos"].y + rng.randf_range(-8, 8))

# ----- evento pela data do PC (91): so decoracao + mensagem, sem servidor -----
func evento_para_data(dia, mes):
	if dia == 19 and mes == 12:
		return {"id":"aniversario","nome":"Aniversario do ZIM","desc":"Bolo gigante no Farol do Zim. Parabens, ilha!"}
	if mes == 12 and dia <= 26:
		return {"id":"luzes","nome":"Festa das Luzes da Ilha","desc":"Luzinhas coloridas e pinheiro na pracinha."}
	if mes == 6:
		return {"id":"junina","nome":"Festa Junina da Ilha","desc":"Bandeirinhas na pracinha e fogueira acesa."}
	if mes == 10 and dia >= 24:
		return {"id":"noite_roxa","nome":"Noite Roxa","desc":"Aboboras roxas vigiando a pracinha. Buu!"}
	if mes == 2:
		return {"id":"carnaval","nome":"Carnaval da Pracinha","desc":"Confete colorido espalhado pela ilha."}
	return {}

func criar_evento_data(data_simulada = null):
	if evento_no != null:
		evento_no.queue_free()
		evento_no = null
	var dia = 1
	var mes = 1
	if data_simulada != null:
		dia = int(data_simulada["day"]); mes = int(data_simulada["month"])
	else:
		var hoje = OS.get_date()
		dia = int(hoje["day"]); mes = int(hoje["month"])
	evento_atual = evento_para_data(dia, mes)
	if evento_atual.empty():
		return evento_atual
	evento_no = Spatial.new()
	add_child(evento_no)
	var cores_festa = [COR_CORAL, Color(1,0.85,0.25), COR_LIMA, Color(0.3,0.75,1), Color(0.85,0.4,1)]
	if evento_atual["id"] == "junina":
		# bandeirinhas cruzando a pracinha + fogueira acesa (91)
		for linha in range(3):
			for i in range(13):
				var t = i / 12.0
				var pos = Vector3(-16 + t * 32, 6.5 - sin(t * PI) * 1.6, -12 + linha * 12)
				caixa(evento_no, pos, Vector3(0.85, 1.05, 0.06), cores_festa[(i + linha) % cores_festa.size()], false)
		for i in range(5):
			var tronco = cilindro(evento_no, Vector3(10 + cos(i * 1.26) * 1.1, 0.35, 12 + sin(i * 1.26) * 1.1), 0.22, 2.4, Color(0.42,0.26,0.14))
			tronco.rotation_degrees.z = 72
		var chama = esfera(evento_no, Vector3(10, 1.15, 12), 0.85, Color(1, 0.55, 0.15))
		chama.material_override = mat_brilho(Color(1, 0.55, 0.15))
		chama.scale = Vector3(1, 1.5, 1)
		placa(evento_no, Vector3(0, 8.6, 0), "FESTA JUNINA DA ILHA", Color(1,0.85,0.3), 56)
	elif evento_atual["id"] == "luzes":
		# pinheiro em camadas com luzinhas na pracinha (91)
		for camada_i in range(4):
			var cone = MeshInstance.new()
			var cm = CylinderMesh.new()
			cm.top_radius = 0.25; cm.bottom_radius = 3.4 - camada_i * 0.72
			cm.height = 2.6; cm.radial_segments = 12
			cone.mesh = cm
			cone.material_override = mat(Color(0.1, 0.45, 0.22))
			cone.translation = Vector3(-11, 2.0 + camada_i * 1.9, 11)
			evento_no.add_child(cone)
		cilindro(evento_no, Vector3(-11, 0.6, 11), 0.4, 1.2, Color(0.42,0.26,0.14))
		for i in range(26):
			var ang = i * 2.4
			var altura = 1.4 + (i % 13) * 0.55
			var raio_l = max(0.5, 3.2 - altura * 0.32)
			var luzinha = esfera(evento_no, Vector3(-11 + cos(ang) * raio_l, altura, 11 + sin(ang) * raio_l),
				0.17, cores_festa[i % cores_festa.size()])
			luzinha.material_override = mat_brilho(cores_festa[i % cores_festa.size()])
		var estrela = esfera(evento_no, Vector3(-11, 9.6, 11), 0.5, Color(1, 0.9, 0.3))
		estrela.material_override = mat_brilho(Color(1, 0.9, 0.3))
		placa(evento_no, Vector3(0, 8.6, 0), "FESTA DAS LUZES", Color(1,0.9,0.4), 56)
	elif evento_atual["id"] == "aniversario":
		# bolo gigante de 3 andares na base do farol (91)
		var base_bolo = Vector3(24, 0, -12)
		cilindro(evento_no, base_bolo + Vector3(0, 0.8, 0), 3.4, 1.6, Color(0.98,0.75,0.85))
		cilindro(evento_no, base_bolo + Vector3(0, 2.3, 0), 2.5, 1.5, Color(0.75,0.9,1))
		cilindro(evento_no, base_bolo + Vector3(0, 3.7, 0), 1.6, 1.4, Color(1,0.95,0.75))
		for i in range(5):
			var ang2 = i * TAU / 5.0
			cilindro(evento_no, base_bolo + Vector3(cos(ang2) * 1.0, 4.85, sin(ang2) * 1.0), 0.09, 0.9, COR_CORAL)
			var chama2 = esfera(evento_no, base_bolo + Vector3(cos(ang2) * 1.0, 5.5, sin(ang2) * 1.0), 0.16, Color(1,0.8,0.25))
			chama2.material_override = mat_brilho(Color(1,0.8,0.25))
		placa(evento_no, base_bolo + Vector3(0, 7.4, 0), "ANIVERSARIO DO ZIM!", COR_LIMA, 60)
	elif evento_atual["id"] == "noite_roxa":
		for i in range(9):
			var ang3 = i * TAU / 9.0
			var pos3 = Vector3(cos(ang3) * 14, 0.65, sin(ang3) * 14)
			var abobora = esfera(evento_no, pos3, 0.85, Color(0.55,0.3,0.85) if i % 2 == 0 else Color(0.95,0.5,0.12))
			abobora.scale.y = 0.82
			cilindro(evento_no, pos3 + Vector3(0, 0.8, 0), 0.12, 0.5, Color(0.2,0.5,0.2))
			esfera(evento_no, pos3 + Vector3(-0.3, 0.12, 0.78), 0.13, Color(1,0.9,0.3)).material_override = mat_brilho(Color(1,0.9,0.3))
			esfera(evento_no, pos3 + Vector3(0.3, 0.12, 0.78), 0.13, Color(1,0.9,0.3)).material_override = mat_brilho(Color(1,0.9,0.3))
		placa(evento_no, Vector3(0, 8.6, 0), "NOITE ROXA", Color(0.8,0.55,1), 60)
	elif evento_atual["id"] == "carnaval":
		for i in range(70):
			var confete_p = caixa(evento_no, Vector3(rand_range(-18,18), rand_range(0.15, 4.5), rand_range(-18,18)),
				Vector3(0.42, 0.05, 0.28), cores_festa[i % cores_festa.size()], false)
			confete_p.rotation_degrees = Vector3(rand_range(0,180), rand_range(0,180), 0)
		placa(evento_no, Vector3(0, 8.6, 0), "CARNAVAL DA PRACINHA", COR_CORAL, 54)
	return evento_atual

# ----- Buggy de Praia (49): um veiculo so, fisica simples e divertida -----
func criar_buggies():
	var pontos = [Vector3(14, 0.56, 30), Vector3(132, 0.56, 82), Vector3(-64, 0.56, -48)]
	var cores_buggy = [COR_CORAL, COR_LIMA, Color(0.3,0.75,1)]
	for i in range(pontos.size()):
		var corpo = KinematicBody.new()
		corpo.translation = pontos[i]
		corpo.rotation_degrees.y = i * 55.0
		add_child(corpo)
		var forma = CollisionShape.new()
		var caixa_forma = BoxShape.new()
		caixa_forma.extents = Vector3(1.05, 0.55, 1.85)
		forma.shape = caixa_forma
		forma.translation = Vector3.ZERO
		corpo.add_child(forma)
		corpo.set_meta("buggy", i)
		# carroceria aberta de praia: chao, frente, bancos, gaiola, rodas grandes
		caixa(corpo, Vector3(0, 0.05, 0), Vector3(2.0, 0.35, 3.6), cores_buggy[i], false)
		caixa(corpo, Vector3(0, 0.42, 1.35), Vector3(1.8, 0.5, 1.0), cores_buggy[i], false)
		caixa(corpo, Vector3(0, 0.75, 0.72), Vector3(1.7, 0.12, 0.08), Color(0.75,0.92,1), false) # para-brisa
		for sx in [-0.48, 0.48]:
			caixa(corpo, Vector3(sx, 0.45, -0.45), Vector3(0.78, 0.22, 0.85), COR_ROXO_ESCURO, false)
			caixa(corpo, Vector3(sx, 0.85, -0.9), Vector3(0.78, 0.85, 0.18), COR_ROXO_ESCURO, false)
			var farol = esfera(corpo, Vector3(sx * 1.35, 0.5, 1.88), 0.17, Color(1,0.95,0.6))
			farol.material_override = mat_brilho(Color(1,0.95,0.6))
		for sx2 in [-0.95, 0.95]:
			cilindro(corpo, Vector3(sx2, 1.15, 0.55), 0.07, 1.7, Color(0.16,0.16,0.2))
			cilindro(corpo, Vector3(sx2, 1.15, -1.15), 0.07, 1.7, Color(0.16,0.16,0.2))
		caixa(corpo, Vector3(0, 2.02, -0.3), Vector3(2.0, 0.14, 1.9), COR_AREIA, false) # tetinho de palha
		var rodas = []
		for rx in [-1.05, 1.05]:
			for rz in [1.25, -1.25]:
				var roda = cilindro(corpo, Vector3(rx, -0.02, rz), 0.52, 0.38, Color(0.1,0.1,0.12))
				roda.rotation_degrees.z = 90
				rodas.append(roda)
				esfera(corpo, Vector3(rx, -0.02, rz), 0.2, Color(0.85,0.87,0.9))
		sombra_falsa(corpo, 1.9).translation.y = -0.52
		placa(corpo, Vector3(0, 3.0, 0), "BUGGY", cores_buggy[i], 44)
		buggies.append({"no": corpo, "vel": 0.0, "angulo": deg2rad(i * 55.0), "vida": 180.0,
			"motorista": "", "rodas": rodas, "cor": cores_buggy[i], "fumaca_timer": 0.0,
			"batida_cd": 0.0})
	motor_player = AudioStreamPlayer.new()
	motor_player.stream = sons["motor"]
	motor_player.volume_db = -60
	add_child(motor_player)

func buggy_perto():
	var melhor = null
	var melhor_dist = 4.6
	for bg in buggies:
		if bg["motorista"] != "" or bg["vida"] <= 0:
			continue
		var d = jogador.translation.distance_to(bg["no"].translation)
		if d < melhor_dist:
			melhor_dist = d
			melhor = bg
	return melhor

func alternar_buggy():
	if rede_partida:
		mostrar_msg("Buggy ainda nao entra na LAN (fica pra proxima leva).")
		tocar("vazio", -8)
		return false
	if buggy_jogador != null:
		sair_buggy()
		return true
	var bg = buggy_perto()
	if bg == null or caindo:
		return false
	bg["motorista"] = "jogador"
	buggy_jogador = bg
	no_skate = false
	jogador.set_collision_layer(0)
	jogador.set_collision_mask(0)
	mostrar_msg("Buggy de Praia! W/S acelera, A/D vira, Espaco freia, X buzina, E sai.")
	tocar("motor", -10, 0.8)
	legenda_som("[motor do buggy]", bg["no"].translation)
	return true

func sair_buggy():
	if buggy_jogador == null:
		return
	var bg = buggy_jogador
	buggy_jogador = null
	bg["motorista"] = ""
	jogador.set_collision_layer(1)
	jogador.set_collision_mask(1)
	var lado = Vector3(cos(bg["angulo"]), 0, -sin(bg["angulo"]))
	jogador.translation = bg["no"].translation + lado * 2.6 + Vector3(0, 0.45, 0)
	vel_y = 0.0
	mostrar_msg("Desceu do Buggy. Ele fica ai, quietinho.")
	tocar("clique", -8)

func buzinar_buggy():
	if buggy_jogador == null:
		return false
	tocar("buzina", -4)
	legenda_som("[buzina do buggy]", buggy_jogador["no"].translation)
	ultimo_tiro_pos = buggy_jogador["no"].translation # buzina entrega a posicao, igual tiro
	ultimo_tiro_tempo = tempo_partida
	return true

func dirigir_buggy(delta, aceleracao, giro, freio):
	# fisica simples de proposito (49): acelera, vira mais devagar em alta,
	# freio de mao derrapa; rio e gosma seguram o buggy tambem
	var bg = buggy_jogador
	if bg == null:
		return
	_mover_buggy(bg, delta, aceleracao, giro, freio)
	# jogador sentado no banco do motorista, acompanhando o carro
	var frente = Vector3(sin(bg["angulo"]), 0, cos(bg["angulo"]))
	var direita = Vector3(cos(bg["angulo"]), 0, -sin(bg["angulo"]))
	jogador.translation = bg["no"].translation + Vector3(0, 0.52, 0) - direita * 0.48 - frente * 0.45
	jogador.rotation.y = bg["angulo"]
	if abs(bg["vel"]) > 7.0:
		ultimo_tiro_pos = bg["no"].translation # buggy e barulhento: bot ouve
		ultimo_tiro_tempo = tempo_partida

func _mover_buggy(bg, delta, aceleracao, giro, freio):
	var vel_max = 21.0
	if abs(bg["no"].translation.x - rio_x) < 5.5:
		vel_max = 8.0 # no rio o buggy vira barco cansado
	bg["vel"] += aceleracao * 13.0 * delta
	if freio:
		bg["vel"] = move_toward(bg["vel"], 0.0, 26.0 * delta)
	elif aceleracao == 0.0:
		bg["vel"] = move_toward(bg["vel"], 0.0, 5.5 * delta) # atrito da areia
	bg["vel"] = clamp(bg["vel"], -8.0, vel_max)
	if abs(bg["vel"]) > 0.4:
		var forca_giro = 1.55 * clamp(abs(bg["vel"]) / 9.0, 0.35, 1.0)
		if freio:
			forca_giro *= 1.5 # derrapada divertida
		bg["angulo"] += giro * forca_giro * delta * (1.0 if bg["vel"] > 0 else -1.0)
	var frente = Vector3(sin(bg["angulo"]), 0, cos(bg["angulo"]))
	var antes = bg["no"].translation
	bg["no"].move_and_slide(frente * bg["vel"] + Vector3(0, -7, 0), Vector3.UP)
	bg["no"].rotation.y = bg["angulo"]
	bg["no"].translation.x = clamp(bg["no"].translation.x, -205, 205)
	bg["no"].translation.z = clamp(bg["no"].translation.z, -205, 205)
	bg["no"].translation.y = max(bg["no"].translation.y, 0.54)
	for roda in bg["rodas"]:
		roda.rotate_object_local(Vector3.UP, bg["vel"] * delta * 1.9)
	# batida: perdeu velocidade de repente = bateu em algo
	bg["batida_cd"] -= delta
	var andou = Vector2(bg["no"].translation.x - antes.x, bg["no"].translation.z - antes.z).length()
	if abs(bg["vel"]) > 7.0 and andou < abs(bg["vel"]) * get_physics_process_delta_time() * 0.35 and bg["batida_cd"] <= 0:
		bg["batida_cd"] = 0.7
		danificar_buggy(bg, abs(bg["vel"]) * 0.9)
		tocar_distancia("impacto", bg["no"].translation, 0.6)
		impacto(bg["no"].translation + frente * 1.8, -frente, "pedra")
		if bg["motorista"] == "jogador":
			trauma = min(1.0, trauma + 0.4)
			mostrar_msg("Ai! O Buggy sentiu essa batida.")
		bg["vel"] *= 0.25
	# atropelar rival/zumbi em velocidade (dano com espera por alvo)
	if abs(bg["vel"]) > 6.0:
		for i in range(bots.size()):
			var b = bots[i]
			if b["vivo"] and tempo_partida > b.get("atropelo_ate", 0.0) and bg["no"].translation.distance_to(b["corpo"].translation) < 2.3:
				b["atropelo_ate"] = tempo_partida + 1.2
				danificar_bot(i, 42.0, bg["motorista"] == "jogador", frente)
				if bg["motorista"] == "jogador":
					mostrar_msg("Atropelou " + b["nome"] + " de Buggy!")
		for zi in range(zumbis.size()):
			if zumbis[zi]["vivo"] and bg["no"].translation.distance_to(zumbis[zi]["corpo"].translation) < 2.3:
				danificar_zumbi(zi, 55.0, bg["motorista"] == "jogador", frente)

func danificar_buggy(bg, dano):
	if rede_modo == "cliente" and rede_partida:
		return # lataria tambem e do host na LAN (95)
	if bg["vida"] <= 0:
		return
	bg["vida"] -= dano
	if bg["vida"] <= 70.0:
		bg["fumaca_timer"] = 0.1
	if bg["vida"] <= 0:
		bg["vida"] = 0.0
		bg["vel"] = 0.0
		impacto(bg["no"].translation + Vector3(0, 0.8, 0), Vector3.UP, "corpo")
		tocar_distancia("explosao", bg["no"].translation, 0.7)
		legenda_som("[buggy quebrou]", bg["no"].translation)
		if bg["motorista"] == "jogador":
			sair_buggy()
			mostrar_msg("O Buggy quebrou de vez! Sai dai, amigo.")
		elif bg["motorista"].begins_with("bot"):
			var idx = int(bg["motorista"].substr(3))
			if idx >= 0 and idx < bots.size():
				bots[idx]["buggy_bot"] = null
				bots[idx]["corpo"].translation = bg["no"].translation + Vector3(2.6, 0.45, 0)
			bg["motorista"] = ""

func atualizar_buggies(delta):
	if rede_modo == "cliente" and rede_partida:
		return # buggy/bot dirigindo e simulacao do host (95)
	for bg in buggies:
		if bg["vida"] > 0 and bg["vida"] <= 70.0:
			bg["fumaca_timer"] -= delta
			if bg["fumaca_timer"] <= 0:
				bg["fumaca_timer"] = 0.28
				impacto(bg["no"].translation + Vector3(0, 1.1, 1.2), Vector3.UP, "fumaca")
		# bot dirigindo: vai para o alvo/zona e desce quando chega (49)
		if bg["motorista"].begins_with("bot") and jogando:
			var idx = int(bg["motorista"].substr(3))
			if idx < 0 or idx >= bots.size() or not bots[idx]["vivo"]:
				bg["motorista"] = ""
				continue
			var b = bots[idx]
			var destino = b["alvo"]
			if Vector2(bg["no"].translation.x, bg["no"].translation.z).length() > zona_raio * 0.8:
				destino = Vector3.ZERO
			var para = destino - bg["no"].translation
			para.y = 0
			if para.length() < 13.0:
				b["buggy_bot"] = null
				bg["motorista"] = ""
				bg["vel"] = 0.0
				b["corpo"].translation = bg["no"].translation + Vector3(2.6, 0.45, 0)
				b["corpo"].set_collision_layer(1)
				b["corpo"].set_collision_mask(1)
			else:
				var angulo_alvo = atan2(para.x, para.z)
				var diferenca = wrapf(angulo_alvo - bg["angulo"], -PI, PI)
				_mover_buggy(bg, delta, 1.0, clamp(diferenca * 1.6, -1.0, 1.0), false)
				var frente = Vector3(sin(bg["angulo"]), 0, cos(bg["angulo"]))
				var direita = Vector3(cos(bg["angulo"]), 0, -sin(bg["angulo"]))
				b["corpo"].translation = bg["no"].translation + Vector3(0, 0.52, 0) - direita * 0.48 - frente * 0.45
				b["corpo"].rotation.y = bg["angulo"]
	# som do motor acompanha a velocidade (so quando voce dirige)
	if motor_player:
		if buggy_jogador != null and jogando:
			if not motor_player.playing:
				motor_player.play()
			motor_player.pitch_scale = 0.75 + abs(buggy_jogador["vel"]) / 21.0 * 0.9
			motor_player.volume_db = -17.0 + abs(buggy_jogador["vel"]) / 21.0 * 7.0
		elif motor_player.playing:
			motor_player.stop()

# ----- Zumbis de Lata (90): ondas cooperativas na vila -----
func iniciar_onda_zumbis():
	onda_zumbi += 1
	var qtd = 3 + onda_zumbi * 2
	anunciar("Onda %d de Zumbis de Lata!" % onda_zumbi)
	tocar("onda", -4)
	legenda_som("[zumbis de lata chegando]", jogador.translation)
	for i in range(qtd):
		var ang = i * TAU / qtd + rand_range(-0.3, 0.3)
		var pos = Vector3(-78 + cos(ang) * rand_range(38, 52), 1.15, -62 + sin(ang) * rand_range(38, 52))
		criar_zumbi(pos)
	adicionar_feed("Onda %d: %d zumbis de lata!" % [onda_zumbi, qtd], COR_CORAL)

func criar_zumbi(pos):
	var corpo = pessoa(Color(0.45, 0.52, 0.48), Color(0.3, 0.33, 0.36))
	corpo.translation = pos
	add_child(corpo)
	# cara de lata: antena, olhos vermelhos, bracos para a frente
	cilindro(corpo, Vector3(0, 1.45, 0), 0.045, 0.55, Color(0.7,0.72,0.76))
	esfera(corpo, Vector3(0, 1.78, 0), 0.11, COR_CORAL).material_override = mat_brilho(COR_CORAL)
	esfera(corpo, Vector3(-0.11, 1.0, 0.24), 0.06, Color(1,0.2,0.15)).material_override = mat_brilho(Color(1,0.2,0.15))
	esfera(corpo, Vector3(0.11, 1.0, 0.24), 0.06, Color(1,0.2,0.15)).material_override = mat_brilho(Color(1,0.2,0.15))
	corpo.get_node("BracoE").rotation_degrees.x = -82
	corpo.get_node("BracoD").rotation_degrees.x = -82
	corpo.get_node("BracoE").translation = Vector3(-0.5, 0.35, 0.32)
	corpo.get_node("BracoD").translation = Vector3(0.5, 0.35, 0.32)
	corpo.set_meta("zumbi", zumbis.size())
	zumbis.append({"corpo": corpo, "vida": 55.0 + onda_zumbi * 18.0, "vivo": true,
		"velocidade": min(5.4, 3.1 + onda_zumbi * 0.32 + rand_range(-0.25, 0.25)),
		"dano": 7.0 + onda_zumbi * 1.6, "ataque_cd": 0.0, "flash": 0.0,
		"gemido_timer": rand_range(1.5, 5.0), "cor": Color(0.45,0.52,0.48)})
	return zumbis.size() - 1

func danificar_zumbi(i, dano, foi_jogador, dir_tiro = Vector3.ZERO):
	if i < 0 or i >= zumbis.size():
		return
	var z = zumbis[i]
	if not z["vivo"]:
		return
	z["vida"] -= dano
	if foi_jogador:
		z["corpo"].get_node("Tronco").material_override = mat_brilho(Color(1,1,1))
		z["corpo"].scale = Vector3(1.08, 0.9, 1.08)
		z["flash"] = 0.1
		if dir_tiro.length() > 0.1:
			z["corpo"].move_and_collide(Vector3(dir_tiro.x, 0, dir_tiro.z).normalized() * 0.3)
	if z["vida"] <= 0:
		z["vivo"] = false
		z["corpo"].set_collision_layer(0)
		z["corpo"].set_collision_mask(0)
		mortos_anim.append({"corpo": z["corpo"], "tempo": 0.0, "cor": z["cor"]})
		impacto(z["corpo"].translation + Vector3(0, 0.4, 0), Vector3.UP, "corpo")
		tocar_distancia("zumbi", z["corpo"].translation, 0.7)
		if foi_jogador:
			zumbis_abates += 1
			abates += 1
			registrar_evento_missao("abates", 1)
			hitmarker_timer = 0.3
			hitmarker.add_color_override("font_color", Color(1, 0.25, 0.2))
			tocar("eliminacao", -6)
			rotulo_coleta.text = "Zumbi de lata desmontado! (%d)" % zumbis_abates
			coleta_timer = 1.6
			if zumbis_abates % 4 == 0: # recompensa no caminho: municao/cura
				criar_item("municao", z["corpo"].translation + Vector3(0, 0.55, 0), {"municao":"pesada"})
			elif zumbis_abates % 7 == 0:
				criar_item("bandagem", z["corpo"].translation + Vector3(0, 0.55, 0))
		# onda limpa?
		var restam = 0
		for zz in zumbis:
			if zz["vivo"]:
				restam += 1
		if restam == 0 and modo_partida == "zumbis" and jogando:
			ondas_completas = onda_zumbi
			if onda_zumbi >= 5:
				fim_de_partida(true)
			else:
				proxima_onda_timer = 5.0
				anunciar("Onda limpa! Respire, a proxima vem ai.")
				tocar("bau", -5)
				vida = min(100.0, vida + 18.0)
				reserva["pesada"] += 40
				mostrar_msg("+18 de vida e municao pela onda limpa!")

func atualizar_zumbis(delta):
	if modo_partida != "zumbis" or not jogando:
		return
	if proxima_onda_timer > 0:
		proxima_onda_timer -= delta
		if proxima_onda_timer <= 0 and onda_zumbi < 5:
			iniciar_onda_zumbis()
	for z in zumbis:
		if not z["vivo"]:
			continue
		var corpo = z["corpo"]
		if z["flash"] > 0:
			z["flash"] -= delta
			if z["flash"] <= 0:
				corpo.get_node("Tronco").material_override = mat(z["cor"])
				corpo.scale = Vector3.ONE
		z["ataque_cd"] -= delta
		z["gemido_timer"] -= delta
		if z["gemido_timer"] <= 0:
			z["gemido_timer"] = rand_range(3.0, 7.0)
			tocar_distancia("zumbi", corpo.translation, rand_range(0.85, 1.1))
			if corpo.translation.distance_to(jogador.translation) < 45.0:
				legenda_som("[gemido de lata]", corpo.translation)
		# persegue o jogador mais perto (na tela dividida, o amigo tambem conta)
		var alvo = jogador
		if jogador2 != null and p2_vida > 0 and corpo.translation.distance_to(jogador2.translation) < corpo.translation.distance_to(jogador.translation):
			alvo = jogador2
		var para = alvo.translation - corpo.translation
		para.y = 0
		var dist = para.length()
		if dist > 1.9:
			var passo = para.normalized() * z["velocidade"]
			# separacao simples: nao empilha um no outro
			for outro in zumbis:
				if outro != z and outro["vivo"]:
					var longe = corpo.translation - outro["corpo"].translation
					longe.y = 0
					if longe.length() > 0.01 and longe.length() < 1.6:
						passo += longe.normalized() * 1.6
			corpo.move_and_slide(passo + Vector3(0, -6, 0), Vector3.UP)
			corpo.rotation.y = lerp_angle(corpo.rotation.y, atan2(para.x, para.z), min(1.0, delta * 5.0))
			# andado de lata: balanca de um lado para o outro
			corpo.rotation_degrees.z = sin(OS.get_ticks_msec() * 0.006 + corpo.translation.x) * 5.0
		elif z["ataque_cd"] <= 0:
			z["ataque_cd"] = 0.95
			corpo.rotation_degrees.x = -14
			tocar_distancia("zumbi", corpo.translation, 1.25)
			if alvo == jogador:
				danificar_jogador(z["dano"], corpo.translation)
				mostrar_msg("Zumbi de lata te alcancou! Corre, amigo!")
			else:
				danificar_jogador2(z["dano"])

func premiar_zumbis(venceu):
	# recompensa coerente com o esforco: ondas + abates, sem exagero (51/90)
	var zins = 15 + ondas_completas * 20 + zumbis_abates * 3 + (80 if venceu else 0)
	var xp = 25 + ondas_completas * 25 + zumbis_abates * 4 + (60 if venceu else 0)
	progresso["zins"] = int(progresso["zins"]) + zins
	progresso["xp"] = int(progresso["xp"]) + xp
	progresso["trilha_pontos"] = int(progresso["trilha_pontos"]) + xp
	progresso["partidas"] = int(progresso["partidas"]) + 1
	if venceu:
		progresso["vitorias"] = int(progresso["vitorias"]) + 1
	progresso["abates_total"] = int(progresso["abates_total"]) + zumbis_abates
	progresso["ondas_max"] = max(int(progresso.get("ondas_max", 0)), ondas_completas)
	salvar_progresso()
	atualizar_lobby_info()
	recompensa_partida = {"zins": zins, "xp": xp, "posicao": 1 if venceu else 6}
	recompensa_anim = 0.0
	return recompensa_partida

# ----- tela dividida local para 2 jogadores (97) -----
func preparar_tela_dividida():
	if jogador2 == null:
		jogador2 = pessoa(Color(0.3, 0.75, 1), COR_ROXO_ESCURO)
		add_child(jogador2)
		var arma2 = caixa(jogador2, Vector3(0.48, 0.28, 0.5), Vector3(0.12, 0.16, 0.8), Color(0.13,0.13,0.16), false)
		arma2.name = "ArmaP2"
		placa(jogador2, Vector3(0, 2.1, 0), "JOGADOR 2", Color(0.3,0.75,1), 44)
		# metade direita da tela: viewport proprio, mesmo mundo (97)
		var camada2 = CanvasLayer.new()
		camada2.layer = 2
		add_child(camada2)
		tela_dividida_no = ViewportContainer.new()
		tela_dividida_no.stretch = true
		tela_dividida_no.mouse_filter = Control.MOUSE_FILTER_IGNORE
		camada2.add_child(tela_dividida_no)
		ancorar(tela_dividida_no, 0.5, 0, 1, 1, 2, 0, 0, 0)
		var vp2 = Viewport.new()
		vp2.own_world = false
		vp2.transparent_bg = false
		tela_dividida_no.add_child(vp2)
		camera2 = Camera.new()
		camera2.far = 180 # metade da tela, metade do custo: pensando no PC fraco
		camera2.fov = 70
		vp2.add_child(camera2)
		camera2.current = true
		rotulo_p2 = rotulo(camada2, "", Vector2.ZERO, 24, Color(0.55, 0.85, 1), true)
		ancorar(rotulo_p2, 0.5, 1, 0.5, 1, 26, -64, 430, -24)
		var divisor = ColorRect.new()
		divisor.color = COR_LIMA
		divisor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		camada2.add_child(divisor)
		ancorar(divisor, 0.5, 0, 0.5, 1, -2, 0, 2, 0)
	jogador2.visible = true
	jogador2.set_collision_layer(1)
	jogador2.set_collision_mask(1)
	jogador2.translation = jogador.translation + Vector3(3.2, 0.2, 0)
	p2_vida = 100.0
	p2_yaw = cam_yaw
	tela_dividida_no.visible = true
	if rotulo_p2:
		rotulo_p2.visible = true

func danificar_jogador2(dano):
	if modo_partida != "dividida" or p2_vida <= 0:
		return
	p2_vida -= dano
	if p2_vida <= 0:
		p2_vida = 100.0
		jogador2.translation = jogador.translation + Vector3(3.2, 0.2, 0)
		mostrar_msg("Jogador 2 voltou perto do amigo!")
		tocar("bau", -6)

func atualizar_jogador2(delta, mover_forcado = null):
	if modo_partida != "dividida" or jogador2 == null or not jogando:
		return
	p2_tiro_cd -= delta
	var dir = Vector3.ZERO
	if mover_forcado != null:
		dir = mover_forcado
	else:
		# mesmo teclado: setas viram/anda, Enter atira, / pula (97)
		if Input.is_key_pressed(KEY_LEFT):
			p2_yaw += delta * 2.1
		if Input.is_key_pressed(KEY_RIGHT):
			p2_yaw -= delta * 2.1
		var frente = Vector3(-sin(p2_yaw), 0, -cos(p2_yaw))
		if Input.is_key_pressed(KEY_UP):
			dir += frente
		if Input.is_key_pressed(KEY_DOWN):
			dir -= frente
		if Input.is_key_pressed(KEY_SLASH) and jogador2.is_on_floor():
			p2_vel_y = 8.5
		if Input.is_key_pressed(KEY_ENTER) and p2_tiro_cd <= 0:
			atirar_jogador2()
	dir = dir.normalized()
	p2_vel_y -= 24.0 * delta
	if jogador2.is_on_floor() and p2_vel_y < 0:
		p2_vel_y = -2.0
	jogador2.move_and_slide(dir * 8.2 + Vector3(0, p2_vel_y, 0), Vector3.UP)
	jogador2.translation.x = clamp(jogador2.translation.x, -208, 208)
	jogador2.translation.z = clamp(jogador2.translation.z, -208, 208)
	jogador2.rotation.y = p2_yaw + PI
	if rotulo_p2:
		rotulo_p2.text = "JOGADOR 2  Vida %d  (setas + Enter)" % int(max(0, p2_vida))

func atirar_jogador2():
	p2_tiro_cd = 0.24
	tocar_distancia("tiro", jogador2.translation, 0.9)
	var origem = jogador2.translation + Vector3(0, 0.55, 0)
	var frente = Vector3(-sin(p2_yaw), -0.03, -cos(p2_yaw)).normalized()
	var destino = origem + frente * 90.0
	var espaco = get_world().direct_space_state
	var acerto = espaco.intersect_ray(origem, destino, [jogador2, jogador])
	var ponto = destino
	if acerto.has("position"):
		ponto = acerto["position"]
	tracante(origem, ponto, Color(0.3, 0.75, 1))
	if acerto.has("collider"):
		var alvo = acerto["collider"]
		if alvo.has_meta("bot"):
			danificar_bot(int(alvo.get_meta("bot")), 13.0, true, frente)
		elif alvo.has_meta("zumbi"):
			danificar_zumbi(int(alvo.get_meta("zumbi")), 16.0, true, frente)
		elif alvo.has_meta("buggy"):
			danificar_buggy(buggies[int(alvo.get_meta("buggy"))], 10.0)
		else:
			impacto(ponto, acerto.get("normal", Vector3.UP), "pedra")

func atualizar_camera2(delta):
	if modo_partida != "dividida" or camera2 == null or jogador2 == null:
		return
	var alvo = jogador2.translation + Vector3(0, 1.85, 0)
	var desloc = Vector3(sin(p2_yaw), 0.34, cos(p2_yaw)) * 7.4
	camera2.translation = alvo + desloc
	camera2.look_at(alvo + Vector3(-sin(p2_yaw), -0.12, -cos(p2_yaw)) * 6.0, Vector3.UP)


# ---------- teste automatico headless: godot --path . -- --zim-teste ----------
func atualizar_teste(delta):
	teste_tempo += delta
	if teste_etapa == 1:
		# mantem o bot alvo parado na frente (senao ele sorteia outro destino e foge)
		bots[0]["corpo"].translation = jogador.translation + Vector3(1.05, 0, -12)
		bots[0]["alvo"] = bots[0]["corpo"].translation + Vector3(0, 0, -40)
		bots[0]["troca"] = 99.0
		bots[0]["pensar"] = 99.0
	if teste_etapa == 0 and teste_tempo > 0.4:
		teste_etapa = 1
		var b = bots[0]
		b["corpo"].translation = jogador.translation + Vector3(1.05, 0, -12)
		b["alvo"] = b["corpo"].translation
		b["troca"] = 99.0
		b["pensar"] = 99.0
		cam_yaw = 0.0
		cam_pitch = 0.15
		atualizar_camera(1.0)
		# E3: lugares nomeados, casas com interior, baus, multimesh
		print("ZIM_TESTE_E3: lugares=", lugares.size(), " telhados=", telhados.size(),
			" portas=", portas.size(), " baus=", baus.size(),
			" grama_multimesh=", grama_multimesh != null, " itens=", itens.size())
		# parede da casa bloqueia tiro e a porta e vao livre (7/33)
		var casa0 = telhados[0]["casa"]
		var espaco = get_world().direct_space_state
		var de_fora = casa0.to_global(Vector3(-3.6, 2.0, 9.0))
		var pra_dentro = casa0.to_global(Vector3(-3.6, 2.0, 0.0))
		var batida_parede = espaco.intersect_ray(de_fora, pra_dentro, [jogador])
		var de_porta = casa0.to_global(Vector3(0, 1.6, 9.0))
		var pra_porta = casa0.to_global(Vector3(0, 1.6, 0.0))
		var batida_porta = espaco.intersect_ray(de_porta, pra_porta, [jogador])
		print("ZIM_TESTE_E3: parede_bloqueia=", batida_parede.has("position"),
			" porta_livre=", not batida_porta.has("position"))
		# percepcao honesta: de costas nao ve; de frente ve, mas com atraso (5/35)
		var b1 = bots[1]
		b1["corpo"].translation = jogador.translation + Vector3(0, 0, -18)
		b1["corpo"].rotation.y = PI # de costas para o jogador (jogador esta em +Z dele)
		var ve_costas = bot_enxerga(b1, jogador.translation + Vector3(0,0.4,0))
		b1["corpo"].rotation.y = 0.0 # de frente
		var ve_frente = bot_enxerga(b1, jogador.translation + Vector3(0,0.4,0))
		b1["viu_jogador"] = false
		bot_pensar(1)
		print("ZIM_TESTE_E3: ve_costas=", ve_costas, " ve_frente=", ve_frente,
			" reacao_atraso=", b1["reacao"], " estado=", b1["estado"],
			" personalidade=", b1["personalidade"], " nome=", b1["nome"])
		print("ZIM_TESTE: atirando no bot da frente")
	elif teste_etapa == 1 and teste_tempo > 0.9:
		teste_etapa = 2
		atualizar_camera(1.0)
		for i in range(6):
			tiro_cooldown = 0.0
			espalhamento = 0.0
			atirar()
		print("ZIM_TESTE: vida do bot0=", bots[0]["vida"], " abates=", abates,
			" caixa_loot=", itens[itens.size()-1]["tipo"])
	elif teste_etapa == 2 and teste_tempo > 1.3:
		teste_etapa = 3
		danificar_jogador(12.0, jogador.translation + Vector3(6, 0, 0))
		mudar_qualidade(2)
		mudar_qualidade(0)
		mudar_dificuldade(2)
		mudar_dificuldade(1)
		alternar_config("tremida")
		alternar_config("tremida")
		aplicar_escala_resolucao(0.8)
		aplicar_escala_resolucao(1.0)
		rotulo_debug.visible = true
		zona_tempo = 0.01
		# top5: deixa so 4 bots vivos e confere o aviso (24)
		for i in range(4, bots.size()):
			if bots[i]["vivo"]:
				bots[i]["vida"] = 1.0
				danificar_bot(i, 999, false)
		print("ZIM_TESTE_E3: top5=", top5_avisado, " vivos=", vivos_total(),
			" comando_chaves=", comando_jogador.keys().size(),
			" dificuldade=", nomes_dificuldade[dificuldade])
		print("ZIM_TESTE: vida jogador=", vida, " qualidade ok")
		# ---- E4: armas/raridade/acessorio/recarga ----
		dar_arma("trovao", 3, [])
		dar_arma("arco", 4, [])
		trocar_arma(0)
		aplicar_item("acessorio", {"acessorio":"mira"})
		aplicar_item("acessorio", {"acessorio":"pente"})
		armas_jogador[0]["pente"] = 2
		sincronizar_municao()
		comecar_recarga()
		atualizar_recarga(99.0)
		print("ZIM_TESTE_E4: armas=", ARMAS.size(), " slots=", armas_jogador.size(),
			" atual=", ARMAS[armas_jogador[arma_atual]["id"]]["nome"],
			" raridade=", RARIDADES[armas_jogador[arma_atual]["raridade"]]["nome"],
			" acessorios=", armas_jogador[arma_atual]["acessorios"],
			" pente_apos_recarga=", armas_jogador[arma_atual]["pente"],
			" reserva_pesada=", reserva["pesada"])
		# granada explode, fumaca bloqueia visao, gosma/pimenta aplicam
		granada_atual = "explosiva"
		granadas_inv["explosiva"] = 2
		jogar_granada()
		var g = granadas_voando[granadas_voando.size() - 1]
		g["no"].translation = bots[1]["corpo"].translation + Vector3(2, 0, 0)
		var vida_bot1_antes = bots[1]["vida"] + bots[1]["escudo_bot"]
		explodir_granada(g)
		granada_atual = "fumaca"
		granadas_inv["fumaca"] = 1
		jogar_granada()
		var gf = granadas_voando[granadas_voando.size() - 1]
		gf["no"].translation = jogador.translation + Vector3(0, 0, -6)
		explodir_granada(gf)
		var fumaca_bloqueia = linha_bloqueada_por_fumaca(jogador.translation, jogador.translation + Vector3(0,0,-14))
		print("ZIM_TESTE_E4: granada_dano_bot=", vida_bot1_antes - (bots[1]["vida"] + bots[1]["escudo_bot"]),
			" fumaca_bloqueia=", fumaca_bloqueia, " fumacas=", fumacas.size())
		# cura com tempo (47): bandagem leva 3s, nao instantaneo
		vida = 50.0
		curas_inv["bandagem"] = 1
		usar_cura("bandagem")
		var vida_durante = vida
		atualizar_uso_item(3.1)
		print("ZIM_TESTE_E4: cura_tempo vida_durante=", vida_durante, " vida_depois=", vida,
			" bandagens_restantes=", curas_inv["bandagem"])
		# rio (29), eventos (31), anuncio/legenda (74/85)
		jogador.translation = Vector3(rio_x, 1.15, 40)
		disparar_drop()
		drop["no"].translation.y = 1.0
		atualizar_eventos(0.5)
		tocar_sino()
		anunciar("Teste de anuncio")
		legenda_som("[tiro]", jogador.translation + Vector3(-10, 0, 0))
		print("ZIM_TESTE_E4: rio_x=", rio_x, " drop_caindo=", drop["caindo"],
			" revelados=", tempo_partida < revelados_ate,
			" anuncio=", rotulo_anuncio.text, " legenda=", rotulo_legenda.text)
		# movimento (48): mola, skate, tirolesa
		molas_inv = 1
		usar_mola()
		tem_skate = true
		no_skate = true
		jogador.translation = tirolesas[0]["de"] + Vector3(0, -1.4, 0)
		usar_tirolesa()
		print("ZIM_TESTE_E4: molas=", molas.size(), " skate=", no_skate,
			" tirolesas=", tirolesas.size(), " na_tirolesa=", na_tirolesa != null,
			" toque_ui=", toque_ui != null)
	elif teste_etapa == 3 and teste_tempo > 2.6:
		teste_etapa = 4
		# tutorial entra e avanca; treino tem alvos moveis (86/88)
		comecar_especial("tutorial")
		jogador.translation = Vector3(0, 1.15, 10)
		atualizar_especial(0.1)
		print("ZIM_TESTE_E4: tutorial_modo=", modo_especial, " passo=", tutorial_passo,
			" objetivo=", rotulo_objetivo.text, " alvos=", alvos.size())
		acertar_alvo(0, 19.0, alvos[0]["no"].translation)
		print("ZIM_TESTE_E4: tutorial_passo_apos_alvo=", tutorial_passo)
	elif teste_etapa == 4 and teste_tempo > 3.0:
		teste_etapa = 5
		# ---- E5: Zins, loja, skin, emote, missao, trilha, save/backup ----
		modo_especial = ""
		var zins_antes = int(progresso["zins"])
		abates = 3
		var premio = premiar_partida(4)
		print("ZIM_TESTE_E5: premio_zins=", premio["zins"], " premio_xp=", premio["xp"],
			" saldo=", progresso["zins"], " esperado=", zins_antes + premio["zins"],
			" nivel=", nivel_conta(), " titulo=", titulo_conta(),
			" partidas=", progresso["partidas"], " top5=", progresso["top5"])
		progresso["zins"] = 1000
		var comprou = comprar_skin("pescador")
		print("ZIM_TESTE_E5: comprou_skin=", comprou, " equipada=", progresso["skin_equipada"],
			" saldo_apos_skin=", progresso["zins"], " chapeu=", jogador.get_node_or_null("ChapeuSkin") != null,
			" lobby_chapeu=", lobby_personagem.get_node_or_null("ChapeuSkin") != null)
		var comprou_emote = comprar_emote("danca")
		var fez_emote = fazer_emote("danca", lobby_personagem)
		atualizar_emote(0.2)
		print("ZIM_TESTE_E5: comprou_emote=", comprou_emote, " fez_emote=", fez_emote,
			" emote_atual=", emote_atual, " saldo=", progresso["zins"])
		# missao diaria: completa e resgata
		var m0 = progresso["missoes"][0]
		registrar_evento_missao(m0["tipo"], int(m0["meta"]))
		var saldo_antes_missao = int(progresso["zins"])
		var resgatou = resgatar_missao(m0)
		print("ZIM_TESTE_E5: missoes_dia=", progresso["missoes"].size(),
			" missao=", m0["id"], " progresso=", m0["progresso"], "/", m0["meta"],
			" resgatou=", resgatou, " ganhou=", int(progresso["zins"]) - saldo_antes_missao)
		# trilha: pontos suficientes pro nivel 3 (skin festa) e resgate
		progresso["trilha_pontos"] = 350
		var resgatou_trilha = resgatar_trilha(3)
		print("ZIM_TESTE_E5: trilha_nivel=", nivel_trilha(), " resgatou_n3=", resgatou_trilha,
			" tem_festa=", "festa" in progresso["skins"],
			" recompensa_n30=", texto_recompensa_trilha(30))
		# conquista secreta do rio
		progresso["entradas_rio"] = 5
		verificar_conquista_secreta()
		print("ZIM_TESTE_E5: conquista_secreta=", "pescador_respingo" in progresso["conquistas"])
		# salvar, recarregar e recuperar do backup com principal corrompido
		salvar_progresso()
		var saldo_salvo = int(progresso["zins"])
		salvar_progresso() # segunda gravacao gera o .bak com o mesmo saldo
		var f_teste = File.new()
		var tem_backup = f_teste.file_exists(caminho_progresso() + ".bak")
		progresso["zins"] = -999
		carregar_progresso()
		var recarregou = int(progresso["zins"]) == saldo_salvo
		if f_teste.open(caminho_progresso(), File.WRITE) == OK:
			f_teste.store_string("{corrompido!!!")
			f_teste.close()
		progresso["zins"] = -999
		carregar_progresso()
		print("ZIM_TESTE_E5: backup_existe=", tem_backup, " recarregou=", recarregou,
			" recuperou_do_backup=", int(progresso["zins"]) == saldo_salvo,
			" skin_apos_recuperar=", progresso["skin_equipada"])
		# paineis abrem sem erro e fonte propria carregou
		abrir_painel_e5("loja")
		var itens_loja = painel_conteudo.get_child_count()
		abrir_painel_e5("trilha")
		var itens_trilha = painel_conteudo.get_child_count()
		abrir_painel_e5("perfil")
		fechar_painel_e5()
		print("ZIM_TESTE_E5: painel_loja_itens=", itens_loja, " painel_trilha_itens=", itens_trilha,
			" fonte=", fonte_jogo(20).font_data.font_path, " lobby_info=", rotulo_lobby_info.text)
		# ---- E6: evento por data, desafio, buggy, modos, zumbis, tela dividida ----
		var ev_junina = evento_para_data(24, 6)["nome"]
		var ev_luzes = evento_para_data(25, 12)["nome"]
		var ev_aniv = evento_para_data(19, 12)["nome"]
		var ev_roxa = evento_para_data(31, 10)["nome"]
		criar_evento_data({"day":24, "month":6})
		var decor_junina = evento_no.get_child_count() if evento_no else 0
		criar_evento_data({"day":19, "month":12})
		var decor_aniv = evento_no.get_child_count() if evento_no else 0
		criar_evento_data()
		print("ZIM_TESTE_E6: eventos=", ev_junina, " | ", ev_luzes, " | ", ev_aniv, " | ", ev_roxa,
			" decor_junina=", decor_junina, " decor_aniversario=", decor_aniv,
			" evento_hoje=", evento_atual.get("nome", "nenhum"))
		# desafio do dia: mesma semente, mesmo loot/bots (92)
		aplicar_semente_desafio(20261220)
		var item0_pos = itens[0]["no"].translation
		var bot0_pos = bots[0]["corpo"].translation
		itens[0]["no"].translation = Vector3(999, 9, 999)
		bots[0]["corpo"].translation = Vector3(999, 9, 999)
		aplicar_semente_desafio(20261220)
		print("ZIM_TESTE_E6: desafio_mesma_semente=", itens[0]["no"].translation == item0_pos,
			" bots_iguais=", bots[0]["corpo"].translation == bot0_pos, " semente=", semente_desafio)
		# buggy: entrar, dirigir, buzinar, sair (49)
		jogador.translation = buggies[0]["no"].translation + Vector3(2.2, 0.4, 0)
		var entrou_buggy = alternar_buggy()
		var buggy_antes = buggies[0]["no"].translation
		buggies[0]["vel"] = 10.0
		for passo_i in range(60):
			dirigir_buggy(1.0 / 30.0, 1.0, 0.25, false)
		var buggy_andou = buggies[0]["no"].translation.distance_to(buggy_antes)
		var buzinou = buzinar_buggy()
		var vel_buggy = buggies[0]["vel"]
		alternar_buggy()
		print("ZIM_TESTE_E6: buggies=", buggies.size(), " entrou=", entrou_buggy,
			" andou_m=", stepify(buggy_andou, 0.1), " vel=", stepify(vel_buggy, 0.1),
			" buzinou=", buzinou, " saiu=", buggy_jogador == null, " vida_buggy=", buggies[0]["vida"])
		# modos corrida/escopeta/arco (89/90)
		comecar_modo("corrida")
		print("ZIM_TESTE_E6: corrida zona=", zona_raio, " vel_zona=", zona_velocidade,
			" arma=", ARMAS[armas_jogador[arma_atual]["id"]]["nome"], " escudo=", escudo)
		comecar_modo("escopeta")
		var bots_escopeta = 0
		for b in bots:
			if b["arma_id"] == "trovao": bots_escopeta += 1
		print("ZIM_TESTE_E6: so_escopeta arma=", armas_jogador[arma_atual]["id"], " bots_trovao=", bots_escopeta)
		comecar_modo("arco")
		var bots_arco = 0
		for b in bots:
			if b["arma_id"] == "arco": bots_arco += 1
		print("ZIM_TESTE_E6: so_arco arma=", armas_jogador[arma_atual]["id"], " bots_arco=", bots_arco)
		# tela dividida (97): P2 existe, viewport visivel, anda e atira
		comecar_modo("dividida")
		jogador.translation = Vector3(0, 1.15, 42)
		jogador2.translation = Vector3(4, 1.15, 42)
		var p2_antes = jogador2.translation
		for passo_i2 in range(60):
			atualizar_jogador2(1.0 / 30.0, Vector3(0, 0, -1))
		atirar_jogador2()
		atualizar_camera2(0.1)
		print("ZIM_TESTE_E6: dividida p2=", jogador2 != null, " camera2=", camera2 != null,
			" viewport_visivel=", tela_dividida_no.visible,
			" p2_andou_m=", stepify(jogador2.translation.distance_to(p2_antes), 0.1),
			" p2_vida=", p2_vida)
		# zumbis de lata (90): onda nasce, persegue, morre, recompensa
		comecar_modo("zumbis")
		iniciar_onda_zumbis()
		proxima_onda_timer = 99.0
		var z_vivos = 0
		for z in zumbis:
			if z["vivo"]: z_vivos += 1
		zumbis[0]["corpo"].translation = jogador.translation + Vector3(0, 0, -22)
		var dist_z_antes = zumbis[0]["corpo"].translation.distance_to(jogador.translation)
		for passo_i3 in range(60):
			atualizar_zumbis(1.0 / 30.0)
		var dist_z_depois = zumbis[0]["corpo"].translation.distance_to(jogador.translation)
		danificar_zumbi(0, 9999.0, true)
		print("ZIM_TESTE_E6: zumbis onda=", onda_zumbi, " vivos=", z_vivos,
			" perseguiu=", dist_z_depois < dist_z_antes,
			" dist=", stepify(dist_z_antes, 0.1), "->", stepify(dist_z_depois, 0.1),
			" abates_zumbi=", zumbis_abates, " z0_morto=", not zumbis[0]["vivo"])
		# ---- E7: LAN (unidade; rede de verdade e o teste com 2 instancias) ----
		var nome_teste = rede_nome_limpo("  Ze@@@da Laje!!! NomeGiganteDemais  ")
		var ip_ok = rede_ip_valido("192.168.0.10") and not rede_ip_valido("999.1.1.1") and not rede_ip_valido("abc")
		rede_sala = {999: {"nome": "AmigoTeste", "skin": "robo"}}
		rede_modo = "host"
		rede_partida = true
		var remoto_teste = rede_criar_remoto(999)
		remoto_teste["corpo"].translation = jogador.translation + Vector3(0, 0, -10)
		danificar_remoto(999, 30.0, 1, "HostTeste")
		var vida_remoto_teste = remoto_teste["vida"]
		danificar_remoto(999, 9999.0, 1, "HostTeste")
		print("ZIM_TESTE_E7: nome_limpo=", nome_teste, " ip_valido=", ip_ok,
			" porta=", REDE_PORTA, " versao=", REDE_VERSAO, " max_humanos=", REDE_MAX_HUMANOS,
			" painel=", rede_painel != null, " meu_ip=", rede_meu_ip_local(),
			" remoto_vida_apos_30=", vida_remoto_teste, " remoto_morreu=", not remoto_teste["vivo"],
			" abates_host=", abates)
		rede_desconectar("", true)
		modo_partida = ""
		print("ZIM_TESTE_OK vivos=", vivos_total(), " abates=", abates, " zona_raio=", zona_raio,
			" fase=", zona_fase, " municao=", municao)
		get_tree().quit()


# ---------- Etapa 7: LAN 2-4 jogadores, host autoritativo (94-96) ----------
# Como funciona, em portugues simples:
# - Um PC clica HOSPEDAR: ele vira o "dono da partida" (host) e manda em
#   dano, zona, loot e bots. Os outros clicam ENTRAR com o IP dele.
# - Todo mundo precisa estar na MESMA rede (mesmo Wi-Fi ou cabo). Nao ha
#   servidor central nem online mundial: pela internet exigiria servidor
#   pago/relay e abrir porta no roteador (riscos no README, ideia 96).
# - Posicao vai 20x/s com interpolacao no outro lado; dano/loot/zona so o
#   host decide (95). Transporte WebSocket (TCP) na porta 24567: um pouco
#   mais de latencia que UDP, mas simples e funciona em qualquer rede de casa.

func rede_nome_limpo(nome):
	# nome curto e sem simbolo estranho: quem entra nao escolhe nome gigante
	var limpo = ""
	for c in str(nome).strip_edges():
		if c.is_valid_identifier() or c in [" ", "-", "_"]:
			limpo += c
	limpo = limpo.strip_edges().substr(0, 16)
	return limpo if limpo != "" else "Jogador"

func rede_ip_valido(ip):
	var partes = str(ip).strip_edges().split(".")
	if partes.size() != 4:
		return false
	for parte in partes:
		if not parte.is_valid_integer():
			return false
		var n = int(parte)
		if n < 0 or n > 255:
			return false
	return true

func rede_meu_ip_local():
	# IP que o amigo digita: o da rede de casa (192.168.x.x e parecidos)
	for endereco in IP.get_local_addresses():
		var e = str(endereco)
		if e.begins_with("192.168.") or e.begins_with("10.") or e.begins_with("172."):
			return e
	return "127.0.0.1"

func criar_painel_rede(camada):
	rede_painel = Control.new()
	rede_painel.set_anchors_preset(Control.PRESET_WIDE)
	camada.add_child(rede_painel)
	var fundo = ColorRect.new()
	fundo.color = Color(0.04, 0.03, 0.1, 0.92)
	fundo.set_anchors_preset(Control.PRESET_WIDE)
	rede_painel.add_child(fundo)
	rotulo(rede_painel, "REDE LAN - JOGAR COM AMIGO (2 a 4)", Vector2(70, 34), 44, COR_LIMA, true)
	rotulo(rede_painel, "Mesmo Wi-Fi ou cabo, sem servidor central: um hospeda, os outros entram pelo IP.\nPela internet (casas diferentes) ainda NAO funciona - isso exigiria servidor pago.",
		Vector2(70, 92), 21, Color(0.88, 0.94, 1), true)
	rotulo(rede_painel, "Seu nome na partida:", Vector2(70, 160), 24, COR_TEXTO, true)
	rede_campo_nome = LineEdit.new()
	rede_campo_nome.rect_position = Vector2(70, 196)
	rede_campo_nome.rect_size = Vector2(380, 54)
	rede_campo_nome.max_length = 16
	rede_campo_nome.text = rede_nome
	rede_campo_nome.add_font_override("font", fonte_jogo(26))
	rede_painel.add_child(rede_campo_nome)
	var b_hospedar = botao(rede_painel, "HOSPEDAR PARTIDA", Vector2(70, 272), Vector2(380, 64), COR_LIMA, COR_ROXO_ESCURO)
	b_hospedar.connect("pressed", self, "_rede_botao_hospedar")
	rotulo(rede_painel, "IP de quem hospedou (ele te passa o numero):", Vector2(70, 356), 24, COR_TEXTO, true)
	rede_campo_ip = LineEdit.new()
	rede_campo_ip.rect_position = Vector2(70, 392)
	rede_campo_ip.rect_size = Vector2(380, 54)
	rede_campo_ip.placeholder_text = "ex.: 192.168.0.10"
	rede_campo_ip.add_font_override("font", fonte_jogo(26))
	rede_painel.add_child(rede_campo_ip)
	var b_entrar = botao(rede_painel, "ENTRAR NA PARTIDA", Vector2(70, 462), Vector2(380, 64), COR_CORAL)
	b_entrar.connect("pressed", self, "_rede_botao_entrar")
	rede_botao_comecar = botao(rede_painel, "COMECAR (so quem hospeda)", Vector2(540, 272), Vector2(430, 64), COR_LIMA, COR_ROXO_ESCURO)
	rede_botao_comecar.connect("pressed", self, "_rede_botao_comecar")
	var b_sair_rede = botao(rede_painel, "SAIR DA REDE", Vector2(540, 356), Vector2(300, 56))
	b_sair_rede.connect("pressed", self, "rede_desconectar", ["Voce saiu da rede."])
	var b_voltar = botao(rede_painel, "VOLTAR", Vector2(70, 648), Vector2(200, 56), COR_LIMA, COR_ROXO_ESCURO)
	b_voltar.connect("pressed", self, "fechar_painel_rede")
	rede_status = rotulo(rede_painel, "", Vector2(540, 160), 24, Color(1, 0.92, 0.45), true)
	rede_status.rect_size = Vector2(660, 100)
	rede_status.autowrap = true
	rotulo(rede_painel, "Passo a passo: 1) todo mundo no mesmo Wi-Fi  2) um clica HOSPEDAR e passa o IP que aparecer\n3) os outros digitam o IP e clicam ENTRAR  4) quem hospedou clica COMECAR.\nBots completam a ilha ate 20+. Se o Windows perguntar, permita o jogo na rede privada.",
		Vector2(540, 440), 20, Color(0.85, 0.92, 1), true)
	rede_painel.visible = false

func abrir_painel_rede():
	rede_painel.visible = true
	tocar("clique", -8)
	rede_atualizar_status()

func fechar_painel_rede():
	rede_painel.visible = false
	tocar("clique", -10)

func rede_atualizar_status(extra = ""):
	if rede_status == null:
		return
	var texto = extra
	if rede_modo == "host":
		texto += "\nVoce esta HOSPEDANDO. Seu IP: %s (porta %d)\nNa sala: %s" % [
			rede_meu_ip_local(), REDE_PORTA, rede_lista_nomes()]
	elif rede_modo == "cliente":
		texto += "\nConectado! Esperando quem hospedou clicar COMECAR.\nNa sala: %s" % rede_lista_nomes()
	elif texto == "":
		texto = "Ninguem conectado ainda."
	rede_status.text = texto.strip_edges()
	if rede_botao_comecar:
		rede_botao_comecar.disabled = rede_modo != "host" or rede_partida

func rede_lista_nomes():
	var nomes = []
	for id in rede_sala:
		nomes.append(str(rede_sala[id]["nome"]) + (" (host)" if id == 1 else ""))
	return PoolStringArray(nomes).join(", ") if nomes.size() > 0 else "so voce"

func _rede_botao_hospedar():
	rede_nome = rede_nome_limpo(rede_campo_nome.text)
	rede_campo_nome.text = rede_nome
	rede_hospedar()

func _rede_botao_entrar():
	rede_nome = rede_nome_limpo(rede_campo_nome.text)
	rede_campo_nome.text = rede_nome
	var ip = rede_campo_ip.text.strip_edges()
	if not rede_ip_valido(ip):
		rede_atualizar_status("Esse IP nao parece certo. Confira o numero que seu amigo passou (ex.: 192.168.0.10).")
		tocar("vazio", -8)
		return
	rede_entrar(ip)

func _rede_botao_comecar():
	if rede_modo != "host" or rede_partida:
		return
	if rede_sala.size() < 2:
		rede_atualizar_status("Espera pelo menos 1 amigo entrar antes de comecar (2 a 4 humanos; bots completam).")
		tocar("vazio", -8)
		return
	rede_host_comecar()

func rede_hospedar():
	rede_desconectar("", true)
	rede_peer = WebSocketServer.new()
	var erro = rede_peer.listen(REDE_PORTA, PoolStringArray(), true) # gd_mp_api: peer da MultiplayerAPI
	if erro != OK:
		rede_peer = null
		rede_atualizar_status("Nao consegui hospedar (porta %d ocupada?). Feche outro ZIM ROYALE aberto e tente de novo." % REDE_PORTA)
		return false
	get_tree().network_peer = rede_peer
	rede_modo = "host"
	rede_meu_id = 1
	rede_sala = {1: {"nome": rede_nome, "skin": progresso["skin_equipada"]}}
	rede_atualizar_status("Sala criada! Passe seu IP pro amigo e espere ele entrar.")
	tocar("bau", -8)
	return true

func rede_entrar(ip):
	rede_desconectar("", true)
	rede_peer = WebSocketClient.new()
	var erro = rede_peer.connect_to_url("ws://" + ip + ":" + str(REDE_PORTA), PoolStringArray(), true)
	if erro != OK:
		rede_peer = null
		rede_atualizar_status("Nao consegui nem tentar conectar nesse IP. Confira o numero e o Wi-Fi.")
		return false
	get_tree().network_peer = rede_peer
	rede_modo = "cliente"
	rede_atualizar_status("Conectando em %s... (se demorar, confira IP/Wi-Fi/firewall)" % ip)
	return true

func rede_desconectar(mensagem = "", silencioso = false):
	if rede_peer != null:
		if rede_peer is WebSocketServer:
			rede_peer.stop()
		elif rede_peer is WebSocketClient:
			rede_peer.disconnect_from_host()
		rede_peer = null
	get_tree().network_peer = null
	rede_modo = ""
	rede_partida = false
	rede_morto = false
	rede_sala = {}
	for id in rede_remotos:
		if is_instance_valid(rede_remotos[id]["corpo"]):
			rede_remotos[id]["corpo"].queue_free()
	rede_remotos = {}
	if not silencioso:
		rede_atualizar_status(mensagem)
		if mensagem != "":
			mostrar_msg(mensagem)

# ----- sinais da conexao -----
func _rede_peer_conectou(id):
	# host espera o cliente se apresentar (nome/skin/versao) antes de aceitar
	if rede_modo == "host":
		rede_atualizar_status("Alguem conectou, esperando ele se apresentar...")

func _rede_peer_saiu(id):
	if rede_modo == "host":
		var nome = str(rede_sala.get(id, {}).get("nome", "Um jogador"))
		rede_sala.erase(id)
		if rede_partida and rede_remotos.has(id) and rede_remotos[id]["vivo"]:
			# saiu no meio: conta como eliminado, partida continua pros outros
			danificar_remoto(id, 9999.0, 0, "a conexao")
		rede_remotos.erase(id)
		rpc("_rede_lista_sala", rede_sala)
		rpc("_rede_feed", nome + " saiu da partida", Color(0.85, 0.88, 0.95))
		adicionar_feed(nome + " saiu da partida", Color(0.85, 0.88, 0.95))
		rede_atualizar_status(nome + " saiu.")
		rede_verificar_fim()

func _rede_conectei():
	rede_meu_id = get_tree().get_network_unique_id()
	rpc_id(1, "_rede_apresentar", rede_nome, progresso["skin_equipada"], REDE_VERSAO)
	rede_atualizar_status("Conectado! Me apresentei pro host.")

func _rede_falhou():
	rede_desconectar("", true)
	rede_atualizar_status("Nao consegui conectar. Confira: mesmo Wi-Fi? IP certo? Host clicou HOSPEDAR? Firewall do Windows permitiu?")

func _rede_host_caiu():
	var estava_jogando = rede_partida and jogando
	rede_desconectar("", true)
	rede_atualizar_status("Quem hospedou saiu/fechou o jogo, a partida acabou pra todo mundo.")
	if estava_jogando:
		mostrar_msg("O host saiu: partida encerrada.")
		fim_de_partida(false)

# ----- apresentacao e sala (host valida: versao, lotacao, nome) -----
master func _rede_apresentar(nome, skin, versao):
	var id = get_tree().get_rpc_sender_id()
	if str(versao) != REDE_VERSAO:
		rpc_id(id, "_rede_recusado", "Versao diferente do jogo (sua: %s, host: %s). Atualizem pra mesma versao." % [str(versao), REDE_VERSAO])
		rede_peer.disconnect_peer(id)
		return
	if rede_sala.size() >= REDE_MAX_HUMANOS:
		rpc_id(id, "_rede_recusado", "Sala cheia: maximo %d humanos (bots completam o resto)." % REDE_MAX_HUMANOS)
		rede_peer.disconnect_peer(id)
		return
	if rede_partida:
		rpc_id(id, "_rede_recusado", "A partida ja comecou. Espere a proxima sala.")
		rede_peer.disconnect_peer(id)
		return
	var skin_ok = skin if skin_por_id(str(skin))["id"] == str(skin) else "padrao"
	rede_sala[id] = {"nome": rede_nome_limpo(nome), "skin": skin_ok}
	rpc("_rede_lista_sala", rede_sala)
	_rede_lista_sala(rede_sala)
	rede_atualizar_status(str(rede_sala[id]["nome"]) + " entrou na sala!")
	tocar("pegar", -6)

remote func _rede_recusado(motivo):
	rede_desconectar("", true)
	rede_atualizar_status(motivo)
	tocar("vazio", -6)

remote func _rede_lista_sala(sala):
	rede_sala = sala
	if rede_modo == "cliente":
		rede_atualizar_status("Na sala! Esperando o host comecar.")
	rede_teste_flags["sala"] = sala.size()

remote func _rede_feed(texto, cor):
	adicionar_feed(texto, cor)

# ----- comeco da partida: mesma semente = mesmo loot/bots pra todos -----
func rede_host_comecar():
	var semente = int(OS.get_ticks_msec() % 2000000000)
	rpc("_rede_comecar_partida", semente, rede_sala)
	_rede_comecar_partida(semente, rede_sala)

remote func _rede_comecar_partida(semente, sala):
	rede_sala = sala
	rede_partida = true
	rede_morto = false
	rede_posicao_final = 0
	modo_partida = "lan"
	modo_especial = ""
	zona_velocidade = 2.4
	zona_intervalo = 30.0
	zona_raio = 190.0
	zona_alvo = 190.0
	zona_fase = 0
	zona_tempo = 25.0
	zona_encolhendo = false
	zona_visual.visible = true
	zona_borda.visible = true
	aplicar_semente_desafio(semente) # mesmo loot, bots e baus em todos os PCs
	for b in bots: # bots completam a ilha (94)
		b["vivo"] = true
		b["vida"] = 100.0
		b["escudo_bot"] = 0.0
		b["corpo"].visible = true
		b["corpo"].set_collision_layer(1)
		b["corpo"].set_collision_mask(1)
		b["corpo"].rotation_degrees = Vector3.ZERO
	vida = 100.0
	escudo = 0.0
	abates = 0
	armas_jogador = []
	arma_atual = -1
	dar_arma("piu", 0, []) # todo mundo comeca igual; loot melhor esta no chao
	reserva = {"leve": 60, "pesada": 0, "cartucho": 0, "flecha": 0}
	sincronizar_municao()
	# humanos remotos nascem como bonecos com nome e skin de verdade
	var ids = rede_sala.keys()
	ids.sort()
	for id in ids:
		if id != rede_meu_id:
			rede_criar_remoto(id)
	fechar_painel_rede()
	comecar()
	# queda deterministica por posicao na sala (sem sorteio diferente)
	var meu_indice = ids.find(rede_meu_id)
	var pontos = [Vector2(-90, -40), Vector2(90, -80), Vector2(-70, 110), Vector2(110, 80)]
	var ponto = pontos[meu_indice % pontos.size()]
	jogador.translation = Vector3(ponto.x, 10.0 if rede_teste_modo != "" else 46.0, ponto.y)
	caindo = true
	velocidade_queda = -3.0
	guarda_chuva.visible = true
	adicionar_feed("LAN: %d humanos + %d bots na ilha. Boa sorte!" % [rede_sala.size(), bots.size()], COR_LIMA)
	anunciar("Partida LAN comecou!")
	rede_teste_flags["partida"] = true
	if rede_modo == "host":
		# bandagem de boas-vindas perto de cada queda (loot inicial justo)
		for i in range(ids.size()):
			var p = pontos[i % pontos.size()]
			criar_item("bandagem", Vector3(p.x + 2.0, 0.55, p.y))
			rpc("_rede_criar_item", "bandagem", Vector3(p.x + 2.0, 0.55, p.y), {})

func rede_criar_remoto(id):
	if rede_remotos.has(id):
		return rede_remotos[id]
	var dados = rede_sala.get(id, {"nome": "Jogador", "skin": "padrao"})
	var corpo = pessoa(COR_LIMA, COR_ROXO_ESCURO)
	corpo.set_meta("remoto", id)
	add_child(corpo)
	var arma = caixa(corpo, Vector3(0.48, 0.28, 0.5), Vector3(0.12, 0.16, 0.8), Color(0.13, 0.13, 0.16), false)
	arma.name = "ArmaRemoto"
	placa(corpo, Vector3(0, 2.15, 0), str(dados["nome"]), COR_LIMA, 46)
	aplicar_skin(corpo, str(dados["skin"]))
	corpo.translation = Vector3(0, 46, 0)
	rede_remotos[id] = {"corpo": corpo, "nome": str(dados["nome"]), "skin": str(dados["skin"]),
		"vida": 100.0, "escudo": 0.0, "vivo": true, "alvo_pos": corpo.translation,
		"alvo_rot": 0.0, "arma_id": "piu", "raridade": 0, "abates": 0,
		"ultimo_tiro": -9.0, "ultimo_estado": 0.0, "flash": 0.0}
	return rede_remotos[id]

# ----- sincronizacao de estado: 20x/s posicao, 10x/s mundo (95) -----
func atualizar_rede(delta):
	if rede_peer != null:
		rede_peer.poll() # WebSocket so anda se a gente girar a manivela
	if rede_teste_modo != "":
		atualizar_rede_teste(delta)
	if rede_modo == "" or not rede_partida:
		return
	# interpola bonecos (humanos remotos; e bots, se sou cliente)
	for id in rede_remotos:
		var r = rede_remotos[id]
		if r["vivo"]:
			r["corpo"].translation = r["corpo"].translation.linear_interpolate(
				r["alvo_pos"], min(1.0, delta * 12.0))
			r["corpo"].rotation.y = lerp_angle(r["corpo"].rotation.y, r["alvo_rot"], min(1.0, delta * 12.0))
		if r["flash"] > 0:
			r["flash"] -= delta
			if r["flash"] <= 0 and r["vivo"]:
				aplicar_skin(r["corpo"], r["skin"])
	if rede_modo == "cliente":
		for b in bots:
			if b["vivo"] and b.has("alvo_rede"):
				b["corpo"].translation = b["corpo"].translation.linear_interpolate(
					b["alvo_rede"], min(1.0, delta * 10.0))
				b["corpo"].rotation.y = lerp_angle(b["corpo"].rotation.y, b.get("rot_rede", 0.0), min(1.0, delta * 10.0))
			if b["flash"] > 0:
				b["flash"] -= delta
				if b["flash"] <= 0 and b["vivo"]:
					b["corpo"].get_node("Tronco").material_override = mat(b["cor"])
	# mando meu estado 20x/s (sem confianca: perder um pacote nao trava)
	rede_estado_timer -= delta
	if rede_estado_timer <= 0 and jogando:
		rede_estado_timer = 0.05
		var arma_id = armas_jogador[arma_atual]["id"] if arma_atual >= 0 else ""
		var rar = armas_jogador[arma_atual]["raridade"] if arma_atual >= 0 else 0
		if rede_modo == "cliente":
			rpc_unreliable_id(1, "_rede_estado", jogador.translation, jogador.rotation.y,
				arma_id, rar, agachado)
		else:
			rpc_unreliable("_rede_estado_remoto", 1, jogador.translation, jogador.rotation.y,
				vida, escudo, not rede_morto, arma_id, rar, agachado)
	# host manda o mundo (bots + zona) 10x/s
	if rede_modo == "host" and jogando:
		rede_mundo_timer -= delta
		if rede_mundo_timer <= 0:
			rede_mundo_timer = 0.1
			var estado_bots = []
			for b in bots:
				estado_bots.append([b["corpo"].translation, b["corpo"].rotation.y,
					b["vida"], b["vivo"], b["arma_id"], b["raridade"]])
			rpc_unreliable("_rede_estado_mundo", estado_bots,
				[zona_raio, zona_alvo, zona_fase, zona_tempo, zona_encolhendo])
		# bots tambem atiram nos humanos remotos perto (nao so no host)
		rede_bot_tiro_timer -= delta
		if rede_bot_tiro_timer <= 0:
			rede_bot_tiro_timer = 0.4
			rede_bots_atiram_remotos()

func rede_bots_atiram_remotos():
	var params = params_dificuldade()
	for i in range(bots.size()):
		var b = bots[i]
		if not b["vivo"] or b["estado"] == "curar":
			continue
		for id in rede_remotos:
			var r = rede_remotos[id]
			if not r["vivo"]:
				continue
			var dist = b["corpo"].translation.distance_to(r["corpo"].translation)
			if dist < 36.0 and b["reacao"] <= 0 and bot_enxerga(b, r["corpo"].translation + Vector3(0, 0.4, 0)):
				b["corpo"].rotation.y = atan2(r["corpo"].translation.x - b["corpo"].translation.x,
					r["corpo"].translation.z - b["corpo"].translation.z)
				var boca = b["corpo"].translation + Vector3(0, 0.35, 0)
				var destino = r["corpo"].translation + Vector3(rand_range(-1.5, 1.5), 0.4, rand_range(-1.5, 1.5))
				tracante(boca, destino, RARIDADES[b["raridade"]]["cor"])
				rpc_unreliable("_rede_tracante", boca, destino, RARIDADES[b["raridade"]]["cor"])
				tocar_distancia("tiro", b["corpo"].translation, 0.82)
				if randf() < params["acerto"]:
					danificar_remoto(id, rand_range(params["dano"][0], params["dano"][1]),
						0, b["nome"], b["corpo"].translation)
				break

master func _rede_estado(pos, rot_y, arma_id, raridade, agach):
	# cliente -> host: host confere velocidade (anti-teleporte basico, 96)
	var id = get_tree().get_rpc_sender_id()
	if not rede_remotos.has(id):
		rede_criar_remoto(id)
	var r = rede_remotos[id]
	if not r["vivo"]:
		return
	var agora = tempo_partida
	var dt = max(0.016, agora - r["ultimo_estado"])
	var dist = pos.distance_to(r["alvo_pos"])
	if rede_partida and r["ultimo_estado"] > 0.0 and dist > 3.0 + dt * 42.0:
		# andou rapido demais pra ser verdade: volta pro lugar valido
		rpc_id(id, "_rede_corrigir_posicao", r["alvo_pos"])
		return
	r["ultimo_estado"] = agora
	r["alvo_pos"] = pos
	r["alvo_rot"] = rot_y
	r["arma_id"] = str(arma_id)
	r["raridade"] = clamp(int(raridade), 0, 4)
	r["corpo"].scale.y = 0.74 if agach else 1.0
	rede_atualizar_arma_remoto(r)
	rede_teste_flags["estado_remoto"] = true
	# repassa pros outros clientes (cliente so fala com o host)
	for outro in rede_sala:
		if outro != 1 and outro != id:
			rpc_unreliable_id(outro, "_rede_estado_remoto", id, pos, rot_y,
				r["vida"], r["escudo"], r["vivo"], arma_id, raridade, agach)

remote func _rede_estado_remoto(id, pos, rot_y, vida_r, escudo_r, vivo_r, arma_id, raridade, agach):
	if id == rede_meu_id:
		return
	if not rede_remotos.has(id):
		rede_criar_remoto(id)
	var r = rede_remotos[id]
	r["alvo_pos"] = pos
	r["alvo_rot"] = rot_y
	r["vida"] = vida_r
	r["escudo"] = escudo_r
	r["arma_id"] = str(arma_id)
	r["raridade"] = clamp(int(raridade), 0, 4)
	r["corpo"].scale.y = 0.74 if agach else 1.0
	rede_atualizar_arma_remoto(r)
	if vivo_r and not r["vivo"]:
		r["vivo"] = true
		r["corpo"].visible = true
	rede_teste_flags["estado_remoto"] = true

func rede_atualizar_arma_remoto(r):
	var arma = r["corpo"].get_node_or_null("ArmaRemoto")
	if arma:
		arma.visible = r["arma_id"] != ""
		arma.material_override = mat(RARIDADES[r["raridade"]]["cor"])
		arma.scale = Vector3(1, 1, 1.5 if r["arma_id"] == "olho" else 1.0)

remote func _rede_corrigir_posicao(pos):
	jogador.translation = pos
	mostrar_msg("O host corrigiu sua posicao (rede engasgou?).")

remote func _rede_estado_mundo(estado_bots, estado_zona):
	if rede_modo != "cliente":
		return
	for i in range(min(estado_bots.size(), bots.size())):
		var e = estado_bots[i]
		var b = bots[i]
		var vida_antes = b["vida"]
		b["alvo_rede"] = e[0]
		b["rot_rede"] = e[1]
		b["vida"] = e[2]
		b["arma_id"] = e[4]
		b["raridade"] = e[5]
		if e[3] and not b["vivo"]:
			b["vivo"] = true
			b["corpo"].visible = true
			b["corpo"].set_collision_layer(1)
			b["corpo"].set_collision_mask(1)
		elif not e[3] and b["vivo"]:
			b["vivo"] = false
			b["corpo"].set_collision_layer(0)
			b["corpo"].set_collision_mask(0)
			mortos_anim.append({"corpo": b["corpo"], "tempo": 0.0, "cor": b["cor"]})
			impacto(b["corpo"].translation + Vector3(0, 0.4, 0), Vector3.UP, "corpo")
		elif e[3] and e[2] < vida_antes - 0.5:
			b["corpo"].get_node("Tronco").material_override = mat_brilho(Color(1, 1, 1))
			b["flash"] = 0.1
	zona_raio = estado_zona[0]
	zona_alvo = estado_zona[1]
	zona_fase = estado_zona[2]
	zona_tempo = estado_zona[3]
	zona_encolhendo = estado_zona[4]
	rede_teste_flags["mundo"] = true

remote func _rede_tracante(de, ate, cor):
	tracante(de, ate, cor)
	tocar_distancia("tiro", de, 0.9)
	legenda_som("[tiro]", de)

# ----- dano autoritativo (95): so o host tira vida de alguem -----
func danificar_remoto(id, dano, atacante_id, atacante_nome, origem = null):
	if rede_modo != "host" or not rede_remotos.has(id):
		return
	var r = rede_remotos[id]
	if not r["vivo"] or dano <= 0:
		return
	if r["escudo"] > 0:
		var absorve = min(r["escudo"], dano)
		r["escudo"] -= absorve
		dano -= absorve
	r["vida"] -= dano
	r["corpo"].get_node("Tronco").material_override = mat_brilho(Color(1, 1, 1))
	r["flash"] = 0.1
	rpc_id(id, "_rede_minha_vida", r["vida"], r["escudo"], origem if origem != null else Vector3.ZERO, origem != null)
	if r["vida"] <= 0:
		r["vivo"] = false
		r["corpo"].set_collision_layer(0)
		r["corpo"].set_collision_mask(0)
		mortos_anim.append({"corpo": r["corpo"], "tempo": 0.0, "cor": COR_LIMA})
		impacto(r["corpo"].translation + Vector3(0, 0.4, 0), Vector3.UP, "corpo")
		criar_item("caixa", Vector3(r["corpo"].translation.x, 0.55, r["corpo"].translation.z))
		rpc("_rede_criar_item", "caixa", Vector3(r["corpo"].translation.x, 0.55, r["corpo"].translation.z), {})
		var posicao = vivos_total() + 1
		rpc_id(id, "_rede_voce_morreu", posicao, atacante_nome)
		rpc("_rede_remoto_morreu", id, atacante_nome)
		adicionar_feed("%s eliminou %s" % [atacante_nome, r["nome"]], COR_CORAL)
		rpc("_rede_feed", "%s eliminou %s" % [atacante_nome, r["nome"]], COR_CORAL)
		tocar("zim", -6)
		if atacante_id == 1:
			abates += 1
			registrar_evento_missao("abates", 1)
			rotulo_coleta.text = "VOCE ELIMINOU " + r["nome"] + "!"
			coleta_timer = 2.2
		elif atacante_id > 1 and rede_remotos.has(atacante_id):
			rede_remotos[atacante_id]["abates"] += 1
			rpc_id(atacante_id, "_rede_abate", r["nome"])
		checar_top5()
		rede_verificar_fim()

remote func _rede_minha_vida(nova_vida, novo_escudo, origem, tem_origem):
	var caiu = nova_vida < vida - 0.01
	vida = max(0.0, nova_vida)
	escudo = max(0.0, novo_escudo)
	if caiu and not rede_morto:
		tocar("dano", -7)
		trauma = min(1.0, trauma + 0.45)
		if tem_origem:
			var para_o = origem - jogador.translation
			var rel = atan2(-para_o.x, -para_o.z) - cam_yaw
			var centro_t = get_viewport().get_visible_rect().size * 0.5
			var raio_t = min(centro_t.x, centro_t.y) * 0.62
			indicador_dano.rect_position = centro_t + Vector2(sin(rel), -cos(rel)) * raio_t - Vector2(32, 5)
			indicador_dano.rect_rotation = rad2deg(rel)
			dano_dir_timer = 0.7

remote func _rede_voce_morreu(posicao, atacante_nome):
	rede_morrer_local(posicao)
	mostrar_msg("%s te eliminou. Assistindo ate o fim..." % atacante_nome)

remote func _rede_remoto_morreu(id, atacante_nome):
	if rede_remotos.has(id):
		var r = rede_remotos[id]
		r["vivo"] = false
		r["corpo"].set_collision_layer(0)
		r["corpo"].set_collision_mask(0)
		mortos_anim.append({"corpo": r["corpo"], "tempo": 0.0, "cor": COR_LIMA})
		impacto(r["corpo"].translation + Vector3(0, 0.4, 0), Vector3.UP, "corpo")

remote func _rede_abate(nome_vitima):
	abates += 1
	registrar_evento_missao("abates", 1)
	hitmarker_timer = 0.35
	hitmarker.add_color_override("font_color", Color(1, 0.25, 0.2))
	tocar("eliminacao", -4)
	tocar("zim", -3)
	rotulo_coleta.text = "VOCE ELIMINOU " + nome_vitima + "!"
	coleta_timer = 2.2

func rede_morrer_local(posicao):
	if rede_morto:
		return
	rede_morto = true
	rede_posicao_final = posicao
	vida = 0.0
	guarda_chuva.visible = false
	caindo = false
	jogador.set_collision_layer(0)
	jogador.set_collision_mask(0)
	mortos_anim.append({"corpo": jogador, "tempo": 0.0, "cor": COR_LIMA})
	impacto(jogador.translation + Vector3(0, 0.4, 0), Vector3.UP, "corpo")
	tocar("derrota", -6)
	anunciar("Voce caiu! Posicao %d" % posicao)
	mostrar_msg("Voce ficou em #%d. Assistindo o resto da partida..." % posicao)
	if rede_modo == "host":
		rede_verificar_fim()

func rede_verificar_fim():
	if rede_modo != "host" or not rede_partida or not jogando:
		return
	var humanos_vivos = []
	if not rede_morto:
		humanos_vivos.append(1)
	for id in rede_remotos:
		if rede_remotos[id]["vivo"]:
			humanos_vivos.append(id)
	var bots_vivos = 0
	for b in bots:
		if b["vivo"]:
			bots_vivos += 1
	if humanos_vivos.size() == 1 and bots_vivos == 0:
		var vencedor = humanos_vivos[0]
		var nome_v = rede_nome if vencedor == 1 else rede_remotos[vencedor]["nome"]
		rpc("_rede_fim", vencedor, nome_v)
		_rede_fim(vencedor, nome_v)
	elif humanos_vivos.empty():
		rpc("_rede_fim", 0, "os bots")
		_rede_fim(0, "os bots")

remote func _rede_fim(vencedor_id, nome_vencedor):
	if not jogando:
		return
	var venci = vencedor_id == rede_meu_id
	if not venci and rede_posicao_final == 0:
		rede_posicao_final = max(2, vivos_total())
	if venci:
		rede_posicao_final = 1
	adicionar_feed("Vencedor: " + nome_vencedor, COR_LIMA)
	fim_de_partida(venci)

# ----- pedidos do cliente que o host valida (tiro/loot/bau/cura/granada) -----
master func _rede_pedido_tiro(origem, direcao, arma_id, raridade):
	var id = get_tree().get_rpc_sender_id()
	if not rede_partida or not rede_remotos.has(id) or not rede_remotos[id]["vivo"]:
		return
	if not ARMAS.has(str(arma_id)):
		return
	var r = rede_remotos[id]
	var def = ARMAS[str(arma_id)]
	# ritmo maximo da arma (anti metralhadora infinita) e origem perto do corpo
	if tempo_partida - r["ultimo_tiro"] < def["intervalo"] * 0.8:
		return
	r["ultimo_tiro"] = tempo_partida
	if origem.distance_to(r["corpo"].translation) > 10.5:
		return # origem e a camera (7,2m atras); longe disso nao confia (96)
	var dir = direcao.normalized()
	if dir.length() < 0.5:
		return
	if rede_teste_modo != "":
		print("ZIM_REDE_TESTE: host recebeu pedido tiro origem_dist=",
			origem.distance_to(r["corpo"].translation), " dir=", dir,
			" host_pos=", jogador.translation, " remoto_pos=", r["corpo"].translation)
	ultimo_tiro_pos = r["corpo"].translation
	ultimo_tiro_tempo = tempo_partida
	var rar = clamp(int(raridade), 0, 4)
	var balins = int(def.get("balins", 1))
	var dano_total = 0.0
	var cabeca_algum = false
	var eliminou = ""
	for balim in range(balins):
		var esp = def["esp"] * 2.0
		var d = (dir + Vector3(rand_range(-esp, esp), rand_range(-esp, esp), rand_range(-esp, esp))).normalized()
		var destino = origem + d * def["alcance"]
		var acerto = get_world().direct_space_state.intersect_ray(origem, destino, [r["corpo"]])
		var ponto = acerto.get("position", destino)
		if balim == 0:
			tracante(origem, ponto, RARIDADES[rar]["cor"])
			for outro in rede_sala:
				if outro != 1 and outro != id:
					rpc_unreliable_id(outro, "_rede_tracante", origem, ponto, RARIDADES[rar]["cor"])
		if rede_teste_modo != "" and balim == 0:
			print("ZIM_REDE_TESTE: raycast host acertou=",
				acerto["collider"].name if acerto.has("collider") else "nada",
				" ponto=", ponto)
		if not acerto.has("collider"):
			continue
		var alvo = acerto["collider"]
		var dist = origem.distance_to(ponto)
		var queda = clamp(1.15 - dist / max(40.0, def["alcance"]), 0.35, 1.0)
		if alvo.has_meta("bot"):
			var i = int(alvo.get_meta("bot"))
			var cabeca = ponto.y - bots[i]["corpo"].translation.y > 0.72
			var dano = def["dano"] * RARIDADES[rar]["dano"] * queda * (1.8 if cabeca else 1.0)
			dano_total += dano
			cabeca_algum = cabeca_algum or cabeca
			var estava_vivo = bots[i]["vivo"]
			danificar_bot(i, dano, false, d)
			if estava_vivo and not bots[i]["vivo"]:
				eliminou = bots[i]["nome"]
				r["abates"] += 1
				rpc_id(id, "_rede_abate", eliminou)
		elif alvo.has_meta("remoto"):
			var rid = int(alvo.get_meta("remoto"))
			if rid != id and rede_remotos.has(rid):
				var cabeca2 = ponto.y - rede_remotos[rid]["corpo"].translation.y > 0.72
				var dano2 = def["dano"] * RARIDADES[rar]["dano"] * queda * (1.8 if cabeca2 else 1.0)
				dano_total += dano2
				cabeca_algum = cabeca_algum or cabeca2
				var estava = rede_remotos[rid]["vivo"]
				danificar_remoto(rid, dano2, id, r["nome"], r["corpo"].translation)
				if estava and not rede_remotos[rid]["vivo"]:
					eliminou = rede_remotos[rid]["nome"]
		elif alvo.has_meta("jogador"):
			if not rede_morto:
				var cabeca3 = ponto.y - jogador.translation.y > 0.72
				var dano3 = def["dano"] * RARIDADES[rar]["dano"] * queda * (1.8 if cabeca3 else 1.0)
				dano_total += dano3
				cabeca_algum = cabeca_algum or cabeca3
				danificar_jogador(dano3, r["corpo"].translation)
				if rede_morto:
					eliminou = rede_nome
					r["abates"] += 1
					rpc_id(id, "_rede_abate", eliminou)
		elif alvo.has_meta("buggy"):
			danificar_buggy(buggies[int(alvo.get_meta("buggy"))], def["dano"] * 0.8)
	if dano_total > 0:
		rede_teste_flags["tiro_cliente"] = dano_total
		rpc_id(id, "_rede_confirmacao_tiro", dano_total, cabeca_algum, eliminou)

remote func _rede_confirmacao_tiro(dano, cabeca, eliminou):
	hitmarker_timer = 0.35 if eliminou != "" else 0.22
	hitmarker.add_color_override("font_color",
		Color(1, 0.25, 0.2) if eliminou != "" else (Color(1, 0.82, 0.25) if cabeca else Color(1, 1, 1)))
	tocar("tic_cabeca" if cabeca else "tic", -5)
	mostrar_dano(3000, dano, jogador.translation + Vector3(-sin(cam_yaw), 0.6, -cos(cam_yaw)) * 14.0, cabeca)
	rede_teste_flags["tiro_confirmado"] = dano

master func _rede_pedido_loot(indice):
	var id = get_tree().get_rpc_sender_id()
	if not rede_partida or indice < 0 or indice >= itens.size() or not rede_remotos.has(id):
		return
	var item = itens[indice]
	if item["pego"] or not rede_remotos[id]["vivo"]:
		return
	if rede_remotos[id]["corpo"].translation.distance_to(item["no"].translation) > 4.5:
		return # longe demais: host nao entrega (95/96)
	item["pego"] = true
	item["no"].visible = false
	rpc_id(id, "_rede_ganhou_item", item["tipo"], item["dados"])
	rpc("_rede_item_pego", indice)
	rede_teste_flags["loot_concedido"] = true

remote func _rede_ganhou_item(tipo, dados):
	aplicar_item(tipo, dados)
	rede_teste_flags["loot_recebido"] = true

remote func _rede_item_pego(indice):
	if indice >= 0 and indice < itens.size():
		itens[indice]["pego"] = true
		itens[indice]["no"].visible = false

remote func _rede_criar_item(tipo, pos, dados):
	criar_item(tipo, pos, dados)

master func _rede_pedido_bau(indice):
	var id = get_tree().get_rpc_sender_id()
	if not rede_partida or indice < 0 or indice >= baus.size() or not rede_remotos.has(id):
		return
	var bau = baus[indice]
	if bau["aberto"] or not rede_remotos[id]["vivo"]:
		return
	if rede_remotos[id]["corpo"].translation.distance_to(bau["no"].translation) > 5.0:
		return
	bau["aberto"] = true
	tocar_distancia("bau", bau["no"].translation)
	var base = bau["no"].translation
	criar_item("arma", base + Vector3(1.6, 0.55, 0.8), arma_aleatoria(3))
	criar_item("acessorio", base + Vector3(-1.6, 0.55, 0.8),
		{"acessorio": ACESSORIOS.keys()[randi() % ACESSORIOS.size()]})
	criar_item("kit", base + Vector3(0, 0.55, 1.9))
	rpc("_rede_bau_aberto", indice)
	for k in range(itens.size() - 3, itens.size()):
		rpc("_rede_criar_item", itens[k]["tipo"], itens[k]["no"].translation, itens[k]["dados"])

remote func _rede_bau_aberto(indice):
	if indice >= 0 and indice < baus.size() and not baus[indice]["aberto"]:
		baus[indice]["aberto"] = true
		tocar_distancia("bau", baus[indice]["no"].translation)

master func _rede_pedido_cura(tipo):
	var id = get_tree().get_rpc_sender_id()
	if not rede_remotos.has(id) or not rede_remotos[id]["vivo"]:
		return
	var r = rede_remotos[id]
	# host aplica com teto; cliente nao inventa vida (95)
	if tipo == "bandagem":
		r["vida"] = min(100.0, r["vida"] + 25.0)
	elif tipo == "kit":
		r["vida"] = 100.0
	elif tipo == "suco":
		r["escudo"] = min(50.0, r["escudo"] + 25.0)
	elif tipo == "escudo_cheio":
		r["escudo"] = 50.0
	else:
		return
	rpc_id(id, "_rede_minha_vida", r["vida"], r["escudo"], Vector3.ZERO, false)

master func _rede_pedido_granada(tipo, origem, velocidade):
	var id = get_tree().get_rpc_sender_id()
	if not rede_partida or not rede_remotos.has(id) or not rede_remotos[id]["vivo"]:
		return
	if not GRANADAS.has(str(tipo)):
		return
	if origem.distance_to(rede_remotos[id]["corpo"].translation) > 5.0:
		return
	var no = esfera(self, origem, 0.3,
		{"explosiva": Color(0.3, 0.55, 0.25), "fumaca": COR_ROXO,
		"pimenta": Color(0.95, 0.25, 0.15), "gosma": Color(0.4, 0.95, 0.35)}[str(tipo)])
	granadas_voando.append({"no": no, "tipo": str(tipo), "vel": velocidade, "tempo": 1.6,
		"dono": "remoto", "dono_id": id, "dono_nome": rede_remotos[id]["nome"]})
	for outro in rede_sala:
		if outro != 1 and outro != id:
			rpc_id(outro, "_rede_granada_visual", tipo, origem, velocidade)

remote func _rede_granada_visual(tipo, origem, velocidade):
	var no = esfera(self, origem, 0.3,
		{"explosiva": Color(0.3, 0.55, 0.25), "fumaca": COR_ROXO,
		"pimenta": Color(0.95, 0.25, 0.15), "gosma": Color(0.4, 0.95, 0.35)}.get(str(tipo), Color(0.3, 0.55, 0.25)))
	granadas_voando.append({"no": no, "tipo": str(tipo), "vel": velocidade, "tempo": 1.6, "dono": "visual"})

remote func _rede_drop(pos):
	disparar_drop(pos)

remote func _rede_sino():
	tocar_sino(true)

# ----- teste de rede com 2 instancias: --zim-rede-teste-host/cliente -----
# Host hospeda, cliente entra em 127.0.0.1, host comeca, cliente pousa,
# pega a bandagem de boas-vindas e atira no host; os dois conferem e saem.
func atualizar_rede_teste(delta):
	rede_teste_tempo += delta
	if rede_teste_tempo > 45.0:
		print("ZIM_REDE_TESTE_FALHOU papel=", rede_teste_modo, " flags=", rede_teste_flags,
			" sala=", rede_sala.size(), " partida=", rede_partida, " vida=", vida)
		get_tree().quit()
		return
	if rede_teste_modo == "host":
		if not rede_partida and rede_sala.size() >= 2:
			print("ZIM_REDE_TESTE: host viu cliente, comecando")
			dificuldade = 0 # teste de rede, nao de sobrevivencia
			rede_host_comecar()
		if rede_partida and not rede_teste_flags.get("aproximou", false):
			for id in rede_remotos:
				if rede_remotos[id]["alvo_pos"].y < 3.0:
					# teste: host pousa perto do cliente pro tiro ser possivel
					jogador.translation = rede_remotos[id]["alvo_pos"] + Vector3(0, 0, 12)
					caindo = false
					guarda_chuva.visible = false
					rede_teste_flags["aproximou"] = true
		if rede_partida and rede_teste_flags.get("estado_remoto", false) \
				and rede_teste_flags.get("loot_concedido", false) \
				and rede_teste_flags.get("tiro_cliente", 0.0) > 0.0 and vida < 99.0:
			print("ZIM_REDE_TESTE_HOST_OK sala=", rede_sala.size(),
				" remotos=", rede_remotos.size(), " vida_host=", vida,
				" bots=", bots.size(), " zona=", zona_raio)
			get_tree().quit()
	else:
		if rede_partida and not caindo and not rede_teste_flags.get("agiu", false):
			rede_teste_flags["agiu"] = true
			# bandagem de boas-vindas fica a 2m da queda: pede pelo caminho real
			var melhor = -1
			var melhor_dist = 99.0
			for i in range(itens.size()):
				if itens[i]["tipo"] == "bandagem" and not itens[i]["pego"]:
					var d = jogador.translation.distance_to(itens[i]["no"].translation)
					if d < melhor_dist:
						melhor_dist = d
						melhor = i
			print("ZIM_REDE_TESTE: cliente pousou em ", jogador.translation,
				" bandagem a ", melhor_dist, "m")
			if melhor >= 0:
				rpc_id(1, "_rede_pedido_loot", melhor)
		if rede_partida and rede_teste_flags.get("agiu", false) \
				and rede_teste_flags.get("tiro_confirmado", 0.0) <= 0.0 \
				and rede_teste_tempo > rede_teste_flags.get("proximo_tiro", 0.0) \
				and rede_teste_flags.get("loot_recebido", false):
			rede_teste_flags["proximo_tiro"] = rede_teste_tempo + 2.0
			# mira no host (boneco remoto) e atira pelo caminho real do jogo
			for id in rede_remotos:
				var alvo = rede_remotos[id]["corpo"].translation + Vector3(0, 0.4, 0)
				var para = alvo - jogador.translation
				var para_cam = alvo - camera.translation # mira sai da camera (ombro)
				cam_yaw = atan2(-para_cam.x, -para_cam.z)
				cam_pitch = 0.18 # mira no peito do host (camera de ombro)
				atualizar_camera(1.0)
				tiro_cooldown = 0.0
				espalhamento = 0.0
				atirar()
				rede_teste_flags["atirou"] = true
				print("ZIM_REDE_TESTE: cliente atirou no host a ", para.length(), "m")
		if rede_teste_flags.get("tiro_confirmado", 0.0) > 0.0 \
				and rede_teste_flags.get("mundo", false) \
				and rede_teste_flags.get("loot_recebido", false):
			print("ZIM_REDE_TESTE_CLIENTE_OK sala=", rede_sala.size(),
				" dano_confirmado=", rede_teste_flags["tiro_confirmado"],
				" zona_recebida=", zona_raio, " bots=", bots.size(),
				" remotos=", rede_remotos.size())
			get_tree().quit()
