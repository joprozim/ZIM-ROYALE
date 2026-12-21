# ZIM RUNNER - modelagem original no Blender (headless).
# Gera personagem articulado por partes + capivara guarda e exporta .glb
# para a Godot 3.3. Frente do personagem: -Y no Blender (vira -Z na Godot).
# Uso: blender -b --factory-startup -P modelar_personagens.py
import bpy, math, os
from mathutils import Vector

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
MATS = {}
def mat(nome, rgb, rough=0.75):
    if nome in MATS: return MATS[nome]
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    # cor em sRGB aproximada -> linear
    lin = tuple(pow(c, 2.2) for c in rgb) + (1.0,)
    bsdf.inputs["Base Color"].default_value = lin
    bsdf.inputs["Roughness"].default_value = rough
    MATS[nome] = m
    return m

# Paleta padrao (a Godot troca pelas skins pelo nome do material)
PELE=mat("pele",(0.72,0.48,0.32)); PELE_S=mat("pele_sombra",(0.63,0.41,0.27))
CABELO=mat("cabelo",(0.16,0.09,0.05)); CAMISA=mat("camisa",(0.1,0.75,0.45))
CAMISA_S=mat("camisa_sombra",(0.07,0.58,0.35)); CALCA=mat("calca",(0.15,0.25,0.65))
CALCA_S=mat("calca_sombra",(0.1,0.17,0.46)); BONE=mat("bone",(0.95,0.3,0.25))
BONE_S=mat("bone_sombra",(0.78,0.23,0.19)); MOCHILA=mat("mochila",(0.98,0.65,0.1))
MOCHILA_S=mat("mochila_sombra",(0.8,0.5,0.07)); MOCHILA_C=mat("mochila_clara",(1.0,0.76,0.3))
ACENTO=mat("acento",(1,0.85,0.2)); TENIS=mat("tenis",(0.95,0.3,0.25))
BRANCO=mat("branco",(1,1,1),0.6); PRETO=mat("preto",(0.09,0.08,0.1),0.5)
BLUSH=mat("blush",(0.98,0.55,0.45)); BOCA=mat("boca",(0.45,0.18,0.14))
GORRO=mat("gorro",(0.85,0.12,0.15)); CACHECOL=mat("cachecol",(0.1,0.55,0.3))
MARROM=mat("capivara",(0.58,0.4,0.25)); MARROM_S=mat("capivara_sombra",(0.46,0.31,0.19))
FOCINHO=mat("focinho",(0.66,0.48,0.32)); COLETE=mat("colete",(0.98,0.75,0.15))
AZUL=mat("guarda_azul",(0.16,0.34,0.78)); AZUL_S=mat("guarda_azul_sombra",(0.1,0.2,0.52))
REFLETIVO=mat("refletivo",(0.85,0.95,1),0.4); DOURADO=mat("dourado",(0.99,0.8,0.2),0.45)
GARRAFA=mat("garrafa",(0.25,0.85,0.95),0.35)

def limpar():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
    for b in (bpy.data.meshes, bpy.data.curves, bpy.data.cameras, bpy.data.lights):
        pass

def parentar(obj, pai):
    # Mantem a posicao mundial ja modelada (sem duplicar deslocamento).
    bpy.context.view_layer.update()
    obj.parent = pai
    obj.matrix_parent_inverse = pai.matrix_world.inverted()
    return obj

def finalizar(obj, material, pai=None, subdiv=1):
    if material: obj.data.materials.append(material)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if subdiv:
        mod = obj.modifiers.new("suave", 'SUBSURF'); mod.levels = subdiv; mod.render_levels = subdiv
        bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.ops.object.shade_smooth()
    obj.select_set(False)
    if pai: parentar(obj, pai)
    return obj

def esfera(nome, loc, escala, material, pai=None, subdiv=0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, location=loc)
    o = bpy.context.active_object; o.name = nome; o.scale = escala
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finalizar(o, material, pai, subdiv)

def caixa_redonda(nome, loc, dims, material, pai=None, rot=(0,0,0), bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(location=loc)
    o = bpy.context.active_object; o.name = nome; o.dimensions = dims; o.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    mod = o.modifiers.new("borda", 'BEVEL'); mod.width = min(bevel, min(dims)*0.45); mod.segments = 2
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return finalizar(o, material, pai, 0)

def cilindro(nome, loc, raio, altura, material, pai=None, rot=(0,0,0), raio2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=14, radius1=raio, radius2=raio if raio2 is None else raio2,
                                    depth=altura, location=loc)
    o = bpy.context.active_object; o.name = nome; o.rotation_euler = rot
    return finalizar(o, material, pai, 0)

def capsula(nome, loc, raio, altura, material, pai=None, rot=(0,0,0), escala=(1,1,1)):
    # cilindro + duas esferas unidos (malha limpa, low-poly)
    objs = []
    meio = max(0.02, altura - raio*2)
    c = cilindro(nome+"_c", (0,0,0), raio, meio, material, None, (0,0,0))
    objs.append(c)
    for dz in (-meio/2, meio/2):
        objs.append(esfera(nome+"_e", (0,0,dz), (raio,raio,raio), material, None, 0))
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.active_object; o.name = nome
    o.location = loc; o.rotation_euler = rot; o.scale = escala
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if pai: parentar(o, pai)
    return o

def vazio(nome, loc, pai=None):
    o = bpy.data.objects.new(nome, None); o.empty_display_type = 'PLAIN_AXES'; o.empty_display_size = 0.08
    o.location = loc
    bpy.context.collection.objects.link(o)
    if pai: parentar(o, pai)
    return o

def juntar(objs, nome, pai):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        if o: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.active_object; o.name = nome
    # origem na origem do pai (0,0,0 local do grupo ja esta nas coordenadas)
    if pai: parentar(o, pai)
    return o

# Coordenadas: personagem construido em torno da origem, frente -Y, Z para cima.
# Cada parte e modelada ja na posicao final e depois parentada ao seu pivo,
# com a origem do objeto no pivo (matrix_parent_inverse cuida do resto).
def personagem():
    raiz = vazio("Jogador", (0,0,0))
    corpo = vazio("corpo", (0,0,0), raiz)
    quadril = vazio("quadril", (0,0,0.84), corpo)
    tronco = vazio("tronco", (0,0,0.97), quadril)
    cabeca = vazio("cabeca", (0,0,1.69), tronco)
    # ---- quadril/shorts (coords absolutas; pivo em z=0.84) ----
    partes = []
    partes.append(esfera("shorts", (0,0,0.87), (0.28,0.22,0.2), CALCA))
    partes.append(cilindro("cinto", (0,0,1.01), 0.26, 0.09, CALCA_S))
    partes[-1].scale = (1.05,0.85,1); bpy.context.view_layer.objects.active=partes[-1]
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    partes.append(caixa_redonda("fivela", (0,-0.23,1.01), (0.13,0.04,0.07), ACENTO))
    for lado in (-1,1):
        partes.append(caixa_redonda("bolso_tras", (lado*0.14,0.2,0.86), (0.17,0.045,0.16), CALCA_S))
        partes.append(caixa_redonda("bolso_faixa", (lado*0.14,0.225,0.94), (0.17,0.03,0.035), ACENTO))
    juntar(partes, "quadril_mesh", quadril)
    # ---- tronco: camiseta + mochila + cachecol ----
    partes = []
    partes.append(capsula("camiseta", (0,0,1.27), 0.29, 0.68, CAMISA, escala=(1.08,0.82,1)))
    partes.append(esfera("camiseta_baixo", (0,0,1.05), (0.3,0.23,0.18), CAMISA_S))
    partes.append(cilindro("gola", (0,0,1.58), 0.17, 0.1, CAMISA_S, raio2=0.15))
    f = caixa_redonda("faixa_frente", (0,-0.225,1.27), (0.52,0.045,0.13), ACENTO); f.rotation_euler=(0,math.radians(-16),0); partes.append(f)
    f = caixa_redonda("faixa_tras", (0,0.225,1.27), (0.52,0.045,0.13), ACENTO); f.rotation_euler=(0,math.radians(16),0); partes.append(f)
    partes.append(cilindro("emblema", (0.13,-0.235,1.41), 0.085, 0.04, BRANCO, rot=(math.radians(90),0,0)))
    partes.append(cilindro("emblema2", (0.13,-0.255,1.41), 0.055, 0.04, BONE, rot=(math.radians(90),0,0)))
    # mochila (+Y, costas)
    partes.append(capsula("mochila", (0,0.27,1.31), 0.27, 0.62, MOCHILA, escala=(1.02,0.68,1)))
    partes.append(esfera("mochila_tampa", (0,0.3,1.55), (0.25,0.18,0.14), MOCHILA_S))
    partes.append(capsula("mochila_bolso", (0,0.43,1.21), 0.17, 0.36, MOCHILA_C, escala=(1.05,0.55,1)))
    partes.append(caixa_redonda("ziper", (0,0.52,1.37), (0.3,0.03,0.035), PRETO))
    partes.append(esfera("ziper_puxador", (0.1,0.54,1.33), (0.035,0.035,0.035), ACENTO))
    partes.append(cilindro("remendo", (-0.09,0.52,1.18), 0.07, 0.035, BRANCO, rot=(math.radians(90),0,0)))
    partes.append(cilindro("remendo2", (-0.09,0.535,1.18), 0.042, 0.035, BONE, rot=(math.radians(90),0,0)))
    partes.append(caixa_redonda("refletiva", (0,0.5,1.05), (0.34,0.03,0.05), REFLETIVO))
    for lado in (-1,1):
        partes.append(capsula("bolso_lateral", (lado*0.28,0.29,1.17), 0.1, 0.28, MOCHILA_S, escala=(0.7,0.9,1)))
        a = capsula("alca_mochila", (lado*0.17,-0.2,1.39), 0.055, 0.42, MOCHILA_S, rot=(math.radians(-12),0,0), escala=(1,0.55,1))
        partes.append(a)
    partes.append(cilindro("garrafa", (0.3,0.29,1.39), 0.065, 0.24, GARRAFA))
    partes.append(cilindro("garrafa_tampa", (0.3,0.29,1.54), 0.04, 0.07, AZUL))
    partes.append(cilindro("alca_topo", (0,0.27,1.68), 0.035, 0.2, MOCHILA_S, rot=(0,math.radians(90),0)))
    juntar(partes, "tronco_mesh", tronco)
    # cachecol natalino (a Godot mostra/esconde)
    partes = []
    partes.append(cilindro("cachecol_volta", (0,0,1.6), 0.21, 0.14, CACHECOL))
    partes[-1].scale=(1.05,0.9,1); bpy.context.view_layer.objects.active=partes[-1]
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    partes.append(caixa_redonda("cachecol_ponta", (0.14,-0.2,1.38), (0.16,0.05,0.42), CACHECOL, rot=(math.radians(6),0,math.radians(-6))))
    partes.append(caixa_redonda("cachecol_faixa", (0.15,-0.225,1.24), (0.17,0.03,0.07), BRANCO, rot=(math.radians(6),0,math.radians(-6))))
    for i in range(4):
        partes.append(cilindro("cachecol_franja", (0.09+i*0.04,-0.21,1.15), 0.012, 0.09, BRANCO))
    juntar(partes, "cachecol_mesh", tronco)
    # ---- cabeca ----
    partes = []
    partes.append(cilindro("pescoco", (0,0,1.61), 0.11, 0.16, PELE_S))
    partes.append(esfera("rosto", (0,0,1.83), (0.32,0.31,0.34), PELE))
    partes.append(esfera("queixo", (0,-0.08,1.67), (0.22,0.2,0.17), PELE))
    for lado in (-1,1):
        partes.append(esfera("orelha", (lado*0.31,0,1.81), (0.05,0.07,0.085), PELE))
        partes.append(esfera("orelha_dentro", (lado*0.345,-0.01,1.81), (0.02,0.045,0.055), PELE_S))
        partes.append(esfera("blush", (lado*0.2,-0.26,1.69), (0.065,0.025,0.045), BLUSH))
        partes.append(esfera("olho_branco", (lado*0.12,-0.285,1.87), (0.056,0.035,0.072), BRANCO))
        partes.append(esfera("pupila", (lado*0.12,-0.32,1.865), (0.034,0.02,0.042), PRETO))
        partes.append(esfera("brilho", (lado*0.105,-0.34,1.9), (0.013,0.01,0.013), BRANCO))
        s = caixa_redonda("sobrancelha", (lado*0.12,-0.29,1.98), (0.13,0.03,0.032), CABELO)
        s.rotation_euler = (0, math.radians(lado*10), 0); partes.append(s)
    partes.append(esfera("nariz", (0,-0.315,1.77), (0.05,0.045,0.045), PELE_S))
    for i in range(5):
        t = -1.0 + i*0.5
        partes.append(esfera("boca", (t*0.09, -0.285+abs(t)*0.02, 1.615-(1-abs(t))*0.035), (0.022,0.018,0.022), BOCA, subdiv=0))
    partes.append(caixa_redonda("dentes", (0,-0.29,1.605), (0.1,0.025,0.035), BRANCO))
    # cabelo
    partes.append(esfera("franja", (0,-0.13,2.03), (0.29,0.24,0.15), CABELO))
    for lado in (-1,1):
        partes.append(esfera("cabelo_lado", (lado*0.28,0.05,1.91), (0.09,0.16,0.17), CABELO))
    partes.append(esfera("nuca", (0,0.2,1.89), (0.28,0.17,0.26), CABELO))
    juntar(partes, "cabeca_mesh", cabeca)
    # bone, aba para frente (-Y) - malha separada p/ esconder no Natal
    partes = []
    partes.append(esfera("bone", (0,0.01,2.09), (0.345,0.345,0.23), BONE))
    partes.append(esfera("bone_painel", (0,-0.05,2.13), (0.22,0.27,0.16), BONE))
    aba = esfera("bone_aba", (0,-0.42,2.05), (0.25,0.23,0.04), BONE_S); aba.rotation_euler=(math.radians(-7),0,0); partes.append(aba)
    partes.append(esfera("bone_botao", (0,0.01,2.31), (0.065,0.065,0.065), ACENTO))
    partes.append(caixa_redonda("bone_tira", (0,0.325,2.03), (0.3,0.045,0.09), BONE_S))
    for i in range(4):
        partes.append(esfera("bone_furo", (-0.09+i*0.06,0.355,2.03), (0.016,0.012,0.016), PRETO, subdiv=0))
    partes.append(cilindro("bone_logo", (0,-0.325,2.14), 0.07, 0.035, BRANCO, rot=(math.radians(90),0,0)))
    juntar(partes, "bone_mesh", cabeca)
    # gorro de Natal (a Godot mostra/esconde)
    partes = []
    partes.append(cilindro("gorro_borda", (0,0,2.08), 0.35, 0.13, BRANCO))
    partes[-1].scale=(1,0.97,1); bpy.context.view_layer.objects.active=partes[-1]
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    partes.append(capsula("gorro_cone", (0.05,0.08,2.32), 0.27, 0.62, GORRO, rot=(math.radians(28),0,math.radians(-14)), escala=(1,0.92,1)))
    partes.append(esfera("gorro_pompom", (0.24,0.3,2.42), (0.11,0.11,0.11), BRANCO))
    juntar(partes, "gorro_mesh", cabeca)
    # ---- bracos e pernas ----
    for lado, nome in ((-1,"esq"),(1,"dir")):
        ombro = vazio("ombro_"+nome, (lado*0.35,0,1.49), tronco)
        partes = []
        partes.append(esfera("ombro", (lado*0.35,0,1.49), (0.16,0.16,0.17), CAMISA))
        partes.append(capsula("manga", (lado*0.385,0,1.32), 0.115, 0.38, CAMISA, rot=(0,0,math.radians(-lado*7))))
        partes.append(cilindro("manga_faixa", (lado*0.405,0,1.19), 0.105, 0.08, ACENTO, rot=(0,0,math.radians(-lado*7))))
        juntar(partes, "braco_"+nome+"_mesh", ombro)
        cotovelo = vazio("cotovelo_"+nome, (lado*0.42,0,1.15), ombro)
        partes = []
        partes.append(capsula("antebraco", (lado*0.42,0,1.0), 0.095, 0.36, PELE))
        partes.append(esfera("mao", (lado*0.42,-0.01,0.79), (0.105,0.11,0.13), PELE))
        partes.append(esfera("dedao", (lado*0.33,-0.05,0.83), (0.04,0.045,0.06), PELE))
        juntar(partes, "antebraco_"+nome+"_mesh", cotovelo)
        perna = vazio("perna_"+nome, (lado*0.16,0,0.74), quadril)
        partes = []
        partes.append(capsula("coxa_shorts", (lado*0.16,0,0.61), 0.155, 0.36, CALCA))
        partes.append(cilindro("barra_shorts", (lado*0.16,0,0.46), 0.16, 0.09, CALCA_S, raio2=0.145))
        juntar(partes, "coxa_"+nome+"_mesh", perna)
        joelho = vazio("joelho_"+nome, (lado*0.16,0,0.4), perna)
        partes = []
        partes.append(capsula("canela", (lado*0.16,0.015,0.24), 0.105, 0.38, PELE))
        partes.append(esfera("panturrilha", (lado*0.16,0.07,0.35), (0.1,0.085,0.11), PELE))
        partes.append(cilindro("meia", (lado*0.16,0,0.09), 0.1, 0.11, BRANCO))
        partes.append(caixa_redonda("meia_faixa", (lado*0.16,0,0.125), (0.21,0.21,0.035), ACENTO))
        # tenis grande (bico para -Y)
        partes.append(esfera("tenis_sola", (lado*0.16,-0.08,-0.035), (0.125,0.27,0.055), BRANCO))
        partes.append(esfera("tenis_corpo", (lado*0.16,-0.07,0.035), (0.12,0.24,0.1), TENIS))
        partes.append(esfera("tenis_bico", (lado*0.16,-0.29,0.01), (0.11,0.1,0.065), BRANCO))
        partes.append(esfera("tenis_calcanhar", (lado*0.16,0.12,0.07), (0.11,0.09,0.12), BONE_S))
        partes.append(caixa_redonda("tenis_listra", (lado*0.275,-0.08,0.02), (0.03,0.34,0.07), ACENTO))
        for i in range(3):
            c = caixa_redonda("cadarco", (lado*0.16,-0.21+i*0.09,0.115-i*0.012), (0.15,0.045,0.028), BRANCO)
            c.rotation_euler = (math.radians(18),0,0); partes.append(c)
        juntar(partes, "canela_"+nome+"_mesh", joelho)
    return raiz

def capivara():
    raiz = vazio("Capivara", (0,0,0))
    partes = []
    partes.append(capsula("corpo", (0,0.02,0.62), 0.52, 1.45, MARROM, rot=(math.radians(90),0,0), escala=(1,1,0.92)))
    partes.append(esfera("garupa", (0,0.55,0.66), (0.47,0.4,0.42), MARROM))
    partes.append(esfera("rabinho", (0,0.82,0.5), (0.13,0.12,0.11), MARROM_S))
    partes.append(esfera("cabeca_capivara", (0,-0.68,0.82), (0.33,0.36,0.32), MARROM))
    partes.append(capsula("focinho", (0,-1.0,0.66), 0.24, 0.52, FOCINHO, rot=(math.radians(90),0,0), escala=(1.05,1,0.9)))
    partes.append(esfera("focinho_ponta", (0,-1.24,0.74), (0.2,0.11,0.13), FOCINHO))
    for lado in (-1,1):
        partes.append(esfera("narina", (lado*0.09,-1.36,0.78), (0.038,0.03,0.038), PRETO, subdiv=0))
        partes.append(esfera("olho", (lado*0.24,-0.9,0.94), (0.062,0.05,0.062), PRETO))
        partes.append(esfera("olho_brilho", (lado*0.225,-0.95,0.97), (0.02,0.015,0.02), BRANCO, subdiv=0))
        s = caixa_redonda("sobrancelha", (lado*0.24,-0.9,1.05), (0.16,0.04,0.04), MARROM_S)
        s.rotation_euler=(0,math.radians(-lado*18),0); partes.append(s)
        partes.append(esfera("orelha", (lado*0.27,-0.52,1.13), (0.115,0.065,0.115), MARROM_S))
        partes.append(esfera("orelha_dentro", (lado*0.27,-0.58,1.13), (0.065,0.03,0.065), BLUSH))
        for i in range(2):
            b = cilindro("bigode", (lado*0.3,-1.22,0.68-i*0.07), 0.012, 0.3, BRANCO, rot=(0,math.radians(lado*82),0))
            partes.append(b)
    partes.append(caixa_redonda("dentinhos", (0,-1.3,0.52), (0.16,0.05,0.12), BRANCO))
    partes.append(caixa_redonda("dente_linha", (0,-1.335,0.52), (0.025,0.02,0.12), MARROM_S))
    # chapeu de guarda
    partes.append(cilindro("chapeu_aba", (0,-0.66,1.16), 0.38, 0.07, AZUL_S, raio2=0.3))
    partes.append(esfera("chapeu", (0,-0.64,1.24), (0.27,0.27,0.2), AZUL))
    aba = esfera("chapeu_frente", (0,-1.02,1.13), (0.21,0.18,0.035), AZUL_S); aba.rotation_euler=(math.radians(-8),0,0); partes.append(aba)
    partes.append(cilindro("distintivo", (0,-0.9,1.28), 0.07, 0.04, DOURADO, rot=(math.radians(90),0,0)))
    partes.append(caixa_redonda("chapeu_tira", (0,-0.38,1.18), (0.34,0.04,0.08), AZUL_S))
    # colete
    partes.append(esfera("colete", (0,0.18,0.68), (0.55,0.44,0.48), COLETE))
    partes.append(caixa_redonda("colete_refletiva", (0,0.68,0.78), (0.72,0.06,0.13), REFLETIVO))
    partes.append(caixa_redonda("colete_cinto", (0,0.72,0.52), (0.66,0.06,0.1), PRETO))
    partes.append(cilindro("colete_distintivo", (0,0.62,0.92), 0.09, 0.04, AZUL, rot=(math.radians(90),0,0)))
    for lado in (-1,1):
        partes.append(caixa_redonda("colete_lateral", (lado*0.53,0.15,0.72), (0.05,0.55,0.12), REFLETIVO))
    for px in (-0.34,0.34):
        for py in (-0.42,0.48):
            partes.append(capsula("perna", (px,py,0.26), 0.13, 0.52, MARROM_S))
            partes.append(esfera("pata", (px,py-0.1,0.07), (0.14,0.19,0.08), MARROM_S))
            for d in range(3):
                partes.append(esfera("dedinho", (px-0.07+d*0.07,py-0.27,0.06), (0.04,0.04,0.04), MARROM_S, subdiv=0))
    juntar(partes, "capivara_mesh", raiz)
    return raiz

def exportar(raiz, caminho):
    bpy.ops.object.select_all(action='DESELECT')
    def sel(o):
        o.select_set(True)
        for f in o.children: sel(f)
    sel(raiz)
    bpy.ops.export_scene.gltf(filepath=caminho, export_format='GLB', use_selection=True,
                              export_apply=True, export_yup=True)
    tris = 0
    for o in bpy.data.objects:
        if o.type == 'MESH' and o.select_get():
            tris += sum(len(p.vertices)-2 for p in o.data.polygons)
    print("EXPORTADO", caminho, "triangulos~", tris)

limpar()
p = personagem()
exportar(p, os.path.join(OUT, "personagem.glb"))
limpar()
c = capivara()
exportar(c, os.path.join(OUT, "capivara.glb"))
print("MODELAGEM_OK")
