# ZIM RUNNER - 29 personagens originais sobre base CC0 (Boy Base Body Mesh, Mint).
# (16 da grade original + Papai Noel, Otavio Maquinista e Lia do Apito.)
# Frente = -Y, Z para cima. Gera GLB por personagem + renders individuais.
import bpy, math, os, sys
from mathutils import Vector, Matrix

OUT = "/home/hatch/workspace/zim-royale/repo/modelos/personagens"
REN = "/home/hatch/workspace/zim-royale/personagens16/renders"
os.makedirs(OUT, exist_ok=True); os.makedirs(REN, exist_ok=True)
GLB = "/home/hatch/workspace/zim-royale/modelos-licenca/boy-base-body-mesh.glb"

def srgb(c):
    return tuple((v/12.92 if v <= 0.04045 else ((v+0.055)/1.055)**2.4) for v in c)
MATS = {}
def mat(nome, rgb, rough=0.5, metal=0.0):
    if nome in MATS: return MATS[nome]
    m = bpy.data.materials.new(nome); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = srgb(rgb)+(1,)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    m.diffuse_color = rgb+(1,)
    MATS[nome] = m; return m
def link(o): bpy.context.scene.collection.objects.link(o)
def parentar(o, p):
    bpy.context.view_layer.update()
    o.parent = p; o.matrix_parent_inverse = p.matrix_world.inverted(); return o
def vazio(nome, loc, pai=None):
    o = bpy.data.objects.new(nome, None); o.location = loc; o.empty_display_size = 0.05
    link(o)
    if pai: parentar(o, pai)
    return o

# ---------- primitivas lisas ----------
def esfera(nome, loc, escala, material, seg=24, aneis=16, pai=None, rot=(0,0,0)):
    if seg == 24 and aneis == 16:  # LOD por tamanho: detalhe pequeno, malha leve
        m = max(escala)
        if m < 0.04: seg, aneis = 12, 9
        elif m < 0.075: seg, aneis = 18, 13
        elif m < 0.13: seg, aneis = 20, 14
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=aneis, location=loc)
    o = bpy.context.active_object; o.name = nome; o.scale = escala; o.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def caixa(nome, loc, escala, material, rot=(0,0,0), sub=2, pai=None):
    if sub == 2 and max(escala) < 0.13: sub = 1  # peca pequena: subsurf leve
    bpy.ops.mesh.primitive_cube_add(location=loc)
    o = bpy.context.active_object; o.name = nome; o.scale = escala; o.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if sub:
        mod = o.modifiers.new("suave", 'SUBSURF'); mod.levels = sub; mod.render_levels = sub
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def tubo(nome, a, b, r1, r2, material, seg=18, pai=None):
    a = Vector(a); b = Vector(b); d = b-a
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r1, radius2=r2, depth=d.length, location=(a+b)/2)
    o = bpy.context.active_object; o.name = nome
    o.rotation_mode = 'QUATERNION'
    o.rotation_quaternion = Vector((0,0,1)).rotation_difference(d.normalized())
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def curva(nome, pontos, raios, material, pai=None):
    # tubo afunilado por segmentos suaves (mecha de cabelo, rabo, tromba...)
    for i in range(len(pontos)-1):
        tubo(nome, pontos[i], pontos[i+1], raios[i], raios[i+1], material, seg=14, pai=pai)
        esfera(nome+"_j", pontos[i+1], (raios[i+1],)*3, material, pai=pai)
def torus(nome, loc, maior, menor, material, rot=(0,0,0), escala=(1,1,1), pai=None):
    bpy.ops.mesh.primitive_torus_add(major_segments=26, minor_segments=8,
        major_radius=maior, minor_radius=menor, location=loc)
    o = bpy.context.active_object; o.name = nome; o.rotation_euler = rot; o.scale = escala
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def lathe(nome, perfil, material, seg=34, escala_y=0.78, pai=None, centro=(0,0)):
    verts = []; faces = []
    for r, z in perfil:
        for i in range(seg):
            a = 2*math.pi*i/seg
            verts.append((centro[0]+r*math.cos(a), centro[1]+r*escala_y*math.sin(a), z))
    for j in range(len(perfil)-1):
        for i in range(seg):
            a = j*seg+i; b = j*seg+(i+1)%seg; c = (j+1)*seg+(i+1)%seg; d = (j+1)*seg+i
            faces.append((a,b,c,d))
    me = bpy.data.meshes.new(nome); me.from_pydata(verts, [], faces); me.update()
    o = bpy.data.objects.new(nome, me); link(o); me.materials.append(material)
    for p in me.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def disco(nome, loc, raio, esp, material, rot=(math.radians(90),0,0), pai=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=30, radius=raio, depth=esp, location=loc, rotation=rot)
    o = bpy.context.active_object; o.name = nome; o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o

# pontos do corpo (base CC0, pose neutra, altura ~1.90)
P = {
 'ombro_dir': Vector((-0.23,0,1.16)), 'cotovelo_dir': Vector((-0.36,-0.01,0.90)), 'mao_dir': Vector((-0.43,-0.03,0.60)),
 'ombro_esq': Vector((0.23,0,1.16)), 'cotovelo_esq': Vector((0.36,-0.01,0.90)), 'mao_esq': Vector((0.43,-0.03,0.60)),
 'quadril_dir': Vector((-0.12,0,0.60)), 'joelho_dir': Vector((-0.14,-0.01,0.34)), 'pe_dir': Vector((-0.15,-0.03,0.07)),
 'quadril_esq': Vector((0.12,0,0.60)), 'joelho_esq': Vector((0.14,-0.01,0.34)), 'pe_esq': Vector((0.15,-0.03,0.07)),
}

def parte_da_base(c):
    # classifica face da base CC0 numa parte animavel
    x, y, z = c.x, c.y, c.z
    if z > 1.24: return 'cabeca'
    if abs(x) > 0.24 and z > 0.45:
        lado = 'esq' if x > 0 else 'dir'
        return ('braco_' if z > 0.92 else 'antebraco_') + lado
    if z < 0.62 and abs(x) > 0.035:
        lado = 'esq' if x > 0 else 'dir'
        return ('coxa_' if z > 0.36 else 'canela_') + lado
    return 'tronco'

# ---------- rostos diferenciados (v2) ----------
# Cada personagem tem formato de cabeca e tracos proprios: nao e o mesmo
# rosto com roupa diferente. larg/alt/prof deformam a cabeca da base CC0;
# queixo/mandibula/testa afinam ou alargam por altura.
ROSTOS = {
 'zeca':    dict(larg=1.02, alt=1.00, queixo=0.95, olho=(0.118,0.058,0.072), sobr=(0.082,0.026,-6),
                 nariz=(0.032,0.036), boca='aberta', boca_l=0.096, blush=1.0, orelha=0.052),
 'bia':     dict(larg=0.92, alt=1.04, queixo=0.80, testa=0.98, olho=(0.112,0.064,0.052), olho_incl=10,
                 cilios=1.3, sobr=(0.080,0.013,-18), sobr_cor=(0.12,0.07,0.05), nariz=(0.044,0.026), narinas=True,
                 boca='labios', boca_l=0.078, labio=(0.80,0.30,0.42), blush=0.7, orelha=0.046),
 'nina':    dict(larg=0.90, alt=1.05, queixo=0.76, olho=(0.116,0.060,0.034), olho_incl=14,
                 cilios=1.0, sobr=(0.082,0.012,5), nariz=(0.024,0.028),
                 boca='sorriso', boca_l=0.055, blush=0.0, orelha=0.042),
 'rafa':    dict(larg=1.06, alt=0.96, queixo=1.06, mandibula=1.10, olho=(0.120,0.050,0.046),
                 palpebra=0.55, sobr=(0.084,0.028,-13), nariz=(0.037,0.044),
                 boca='sorriso_lado', boca_l=0.082, dente='falha', sardas=0.7, blush=0.45, orelha=0.058),
 'capitao': dict(larg=1.10, alt=0.98, queixo=1.08, mandibula=1.14, olho=(0.126,0.044,0.040),
                 sobr=(0.088,0.034,-8), sobr_cor=(0.55,0.48,0.42), nariz=(0.043,0.052), nariz_vermelho=True,
                 boca='escondida', blush=0.35, orelha=0.068, rugas=True, barba='cheia'),
 'luna':    dict(larg=1.05, alt=0.97, queixo=0.88, olho=(0.114,0.064,0.080), cilios=1.2,
                 sobr=(0.078,0.014,-16), nariz=(0.038,0.024), narinas=True,
                 boca='labios', boca_l=0.072, labio=(0.72,0.32,0.36), blush=1.15, orelha=0.048),
 'zumbi':   dict(larg=0.92, alt=1.08, queixo=0.84, olho=(0.116,0.052,0.058), olho_assim=True,
                 sobr=(0.080,0.020,16), nariz=(0.040,0.028), boca='torta', boca_l=0.080,
                 olheira=True, blush=0.0, orelha=0.062),
 'rei':     dict(larg=1.08, alt=1.00, queixo=1.02, mandibula=1.12, olho=(0.122,0.046,0.042),
                 sobr=(0.088,0.032,-22), nariz=(0.038,0.052), boca='seria', boca_l=0.070,
                 blush=0.0, orelha=0.056, barba='pontuda'),
 'dj':      dict(larg=0.96, alt=1.03, queixo=0.90, olho=(0.114,0.052,0.050),
                 sobr=(0.082,0.020,-10), sobr_cor=(0.08,0.06,0.05), nariz=(0.042,0.034), narinas=True,
                 boca='sorriso', boca_l=0.084, dente='ouro', blush=0.0, orelha=0.050, barba='cavanhaque'),
 'lili':    dict(larg=0.94, alt=1.02, queixo=0.80, olho=(0.112,0.061,0.071), cilios=1.25,
                 sobr=(0.078,0.014,-17), nariz=(0.026,0.030), boca='labios', boca_l=0.070,
                 labio=(0.88,0.38,0.44), sardas=0.45, blush=1.0, orelha=0.046),
 'vampiro': dict(larg=0.88, alt=1.09, queixo=0.70, testa=0.96, olho=(0.110,0.056,0.040), olho_incl=16,
                 sobr=(0.084,0.014,-26), nariz=(0.028,0.050), boca='sorriso', boca_l=0.078,
                 olheira=True, blush=0.0, orelha=0.075, orelha_pontuda=True),
 'bombeira':dict(larg=1.00, alt=0.99, queixo=0.86, olho=(0.114,0.059,0.068), cilios=1.15,
                 sobr=(0.078,0.015,-15), nariz=(0.027,0.031), boca='labios', boca_l=0.072,
                 labio=(0.86,0.42,0.40), sardas=1.2, blush=1.15, orelha=0.048),
 # velhinho redondo: cabeca larga e baixa, olho gentil com palpebra,
 # sobrancelha branca grossa, nariz grande vermelho, boca escondida na barba
 'papainoel':dict(larg=1.12, alt=0.97, queixo=1.05, mandibula=1.10, olho=(0.118,0.052,0.058),
                 palpebra=0.30, sobr=(0.090,0.034,-6), sobr_cor=(0.86,0.88,0.92),
                 nariz=(0.050,0.046), nariz_vermelho=True, boca='escondida',
                 blush=0.85, rugas=True, orelha=0.060, barba='cheia'),
 # velho magro e comprido: cabeca estreita, olho cansado, sobrancelha
 # grisalha grossa, nariz grande, orelha grande, boca escondida no bigode
 'maquinista':dict(larg=0.92, alt=1.04, queixo=0.92, mandibula=0.98, olho=(0.112,0.050,0.048),
                 palpebra=0.45, sobr=(0.086,0.032,-12), sobr_cor=(0.65,0.63,0.60),
                 nariz=(0.040,0.048), boca='escondida', blush=0.30, rugas=True, orelha=0.066),
 # menina de rosto fino: olho grande com cilios, nariz largo achatado
 # com narinas, labios marcados
 'lia':     dict(larg=0.95, alt=1.03, queixo=0.82, olho=(0.114,0.062,0.070), cilios=1.3,
                 sobr=(0.080,0.015,-16), sobr_cor=(0.08,0.05,0.04),
                 nariz=(0.046,0.028), narinas=True, boca='labios', boca_l=0.074,
                 labio=(0.72,0.28,0.30), blush=0.55, orelha=0.048),
 'elfo':    dict(larg=0.92, alt=1.04, queixo=0.78, olho=(0.114,0.062,0.068), cilios=1.1,
                 sobr=(0.080,0.014,-14), nariz=(0.026,0.030), boca='sorriso', boca_l=0.082,
                 blush=1.1, sardas=0.6, orelha=0.040),
 'ano_novo_2026': dict(larg=1.0, alt=1.0, queixo=0.90, olho=(0.116,0.060,0.072), cilios=0.8,
                 sobr=(0.082,0.022,-12), nariz=(0.034,0.034), boca='aberta', boca_l=0.10,
                 blush=0.9, orelha=0.052),
 'sereia':  dict(larg=0.94, alt=1.03, queixo=0.80, olho=(0.114,0.064,0.076), cilios=1.35,
                 sobr=(0.078,0.013,-18), nariz=(0.028,0.028), boca='labios', boca_l=0.072,
                 labio=(0.92,0.35,0.50), blush=1.1, orelha=0.044),
 'cavaleiro': dict(larg=1.06, alt=0.99, queixo=1.04, mandibula=1.10, olho=(0.118,0.048,0.046),
                 sobr=(0.086,0.030,-16), nariz=(0.038,0.046), boca='seria', boca_l=0.072,
                 blush=0.2, orelha=0.056),
 'bruxinha': dict(larg=0.94, alt=1.03, queixo=0.82, olho=(0.114,0.062,0.072), cilios=1.3,
                 sobr=(0.080,0.015,-15), nariz=(0.028,0.032), boca='labios', boca_l=0.074,
                 labio=(0.65,0.25,0.55), sardas=0.8, blush=1.0, orelha=0.046),
 'heroi':   dict(larg=1.04, alt=1.0, queixo=1.06, mandibula=1.12, olho=(0.118,0.052,0.050),
                 sobr=(0.086,0.028,-20), nariz=(0.036,0.044), boca='sorriso', boca_l=0.088,
                 blush=0.25, orelha=0.054),
 'farao':   dict(larg=0.96, alt=1.03, queixo=0.88, mandibula=1.02, olho=(0.120,0.052,0.044), olho_incl=10,
                 sobr=(0.086,0.022,-10), sobr_cor=(0.08,0.06,0.05), nariz=(0.036,0.044),
                 boca='seria', boca_l=0.068, blush=0.3, orelha=0.052),
}
CFG = {}
def rosto_cfg(cfg):
    r = dict(larg=1.0, alt=1.0, prof=1.0, queixo=1.0, mandibula=1.0, testa=1.0,
             olho=(0.115,0.056,0.070), olho_incl=0, cilios=0, palpebra=0, olho_assim=False,
             sobr=(0.076,0.020,-9), sobr_cor=None, nariz=(0.030,0.034), narinas=False,
             nariz_vermelho=False, boca='aberta', boca_l=0.094, labio=None, dente=None,
             blush=1.0, sardas=0, olheira=False, rugas=False, orelha=0.052,
             orelha_pontuda=False, barba=None)
    r.update(ROSTOS.get(cfg['arquivo'], {})); return r

def deformar_cabeca(obj, r):
    # deforma a cabeca da base: largura/altura gerais + queixo/mandibula/testa
    pontos = [(1.20, r['queixo']*0.92), (1.40, r['queixo']), (1.48, r['mandibula']),
              (1.58, 1.0), (1.72, 1.0), (1.86, r['testa']), (2.05, r['testa'])]
    def fator(z):
        for i in range(len(pontos)-1):
            z0, f0 = pontos[i]; z1, f1 = pontos[i+1]
            if z0 <= z <= z1: return f0 + (f1-f0)*(z-z0)/(z1-z0)
        return pontos[-1][1]
    for v in obj.data.vertices:
        x, y, z = v.co
        if z > 1.20:
            v.co.x = x * r['larg'] * fator(z)
            v.co.y = y * r['prof']
            v.co.z = 1.52 + (z-1.52) * r['alt']
    obj.data.update()

def desenhar_rosto(M, cabeca, cfg):
    r = rosto_cfg(cfg); prof = r['prof']
    sep, ol, oa = r['olho']; olho_z = 1.52 + (1.585-1.52)*r['alt']
    sobr_l, sobr_e, sobr_a = r['sobr']
    sobr_m = mat("sobrancelha", r['sobr_cor'], 0.4) if r['sobr_cor'] else M['cabelo']
    for s in (-1, 1):
        # orelha (tamanho/formato por personagem)
        ex = s * 0.30 * r['larg']
        if r['orelha_pontuda']:
            tubo("orelha", (ex*0.92, 0.0, 1.54), (s*0.42*r['larg'], 0.02, 1.66),
                 r['orelha']*0.85, 0.008, M['pele'], seg=16, pai=cabeca)
        else:
            esfera("orelha", (ex, 0.0, 1.55), (0.034, 0.048, r['orelha']), M['pele'], pai=cabeca)
            esfera("orelha_dentro_r", (ex+s*0.022, -0.012, 1.55),
                   (0.016, 0.026, r['orelha']*0.55), M['blush'], seg=14, aneis=10, pai=cabeca)
        # olho: formato, inclinacao, iris; zumbi tem olhos assimetricos
        el, ea, ez = ol, oa, olho_z
        iris_m = M['iris']
        if r['olho_assim']:
            if s > 0: el, ea, ez = 0.062, 0.066, olho_z-0.045   # olho caido grande
            else: el, ea, ez, iris_m = 0.038, 0.040, olho_z+0.012, mat("iris_zumbi",(0.85,0.75,0.20),0.15)
        incl = math.radians(s * r['olho_incl'])
        esfera("olho_branco", (s*sep, -0.252*prof, ez), (el, 0.034, ea), M['branco'],
               pai=cabeca, rot=(0, 0, incl))
        esfera("iris", (s*sep, -0.280*prof, ez+0.003), (el*0.73, 0.019, ea*0.77), iris_m,
               pai=cabeca, rot=(0, 0, incl))
        esfera("pupila", (s*sep, -0.294*prof, ez+0.007), (el*0.38, 0.010, ea*0.42), M['preto'],
               pai=cabeca, rot=(0, 0, incl))
        esfera("brilho", (s*sep-0.016, -0.302*prof, ez+ea*0.5), (0.011, 0.006, 0.011),
               M['branco'], seg=12, aneis=8, pai=cabeca)
        if r['palpebra']:  # palpebra caida / olho sonolento
            esfera("palpebra", (s*sep, -0.262*prof, ez+ea*r['palpebra']),
                   (el*1.08, 0.030, ea*0.62), M['pele'], pai=cabeca, rot=(0, 0, incl))
            tubo("linha_palpebra", (s*sep-el, -0.288*prof, ez+ea*0.28),
                 (s*sep+el, -0.288*prof, ez+ea*0.28), 0.007, 0.007, M['preto'], seg=8, pai=cabeca)
        if r['cilios']:
            for i in range(3):
                cx = s*sep + s*el*(0.25+0.32*i)
                tubo("cilios", (cx, -0.282*prof, ez+ea*0.82),
                     (cx+s*0.020*r['cilios'], -0.292*prof, ez+ea*0.82+0.030*r['cilios']),
                     0.006, 0.003, M['preto'], seg=6, pai=cabeca)
        if r['olheira']:
            esfera("olheira", (s*sep, -0.248*prof, ez-ea-0.018), (el*0.95, 0.020, 0.026),
                   mat("olheira", (0.42, 0.30, 0.48), 0.6), pai=cabeca)
        ang = sobr_a if not r['olho_assim'] else (sobr_a if s < 0 else -20)
        caixa("sobrancelha", (s*(sep+0.005), -0.258*prof, olho_z+oa+0.048),
              (sobr_l, 0.018, sobr_e), sobr_m, rot=(0, 0, s*math.radians(ang)), sub=1, pai=cabeca)
        if r['blush']:
            esfera("bochecha", (s*0.19*r['larg'], -0.208*prof, 1.468),
                   (0.056*r['blush'], 0.026, 0.041*r['blush']), M['blush'], pai=cabeca)
    if r['rugas']:
        for i in range(2):
            tubo("ruga_testa", (-0.11, -0.262*prof, 1.735+i*0.035),
                 (0.11, -0.262*prof, 1.735+i*0.035), 0.006, 0.006,
                 mat("pele_sombra", (0.72, 0.50, 0.38), 0.55), seg=8, pai=cabeca)
    if r['sardas']:
        sarda = mat("sardas", (0.55, 0.32, 0.18), 0.6)
        pts = [(-0.16,1.50),(-0.12,1.53),(-0.08,1.50),(-0.04,1.535),(0.0,1.52),
               (0.04,1.535),(0.08,1.50),(0.12,1.53),(0.16,1.50),(-0.14,1.47),(0.14,1.47)]
        for x, z in pts[:int(len(pts)*min(1.0, r['sardas']))]:
            esfera("sarda", (x*r['larg'], -0.272*prof, z), (0.009, 0.005, 0.009),
                   sarda, seg=8, aneis=6, pai=cabeca)
    # nariz: botao, largo achatado, grande, pontudo...
    nl, na = r['nariz']
    esfera("nariz", (0, -0.285*prof, 1.520), (nl, 0.026, na), M['pele'], pai=cabeca)
    if r['nariz_vermelho']:
        esfera("nariz_ponta", (0, -0.302*prof, 1.505), (nl*0.62, 0.016, na*0.5),
               mat("nariz_vermelho", (0.88, 0.42, 0.34), 0.5), pai=cabeca)
    if r['narinas']:
        for s in (-1, 1):
            esfera("narina_r", (s*nl*0.55, -0.300*prof, 1.500), (0.010, 0.007, 0.008),
                   mat("narina", (0.30, 0.16, 0.12), 0.6), seg=10, aneis=8, pai=cabeca)
    # boca por tipo
    bl, bz, y = r['boca_l'], 1.420, -0.272*prof
    tipo = r['boca']
    if tipo == 'aberta':
        esfera("boca_fundo", (0, -0.256*prof, bz), (bl, 0.030, 0.052), M['boca'], pai=cabeca)
        caixa("dentes", (0, -0.284*prof, bz+0.026), (bl*0.70, 0.011, 0.017), M['branco'], sub=1, pai=cabeca)
        esfera("lingua", (0, -0.280*prof, bz-0.024), (bl*0.53, 0.017, 0.022), M['lingua'], pai=cabeca)
    elif tipo in ('sorriso', 'sorriso_lado', 'torta'):
        sobe = 0.030 if tipo != 'torta' else 0.0
        pts = []
        for i in range(7):
            t = -1 + i/3.0
            zz = bz - 0.018 + sobe*t*t + (0.035*t if tipo in ('sorriso_lado', 'torta') else 0)
            pts.append((t*bl, y - 0.012*(1-t*t), zz))
        for i in range(6):
            tubo("boca_sorriso", pts[i], pts[i+1], 0.013, 0.013, M['boca'], seg=10, pai=cabeca)
        if r['dente'] == 'falha':
            caixa("dente_falha", (0.028, y-0.008, bz-0.030), (0.020, 0.010, 0.020), M['branco'], sub=1, pai=cabeca)
            caixa("dente_falha2", (-0.030, y-0.008, bz-0.038), (0.018, 0.010, 0.016), M['branco'], sub=1, pai=cabeca)
        if r['dente'] == 'ouro':
            caixa("dente_ouro", (0.030, y-0.010, bz-0.026), (0.020, 0.010, 0.022), M['ouro'], sub=1, pai=cabeca)
        if tipo == 'torta':
            for i, dx in enumerate((-0.045, -0.015, 0.018, 0.048)):
                caixa("dente_torto", (dx, y-0.006, bz-0.030+dx*0.4), (0.013, 0.009, 0.020),
                      M['branco'], rot=(0, 0, math.radians(-14+9*i)), sub=1, pai=cabeca)
    elif tipo == 'labios':
        labio_m = mat("labios", r['labio'] or (0.85, 0.40, 0.42), 0.35)
        esfera("labio_cima", (0, y, bz+0.016), (bl, 0.024, 0.020), labio_m, pai=cabeca)
        esfera("labio_baixo", (0, y-0.004, bz-0.020), (bl*0.82, 0.026, 0.024), labio_m, pai=cabeca)
        tubo("boca_linha", (-bl*0.85, y-0.020, bz), (bl*0.85, y-0.020, bz),
             0.006, 0.006, M['boca'], seg=8, pai=cabeca)
        esfera("brilho_labio", (-bl*0.35, y-0.026, bz-0.024), (0.016, 0.006, 0.008),
               M['branco'], seg=10, aneis=8, pai=cabeca)
    elif tipo == 'seria':
        tubo("boca_seria", (-bl, y, bz+0.006), (bl, y, bz+0.006), 0.010, 0.010, M['boca'], seg=10, pai=cabeca)
        for s in (-1, 1):
            tubo("boca_canto", (s*bl, y, bz+0.006), (s*(bl+0.018), y+0.006, bz-0.014),
                 0.009, 0.007, M['boca'], seg=8, pai=cabeca)
    # barba / bigode de adulto
    if r['barba'] == 'cheia':
        esfera("barba_cheia", (0, -0.13*prof, 1.36), (0.255*r['larg'], 0.17, 0.21), M['cabelo'], pai=cabeca)
        for s in (-1, 1):
            esfera("bigode", (s*0.075, -0.300*prof, 1.452), (0.082, 0.030, 0.034), M['cabelo'],
                   pai=cabeca, rot=(0, 0, s*math.radians(-14)))
            curva("barba_lateral", [(s*0.27*r['larg'], -0.05, 1.62), (s*0.26*r['larg'], -0.14, 1.44),
                                    (s*0.18*r['larg'], -0.20, 1.30)], [0.055, 0.065, 0.045], M['cabelo'], pai=cabeca)
        esfera("barba_grisalha", (0.07, -0.20*prof, 1.24), (0.11, 0.05, 0.08),
               mat("grisalho", (0.62, 0.58, 0.54), 0.5), pai=cabeca)
    elif r['barba'] == 'pontuda':
        for s in (-1, 1):
            curva("barba_lateral", [(s*0.26*r['larg'], -0.04, 1.60), (s*0.24*r['larg'], -0.16, 1.42),
                                    (s*0.10, -0.22, 1.30)], [0.045, 0.055, 0.040], M['cabelo'], pai=cabeca)
            esfera("bigode", (s*0.062, -0.292*prof, 1.458), (0.068, 0.026, 0.028), M['cabelo'],
                   pai=cabeca, rot=(0, 0, s*math.radians(-10)))
        tubo("barba_ponta", (0, -0.20*prof, 1.42), (0, -0.19*prof, 1.18), 0.115, 0.020, M['cabelo'], pai=cabeca)
    elif r['barba'] == 'cavanhaque':
        esfera("cavanhaque", (0, -0.235*prof, 1.345), (0.075, 0.045, 0.075), M['preto'], pai=cabeca)
        for s in (-1, 1):
            esfera("bigodinho", (s*0.055, -0.288*prof, 1.452), (0.058, 0.022, 0.022), M['preto'],
                   pai=cabeca, rot=(0, 0, s*math.radians(-8)))

def construir(cfg):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear(); CFG.clear(); CFG.update(cfg)
    C = cfg['cores']
    pele   = mat("pele", C['pele'], 0.42)
    camisa = mat("camisa", C['camisa'], 0.5)
    camisa_d = mat("camisa_sombra", tuple(v*0.72 for v in C['camisa']), 0.55)
    calca  = mat("calca", C['calca'], 0.6)
    calca_d = mat("calca_sombra", tuple(v*0.7 for v in C['calca']), 0.6)
    bone_m = mat("bone", C['bone'], 0.42)
    bone_d = mat("bone_sombra", tuple(v*0.66 for v in C['bone']), 0.45)
    moch   = mat("mochila", C['mochila'], 0.48)
    moch_d = mat("mochila_sombra", tuple(v*0.72 for v in C['mochila']), 0.5)
    cabelo = mat("cabelo", C['cabelo'], 0.34)
    cabelo_l = mat("cabelo_luz", tuple(min(1, v*1.7+0.05) for v in C['cabelo']), 0.3)
    tenis  = mat("tenis", C['tenis'], 0.4)
    acento = mat("acento", C['acento'], 0.4)
    branco = mat("branco", (0.99,0.98,0.96), 0.3)
    preto  = mat("preto", (0.05,0.04,0.06), 0.3)
    iris   = mat("iris", C.get('iris',(0.62,0.32,0.05)), 0.15)
    boca_m = mat("boca", (0.40,0.09,0.09), 0.4)
    lingua = mat("lingua", (0.90,0.38,0.40), 0.35)
    sola   = mat("sola", (0.96,0.93,0.88), 0.55)
    metal  = mat("metal", (0.62,0.65,0.70), 0.28, 0.55)
    ouro   = mat("ouro", (0.98,0.76,0.16), 0.3, 0.35)
    blush  = mat("blush", (0.88,0.46,0.32), 0.6)
    M = dict(pele=pele, camisa=camisa, camisa_d=camisa_d, calca=calca, calca_d=calca_d,
             bone=bone_m, bone_d=bone_d, moch=moch, moch_d=moch_d, cabelo=cabelo,
             cabelo_l=cabelo_l, tenis=tenis, acento=acento, branco=branco, preto=preto,
             iris=iris, boca=boca_m, lingua=lingua, sola=sola, metal=metal, ouro=ouro, blush=blush)

    # hierarquia de pivos (nomes que a animacao do jogo usa)
    corpo = vazio("corpo", (0,0,0))
    quadril = vazio("quadril", (0,0,0.84), corpo)
    tronco = vazio("tronco", (0,0,0.97), quadril)
    cabeca = vazio("cabeca", (0,0,1.62), tronco)
    pivos = {'corpo':corpo,'quadril':quadril,'tronco':tronco,'cabeca':cabeca}
    for lado in ('esq','dir'):
        pivos['ombro_'+lado] = vazio('ombro_'+lado, P['ombro_'+lado], tronco)
        pivos['cotovelo_'+lado] = vazio('cotovelo_'+lado, P['cotovelo_'+lado], pivos['ombro_'+lado])
        pivos['perna_'+lado] = vazio('perna_'+lado, P['quadril_'+lado], quadril)
        pivos['joelho_'+lado] = vazio('joelho_'+lado, P['joelho_'+lado], pivos['perna_'+lado])
    pai_parte = {'cabeca':cabeca,'tronco':tronco,
        'braco_esq':pivos['ombro_esq'],'braco_dir':pivos['ombro_dir'],
        'antebraco_esq':pivos['cotovelo_esq'],'antebraco_dir':pivos['cotovelo_dir'],
        'coxa_esq':pivos['perna_esq'],'coxa_dir':pivos['perna_dir'],
        'canela_esq':pivos['joelho_esq'],'canela_dir':pivos['joelho_dir']}
    mat_parte = {'cabeca':pele,'tronco':camisa,'braco_esq':camisa,'braco_dir':camisa,
        'antebraco_esq':pele,'antebraco_dir':pele,'coxa_esq':calca,'coxa_dir':calca,
        'canela_esq':calca,'canela_dir':calca}

    # base CC0 dividida em partes
    bpy.ops.import_scene.gltf(filepath=GLB)
    base = [o for o in bpy.data.objects if o.type=='MESH'][0]
    verts = [Vector(v.co) + Vector((0,0,0.954)) for v in base.data.vertices]
    grupos = {}
    for pol in base.data.polygons:
        c = sum((verts[i] for i in pol.vertices), Vector())/len(pol.vertices)
        grupos.setdefault(parte_da_base(c), []).append(list(pol.vertices))
    bpy.data.objects.remove(base, do_unlink=True)
    for nome, faces in grupos.items():
        usados = sorted({i for f in faces for i in f})
        mapa = {v:i for i,v in enumerate(usados)}
        me = bpy.data.meshes.new(nome+"_mesh")
        me.from_pydata([tuple(verts[i]) for i in usados], [],
                       [[mapa[i] for i in f] for f in faces])
        me.update()
        o = bpy.data.objects.new(nome+"_mesh", me); link(o)
        me.materials.append(mat_parte[nome])
        for p in me.polygons: p.use_smooth = True
        parentar(o, pai_parte[nome])
    deformar_cabeca(bpy.data.objects["cabeca_mesh"], rosto_cfg(cfg))

    # roupa: tronco, mangas, calcas, tenis
    lathe("camisa_tronco", [(0.01,0.58),(0.285,0.58),(0.31,0.66),(0.315,0.84),(0.30,1.02),(0.275,1.15),(0.21,1.23),(0.11,1.28),(0.01,1.29)], camisa, pai=tronco)
    torus("camisa_barra", (0,0,0.625), 0.295, 0.030, camisa_d, escala=(1,0.78,1), pai=tronco)
    for lado in ('esq','dir'):
        tubo("manga_"+lado, P['ombro_'+lado], P['cotovelo_'+lado], 0.118, 0.096, camisa, pai=pivos['ombro_'+lado])
        esfera("cotovelo_manga_"+lado, P['cotovelo_'+lado], (0.098,0.098,0.098), camisa, pai=pivos['cotovelo_'+lado])
        tubo("manga2_"+lado, P['cotovelo_'+lado], P['mao_'+lado].lerp(P['cotovelo_'+lado],0.42), 0.096, 0.082, camisa, pai=pivos['cotovelo_'+lado])
        # mao com forma de mao: palma + dedos juntos + dedao
        mao = P['mao_'+lado]; s = 1 if lado=='esq' else -1
        caixa("mao_"+lado, mao+Vector((s*0.01,0,-0.035)), (0.058,0.034,0.070), pele, pai=pivos['cotovelo_'+lado])
        for i in range(4):
            fx = mao.x + s*(0.036-0.024*i)
            curva("dedo_"+lado, [(fx,mao.y-0.005,mao.z-0.08),(fx,mao.y-0.018,mao.z-0.12),(fx,mao.y-0.002,mao.z-0.135)],
                  [0.016,0.015,0.012], pele, pai=pivos['cotovelo_'+lado])
        curva("dedao_"+lado, [(mao.x-s*0.05,mao.y-0.01,mao.z-0.05),(mao.x-s*0.065,mao.y-0.035,mao.z-0.10)],
              [0.016,0.013], pele, pai=pivos['cotovelo_'+lado])
        tubo("calca_coxa_"+lado, P['quadril_'+lado]+Vector((0,0,0.05)), P['joelho_'+lado], 0.126, 0.104, calca, pai=pivos['perna_'+lado])
        tubo("calca_canela_"+lado, P['joelho_'+lado]+Vector((0,0,0.07)), P['pe_'+lado]+Vector((0,0,0.11)), 0.106, 0.089, calca, pai=pivos['joelho_'+lado])
        tubo("calca_barra_"+lado, P['pe_'+lado]+Vector((0,0,0.17)), P['pe_'+lado]+Vector((0,0,0.10)), 0.090, 0.092, calca_d, pai=pivos['joelho_'+lado])
        pe = P['pe_'+lado]
        caixa("sola_"+lado, (pe.x,pe.y-0.035,0.038), (0.108,0.205,0.040), sola, pai=pivos['joelho_'+lado])
        caixa("tenis_"+lado, (pe.x,pe.y-0.02,0.108), (0.100,0.188,0.078), tenis, pai=pivos['joelho_'+lado])
        esfera("tenis_bico_"+lado, (pe.x,pe.y-0.18,0.082), (0.094,0.056,0.054), tenis, pai=pivos['joelho_'+lado])
        caixa("tenis_lingueta_"+lado, (pe.x,pe.y-0.05,0.19), (0.056,0.030,0.046), branco, rot=(math.radians(-18),0,0), pai=pivos['joelho_'+lado])
        for i in range(4):
            y = pe.y-0.135+i*0.046; z = 0.168+i*0.012
            tubo("cadarco_"+lado, (pe.x-0.056,y,z), (pe.x+0.056,y+0.021,z), 0.011, 0.011, branco, seg=10, pai=pivos['joelho_'+lado])
            tubo("cadarco_"+lado, (pe.x+0.056,y,z), (pe.x-0.056,y+0.021,z), 0.011, 0.011, branco, seg=10, pai=pivos['joelho_'+lado])
    # mochila (identidade do jogo; cores mudam por personagem)
    caixa("mochila", (0.06,0.30,0.94), (0.235,0.125,0.295), moch, pai=tronco)
    caixa("mochila_bolso", (0.20,0.34,0.79), (0.068,0.098,0.135), moch_d, pai=tronco)
    for s in (-1,1):
        curva("alca", [(s*0.16,-0.12,1.23),(s*0.20,-0.225,1.05),(s*0.205,-0.24,0.88)], [0.030,0.030,0.030], moch, pai=tronco)
        caixa("fivela", (s*0.21,-0.255,0.92), (0.044,0.015,0.034), preto, sub=1, pai=tronco)

    # rosto expressivo diferenciado por personagem
    if cfg.get('olhos') not in ('visor', 'especial'):
        desenhar_rosto(M, cabeca, cfg)

    # cabelo + chapeu + extras por personagem
    cfg['vestir'](M, pivos, cfg)
    diferenciar(M, pivos, cfg)
    # gorro/cachecol de Natal (o jogo liga/desliga)
    gorro = esfera("gorro_mesh", (0,0.03,1.86), (0.30,0.29,0.24), mat("gorro",(0.85,0.10,0.12),0.5), pai=cabeca)
    torus("gorro_borda", (0,0,1.76), 0.29, 0.055, branco, escala=(1,0.92,1), pai=cabeca)
    esfera("gorro_pompom", (0.16,0.10,2.06), (0.075,)*3, branco, pai=cabeca)
    torus("cachecol_mesh", (0,0,1.30), 0.20, 0.062, mat("cachecol",(0.85,0.10,0.12),0.55), escala=(1,0.85,1), pai=tronco)
    caixa("cachecol_ponta", (0.16,-0.20,1.12), (0.055,0.025,0.11), mat("cachecol",(0.85,0.10,0.12),0.55), pai=tronco)

    for o in bpy.data.objects:
        if o.name.startswith(('gorro','cachecol')): o.hide_render = True
    # decimate por parte da base: tronco/braco/perna ficam sob a roupa (leve);
    # cabeca preservada p/ o rosto, exceto onde uma casca cobre tudo
    cabeca_coberta = cfg['arquivo'] in ('robo', 'alien', 'coelho', 'capivara_jogavel')
    teto = {'cabeca_mesh': 700 if cabeca_coberta else 3000, 'tronco_mesh': 800,
            'braco_esq_mesh': 600, 'braco_dir_mesh': 600,
            'antebraco_esq_mesh': 1000, 'antebraco_dir_mesh': 1000,
            'coxa_esq_mesh': 600, 'coxa_dir_mesh': 600,
            'canela_esq_mesh': 800, 'canela_dir_mesh': 800}
    for o in list(bpy.data.objects):
        limite = teto.get(o.name, 3800)
        if o.type=='MESH' and o.name.endswith('_mesh') and len(o.data.polygons) > limite:
            mod = o.modifiers.new("leve", 'DECIMATE'); mod.ratio = limite/len(o.data.polygons)
            bpy.context.view_layer.objects.active = o
            bpy.ops.object.modifier_apply(modifier=mod.name)
    tris = sum(len(o.data.polygons) for o in bpy.data.objects if o.type=='MESH')
    print("PERSONAGEM", cfg['arquivo'], "objetos", len(bpy.data.objects), "polys", tris)
    return tris

def cena_render(arquivo_png, largura=480, altura=600):
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'; scene.cycles.samples = 12; scene.cycles.device = 'CPU'
    scene.view_settings.view_transform = 'Standard'
    scene.render.resolution_x = largura; scene.render.resolution_y = altura
    scene.render.filepath = arquivo_png
    world = bpy.data.worlds.new("W"); scene.world = world; world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.90,0.93,0.97,1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.85
    bpy.ops.mesh.primitive_plane_add(size=30, location=(0,0,0))
    chao = bpy.context.active_object; chao.name = "chao_render"
    chao.data.materials.append(mat("chao_render",(0.93,0.94,0.96),0.9))
    cd = bpy.data.cameras.new("cam"); co = bpy.data.objects.new("cam", cd); link(co)
    co.location = (1.35,-3.4,1.42); co.rotation_euler = (math.radians(84),0,math.radians(21)); cd.lens = 56
    scene.camera = co
    ld = bpy.data.lights.new("sol",'SUN'); lo = bpy.data.objects.new("sol", ld); link(lo)
    lo.rotation_euler = (math.radians(48),0,math.radians(-35)); ld.energy = 3.0
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(chao, do_unlink=True)
    bpy.data.objects.remove(co, do_unlink=True)
    bpy.data.objects.remove(lo, do_unlink=True)

def exportar(cfg):
    for o in bpy.data.objects: o.hide_render = False
    caminho = os.path.join(OUT, cfg['arquivo']+".glb")
    bpy.ops.export_scene.gltf(filepath=caminho, export_format='GLB',
        export_apply=True, export_yup=True)
    print("EXPORTADO", caminho, os.path.getsize(caminho))

# ---------- cabelo e chapeus ----------
def cabelo_massa(M, cabeca, topo=1.68, escala=(0.345,0.32,0.33)):
    import bmesh
    r = rosto_cfg(CFG)  # acompanha largura/altura da cabeca deformada
    topo = 1.52 + (topo-1.52)*r['alt']
    escala = (escala[0]*r['larg'], escala[1]*r['prof'], escala[2]*r['alt'])
    o = esfera("cabelo_massa", (0,0.06,topo), escala, M['cabelo'], seg=32, aneis=22, pai=cabeca)
    bm = bmesh.new(); bm.from_mesh(o.data)
    rem = [f for f in bm.faces
           if (o.matrix_world @ f.calc_center_median()).y < -0.15
           and (o.matrix_world @ f.calc_center_median()).z < topo+0.05]
    bmesh.ops.delete(bm, geom=rem, context='FACES_ONLY'); bm.to_mesh(o.data); bm.free()
    sol = o.modifiers.new("espessura",'SOLIDIFY'); sol.thickness = 0.028
    bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier=sol.name)
    return o
def mechas_onduladas(M, cabeca):
    # mechas varridas e afuniladas (sem bolinhas): franja e laterais
    for i, (x, rz) in enumerate([(-0.22,-1),(-0.11,-0.5),(0.0,0.15),(0.11,0.6),(0.22,1)]):
        curva("mecha", [(x*0.7,-0.16,1.92),(x,-0.27,1.84),(x+rz*0.05,-0.285,1.74)],
              [0.062,0.054,0.026], M['cabelo_l'] if i%2 else M['cabelo'], pai=cabeca)
    for s in (-1,1):
        curva("mecha_lateral", [(s*0.27,-0.10,1.86),(s*0.335,-0.08,1.68),(s*0.325,-0.04,1.50)],
              [0.068,0.060,0.032], M['cabelo'], pai=cabeca)
        curva("mecha_nuca", [(s*0.20,0.24,1.80),(s*0.27,0.26,1.62),(s*0.24,0.24,1.47)],
              [0.055,0.048,0.024], M['cabelo_l'], pai=cabeca)
def bone_virado(M, cabeca):
    import bmesh
    r = rosto_cfg(CFG); dz = (r['alt']-1.0)*0.33
    o = esfera("bone_mesh", (0,0.045,1.85+dz), (0.335*r['larg'],0.325,0.245*r['alt']), M['bone'], seg=32, aneis=22, pai=cabeca)
    bm = bmesh.new(); bm.from_mesh(o.data)
    rem = [f for f in bm.faces if (o.matrix_world @ f.calc_center_median()).z < 1.80+dz]
    bmesh.ops.delete(bm, geom=rem, context='FACES_ONLY'); bm.to_mesh(o.data); bm.free()
    sol = o.modifiers.new("espessura",'SOLIDIFY'); sol.thickness = 0.016
    bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier=sol.name)
    caixa("bone_aba", (0,0.41,1.80+dz), (0.20,0.17,0.018), M['bone'], rot=(math.radians(14),0,0), pai=cabeca)
    caixa("bone_tira", (0,-0.285,1.845+dz), (0.13,0.020,0.032), M['bone_d'], sub=1, pai=cabeca)
    for i in range(5):
        esfera("bone_furo", (-0.08+i*0.04,-0.308,1.845+dz), (0.009,0.006,0.009), M['preto'], seg=12, aneis=8, pai=cabeca)
    esfera("bone_botao", (0,0.045,2.09+dz), (0.035,0.035,0.022), M['bone_d'], pai=cabeca)
def detalhes_moletom(M, tronco, logo=True):
    caixa("ziper", (0,-0.262,0.95), (0.016,0.012,0.27), M['camisa_d'], sub=1, pai=tronco)
    caixa("ziper_puxador", (0,-0.280,1.16), (0.020,0.010,0.045), M['metal'], sub=1, pai=tronco)
    for s in (-1,1):
        curva("cordao", [(s*0.07,-0.245,1.20),(s*0.085,-0.29,1.0)], [0.011,0.011], M['branco'], pai=tronco)
    caixa("bolso", (0,-0.242,0.74), (0.17,0.045,0.10), M['camisa'], rot=(math.radians(-8),0,0), pai=tronco)
    if logo:
        disco("logo_fundo", (0.115,-0.252,1.05), 0.062, 0.016, mat("logo_z",(0.04,0.16,0.30),0.4), pai=tronco)
        tubo("logo_z1", (0.082,-0.268,1.08),(0.148,-0.268,1.08),0.009,0.009,M['branco'],seg=10,pai=tronco)
        tubo("logo_z2", (0.148,-0.268,1.08),(0.082,-0.268,1.02),0.009,0.009,M['branco'],seg=10,pai=tronco)
        tubo("logo_z3", (0.082,-0.268,1.02),(0.148,-0.268,1.02),0.009,0.009,M['branco'],seg=10,pai=tronco)

def v_zeca(M,p,cfg):
    cabelo_massa(M,p['cabeca']); mechas_onduladas(M,p['cabeca']); bone_virado(M,p['cabeca'])
    esfera("capuz",(0,0.21,1.18),(0.24,0.15,0.17),M['camisa'],pai=p['tronco'])
    detalhes_moletom(M,p['tronco'])
    torus("pulseira",P['mao_esq'].lerp(P['cotovelo_esq'],0.32),0.064,0.016,mat("pulseira",(0.05,0.62,0.28),0.5),rot=(math.radians(55),0,math.radians(-20)),pai=p['cotovelo_esq'])
    torus("pulseira2",P['mao_esq'].lerp(P['cotovelo_esq'],0.40),0.064,0.013,mat("pulseira_amarela",(0.98,0.80,0.10),0.5),rot=(math.radians(55),0,math.radians(-20)),pai=p['cotovelo_esq'])
def v_bia(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.70,escala=(0.32,0.30,0.31))
    for s in (-1,1):  # puffs cacheados grandes (volume feminino, nao mecha lisa)
        for dx,dy,dz,rr in [(0,0,0,0.150),(0.07,0.03,0.09,0.115),(-0.05,-0.04,0.10,0.105),
                            (0.09,-0.02,-0.07,0.110),(-0.02,0.07,-0.08,0.100),(0.03,-0.07,0.04,0.095)]:
            esfera("puff_cacheado",(s*(0.37+dx),0.03+dy,1.82+dz),(rr,rr*0.92,rr),
                   M['cabelo_l'] if dx>0.05 else M['cabelo'],seg=18,aneis=12,pai=p['cabeca'])
        esfera("xuxinha",(s*0.27,0.02,1.86),(0.048,)*3,M['acento'],pai=p['cabeca'])
        torus("brinco_argola",(s*0.285,0.0,1.44),0.042,0.009,M['ouro'],
              rot=(0,math.radians(90),0),pai=p['cabeca'])
    for i,x in enumerate([-0.18,-0.09,0.0,0.09,0.18]):  # franja cacheadinha
        esfera("franja_cacheada",(x,-0.25,1.815),(0.05,0.04,0.05),
               M['cabelo_l'] if i%2 else M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
    bone_virado(M,p['cabeca'])
    detalhes_moletom(M,p['tronco'],logo=False)
    caixa("spray",(0.30,0.30,0.86),(0.05,0.05,0.11),M['acento'],pai=p['tronco'])
    disco("spray_tampa",(0.30,0.30,0.99),0.045,0.05,M['metal'],rot=(0,0,0),pai=p['tronco'])
def v_robo(M,p,cfg):
    caixa("bone_mesh",(0,0,1.66),(0.315,0.28,0.31),M['bone'],pai=p['cabeca'])  # cabeca lata quadrada
    caixa("mandibula_metal",(0,-0.10,1.34),(0.24,0.20,0.075),M['metal'],pai=p['cabeca'])
    disco("pescoco_metal",(0,0,1.30),0.13,0.12,M['metal'],rot=(0,0,0),pai=p['cabeca'])
    for s in (-1,1):  # respiros laterais + parafuso na testa
        for i in range(3):
            caixa("respiro",(s*0.325,0.06,1.78-i*0.07),(0.012,0.09,0.018),M['metal'],sub=1,pai=p['cabeca'])
        disco("parafuso_testa",(s*0.20,-0.285,1.86),0.028,0.02,M['metal'],pai=p['cabeca'])
    caixa("visor",(0,-0.27,1.62),(0.22,0.03,0.09),M['preto'],pai=p['cabeca'])
    for s in (-1,1):
        esfera("olho_led",(s*0.10,-0.305,1.63),(0.038,0.016,0.038),mat("led",(0.25,0.95,1.0),0.15),pai=p['cabeca'])
        disco("orelha_parafuso",(s*0.315,0,1.60),0.07,0.05,M['metal'],rot=(0,math.radians(90),0),pai=p['cabeca'])
    tubo("antena",(0,0,1.96),(0.06,0,2.22),0.016,0.016,M['metal'],pai=p['cabeca'])
    esfera("antena_bola",(0.065,0,2.25),(0.05,)*3,M['acento'],pai=p['cabeca'])
    for i in range(3):
        caixa("boca_grade",(-0.07+i*0.07,-0.285,1.42),(0.022,0.012,0.05),M['metal'],sub=1,pai=p['cabeca'])
    disco("peito_luz",(0,-0.30,1.02),0.085,0.03,mat("led",(0.25,0.95,1.0),0.15),pai=p['tronco'])
    torus("peito_anel",(0,-0.30,1.02),0.105,0.018,M['metal'],pai=p['tronco'])
def v_nina(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.72,escala=(0.315,0.30,0.32))
    caixa("franja_reta",(0,-0.255,1.815),(0.24,0.055,0.085),M['cabelo'],pai=p['cabeca'])  # franja reta lisa
    for s in (-1,1):  # mechas laterais longas e retas ate o ombro (hime)
        caixa("mecha_longa_lisa",(s*0.285,-0.10,1.58),(0.055,0.075,0.30),M['cabelo'],pai=p['cabeca'])
    curva("rabo_ninja",[(0,0.28,1.88),(0.10,0.44,1.66),(0.06,0.46,1.40)],[0.07,0.06,0.03],M['cabelo'],pai=p['cabeca'])
    esfera("bone_mesh",(0,-0.16,1.44),(0.275,0.17,0.145),M['bone'],pai=p['cabeca'])  # mascara cobre nariz/boca
    caixa("faixa",(0,-0.24,1.80),(0.30,0.10,0.055),M['acento'],pai=p['cabeca'])
    for s in (-1,1):
        curva("faixa_ponta",[(s*0.28,0.10,1.80),(s*0.42,0.30,1.66),(s*0.40,0.36,1.48)],[0.035,0.03,0.018],M['acento'],pai=p['cabeca'])
    torus("cinto",(0,0,0.68),0.30,0.035,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
def v_rafa(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.33,0.31,0.30))
    for i,x in enumerate([-0.18,-0.06,0.06,0.18]):  # topete skatista
        curva("topete",[(x,-0.14,1.88),(x*1.2,-0.24,1.98),(x*1.35,-0.20,2.06)],[0.05,0.042,0.018],M['cabelo_l'] if i%2 else M['cabelo'],pai=p['cabeca'])
    bone_virado(M,p['cabeca']); detalhes_moletom(M,p['tronco'],logo=False)
    caixa("curativo",(0.185,-0.245,1.50),(0.055,0.012,0.020),mat("curativo",(0.96,0.82,0.62),0.6),
          rot=(0,0,math.radians(-24)),sub=1,pai=p['cabeca'])  # tombo de skate
def v_capitao(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66)
    disco("bone_mesh",(0,0,1.90),0.30,0.10,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    caixa("bone_aba_frente",(0,-0.32,1.86),(0.20,0.13,0.018),M['bone_d'],pai=p['cabeca'])
    disco("ancora",(0,-0.27,1.92),0.055,0.02,M['ouro'],pai=p['cabeca'])
    # barba cheia de adulto vem de desenhar_rosto; aqui so costeletas grisalhas
    for s in (-1,1):
        caixa("costeleta",(s*0.32,0.02,1.66),(0.04,0.08,0.12),
              mat("grisalho",(0.62,0.58,0.54),0.5),pai=p['cabeca'])
    for s in (-1,1):
        caixa("ombreira",(s*0.30,0,1.20),(0.11,0.13,0.045),M['ouro'],pai=p['tronco'])
    for i in range(3):
        esfera("botao_ouro",(0,-0.295,1.08-i*0.16),(0.028,0.016,0.028),M['ouro'],pai=p['tronco'])
def v_luna(M,p,cfg):
    vidro=mat("vidro",(0.75,0.88,0.98),0.08)
    vidro.blend_method='BLEND'
    vidro.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value=0.28
    esfera("bone_mesh",(0,0,1.66),(0.40,0.39,0.40),vidro,pai=p['cabeca'])
    torus("capacete_anel",(0,0,1.34),0.30,0.05,M['branco'],escala=(1,0.92,1),pai=p['cabeca'])
    cabelo_massa(M,p['cabeca'],topo=1.70,escala=(0.31,0.29,0.29))
    for i in range(14):  # afro cacheado volumoso dentro do capacete
        a = 2*math.pi*i/14; rr = 0.075 if i%2 else 0.062
        esfera("cacheado_afro",(0.27*math.cos(a),0.05+0.24*math.sin(a),1.86+0.05*math.sin(2*a)),
               (rr,rr,rr),M['cabelo_l'] if i%3==0 else M['cabelo'],seg=14,aneis=10,pai=p['cabeca'])
    esfera("cacheado_topo",(0,0.02,1.98),(0.11,0.10,0.09),M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
    for s in (-1,1):
        esfera("brinco_estrela",(s*0.30,0.0,1.46),(0.030,0.014,0.030),M['ouro'],seg=10,aneis=8,pai=p['cabeca'])
    caixa("mochila_oxigenio",(0,0.34,0.98),(0.26,0.14,0.34),M['branco'],pai=p['tronco'])
    caixa("painel_peito",(0,-0.29,1.02),(0.13,0.025,0.10),M['metal'],pai=p['tronco'])
    for i,c in enumerate([(0.95,0.2,0.2),(0.2,0.9,0.4),(0.25,0.5,1.0)]):
        esfera("botao_painel",(-0.07+i*0.07,-0.315,1.04),(0.024,0.012,0.024),mat("botao%d"%i,c,0.25),pai=p['tronco'])
    disco("bandeira",(0.14,-0.28,0.84),0.05,0.015,M['acento'],pai=p['tronco'])
def v_zumbi(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.68,escala=(0.34,0.31,0.31))
    for i,x in enumerate([-0.2,-0.07,0.08,0.2]):
        curva("fio_cabelo",[(x,-0.1,1.94),(x*1.3,-0.16,2.08)],[0.028,0.010],M['cabelo'],pai=p['cabeca'])
    bone_virado(M,p['cabeca'])
    for i in range(4):  # costura na bochecha
        tubo("costura",(0.16,-0.27,1.52-i*0.045),(0.22,-0.27,1.50-i*0.045),0.008,0.008,M['preto'],seg=8,pai=p['cabeca'])
    caixa("remendo",( -0.14,-0.28,0.92),(0.09,0.02,0.09),M['acento'],rot=(0,0,math.radians(12)),pai=p['tronco'])
    for i in range(4):  # cicatriz costurada na testa
        tubo("costura_testa",(-0.16+i*0.045,-0.272,1.80),(-0.145+i*0.045,-0.272,1.745),
             0.007,0.007,M['preto'],seg=8,pai=p['cabeca'])
    esfera("mancha_pele",(-0.20,-0.20,1.44),(0.055,0.024,0.065),
           mat("mancha_zumbi",(0.38,0.55,0.34),0.6),pai=p['cabeca'])
def v_rei(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.64,escala=(0.35,0.32,0.30))
    for i,x in enumerate([-0.16,-0.08,0.0,0.08,0.16]):  # penteado para tras de adulto
        curva("penteado_tras",[(x,-0.24,1.84),(x*1.15,-0.05,1.97),(x*1.2,0.22,1.86)],
              [0.042,0.046,0.034],M['cabelo_l'] if i%2 else M['cabelo'],pai=p['cabeca'])
    disco("bone_mesh",(0,0,1.94),0.27,0.13,M['ouro'],rot=(0,0,0),pai=p['cabeca'])
    for i in range(8):
        a=2*math.pi*i/8
        tubo("coroa_ponta",(0.24*math.cos(a),0.24*math.sin(a),1.98),(0.27*math.cos(a),0.27*math.sin(a),2.16),0.045,0.012,M['ouro'],pai=p['cabeca'])
        esfera("coroa_joia",(0.265*math.cos(a),0.265*math.sin(a),2.02),(0.028,)*3,mat("joia",(0.9,0.15,0.3) if i%2 else (0.2,0.5,1.0),0.2),pai=p['cabeca'])
    caixa("capa",(0,0.34,0.92),(0.34,0.05,0.44),M['bone'],pai=p['tronco'])
    torus("gola_fofa",(0,0,1.26),0.24,0.075,M['branco'],escala=(1,0.85,1),pai=p['tronco'])
    disco("medalhao",(0,-0.29,1.06),0.07,0.025,M['ouro'],pai=p['tronco'])
def v_coelho(M,p,cfg):
    # cabeca de coelho de verdade (casca branca alongada cobre a base humana)
    esfera("cabeca_coelho",(0,0.01,1.63),(0.325,0.30,0.355),M['pele'],seg=32,aneis=22,pai=p['cabeca'])
    for s in (-1,1):  # bochechas peludas
        esfera("bochecha_peluda",(s*0.24,-0.16,1.44),(0.11,0.09,0.11),M['pele'],pai=p['cabeca'])
    esfera("focinho_coelho",(0,-0.27,1.44),(0.13,0.09,0.10),M['pele'],pai=p['cabeca'])
    esfera("nariz_coelho",(0,-0.355,1.505),(0.042,0.022,0.028),mat("rosa",(0.96,0.50,0.60),0.4),pai=p['cabeca'])
    tubo("boca_coelho",(0,-0.35,1.485),(0,-0.35,1.435),0.007,0.007,M['preto'],seg=8,pai=p['cabeca'])
    for s in (-1,1):
        esfera("olho_coelho",(s*0.135,-0.265,1.65),(0.052,0.028,0.075),M['iris'],pai=p['cabeca'])
        esfera("pupila_coelho",(s*0.135,-0.29,1.65),(0.026,0.014,0.042),M['preto'],pai=p['cabeca'])
        esfera("brilho_coelho",(s*0.12,-0.30,1.70),(0.012,0.006,0.012),M['branco'],seg=10,aneis=8,pai=p['cabeca'])
        esfera("blush_coelho",(s*0.21,-0.24,1.50),(0.045,0.02,0.035),mat("rosa",(0.96,0.62,0.70),0.5),pai=p['cabeca'])
        for i in range(3):  # bigodes
            tubo("bigode_coelho",(s*0.10,-0.33,1.47-i*0.03),(s*0.32,-0.37,1.50-i*0.045),
                 0.004,0.002,mat("bigode_cinza",(0.45,0.45,0.48),0.6),seg=6,pai=p['cabeca'])
    caixa("orelha_coelho",(-0.14,0.02,2.22),(0.078,0.036,0.36),M['pele'],rot=(0,math.radians(-7),0),pai=p['cabeca'])
    caixa("orelha_dentro",(-0.14,-0.028,2.22),(0.044,0.016,0.28),mat("rosa",(0.96,0.62,0.70),0.5),rot=(0,math.radians(-7),0),pai=p['cabeca'])
    # outra orelha dobrada (charme + diferenca)
    caixa("bone_mesh",(0.15,0.02,2.10),(0.078,0.036,0.24),M['pele'],rot=(0,math.radians(38),0),pai=p['cabeca'])
    caixa("orelha_dobrada_dentro",(0.20,-0.028,2.02),(0.044,0.016,0.17),mat("rosa",(0.96,0.62,0.70),0.5),rot=(0,math.radians(38),0),pai=p['cabeca'])
    caixa("dentes_coelho",(0,-0.335,1.375),(0.042,0.014,0.062),M['branco'],sub=1,pai=p['cabeca'])
    tubo("dentes_risco",(0,-0.352,1.405),(0,-0.352,1.345),0.005,0.005,M['preto'],seg=6,pai=p['cabeca'])
    caixa("gravata",(0,-0.28,1.02),(0.045,0.02,0.20),M['acento'],pai=p['tronco'])
    esfera("rabo_pompom",(0,0.30,0.66),(0.09,)*3,M['branco'],pai=p['tronco'])
    caixa("maleta",(0.52,-0.03,0.42),(0.16,0.06,0.12),mat("couro",(0.35,0.20,0.10),0.5),pai=p['cotovelo_esq'])
def v_dj(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.70)
    for i in range(7):  # moicano neon
        z=1.78+0.05*math.sin(i/6*math.pi); y=-0.22+i*0.075
        caixa("moicano",(0,y,z+0.10),(0.035,0.05,0.13),M['cabelo'],rot=(math.radians(-18+i*6),0,0),pai=p['cabeca'])
    torus("bone_mesh",(0,0,1.72),0.33,0.035,M['bone'],rot=(0,math.radians(90),0),pai=p['cabeca'])
    for s in (-1,1):
        disco("fone",(s*0.35,0,1.60),0.145,0.09,M['bone'],rot=(0,math.radians(90),0),pai=p['cabeca'])
        disco("fone_luz",(s*0.40,0,1.60),0.095,0.025,M['acento'],rot=(0,math.radians(90),0),pai=p['cabeca'])
    caixa("oculos_dj",(0,-0.28,1.60),(0.24,0.025,0.065),M['preto'],pai=p['cabeca'])
    torus("brinco_dj",(-0.295,0.0,1.45),0.038,0.009,M['ouro'],rot=(0,math.radians(90),0),pai=p['cabeca'])
    disco("disco_vinil",(0,-0.29,0.94),0.11,0.02,M['preto'],pai=p['tronco'])
    disco("disco_centro",(0,-0.305,0.94),0.04,0.022,M['acento'],pai=p['tronco'])
def v_lili(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.68,escala=(0.315,0.295,0.30))
    curva("franja_lateral",[(-0.24,-0.20,1.88),(-0.05,-0.285,1.84),(0.20,-0.26,1.80)],
          [0.055,0.060,0.040],M['cabelo'],pai=p['cabeca'])  # franja de lado feminina
    for s in (-1,1):
        curva("mecha_feminina",[(s*0.27,-0.12,1.82),(s*0.33,-0.10,1.60),(s*0.31,-0.05,1.42)],
              [0.055,0.048,0.028],M['cabelo'],pai=p['cabeca'])
    curva("rabo_lutadora",[(0,0.26,1.88),(0.16,0.44,1.64),(0.12,0.46,1.34)],[0.09,0.075,0.04],M['cabelo'],pai=p['cabeca'])
    esfera("xuxinha_lili",(0,0.27,1.89),(0.05,)*3,M['acento'],pai=p['cabeca'])
    caixa("curativo_lili",(-0.185,-0.235,1.52),(0.05,0.012,0.018),mat("curativo",(0.96,0.82,0.62),0.6),
          rot=(0,0,math.radians(20)),sub=1,pai=p['cabeca'])
    caixa("bone_mesh",(0,-0.22,1.80),(0.30,0.10,0.085),M['bone'],pai=p['cabeca'])
    for lado in ('esq','dir'):
        esfera("luva_"+lado,P['mao_'+lado]+Vector((0,0,-0.06)),(0.105,0.105,0.115),M['acento'],pai=p['cotovelo_'+lado])
    torus("cinturao",(0,0,0.68),0.30,0.045,M['ouro'],escala=(1,0.78,1),pai=p['tronco'])
    disco("cinturao_placa",(0,-0.27,0.68),0.075,0.03,M['ouro'],pai=p['tronco'])
def v_vampiro(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.74,escala=(0.315,0.30,0.33))
    for s in (-1,1):  # cabelo liso escorrido dos lados do rosto estreito
        caixa("cabelo_liso_lado",(s*0.265,-0.06,1.62),(0.05,0.08,0.27),M['cabelo'],pai=p['cabeca'])
    caixa("bone_mesh",(0,-0.24,1.84),(0.10,0.06,0.10),M['cabelo'],rot=(0,0,math.radians(45)),pai=p['cabeca'])  # bico viuva
    for s in (-1,1):
        tubo("presa",(s*0.05,-0.30,1.44),(s*0.05,-0.305,1.36),0.016,0.004,M['branco'],seg=10,pai=p['cabeca'])
        caixa("gola_vampiro",(s*0.26,0.16,1.34),(0.10,0.04,0.24),M['bone'],rot=(math.radians(-20),0,s*math.radians(-24)),pai=p['tronco'])
    caixa("capa_vampiro",(0,0.35,0.90),(0.36,0.045,0.46),M['bone_d'],pai=p['tronco'])
    disco("medalhao_vampiro",(0,-0.29,1.08),0.06,0.025,mat("rubi",(0.85,0.08,0.18),0.2),pai=p['tronco'])
def v_alien(M,p,cfg):
    esfera("cabeca_alien",(0,0,1.68),(0.355,0.325,0.39),M['pele'],seg=32,aneis=22,pai=p['cabeca'])
    esfera("queixo_alien",(0,-0.06,1.36),(0.16,0.15,0.14),M['pele'],pai=p['cabeca'])  # queixo fino
    for x,z in [(-0.20,1.88),(0.17,1.94),(0.24,1.76)]:  # manchas da pele
        esfera("mancha_alien",(x,-0.20,z),(0.045,0.03,0.045),
               mat("mancha_alien",(0.30,0.72,0.38),0.5),seg=14,aneis=10,pai=p['cabeca'])
    tubo("boca_alien",(-0.055,-0.235,1.42),(0.055,-0.235,1.42),0.009,0.009,M['preto'],seg=8,pai=p['cabeca'])
    for s in (-1,1):
        esfera("narina_alien",(s*0.028,-0.26,1.50),(0.010,0.008,0.014),M['preto'],seg=10,aneis=8,pai=p['cabeca'])
        esfera("olho_alien",(s*0.145,-0.265,1.64),(0.088,0.035,0.122),M['preto'],
               pai=p['cabeca'],rot=(0,0,s*math.radians(18)))
        esfera("brilho_alien",(s*0.11,-0.305,1.68),(0.02,0.01,0.02),M['branco'],pai=p['cabeca'])
        curva("antena_alien",[(s*0.16,0,1.96),(s*0.30,0,2.24)],[0.020,0.015],M['pele'],pai=p['cabeca'])
        esfera("antena_ponta",(s*0.31,0,2.28),(0.058,)*3,M['acento'],pai=p['cabeca'])
    caixa("bone_mesh",(0,0,1.30),(0.20,0.16,0.05),M['bone'],pai=p['tronco'])  # gola traje
    disco("emblema_alien",(0,-0.30,1.02),0.075,0.025,M['acento'],pai=p['tronco'])
def v_bombeira(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.335,0.31,0.31))
    for i,x in enumerate([-0.16,-0.08,0.0,0.08,0.16]):  # franjinha ruiva sob o capacete
        esfera("franja_ruiva",(x,-0.26,1.76),(0.052,0.04,0.05),
               M['cabelo_l'] if i%2 else M['cabelo'],seg=14,aneis=10,pai=p['cabeca'])
    for i in range(6):  # tranca lateral segmentada sobre o ombro
        t = i/5.0
        esfera("tranca",(0.30+0.05*math.sin(t*5.0),-0.16-0.05*t,1.62-0.42*t),
               (0.062-0.02*t,0.055-0.015*t,0.062-0.02*t),
               M['cabelo_l'] if i%2 else M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
    esfera("xuxinha_tranca",(0.30,-0.22,1.16),(0.035,)*3,M['acento'],pai=p['cabeca'])
    esfera("bone_mesh",(0,0,1.84),(0.36,0.35,0.24),M['bone'],pai=p['cabeca'])
    disco("bone_aba_redonda",(0,0,1.78),0.42,0.035,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    disco("distintivo",(0,-0.33,1.86),0.07,0.025,M['ouro'],pai=p['cabeca'])
    for z in (1.08,0.86):
        torus("faixa_refletiva",(0,0,z),0.315,0.028,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
    tubo("mangueira",(0.30,0.28,1.05),(0.34,0.30,0.72),0.045,0.045,mat("mangueira",(0.85,0.75,0.55),0.6),pai=p['tronco'])
def v_capivara(M,p,cfg):
    # CAPIVARA de verdade: cabeca quadrada marrom cobre toda a base humana,
    # focinho quadrado claro, olhos pequenos no alto, orelhas redondas,
    # dentinhos e bigodes. Nada de rosto humano com chapeu.
    pelo = mat("pelo_capivara",(0.55,0.36,0.20),0.65)
    pelo_claro = mat("focinho",(0.78,0.58,0.38),0.6)
    caixa("cabeca_capivara",(0,0.01,1.62),(0.335,0.30,0.325),pelo,pai=p['cabeca'])
    caixa("focinho",(0,-0.315,1.47),(0.205,0.145,0.165),pelo_claro,pai=p['cabeca'])
    caixa("queixo_capivara",(0,-0.26,1.315),(0.16,0.11,0.06),pelo_claro,pai=p['cabeca'])
    for s in (-1,1):
        esfera("narina",(s*0.075,-0.455,1.535),(0.032,0.018,0.030),M['preto'],pai=p['cabeca'])
        # olho pequeno e redondo, alto e lateral (como capivara)
        esfera("olho_capivara",(s*0.175,-0.30,1.70),(0.046,0.030,0.046),M['preto'],pai=p['cabeca'])
        esfera("brilho_capivara",(s*0.16,-0.325,1.725),(0.013,0.007,0.013),M['branco'],seg=10,aneis=8,pai=p['cabeca'])
        esfera("palpebra_capivara",(s*0.175,-0.285,1.755),(0.054,0.032,0.028),pelo,pai=p['cabeca'])
        # orelha redonda pequena no topo, com interior rosa
        esfera("orelha_capivara",(s*0.255,0.03,1.945),(0.085,0.055,0.085),pelo,pai=p['cabeca'])
        esfera("orelha_dentro_c",(s*0.255,-0.025,1.945),(0.05,0.028,0.05),mat("rosa",(0.85,0.55,0.50),0.55),pai=p['cabeca'])
        for i in range(3):  # bigodes
            tubo("bigode",(s*0.17,-0.43,1.47-i*0.04),(s*0.40,-0.47,1.49-i*0.05),0.005,0.003,M['preto'],seg=6,pai=p['cabeca'])
        esfera("bochecha_capivara",(s*0.26,-0.17,1.50),(0.075,0.06,0.09),pelo,pai=p['cabeca'])
    tubo("boca_capivara",(-0.07,-0.45,1.40),(0.07,-0.45,1.40),0.008,0.008,M['preto'],seg=8,pai=p['cabeca'])
    caixa("dentinhos",(0,-0.435,1.335),(0.052,0.016,0.065),M['branco'],sub=1,pai=p['cabeca'])
    tubo("dentinhos_risco",(0,-0.455,1.37),(0,-0.455,1.30),0.005,0.005,M['preto'],seg=6,pai=p['cabeca'])
    for i,x in enumerate([-0.10,0.0,0.10]):  # tufo de pelo no topo
        curva("tufo_pelo",[(x,-0.05,1.94),(x*1.3,-0.02,2.05)],[0.035,0.014],pelo,pai=p['cabeca'])
    # chapeu de guarda menor, entre as orelhas
    esfera("bone_mesh",(0,0.03,1.95),(0.26,0.25,0.15),M['bone'],pai=p['cabeca'])
    caixa("bone_aba_guarda",(0,-0.30,1.90),(0.17,0.13,0.018),M['bone_d'],pai=p['cabeca'])
    disco("distintivo_guarda",(0,-0.235,1.98),0.05,0.02,M['ouro'],pai=p['cabeca'])
    torus("colete_faixa",(0,0,0.94),0.32,0.04,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
    curva("rabo_capivara",[(0,0.28,0.66),(0.08,0.44,0.52)],[0.05,0.03],M['pele'],pai=p['tronco'])

def v_papainoel(M,p,cfg):
    # cabelo branco + laterais longas descendo ate os ombros
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.30,0.29,0.30))
    for s in (-1,1):
        curva("cabelo_lateral_branco",[(s*0.30,0.04,1.80),(s*0.33,0.02,1.56),(s*0.31,-0.02,1.32)],
              [0.072,0.066,0.042],M['cabelo'],pai=p['cabeca'])
    # barba cheia vem de desenhar_rosto; aqui ela ganha comprimento e fios
    sombra = mat("barba_sombra",(0.87,0.89,0.93),0.5)
    esfera("barba_longa",(0,-0.15,1.30),(0.26,0.18,0.24),M['cabelo'],pai=p['cabeca'])
    tubo("barba_ponta",(0,-0.22,1.24),(0,-0.27,1.00),0.165,0.055,M['cabelo'],pai=p['cabeca'])
    for s in (-1,1):  # bigode por cima da barba, caindo dos lados da boca
        esfera("bigode_noel",(s*0.082,-0.318,1.452),(0.092,0.033,0.040),M['cabelo'],
               pai=p['cabeca'],rot=(0,0,s*math.radians(-16)))
    for x in (-0.15,-0.08,0.0,0.08,0.15):  # fios da barba (sombra leve)
        curva("fio_barba",[(x,-0.300,1.40),(x*0.85,-0.335,1.20),(x*0.55,-0.300,1.05)],
              [0.016,0.014,0.009],sombra,pai=p['cabeca'])
    # gorro proprio: peca principal "bone_mesh" (o jogo esconde quando o
    # gorro de Natal generico liga); borda de pelo e pompom sao bone_*
    gorro = lathe("bone_mesh",[(0.35,1.74),(0.345,1.83),(0.30,1.94),(0.21,2.04),(0.10,2.11),(0.01,2.15)],
                  M['bone'],escala_y=0.92,pai=p['cabeca'])
    for v in gorro.data.vertices:  # dobra a ponta do gorro para o lado
        if v.co.z > 1.88:
            d = v.co.z - 1.88
            v.co.x += d*d*1.8; v.co.z -= d*d*0.7
    gorro.data.update()
    torus("bone_borda",(0,0,1.78),0.325,0.062,M['branco'],escala=(1,0.92,1),pai=p['cabeca'])
    esfera("bone_pompom",(0.16,0,2.08),(0.078,)*3,M['branco'],pai=p['cabeca'])
    # barriga de velhinho por cima do casaco + faixa de pelo na frente
    esfera("barriga",(0,-0.06,0.88),(0.36,0.30,0.38),M['camisa'],pai=p['tronco'])
    curva("pelo_frente",[(0,-0.255,1.26),(0,-0.345,1.08),(0,-0.375,0.88),(0,-0.345,0.70),(0,-0.285,0.60)],
          [0.042,0.046,0.048,0.046,0.040],M['branco'],pai=p['tronco'])
    torus("pelo_barra",(0,-0.03,0.60),0.335,0.052,M['branco'],escala=(1,0.86,1),pai=p['tronco'])
    torus("pelo_gola",(0,0,1.28),0.215,0.060,M['branco'],escala=(1,0.86,1),pai=p['tronco'])
    # cinto preto largo com fivela dourada sobre a barriga
    torus("cinto_noel",(0,-0.03,0.80),0.365,0.058,M['preto'],escala=(1,0.90,1),pai=p['tronco'])
    caixa("fivela_dourada",(0,-0.398,0.80),(0.095,0.026,0.075),M['ouro'],sub=1,pai=p['tronco'])
    caixa("fivela_meio",(0,-0.416,0.80),(0.058,0.014,0.042),M['preto'],sub=1,pai=p['tronco'])
    for lado in ('esq','dir'):  # punhos de pelo + botas pretas
        a = P['cotovelo_'+lado].lerp(P['mao_'+lado],0.52)
        b = P['cotovelo_'+lado].lerp(P['mao_'+lado],0.78)
        tubo("punho_pelo_"+lado,a,b,0.098,0.092,M['branco'],pai=p['cotovelo_'+lado])
        pe = P['pe_'+lado]
        tubo("bota_cano_"+lado,(pe.x,pe.y,0.37),(pe.x,pe.y,0.15),0.110,0.104,M['tenis'],pai=p['joelho_'+lado])
        torus("bota_pelo_"+lado,(pe.x,pe.y,0.37),0.106,0.034,M['branco'],pai=p['joelho_'+lado])
        caixa("bota_pe_"+lado,(pe.x,pe.y-0.04,0.10),(0.106,0.196,0.095),M['tenis'],pai=p['joelho_'+lado])
        esfera("bota_bico_"+lado,(pe.x,pe.y-0.20,0.085),(0.096,0.062,0.064),M['tenis'],pai=p['joelho_'+lado])
        caixa("bota_sola_"+lado,(pe.x,pe.y-0.04,0.028),(0.112,0.206,0.034),
              mat("sola_escura",(0.14,0.10,0.08),0.6),pai=p['joelho_'+lado])
    # saco verde de presentes nas costas (cobre a mochila generica),
    # amarrado com corda e com presentes espiando por cima do ombro
    esfera("saco_presentes",(0.08,0.38,0.90),(0.35,0.25,0.41),M['moch'],pai=p['tronco'])
    esfera("saco_remendo",(0.40,0.32,0.82),(0.055,0.13,0.15),M['moch_d'],pai=p['tronco'])
    tubo("saco_boca",(0.06,0.36,1.22),(0.04,0.34,1.40),0.165,0.095,M['moch'],pai=p['tronco'])
    torus("saco_corda",(0.055,0.355,1.30),0.145,0.032,mat("corda",(0.62,0.45,0.25),0.65),
          escala=(1,0.85,1),pai=p['tronco'])
    esfera("saco_no",(0.20,0.30,1.31),(0.045,)*3,mat("corda",(0.62,0.45,0.25),0.65),pai=p['tronco'])
    caixa("presente",(0.30,0.34,1.42),(0.105,0.105,0.105),
          mat("presente_rosa",(0.88,0.20,0.42),0.4),rot=(0,0,math.radians(20)),pai=p['tronco'])
    caixa("presente_fita",(0.30,0.34,1.42),(0.112,0.112,0.032),M['ouro'],
          rot=(0,0,math.radians(20)),sub=1,pai=p['tronco'])
    caixa("presente_fita2",(0.30,0.34,1.42),(0.032,0.112,0.112),M['ouro'],
          rot=(0,0,math.radians(20)),sub=1,pai=p['tronco'])
    caixa("presente2",(-0.25,0.37,1.38),(0.082,0.082,0.082),
          mat("presente_azul",(0.15,0.55,0.85),0.4),rot=(0,0,math.radians(-16)),pai=p['tronco'])
    caixa("presente2_fita",(-0.25,0.37,1.38),(0.088,0.088,0.026),M['branco'],
          rot=(0,0,math.radians(-16)),sub=1,pai=p['tronco'])
    esfera("bola_dourada",(0.02,0.30,1.46),(0.055,)*3,M['ouro'],pai=p['tronco'])
def v_maquinista(M,p,cfg):
    grisalho = mat("grisalho",(0.65,0.63,0.60),0.5)
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.32,0.30,0.30))
    for s in (-1,1):  # cabelo grisalho dos lados + costeletas
        curva("cabelo_lateral_grisalho",[(s*0.28,0.05,1.78),(s*0.30,0.02,1.60),(s*0.28,-0.02,1.46)],
              [0.058,0.054,0.036],grisalho,pai=p['cabeca'])
    # bigode grisalho grande, caindo dos lados (boca escondida)
    for s in (-1,1):
        esfera("bigode_maquinista",(s*0.088,-0.305,1.452),(0.098,0.036,0.046),grisalho,
               pai=p['cabeca'],rot=(0,0,s*math.radians(-18)))
        curva("bigode_ponta",[(s*0.13,-0.305,1.44),(s*0.19,-0.275,1.39),(s*0.21,-0.23,1.32)],
              [0.040,0.034,0.018],grisalho,pai=p['cabeca'])
    # mancha de fuligem na bochecha e na testa
    fuligem = mat("fuligem",(0.44,0.40,0.36),0.7)
    esfera("fuligem_bochecha",(0.205,-0.215,1.49),(0.048,0.016,0.058),fuligem,pai=p['cabeca'])
    esfera("fuligem_bochecha2",(0.16,-0.245,1.44),(0.032,0.012,0.036),fuligem,pai=p['cabeca'])
    # oculos redondos de metal
    for s in (-1,1):
        torus("oculos_lente",(s*0.112,-0.298,1.588),0.086,0.011,M['metal'],
              rot=(math.radians(90),0,0),pai=p['cabeca'])
        tubo("oculos_haste",(s*0.196,-0.285,1.605),(s*0.285,-0.04,1.585),0.009,0.009,
             M['metal'],seg=8,pai=p['cabeca'])
    tubo("oculos_ponte",(-0.030,-0.305,1.615),(0.030,-0.305,1.615),0.009,0.009,M['metal'],seg=8,pai=p['cabeca'])
    # quepe de maquinista azul listrado (peca principal "bone_mesh")
    lathe("bone_mesh",[(0.315,1.79),(0.332,1.88),(0.320,1.96),(0.240,2.02),(0.01,2.05)],
          M['bone'],escala_y=0.92,pai=p['cabeca'])
    listra = mat("listra_quepe",(0.85,0.90,0.98),0.5)
    torus("bone_listra",(0,0,1.905),0.326,0.011,listra,escala=(1,0.92,1),pai=p['cabeca'])
    torus("bone_listra2",(0,0,1.965),0.308,0.011,listra,escala=(1,0.92,1),pai=p['cabeca'])
    torus("bone_faixa",(0,0,1.805),0.313,0.034,M['bone_d'],escala=(1,0.92,1),pai=p['cabeca'])
    caixa("bone_aba",(0,-0.345,1.795),(0.195,0.140,0.018),M['bone_d'],
          rot=(math.radians(-7),0,0),pai=p['cabeca'])
    esfera("bone_botao_topo",(0,0,2.05),(0.036,0.036,0.022),M['bone_d'],pai=p['cabeca'])
    # camisa xadrez vermelha: listras escuras/claras nas mangas
    xadrez = mat("xadrez_escuro",(0.42,0.07,0.08),0.55)
    for lado in ('esq','dir'):
        o_, c_, m_ = P['ombro_'+lado], P['cotovelo_'+lado], P['mao_'+lado]
        for t, r in ((0.28,0.117),(0.58,0.110)):
            tubo("xadrez_manga_"+lado,o_.lerp(c_,t),o_.lerp(c_,t+0.09),r,r-0.003,xadrez,pai=p['ombro_'+lado])
            tubo("xadrez_claro_"+lado,o_.lerp(c_,t+0.11),o_.lerp(c_,t+0.15),r-0.005,r-0.007,M['branco'],pai=p['ombro_'+lado])
        tubo("xadrez_antebraco_"+lado,c_.lerp(m_,0.14),c_.lerp(m_,0.24),0.095,0.092,xadrez,pai=p['cotovelo_'+lado])
    # macacao jeans: parte de baixo do tronco, peitoral, alcas e botoes dourados
    lathe("macacao_baixo",[(0.01,0.55),(0.315,0.55),(0.338,0.67),(0.338,0.86),(0.312,0.94),(0.01,0.95)],
          M['calca'],pai=p['tronco'])
    torus("macacao_cintura",(0,0,0.915),0.326,0.030,M['calca_d'],escala=(1,0.78,1),pai=p['tronco'])
    caixa("macacao_peitoral",(0,-0.242,1.03),(0.170,0.045,0.205),M['calca'],pai=p['tronco'])
    caixa("macacao_bolso",(0,-0.282,1.02),(0.095,0.022,0.095),M['calca_d'],pai=p['tronco'])
    for s in (-1,1):
        caixa("macacao_alca",(s*0.132,-0.205,1.25),(0.046,0.030,0.105),M['calca'],
              rot=(math.radians(10),0,0),pai=p['tronco'])
        esfera("botao_dourado",(s*0.132,-0.292,1.185),(0.030,0.017,0.030),M['ouro'],pai=p['tronco'])
        esfera("botao_quadril",(s*0.315,-0.10,0.90),(0.028,0.020,0.028),M['ouro'],pai=p['tronco'])
        for i in range(3):  # costura amarela do bolso do peitoral
            tubo("costura_bolso",(s*0.098,-0.298,0.96+i*0.055),(s*0.098,-0.298,0.985+i*0.055),
                 0.006,0.006,mat("costura",(0.95,0.62,0.15),0.55),seg=6,pai=p['tronco'])
    # relogio de bolso dourado com correntinha no peitoral
    curva("corrente_relogio",[(-0.09,-0.30,1.12),(-0.03,-0.325,1.05),(0.0,-0.315,1.045)],
          [0.006,0.006,0.006],M['ouro'],pai=p['tronco'])
    disco("relogio_bolso",(0.0,-0.305,1.02),0.038,0.022,M['ouro'],pai=p['tronco'])
    disco("relogio_mostrador",(0.0,-0.320,1.02),0.027,0.008,M['branco'],pai=p['tronco'])
    # lenco amarelo no pescoco, com no e ponta sobre o peitoral
    lenco = mat("lenco",(0.96,0.72,0.14),0.55)
    torus("lenco_pescoco",(0,0,1.285),0.188,0.050,lenco,escala=(1,0.86,1),pai=p['tronco'])
    esfera("lenco_no",(0.06,-0.225,1.245),(0.044,0.038,0.042),lenco,pai=p['tronco'])
    # chave inglesa na mao esquerda (lado da camera do render)
    caixa("chave_cabo",(0.452,-0.05,0.44),(0.042,0.026,0.19),M['metal'],
          rot=(0,0,math.radians(-6)),sub=1,pai=p['cotovelo_esq'])
    torus("chave_cabeca",(0.478,-0.05,0.68),0.064,0.030,M['metal'],
          rot=(math.radians(90),0,0),pai=p['cotovelo_esq'])
    torus("chave_ponta",(0.438,-0.05,0.305),0.036,0.017,M['metal'],
          rot=(math.radians(90),0,0),pai=p['cotovelo_esq'])
    for lado in ('esq','dir'):  # botas marrons com barra da calca dobrada
        pe = P['pe_'+lado]
        tubo("bota_cano_"+lado,(pe.x,pe.y,0.35),(pe.x,pe.y,0.15),0.108,0.102,M['tenis'],pai=p['joelho_'+lado])
        torus("calca_dobrada_"+lado,(pe.x,pe.y,0.395),0.100,0.032,M['calca'],pai=p['joelho_'+lado])
        caixa("bota_pe_"+lado,(pe.x,pe.y-0.04,0.098),(0.105,0.195,0.090),M['tenis'],pai=p['joelho_'+lado])
        esfera("bota_bico_"+lado,(pe.x,pe.y-0.20,0.082),(0.095,0.060,0.062),M['tenis'],pai=p['joelho_'+lado])
        caixa("bota_sola_"+lado,(pe.x,pe.y-0.04,0.028),(0.111,0.205,0.034),
              mat("sola_escura",(0.16,0.10,0.07),0.6),pai=p['joelho_'+lado])
def v_lia(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.68,escala=(0.32,0.30,0.31))
    # coque alto cacheado atras/acima do quepe, com mecha dourada
    mecha = mat("mecha_dourada",(0.88,0.60,0.14),0.35)
    for i,(x,y,z,rr) in enumerate([(0,0.18,2.00,0.130),(-0.095,0.20,1.95,0.100),
            (0.095,0.20,1.95,0.100),(0,0.24,2.08,0.100),(-0.055,0.12,2.08,0.090),
            (0.065,0.13,2.07,0.085)]):
        esfera("coque_cacheado",(x,y,z),(rr,rr*0.92,rr),
               M['cabelo_l'] if i%2 else M['cabelo'],seg=18,aneis=12,pai=p['cabeca'])
    curva("mecha_coque",[(-0.11,0.10,2.00),(0.0,0.05,2.12),(0.11,0.12,2.01)],
          [0.020,0.018,0.013],mecha,pai=p['cabeca'])
    for i,x in enumerate([-0.17,-0.085,0.0,0.085,0.17]):  # franjinha cacheada
        esfera("franja_cacheada_lia",(x,-0.252,1.80),(0.048,0.038,0.048),
               M['cabelo_l'] if i%2 else M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
    for s in (-1,1):  # cachos dos lados + mecha dourada na frente + brinco
        for z,rr in ((1.68,0.068),(1.56,0.060)):
            esfera("cacho_lateral",(s*0.295,-0.08,z),(rr,rr*0.9,rr),
                   M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
        curva("mecha_frente",[(s*0.255,-0.185,1.78),(s*0.305,-0.165,1.62),(s*0.29,-0.12,1.48)],
              [0.019,0.017,0.011],mecha,pai=p['cabeca'])
        torus("brinco_argola_lia",(s*0.29,0.0,1.44),0.040,0.009,M['ouro'],
              rot=(0,math.radians(90),0),pai=p['cabeca'])
    # quepe de condutora verde-petroleo (peca principal "bone_mesh")
    lathe("bone_mesh",[(0.310,1.81),(0.326,1.90),(0.305,1.98),(0.205,2.03),(0.01,2.055)],
          M['bone'],escala_y=0.92,pai=p['cabeca'])
    torus("bone_faixa",(0,0,1.835),0.310,0.038,M['bone_d'],escala=(1,0.92,1),pai=p['cabeca'])
    caixa("bone_aba",(0,-0.335,1.82),(0.188,0.135,0.018),M['bone_d'],
          rot=(math.radians(-7),0,0),pai=p['cabeca'])
    disco("distintivo_lia",(0,-0.318,1.925),0.052,0.022,M['ouro'],pai=p['cabeca'])
    esfera("distintivo_meio",(0,-0.335,1.925),(0.021,0.012,0.021),M['bone'],pai=p['cabeca'])
    # jaqueta verde-petroleo: gola, lapelas, ombreiras, botoes, bolsos, cinto
    torus("jaqueta_gola",(0,0,1.275),0.202,0.042,M['camisa_d'],escala=(1,0.86,1),pai=p['tronco'])
    for s in (-1,1):
        caixa("lapela",(s*0.112,-0.248,1.20),(0.076,0.026,0.092),M['camisa_d'],
              rot=(0,0,s*math.radians(20)),pai=p['tronco'])
        caixa("ombreira_lia",(s*0.27,0,1.235),(0.102,0.122,0.036),M['camisa_d'],pai=p['tronco'])
        esfera("ombreira_botao",(s*0.27,-0.105,1.252),(0.026,0.016,0.026),M['ouro'],pai=p['tronco'])
        caixa("bolso_jaqueta",(s*0.172,-0.242,0.83),(0.086,0.032,0.078),M['camisa_d'],pai=p['tronco'])
        esfera("bolso_botao",(s*0.172,-0.278,0.865),(0.023,0.013,0.023),M['ouro'],pai=p['tronco'])
    for i in range(4):
        esfera("botao_jaqueta",(0,-0.288,1.14-i*0.145),(0.027,0.016,0.027),M['ouro'],pai=p['tronco'])
    caixa("cracha",(-0.165,-0.268,1.10),(0.062,0.015,0.026),M['branco'],sub=1,pai=p['tronco'])
    torus("cinto_lia",(0,0,0.685),0.306,0.038,mat("cinto_marrom",(0.30,0.18,0.10),0.5),
          escala=(1,0.78,1),pai=p['tronco'])
    caixa("cinto_fivela",(0,-0.272,0.685),(0.062,0.020,0.047),M['ouro'],sub=1,pai=p['tronco'])
    for lado in ('esq','dir'):  # punhos da jaqueta com faixa dourada
        a = P['cotovelo_'+lado].lerp(P['mao_'+lado],0.46)
        b = P['cotovelo_'+lado].lerp(P['mao_'+lado],0.66)
        c_ = P['cotovelo_'+lado].lerp(P['mao_'+lado],0.74)
        tubo("punho_jaqueta_"+lado,a,b,0.092,0.088,M['camisa_d'],pai=p['cotovelo_'+lado])
        tubo("punho_faixa_"+lado,b,c_,0.088,0.086,M['ouro'],pai=p['cotovelo_'+lado])
    # apito dourado no cordao vermelho, pendurado no peito
    cordao = mat("cordao_apito",(0.82,0.12,0.16),0.5)
    for s in (-1,1):
        curva("cordao_apito",[(s*0.105,-0.235,1.25),(s*0.07,-0.295,1.13),(0.0,-0.305,1.035)],
              [0.011,0.011,0.011],cordao,pai=p['tronco'])
    caixa("apito",(0.0,-0.318,0.985),(0.070,0.033,0.039),M['ouro'],
          rot=(0,0,math.radians(-8)),sub=1,pai=p['tronco'])
    tubo("apito_bocal",(-0.048,-0.318,1.005),(-0.095,-0.302,1.045),0.014,0.012,M['ouro'],pai=p['tronco'])
    disco("apito_furo",(0.02,-0.352,0.995),0.014,0.012,M['preto'],pai=p['tronco'])
    # bandeirinha verde de sinalizacao na mao esquerda
    tubo("bandeira_cabo",(0.432,-0.05,0.50),(0.52,-0.09,1.00),0.013,0.013,
         mat("madeira",(0.55,0.38,0.22),0.6),pai=p['cotovelo_esq'])
    esfera("bandeira_topo",(0.522,-0.09,1.015),(0.024,)*3,M['ouro'],pai=p['cotovelo_esq'])
    caixa("bandeirinha",(0.61,-0.09,0.92),(0.125,0.012,0.11),
          mat("bandeira_verde",(0.10,0.72,0.34),0.5),rot=(0,0,math.radians(-4)),sub=0,pai=p['cotovelo_esq'])
    caixa("bandeirinha_faixa",(0.61,-0.104,0.92),(0.125,0.006,0.024),M['branco'],
          rot=(0,0,math.radians(-4)),sub=0,pai=p['cotovelo_esq'])

# ---------- 10 novos (1.3.0): 3 de Natal, Ano Novo 2026 e 6 variados ----------
def _digito(M, pai, d, cx, cy, cz, tam, material, espelho=False):
    # digito estilo placar feito de tubinhos (para o ano nas costas)
    seg = {'0':'abcdef','1':'bc','2':'abged','3':'abgcd','4':'fgbc','5':'afgcd','6':'afgedc','7':'abc','8':'abcdefg','9':'abfgcd'}
    w, h = tam*0.62, tam
    linhas = {'a':((-w/2,h/2),(w/2,h/2)),'b':((w/2,h/2),(w/2,0)),'c':((w/2,0),(w/2,-h/2)),
              'd':((-w/2,-h/2),(w/2,-h/2)),'e':((-w/2,0),(-w/2,-h/2)),'f':((-w/2,h/2),(-w/2,0)),
              'g':((-w/2,0),(w/2,0))}
    for nome in seg[d]:
        (x1,z1),(x2,z2) = linhas[nome]
        if espelho: x1, x2 = -x1, -x2
        tubo("digito_"+d,(cx+x1,cy,cz+z1),(cx+x2,cy,cz+z2),tam*0.09,tam*0.09,material,seg=8,pai=pai)

def v_elfo(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.68,escala=(0.32,0.30,0.30))
    for s in (-1,1):  # orelhas pontudas de elfo
        tubo("orelha_elfo",(s*0.28,0,1.62),(s*0.47,-0.02,1.74),0.055,0.008,M['pele'],pai=p['cabeca'])
        esfera("sino_orelha",(s*0.44,-0.02,1.66),(0.032,)*3,M['ouro'],pai=p['cabeca'])
        curva("mecha_elfo",[(s*0.26,-0.12,1.84),(s*0.33,-0.08,1.60),(s*0.30,-0.03,1.42)],[0.055,0.048,0.028],M['cabelo'],pai=p['cabeca'])
    gorro = lathe("bone_mesh",[(0.34,1.76),(0.32,1.88),(0.24,2.02),(0.10,2.14),(0.01,2.20)],M['bone'],escala_y=0.92,pai=p['cabeca'])
    for v in gorro.data.vertices:
        if v.co.z > 1.95:
            d=v.co.z-1.95; v.co.x += d*d*2.2; v.co.z -= d*d*0.9
    gorro.data.update()
    torus("bone_borda",(0,0,1.80),0.325,0.052,M['branco'],escala=(1,0.92,1),pai=p['cabeca'])
    esfera("bone_sino",(0.15,0,2.12),(0.052,)*3,M['ouro'],pai=p['cabeca'])
    for i in range(5):  # gola de sininhos
        a=-0.9+i*0.45
        esfera("sino_gola",(0.20*math.sin(a),-0.20*math.cos(a),1.24),(0.034,)*3,M['ouro'],pai=p['tronco'])
    torus("cinto_elfo",(0,0,0.70),0.31,0.045,mat("cinto_elfo",(0.30,0.18,0.10),0.5),escala=(1,0.78,1),pai=p['tronco'])
    caixa("fivela_elfo",(0,-0.27,0.70),(0.075,0.02,0.055),M['ouro'],sub=1,pai=p['tronco'])
    for i,z in enumerate((1.08,0.92)):
        esfera("botao_elfo",(0,-0.285,z),(0.028,0.016,0.028),M['ouro'],pai=p['tronco'])
    caixa("presentinho",(0.48,-0.05,0.50),(0.13,0.13,0.13),mat("presente_elfo",(0.15,0.55,0.85),0.4),rot=(0,0,math.radians(14)),pai=p['cotovelo_esq'])
    caixa("presentinho_fita",(0.48,-0.05,0.50),(0.138,0.138,0.04),M['ouro'],rot=(0,0,math.radians(14)),sub=1,pai=p['cotovelo_esq'])
    for lado in ('esq','dir'):  # sapatinho com ponta virada e sino
        pe=P['pe_'+lado]
        curva("sapato_ponta_"+lado,[(pe.x,pe.y-0.16,0.07),(pe.x,pe.y-0.27,0.10),(pe.x,pe.y-0.30,0.18)],[0.055,0.045,0.025],M['tenis'],pai=p['joelho_'+lado])
        esfera("sino_sapato_"+lado,(pe.x,pe.y-0.30,0.20),(0.032,)*3,M['ouro'],pai=p['joelho_'+lado])

def v_boneco_neve(M,p,cfg):
    esfera("cabeca_neve",(0,0,1.66),(0.345,0.325,0.345),M['pele'],seg=32,aneis=22,pai=p['cabeca'])
    esfera("barriga_neve",(0,-0.03,0.92),(0.37,0.32,0.40),M['camisa'],pai=p['tronco'])
    tubo("nariz_cenoura",(0,-0.30,1.66),(0,-0.52,1.64),0.045,0.006,mat("cenoura",(0.95,0.48,0.08),0.5),pai=p['cabeca'])
    for s in (-1,1):
        esfera("olho_carvao",(s*0.13,-0.30,1.76),(0.040,0.022,0.040),M['preto'],pai=p['cabeca'])
        esfera("blush_neve",(s*0.22,-0.26,1.58),(0.05,0.02,0.04),mat("rosa",(0.96,0.62,0.70),0.5),pai=p['cabeca'])
        curva("braco_galho",[(s*0.30,0,1.12),(s*0.52,-0.05,1.30),(s*0.62,-0.08,1.46)],[0.035,0.028,0.016],mat("galho",(0.35,0.22,0.12),0.65),pai=p['ombro_'+('esq' if s>0 else 'dir')])
        for dx,dz in ((0.08,0.10),(0.11,0.02),(0.06,-0.06)):
            tubo("dedo_galho",(s*0.62,-0.08,1.46),(s*(0.62+dx),-0.09,1.46+dz),0.012,0.005,mat("galho",(0.35,0.22,0.12),0.65),seg=8,pai=p['ombro_'+('esq' if s>0 else 'dir')])
    for i in range(5):  # boca de carvaozinhos sorrindo
        a=math.radians(-50+i*25)
        esfera("boca_carvao",(0.13*math.sin(a),-0.315,1.52-0.05*math.cos(a)),(0.018,0.010,0.018),M['preto'],seg=10,aneis=8,pai=p['cabeca'])
    disco("bone_mesh",(0,0,1.98),0.24,0.05,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    disco("cartola",(0,0,2.13),0.175,0.26,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    torus("cartola_faixa",(0,0,2.03),0.178,0.026,M['acento'],pai=p['cabeca'])
    torus("lenco_neve",(0,0,1.33),0.24,0.065,M['acento'],escala=(1,0.88,1),pai=p['tronco'])
    caixa("lenco_neve_ponta2",(0.18,-0.22,1.10),(0.06,0.028,0.13),M['acento'],pai=p['tronco'])
    for i,z in enumerate((1.10,0.92,0.74)):
        esfera("botao_carvao",(0,-0.345,z),(0.038,0.020,0.038),M['preto'],pai=p['tronco'])

def v_rena(M,p,cfg):
    pelo=mat("pelo_rena",(0.55,0.36,0.20),0.6); claro=mat("focinho_rena",(0.82,0.64,0.44),0.55)
    caixa("cabeca_rena",(0,0.01,1.64),(0.32,0.29,0.33),pelo,pai=p['cabeca'])
    caixa("focinho_rena",(0,-0.32,1.50),(0.19,0.15,0.16),claro,pai=p['cabeca'])
    esfera("nariz_vermelho",(0,-0.47,1.56),(0.075,0.055,0.065),mat("nariz_brilha",(0.92,0.10,0.14),0.18),pai=p['cabeca'])
    esfera("nariz_brilho",(-0.025,-0.52,1.60),(0.020,0.010,0.020),M['branco'],seg=10,aneis=8,pai=p['cabeca'])
    for s in (-1,1):
        esfera("olho_rena",(s*0.17,-0.29,1.74),(0.052,0.030,0.062),M['preto'],pai=p['cabeca'])
        esfera("brilho_rena",(s*0.15,-0.32,1.78),(0.015,0.008,0.015),M['branco'],seg=10,aneis=8,pai=p['cabeca'])
        esfera("orelha_rena",(s*0.33,0.02,1.82),(0.11,0.045,0.065),pelo,pai=p['cabeca'],rot=(0,0,s*math.radians(-24)))
        esfera("orelha_rena_dentro",(s*0.34,-0.02,1.82),(0.07,0.025,0.04),mat("rosa",(0.90,0.58,0.55),0.5),pai=p['cabeca'],rot=(0,0,s*math.radians(-24)))
        # galhada grande ramificada dourada (ultra raro!)
        curva("galho_principal",[(s*0.17,0.03,1.94),(s*0.30,0.05,2.22),(s*0.38,0.06,2.48)],[0.040,0.032,0.016],M['ouro'],pai=p['cabeca'])
        curva("galho_ramo1",[(s*0.26,0.04,2.14),(s*0.42,0.02,2.28)],[0.024,0.010],M['ouro'],pai=p['cabeca'])
        curva("galho_ramo2",[(s*0.33,0.05,2.34),(s*0.50,0.03,2.44)],[0.020,0.008],M['ouro'],pai=p['cabeca'])
        curva("galho_ramo3",[(s*0.22,0.04,2.04),(s*0.16,0.0,2.24)],[0.020,0.008],M['ouro'],pai=p['cabeca'])
        esfera("sino_galhada",(s*0.42,0.02,2.24),(0.036,)*3,M['acento'],pai=p['cabeca'])
        esfera("bola_galhada",(s*0.50,0.03,2.40),(0.034,)*3,mat("bola_rena",(0.15,0.55,0.85),0.25),pai=p['cabeca'])
    caixa("bone_mesh",(0,0,1.97),(0.20,0.17,0.09),M['bone'],pai=p['cabeca'])
    esfera("bone_pompom_rena",(0,0,2.07),(0.055,)*3,M['branco'],pai=p['cabeca'])
    torus("coleira_sinos",(0,0,1.32),0.25,0.045,M['acento'],escala=(1,0.86,1),pai=p['tronco'])
    for i in range(7):
        a=-1.1+i*0.37
        esfera("sino_coleira",(0.24*math.sin(a),-0.21*math.cos(a),1.28),(0.038,)*3,M['ouro'],pai=p['tronco'])
    esfera("barriga_rena",(0,-0.10,0.92),(0.30,0.24,0.34),claro,pai=p['tronco'])
    for lado in ('esq','dir'):
        pe=P['pe_'+lado]
        caixa("casco_"+lado,(pe.x,pe.y-0.05,0.07),(0.10,0.17,0.07),mat("casco",(0.22,0.14,0.10),0.45),pai=p['joelho_'+lado])

def v_ano_novo(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.70,escala=(0.33,0.31,0.31))
    for i,x in enumerate([-0.20,-0.10,0.0,0.10,0.20]):
        curva("mecha_festa",[(x,-0.14,1.92),(x*1.25,-0.26,2.02),(x*1.4,-0.18,2.10)],[0.052,0.045,0.02],
              mat("mecha_festa%d"%i,[(0.95,0.25,0.55),(0.15,0.75,0.95),(0.98,0.80,0.15),(0.45,0.90,0.35),(0.65,0.35,0.95)][i],0.35),pai=p['cabeca'])
    disco("bone_mesh",(0,0,1.92),0.27,0.10,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    tubo("chapeu_festa",(0,0,1.95),(0.05,0,2.34),0.20,0.02,M['bone'],seg=24,pai=p['cabeca'])
    torus("chapeu_faixa",(0.01,0,2.05),0.16,0.028,M['ouro'],pai=p['cabeca'])
    esfera("chapeu_pompom",(0.05,0,2.37),(0.055,)*3,M['ouro'],pai=p['cabeca'])
    for s in (-1,1):
        esfera("brinco_estrela",(s*0.30,0,1.46),(0.034,0.016,0.034),M['ouro'],seg=10,aneis=8,pai=p['cabeca'])
    # 2026 bem grande nas costas (na mochila, que a camera ve correndo)
    caixa("placa_ano",(0.06,0.435,0.98),(0.24,0.018,0.20),mat("placa_ano",(0.08,0.08,0.22),0.4),pai=p['tronco'])
    for i,d in enumerate("2026"):
        # espelhado: quem ve e a camera atras do personagem correndo
        _digito(M,p['tronco'],d,0.225-i*0.11,0.458,0.98,0.15,M['ouro'],espelho=True)
    for i,d in enumerate("2026"):
        _digito(M,p['tronco'],d,-0.075+i*0.05,-0.285,1.12,0.07,M['branco'])
    for i in range(9):  # confete na camisa
        esfera("confete_camisa",(-0.20+ (i%3)*0.20,-0.285,0.78+ (i//3)*0.16),(0.026,0.010,0.014),
               mat("confete%d"%i,[(0.95,0.30,0.55),(0.20,0.85,0.95),(0.98,0.82,0.15)][i%3],0.4),seg=10,aneis=8,pai=p['tronco'])
    tubo("corneta",(0.47,-0.05,0.52),(0.62,-0.16,0.82),0.034,0.095,M['ouro'],pai=p['cotovelo_esq'])
    esfera("corneta_boca",(0.625,-0.165,0.84),(0.095,0.035,0.095),M['acento'],pai=p['cotovelo_esq'])

def v_sereia(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.70,escala=(0.34,0.31,0.32))
    for s in (-1,1):  # cabelo longo ondulado ate a cintura, com estrela do mar
        for i in range(4):
            esfera("cabelo_onda",(s*(0.30+0.03*math.sin(i*1.7)),-0.05,1.72-i*0.17),(0.085,0.075,0.095),
                   M['cabelo_l'] if i%2 else M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
        esfera("concha_brinco",(s*0.30,0,1.46),(0.038,0.018,0.046),mat("concha",(0.98,0.78,0.72),0.35),pai=p['cabeca'])
    esfera("bone_mesh",(0.20,-0.22,1.90),(0.075,0.035,0.075),mat("estrela_mar",(0.98,0.55,0.20),0.45),pai=p['cabeca'])
    for i in range(5):
        a=2*math.pi*i/5
        tubo("estrela_ponta",(0.20,-0.25,1.90),(0.20+0.09*math.cos(a),-0.25,1.90+0.09*math.sin(a)),0.026,0.008,mat("estrela_mar",(0.98,0.55,0.20),0.45),seg=10,pai=p['cabeca'])
    torus("colar_perolas",(0,0,1.30),0.20,0.026,M['branco'],escala=(1,0.86,1),pai=p['tronco'])
    disco("concha_peito",(0,-0.29,1.08),0.075,0.028,mat("concha",(0.98,0.78,0.72),0.35),pai=p['tronco'])
    for i in range(12):  # escamas brilhantes na calca/cauda
        lado='esq' if i%2==0 else 'dir'; pe=P['pe_'+lado]
        esfera("escama",(pe.x+(0.05 if i%4<2 else -0.05),-0.10,0.52-(i//2)*0.07),(0.045,0.02,0.035),
               mat("escama%d"%(i%3),[(0.15,0.85,0.80),(0.25,0.65,0.95),(0.55,0.95,0.85)][i%3],0.25),seg=12,aneis=8,pai=p['joelho_'+lado])
    curva("cauda_sereia",[(0,0.26,0.70),(0.20,0.48,0.44),(0.36,0.52,0.20)],[0.13,0.10,0.06],M['calca'],pai=p['tronco'])
    caixa("nadadeira",(0.42,0.52,0.17),(0.19,0.025,0.12),M['acento'],rot=(0,math.radians(-24),math.radians(18)),pai=p['tronco'])

def v_cavaleiro(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.32,0.30,0.30))
    esfera("bone_mesh",(0,0.02,1.80),(0.345,0.33,0.27),M['bone'],pai=p['cabeca'])
    caixa("viseira",(0,-0.30,1.66),(0.25,0.045,0.16),M['bone_d'],pai=p['cabeca'])
    for i in range(5):
        caixa("viseira_fenda",(-0.16+i*0.08,-0.35,1.66),(0.018,0.012,0.11),M['preto'],sub=1,pai=p['cabeca'])
    for i in range(6):  # penacho vermelho do elmo
        curva("penacho",[(0,-0.24+i*0.10,2.02),(0,-0.26+i*0.11,2.20)],[0.045,0.020],M['acento'],pai=p['cabeca'])
    caixa("armadura_peito",(0,-0.24,1.02),(0.24,0.07,0.26),M['bone'],pai=p['tronco'])
    disco("emblema_escudo",(0,-0.315,1.06),0.075,0.024,M['acento'],pai=p['tronco'])
    for s in (-1,1):
        esfera("ombreira_metal",(s*0.32,0,1.20),(0.13,0.13,0.11),M['bone'],pai=p['tronco'])
    caixa("capa_cavaleiro",(0,0.36,0.92),(0.34,0.045,0.46),M['acento'],pai=p['tronco'])
    caixa("escudo",(-0.52,-0.08,0.78),(0.04,0.24,0.32),M['bone'],pai=p['cotovelo_dir'])
    caixa("escudo_cruz_v",(-0.565,-0.08,0.78),(0.012,0.065,0.27),M['acento'],sub=1,pai=p['cotovelo_dir'])
    caixa("escudo_cruz_h",(-0.565,-0.08,0.88),(0.012,0.19,0.06),M['acento'],sub=1,pai=p['cotovelo_dir'])
    tubo("espada_lamina",(0.47,-0.05,0.55),(0.64,-0.14,1.14),0.042,0.008,M['metal'],seg=10,pai=p['cotovelo_esq'])
    caixa("espada_guarda",(0.465,-0.05,0.53),(0.09,0.025,0.025),M['ouro'],sub=1,pai=p['cotovelo_esq'])
    tubo("espada_cabo",(0.45,-0.05,0.42),(0.47,-0.05,0.53),0.022,0.022,mat("couro",(0.35,0.20,0.10),0.55),pai=p['cotovelo_esq'])

def v_bruxinha(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.68,escala=(0.34,0.31,0.32))
    for s in (-1,1):
        for i in range(3):
            esfera("cabelo_bruxa",(s*0.31,-0.06,1.66-i*0.16),(0.080,0.070,0.090),M['cabelo_l'] if i%2 else M['cabelo'],seg=16,aneis=12,pai=p['cabeca'])
        esfera("brinco_lua",(s*0.30,0,1.46),(0.032,0.014,0.042),M['ouro'],seg=12,aneis=10,pai=p['cabeca'])
    disco("bone_mesh",(0,0,1.84),0.40,0.035,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    tubo("chapeu_bruxa",(0,0,1.85),(0.10,0.02,2.42),0.27,0.015,M['bone'],seg=26,pai=p['cabeca'])
    torus("chapeu_faixa",(0.02,0.01,1.94),0.235,0.035,M['acento'],pai=p['cabeca'])
    caixa("chapeu_fivela",(0,-0.25,1.94),(0.07,0.02,0.055),M['ouro'],sub=1,pai=p['cabeca'])
    esfera("lua_peito",(0,-0.29,1.08),(0.065,0.025,0.075),M['ouro'],pai=p['tronco'])
    esfera("lua_corte",(0.035,-0.30,1.10),(0.055,0.028,0.065),M['camisa'],pai=p['tronco'])
    for i,(x,z) in enumerate([(-0.18,0.86),(0.16,0.78),(-0.10,0.68)]):
        esfera("estrela_vestido",(x,-0.29,z),(0.032,0.012,0.032),M['ouro'],seg=10,aneis=8,pai=p['tronco'])
    tubo("vassoura_cabo",(0.44,-0.02,0.38),(0.58,-0.10,1.05),0.022,0.022,mat("madeira",(0.55,0.38,0.22),0.6),pai=p['cotovelo_esq'])
    tubo("vassoura_palha",(0.44,-0.02,0.42),(0.36,-0.02,0.10),0.045,0.11,mat("palha",(0.88,0.68,0.30),0.65),seg=14,pai=p['cotovelo_esq'])

def v_heroi(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.70,escala=(0.33,0.31,0.31))
    for i,x in enumerate([-0.18,-0.06,0.06,0.18]):
        curva("topete_heroi",[(x,-0.12,1.92),(x*1.3,-0.24,2.06)],[0.055,0.022],M['cabelo_l'] if i%2 else M['cabelo'],pai=p['cabeca'])
    caixa("bone_mesh",(0,-0.24,1.68),(0.27,0.075,0.085),M['bone'],pai=p['cabeca'])
    for s in (-1,1):
        esfera("olho_mascara",(s*0.115,-0.315,1.68),(0.052,0.018,0.040),M['branco'],pai=p['cabeca'])
        esfera("pupila_heroi",(s*0.115,-0.332,1.68),(0.024,0.010,0.026),M['preto'],seg=12,aneis=10,pai=p['cabeca'])
    caixa("capa_heroi",(0,0.37,0.94),(0.37,0.045,0.50),M['bone'],pai=p['tronco'])
    caixa("capa_ponta",(0,0.40,0.46),(0.30,0.04,0.10),M['bone_d'],rot=(math.radians(10),0,0),pai=p['tronco'])
    disco("emblema_raio",(0,-0.29,1.08),0.105,0.028,M['branco'],pai=p['tronco'])
    tubo("raio1",(-0.01,-0.325,1.16),(-0.055,-0.325,1.06),0.026,0.026,M['acento'],seg=10,pai=p['tronco'])
    tubo("raio2",(-0.055,-0.325,1.06),(0.045,-0.325,1.06),0.026,0.026,M['acento'],seg=10,pai=p['tronco'])
    tubo("raio3",(0.045,-0.325,1.06),(-0.01,-0.325,0.96),0.026,0.026,M['acento'],seg=10,pai=p['tronco'])
    torus("cinto_heroi",(0,0,0.70),0.31,0.042,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
    for lado in ('esq','dir'):
        a=P['cotovelo_'+lado].lerp(P['mao_'+lado],0.45); b=P['cotovelo_'+lado].lerp(P['mao_'+lado],0.80)
        tubo("luva_heroi_"+lado,a,b,0.096,0.088,M['bone'],pai=p['cotovelo_'+lado])
        pe=P['pe_'+lado]
        tubo("bota_heroi_"+lado,(pe.x,pe.y,0.34),(pe.x,pe.y,0.15),0.108,0.102,M['tenis'],pai=p['joelho_'+lado])

def v_panda(M,p,cfg):
    esfera("cabeca_panda",(0,0,1.66),(0.35,0.32,0.34),M['pele'],seg=32,aneis=22,pai=p['cabeca'])
    for s in (-1,1):
        esfera("orelha_panda",(s*0.27,0.02,1.96),(0.105,0.07,0.105),M['preto'],pai=p['cabeca'])
        esfera("orelha_panda_dentro",(s*0.27,-0.04,1.96),(0.055,0.03,0.055),mat("rosa",(0.90,0.62,0.66),0.5),pai=p['cabeca'])
        esfera("mancha_olho",(s*0.14,-0.28,1.70),(0.085,0.035,0.105),M['preto'],pai=p['cabeca'],rot=(0,0,s*math.radians(16)))
        esfera("olho_panda",(s*0.135,-0.315,1.71),(0.038,0.018,0.046),M['branco'],pai=p['cabeca'])
        esfera("pupila_panda",(s*0.135,-0.332,1.71),(0.020,0.010,0.026),M['preto'],seg=12,aneis=10,pai=p['cabeca'])
        esfera("blush_panda",(s*0.24,-0.25,1.55),(0.045,0.02,0.035),mat("rosa",(0.96,0.62,0.70),0.5),pai=p['cabeca'])
    esfera("focinho_panda",(0,-0.30,1.52),(0.12,0.07,0.085),M['pele'],pai=p['cabeca'])
    esfera("nariz_panda",(0,-0.37,1.56),(0.042,0.022,0.028),M['preto'],pai=p['cabeca'])
    tubo("boca_panda",(-0.05,-0.365,1.48),(0,-0.375,1.455),0.008,0.008,M['preto'],seg=8,pai=p['cabeca'])
    tubo("boca_panda2",(0,-0.375,1.455),(0.05,-0.365,1.48),0.008,0.008,M['preto'],seg=8,pai=p['cabeca'])
    disco("bone_mesh",(0,0,1.94),0.42,0.035,mat("palha",(0.88,0.72,0.38),0.6),rot=(0,0,0),pai=p['cabeca'])
    tubo("chapeu_palha_topo",(0,0,1.94),(0,0,2.10),0.24,0.10,mat("palha",(0.88,0.72,0.38),0.6),seg=24,pai=p['cabeca'])
    caixa("folha_chapeu",(0.20,-0.16,2.02),(0.10,0.03,0.05),mat("bambu",(0.25,0.72,0.35),0.5),rot=(0,0,math.radians(-18)),sub=1,pai=p['cabeca'])
    esfera("barriga_panda",(0,-0.08,0.92),(0.34,0.28,0.37),M['branco'],pai=p['tronco'])
    tubo("bambu",(0.46,-0.05,0.36),(0.56,-0.11,1.12),0.042,0.038,mat("bambu",(0.35,0.78,0.38),0.5),pai=p['cotovelo_esq'])
    for z in (0.58,0.78,0.96):
        torus("bambu_no",(0.46+(z-0.42)*0.13,-0.05-(z-0.42)*0.08,z),0.037,0.010,mat("bambu_escuro",(0.18,0.55,0.28),0.5),pai=p['cotovelo_esq'])
    for dx,dz in ((-0.10,0.10),(0.10,0.14),(0.02,0.20)):
        caixa("folha_bambu",(0.54+dx,-0.10,1.02+dz),(0.09,0.012,0.028),mat("bambu",(0.35,0.78,0.38),0.5),rot=(0,0,math.radians(28 if dx<0 else -28)),sub=1,pai=p['cotovelo_esq'])

def v_farao(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.32,0.30,0.30))
    # nemes listrado azul/ouro (cromatico: dourado por todo lado)
    esfera("bone_mesh",(0,0.03,1.82),(0.36,0.34,0.28),M['bone'],pai=p['cabeca'])
    for s in (-1,1):
        caixa("nemes_lado",(s*0.33,0.02,1.52),(0.085,0.24,0.34),M['bone'],pai=p['cabeca'])
        for i in range(4):
            caixa("nemes_listra",(s*0.425,0.02,1.70-i*0.14),(0.014,0.25,0.045),M['ouro'],sub=1,pai=p['cabeca'])
    torus("nemes_testa",(0,0,1.90),0.335,0.045,M['ouro'],escala=(1,0.92,1),pai=p['cabeca'])
    tubo("cobra_testa",(0,-0.33,1.90),(0,-0.38,2.04),0.030,0.018,M['ouro'],pai=p['cabeca'])
    esfera("cobra_cabeca",(0,-0.385,2.07),(0.042,0.03,0.05),M['ouro'],pai=p['cabeca'])
    for s in (-1,1):
        tubo("delineado",(s*0.17,-0.29,1.70),(s*0.30,-0.27,1.73),0.012,0.006,M['preto'],seg=8,pai=p['cabeca'])
        torus("brinco_ouro",(s*0.30,0,1.44),0.045,0.012,M['ouro'],rot=(0,math.radians(90),0),pai=p['cabeca'])
    tubo("barba_farao",(0,-0.28,1.42),(0,-0.30,1.18),0.045,0.032,M['bone'],pai=p['cabeca'])
    for z in (1.36,1.29,1.22):
        torus("barba_anel",(0,-0.29,z),0.042,0.010,M['ouro'],pai=p['cabeca'])
    torus("colar_ouro",(0,0,1.27),0.26,0.07,M['ouro'],escala=(1,0.86,1),pai=p['tronco'])
    for i in range(9):
        a=-1.2+i*0.3
        esfera("gema_colar",(0.25*math.sin(a),-0.22*math.cos(a),1.22),(0.034,0.018,0.034),
               mat("gema%d"%(i%3),[(0.15,0.55,0.95),(0.90,0.15,0.30),(0.20,0.85,0.55)][i%3],0.18),pai=p['tronco'])
    disco("escaravelho",(0,-0.30,1.02),0.075,0.030,mat("turquesa",(0.10,0.80,0.75),0.25),pai=p['tronco'])
    for s in (-1,1):
        caixa("asa_escaravelho",(s*0.13,-0.29,1.04),(0.09,0.018,0.045),M['ouro'],rot=(0,0,s*math.radians(18)),sub=1,pai=p['tronco'])
        a=P['cotovelo_'+('esq' if s>0 else 'dir')].lerp(P['mao_'+('esq' if s>0 else 'dir')],0.55)
        torus("pulseira_ouro",a,0.075,0.024,M['ouro'],rot=(math.radians(55),0,s*math.radians(-20)),pai=p['cotovelo_'+('esq' if s>0 else 'dir')])
    tubo("cajado",(0.48,-0.05,0.30),(0.55,-0.08,1.38),0.024,0.024,M['ouro'],pai=p['cotovelo_esq'])
    curva("cajado_curva",[(0.55,-0.08,1.38),(0.65,-0.08,1.54),(0.53,-0.08,1.63),(0.44,-0.08,1.53)],[0.022,0.020,0.016,0.012],M['ouro'],pai=p['cotovelo_esq'])


# ---------- diferenciacao v3: silhueta, item na mao e costas por personagem ----------
# Pedido do Noob: nenhum pode parecer o mesmo com roupa trocada. Alem dos
# rostos/cabelos proprios, cada um ganha proporcao (largura do tronco,
# tamanho da cabeca e dos bracos), roupa com formato proprio (saia, casaco
# longo, manto, bermuda, bufante...), item grande na mao e costas
# reconheciveis correndo (capa, katana, saco, tanques, cauda...).
# Nomes novos nunca comecam com bone_/gorro/cachecol (o jogo liga/desliga
# chapeu proprio e gorro de Natal por esses prefixos) nem reusam nome de
# pivo. Materiais de regiao (camisa/calca/bone/mochila/acento/tenis/
# cabelo/pele e sombras) seguem os mesmos para estilos/recolorizacao.
PROPORCAO = {  # arquivo: (largura tronco, cabeca, bracos)
 'zeca': (1.00, 1.00, 1.00), 'bia': (0.94, 0.97, 0.95),
 'robo': (1.10, 1.05, 1.12), 'nina': (0.88, 0.95, 0.92),
 'rafa': (0.96, 1.00, 0.98), 'capitao': (1.12, 1.02, 1.08),
 'luna': (1.08, 1.00, 1.05), 'zumbi': (0.90, 0.98, 1.10),
 'rei': (1.10, 1.02, 1.05), 'coelho': (0.92, 1.03, 0.95),
 'dj': (0.94, 0.98, 0.96), 'lili': (1.06, 0.97, 1.14),
 'vampiro': (0.90, 0.96, 1.02), 'alien': (0.88, 1.08, 1.12),
 'bombeira': (1.04, 1.00, 1.02), 'capivara_jogavel': (1.12, 1.06, 0.95),
 'papainoel': (1.14, 1.03, 1.05), 'maquinista': (0.96, 0.98, 1.00),
 'lia': (0.94, 0.97, 0.96), 'elfo': (0.90, 0.95, 0.92),
 'boneco_neve': (1.12, 1.05, 0.90), 'rena': (1.00, 1.02, 0.95),
 'ano_novo_2026': (0.96, 1.00, 0.98), 'sereia': (0.92, 0.98, 0.94),
 'cavaleiro': (1.12, 1.00, 1.10), 'bruxinha': (0.92, 0.98, 0.94),
 'heroi': (1.12, 1.00, 1.12), 'panda': (1.14, 1.07, 0.92),
 'farao': (1.02, 1.00, 1.00),
}

def _paleta():
    return dict(
        vermelho=mat("vermelho", (0.85, 0.12, 0.16), 0.45),
        azul=mat("azul", (0.15, 0.40, 0.90), 0.45),
        verde=mat("verde", (0.15, 0.65, 0.30), 0.45),
        amarelo=mat("amarelo", (0.98, 0.80, 0.12), 0.4),
        roxo=mat("roxo", (0.50, 0.25, 0.80), 0.45),
        laranja=mat("laranja", (0.95, 0.50, 0.10), 0.45),
        ciano=mat("ciano", (0.15, 0.85, 0.90), 0.35),
        rosa_choque=mat("rosa_choque", (0.95, 0.30, 0.65), 0.4),
        marrom=mat("marrom", (0.40, 0.25, 0.14), 0.55),
        bege=mat("bege", (0.85, 0.75, 0.55), 0.6),
        cinza=mat("cinza", (0.50, 0.53, 0.58), 0.5),
        couro=mat("couro", (0.35, 0.20, 0.10), 0.5),
        madeira=mat("madeira", (0.55, 0.38, 0.22), 0.6),
        rosa=mat("rosa", (0.96, 0.62, 0.70), 0.5),
    )

def _saia(pai, material, z_baixo=0.52, r_baixo=0.40, z_cima=0.86, r_cima=0.30):
    lathe("saia", [(0.01, z_baixo), (r_baixo, z_baixo), (r_baixo*0.92, z_baixo+0.10),
                   (r_cima, z_cima), (0.01, z_cima+0.02)], material, escala_y=0.80, pai=pai)
    torus("saia_barra", (0, 0, z_baixo+0.02), r_baixo-0.01, 0.022, material,
          escala=(1, 0.80, 1), pai=pai)

def _capa(pai, material, largura=0.38, z_topo=1.24, z_baixo=0.34, y=0.34, barra=None):
    caixa("capa_grande", (0, y, (z_topo+z_baixo)/2), (largura, 0.045, (z_topo-z_baixo)/2),
          material, pai=pai)
    caixa("capa_ponta", (0, y+0.03, z_baixo+0.04), (largura*0.82, 0.04, 0.10),
          material, rot=(math.radians(12), 0, 0), pai=pai)
    if barra is not None:
        caixa("capa_barra", (0, y+0.015, z_baixo+0.10), (largura*0.98, 0.05, 0.055),
              barra, sub=1, pai=pai)

def _botas(M, p, material, altura=0.34, faixa=None):
    for lado in ('esq', 'dir'):
        pe = P['pe_' + lado]
        tubo("bota_cano_" + lado, (pe.x, pe.y, altura), (pe.x, pe.y, 0.14),
             0.108, 0.102, material, pai=p['joelho_' + lado])
        caixa("bota_pe_" + lado, (pe.x, pe.y-0.04, 0.095), (0.105, 0.195, 0.09),
              material, pai=p['joelho_' + lado])
        esfera("bota_bico_" + lado, (pe.x, pe.y-0.20, 0.08), (0.095, 0.06, 0.06),
               material, pai=p['joelho_' + lado])
        if faixa is not None:
            torus("bota_faixa_" + lado, (pe.x, pe.y, altura-0.02), 0.104, 0.024,
                  faixa, pai=p['joelho_' + lado])

def _bermuda(M, p, material, barra=None, larga=0.145):
    for lado in ('esq', 'dir'):
        tubo("bermuda_" + lado, P['quadril_' + lado] + Vector((0, 0, 0.06)),
             P['joelho_' + lado] + Vector((0, 0, 0.10)), larga, larga-0.015,
             material, pai=p['perna_' + lado])
        if barra is not None:
            tubo("bermuda_barra_" + lado, P['joelho_' + lado] + Vector((0, 0, 0.14)),
                 P['joelho_' + lado] + Vector((0, 0, 0.08)), larga-0.012, larga-0.012,
                 barra, pai=p['perna_' + lado])

def _meia_alta(M, p, material, faixa=None):
    for lado in ('esq', 'dir'):
        pe = P['pe_' + lado]
        tubo("meia_" + lado, (pe.x, pe.y, 0.34), (pe.x, pe.y, 0.15),
             0.098, 0.094, material, pai=p['joelho_' + lado])
        if faixa is not None:
            torus("meia_faixa_" + lado, (pe.x, pe.y, 0.32), 0.096, 0.020,
                  faixa, pai=p['joelho_' + lado])

def _cinto(M, p, material, z=0.70, r=0.315, fivela=None):
    torus("cinto_extra", (0, 0, z), r, 0.040, material, escala=(1, 0.79, 1), pai=p['tronco'])
    caixa("cinto_fivela_extra", (0, -r*0.79-0.01, z), (0.065, 0.02, 0.05),
          fivela or M['ouro'], sub=1, pai=p['tronco'])

def _spray(M, pai, loc, material, tam=1.0):
    x, y, z = loc
    disco("lata_spray", (x, y, z), 0.055*tam, 0.20*tam, material, rot=(0, 0, 0), pai=pai)
    disco("lata_spray_faixa", (x, y, z-0.02*tam), 0.058*tam, 0.07*tam, M['branco'],
          rot=(0, 0, 0), pai=pai)
    disco("lata_spray_tampa", (x, y, z+0.125*tam), 0.042*tam, 0.055*tam, M['preto'],
          rot=(0, 0, 0), pai=pai)
    esfera("lata_spray_botao", (x, y-0.03*tam, z+0.16*tam), (0.018*tam,)*3,
           M['preto'], seg=10, aneis=8, pai=pai)

def _sino(M, pai, loc, tam=1.0):
    x, y, z = loc
    tubo("sino_corpo", (x, y, z+0.07*tam), (x, y, z-0.05*tam), 0.035*tam, 0.075*tam,
         M['ouro'], seg=16, pai=pai)
    esfera("sino_bola", (x, y, z-0.075*tam), (0.028*tam,)*3, M['ouro'], pai=pai)
    torus("sino_alca", (x, y, z+0.10*tam), 0.032*tam, 0.011*tam, M['ouro'],
          rot=(math.radians(90), 0, 0), pai=pai)

def diferenciar(M, p, cfg):
    arq = cfg['arquivo']
    larg, cab, braco = PROPORCAO.get(arq, (1.0, 1.0, 1.0))
    p['tronco'].scale = (larg, larg, 1.0)
    p['cabeca'].scale = (cab, cab, cab)
    for lado in ('esq', 'dir'):
        p['ombro_' + lado].scale = (braco, braco, braco)
    C = _paleta()
    tr, ca = p['tronco'], p['cabeca']
    me, md = P['mao_esq'], P['mao_dir']

    if arq == 'zeca':
        # lata na mao esquerda, 3 latas saindo da mochila, fone no pescoco, bermuda
        _spray(M, p['cotovelo_esq'], (me.x+0.06, me.y-0.05, me.z-0.02), C['verde'], 1.3)
        for i, (dx, m) in enumerate(((-0.13, C['vermelho']), (0.0, C['ciano']), (0.13, C['amarelo']))):
            _spray(M, tr, (0.06+dx, 0.34, 1.30), m, 0.85)
        torus("fone_pescoco", (0, -0.04, 1.27), 0.19, 0.028, M['preto'],
              escala=(1, 0.85, 1), pai=tr)
        for s in (-1, 1):
            disco("fone_pescoco_concha", (s*0.17, -0.16, 1.20), 0.065, 0.045,
                  C['vermelho'], rot=(math.radians(70), 0, s*math.radians(20)), pai=tr)
        _bermuda(M, p, M['calca'], barra=M['calca_d'])
        _meia_alta(M, p, M['branco'], faixa=C['vermelho'])
        caixa("faixa_peito", (0, -0.27, 1.02), (0.30, 0.02, 0.055), M['acento'],
              rot=(0, 0, math.radians(-14)), sub=1, pai=tr)
    elif arq == 'bia':
        # mascara de grafite (respirador), lata grande, saia rodada, estrela nas costas
        esfera("mascara_grafite", (0, -0.24, 1.44), (0.17, 0.10, 0.115), C['ciano'], pai=ca)
        for s in (-1, 1):
            disco("mascara_filtro", (s*0.17, -0.24, 1.43), 0.055, 0.05, C['rosa_choque'],
                  rot=(0, math.radians(90), 0), pai=ca)
            curva("mascara_alca", [(s*0.16, -0.20, 1.50), (s*0.30, -0.02, 1.56)],
                  [0.014, 0.014], M['preto'], pai=ca)
        disco("mascara_valvula", (0, -0.335, 1.44), 0.038, 0.025, M['branco'], pai=ca)
        _spray(M, p['cotovelo_esq'], (me.x+0.02, me.y-0.02, me.z-0.01), C['rosa_choque'], 1.2)
        _saia(tr, M['calca'], z_baixo=0.50, r_baixo=0.42, z_cima=0.84, r_cima=0.30)
        _cinto(M, p, M['preto'], z=0.86, r=0.315, fivela=C['ciano'])
        caixa("faixa_grafite", (0, -0.275, 1.04), (0.30, 0.018, 0.05), C['ciano'],
              rot=(0, 0, math.radians(18)), sub=1, pai=tr)
        esfera("estrela_costas", (0.06, 0.45, 0.98), (0.13, 0.03, 0.13), C['amarelo'], pai=tr)
        for i in range(5):
            a = 2*math.pi*i/5 + 0.5
            tubo("estrela_costas_ponta", (0.06, 0.45, 0.98),
                 (0.06+0.17*math.cos(a), 0.45, 0.98+0.17*math.sin(a)),
                 0.035, 0.010, C['amarelo'], seg=10, pai=tr)
        _botas(M, p, M['tenis'], altura=0.30, faixa=C['ciano'])
    elif arq == 'robo':
        # ombros quadrados, bracos/pernas segmentados, bateria nas costas, painel
        for lado in ('esq', 'dir'):
            s = 1 if lado == 'esq' else -1
            caixa("ombro_quadrado_" + lado, (s*0.30, 0, 1.20), (0.13, 0.14, 0.11),
                  M['metal'], pai=p['ombro_' + lado])
            for t in (0.35, 0.65):
                pos = P['ombro_' + lado].lerp(P['cotovelo_' + lado], t)
                torus("anel_braco_" + lado, pos, 0.105, 0.022, M['metal'],
                      rot=(math.radians(58), 0, s*math.radians(-22)), pai=p['ombro_' + lado])
            caixa("mao_garra_" + lado, P['mao_' + lado] + Vector((s*0.01, 0, -0.07)),
                  (0.075, 0.06, 0.08), M['metal'], pai=p['cotovelo_' + lado])
            pe = P['pe_' + lado]
            caixa("pe_metal_" + lado, (pe.x, pe.y-0.04, 0.075), (0.12, 0.21, 0.075),
                  M['metal'], pai=p['joelho_' + lado])
            torus("anel_perna_" + lado, (pe.x, pe.y, 0.30), 0.10, 0.024, M['acento'],
                  pai=p['joelho_' + lado])
        caixa("bateria_costas", (0.06, 0.42, 0.98), (0.20, 0.09, 0.30), M['bone'], pai=tr)
        tubo("raio_bateria", (0.06, 0.52, 1.14), (0.0, 0.52, 0.98), 0.028, 0.028,
             C['amarelo'], seg=10, pai=tr)
        tubo("raio_bateria2", (0.0, 0.52, 0.98), (0.12, 0.52, 0.98), 0.028, 0.028,
             C['amarelo'], seg=10, pai=tr)
        tubo("raio_bateria3", (0.12, 0.52, 0.98), (0.05, 0.52, 0.82), 0.028, 0.028,
             C['amarelo'], seg=10, pai=tr)
        for s in (-1, 1):
            curva("cabo_bateria", [(s*0.14, 0.40, 1.18), (s*0.30, 0.30, 1.28), (s*0.28, 0.10, 1.30)],
                  [0.020, 0.020, 0.016], C['vermelho'] if s > 0 else C['azul'], pai=tr)
        caixa("painel_barriga", (0, -0.28, 0.80), (0.17, 0.03, 0.12), M['metal'], pai=tr)
        for i in range(4):
            esfera("painel_botao", (-0.11+i*0.075, -0.315, 0.84), (0.022, 0.012, 0.022),
                   [C['vermelho'], C['verde'], C['amarelo'], C['ciano']][i], pai=tr)
        tubo("antena2", (-0.18, 0, 1.94), (-0.30, 0, 2.14), 0.014, 0.014, M['metal'], pai=ca)
        disco("antena_prato", (-0.32, 0, 2.17), 0.075, 0.025, M['metal'],
              rot=(0, math.radians(50), 0), pai=ca)
    elif arq == 'nina':
        # katana diagonal nas costas, shuriken na mao, calca bufante, lenco
        tubo("katana_bainha", (-0.26, 0.38, 0.62), (0.20, 0.38, 1.30), 0.045, 0.040,
             M['preto'], pai=tr)
        tubo("katana_cabo_grande", (0.20, 0.38, 1.30), (0.34, 0.36, 1.52), 0.030, 0.028,
             M['acento'], pai=tr)
        disco("katana_guarda", (0.21, 0.38, 1.32), 0.065, 0.025, M['ouro'],
              rot=(math.radians(55), 0, math.radians(-35)), pai=tr)
        disco("shuriken", (me.x+0.03, me.y-0.04, me.z-0.06), 0.075, 0.018, M['metal'], pai=p['cotovelo_esq'])
        for i in range(4):
            a = math.pi/2*i + 0.4
            tubo("shuriken_ponta", (me.x+0.03, me.y-0.045, me.z-0.06),
                 (me.x+0.03+0.12*math.cos(a), me.y-0.045, me.z-0.06+0.12*math.sin(a)),
                 0.030, 0.006, M['metal'], seg=8, pai=p['cotovelo_esq'])
        for lado in ('esq', 'dir'):
            tubo("calca_bufante_" + lado, P['quadril_' + lado] + Vector((0, 0, 0.04)),
                 P['joelho_' + lado] + Vector((0, 0, 0.06)), 0.155, 0.125,
                 M['calca'], pai=p['perna_' + lado])
            torus("calca_amarrada_" + lado, P['joelho_' + lado] + Vector((0, 0, 0.02)),
                  0.105, 0.028, M['acento'], pai=p['joelho_' + lado])
            pe = P['pe_' + lado]
            caixa("sandalia_" + lado, (pe.x, pe.y-0.04, 0.045), (0.105, 0.20, 0.045),
                  C['marrom'], pai=p['joelho_' + lado])
        torus("lenco_ninja", (0, 0, 1.29), 0.20, 0.045, M['acento'], escala=(1, 0.85, 1), pai=tr)
        caixa("lenco_ponta_ninja", (0.18, 0.24, 1.08), (0.055, 0.025, 0.16), M['acento'],
              rot=(math.radians(-10), 0, math.radians(-8)), pai=tr)
        caixa("kunai_cinto", (-0.30, -0.10, 0.66), (0.025, 0.025, 0.11), M['metal'],
              rot=(0, 0, math.radians(18)), sub=1, pai=tr)
    elif arq == 'rafa':
        # skate grande na mao esquerda, joelheiras/cotoveleiras, bermuda larga
        caixa("skate_mao", (me.x+0.10, me.y-0.02, me.z+0.02), (0.115, 0.028, 0.44),
              M['acento'], rot=(0, math.radians(-8), 0), pai=p['cotovelo_esq'])
        caixa("skate_mao_lixa", (me.x+0.10, me.y+0.018, me.z+0.02), (0.105, 0.012, 0.42),
              M['preto'], rot=(0, math.radians(-8), 0), sub=1, pai=p['cotovelo_esq'])
        tubo("skate_raio", (me.x+0.13, me.y-0.058, me.z+0.24), (me.x+0.07, me.y-0.058, me.z+0.02),
             0.026, 0.026, C['amarelo'], seg=10, pai=p['cotovelo_esq'])
        tubo("skate_raio2", (me.x+0.07, me.y-0.058, me.z+0.02), (me.x+0.15, me.y-0.058, me.z+0.02),
             0.026, 0.026, C['amarelo'], seg=10, pai=p['cotovelo_esq'])
        tubo("skate_raio3", (me.x+0.15, me.y-0.058, me.z+0.02), (me.x+0.09, me.y+0.015, me.z-0.20),
             0.026, 0.026, C['amarelo'], seg=10, pai=p['cotovelo_esq'])
        for dz in (-0.30, 0.30):
            disco("skate_roda_mao", (me.x+0.10, me.y+0.03, me.z+dz), 0.048, 0.045,
                  M['branco'], rot=(0, math.radians(90), 0), pai=p['cotovelo_esq'])
        for lado in ('esq', 'dir'):
            jo = P['joelho_' + lado]
            esfera("joelheira_" + lado, (jo.x, jo.y-0.11, jo.z), (0.095, 0.05, 0.095),
                   M['preto'], pai=p['joelho_' + lado])
            esfera("joelheira_luz_" + lado, (jo.x, jo.y-0.15, jo.z), (0.045, 0.025, 0.045),
                   C['ciano'], pai=p['joelho_' + lado])
            co = P['cotovelo_' + lado]
            esfera("cotoveleira_" + lado, (co.x, co.y+0.07, co.z), (0.085, 0.06, 0.085),
                   M['preto'], pai=p['cotovelo_' + lado])
        _bermuda(M, p, M['calca'], barra=C['amarelo'], larga=0.155)
        _meia_alta(M, p, M['branco'], faixa=C['vermelho'])
    elif arq == 'capitao':
        # leme na mao, papagaio no ombro, casaco longo, botas, ancora no peito
        torus("leme", (me.x+0.06, me.y-0.06, me.z+0.02), 0.17, 0.028, C['madeira'],
              rot=(math.radians(90), 0, 0), pai=p['cotovelo_esq'])
        for i in range(4):
            a = math.pi/2*i + 0.4
            tubo("leme_raio", (me.x+0.06, me.y-0.06, me.z+0.02),
                 (me.x+0.06+0.21*math.cos(a), me.y-0.06, me.z+0.02+0.21*math.sin(a)),
                 0.020, 0.016, C['madeira'], seg=10, pai=p['cotovelo_esq'])
        esfera("leme_cubo", (me.x+0.06, me.y-0.06, me.z+0.02), (0.05, 0.04, 0.05),
               M['ouro'], pai=p['cotovelo_esq'])
        # papagaio no ombro direito
        esfera("papagaio_corpo", (0.45, -0.10, 1.38), (0.075, 0.07, 0.11), C['verde'], pai=tr)
        esfera("papagaio_cabeca", (0.45, -0.13, 1.54), (0.062,)*3, C['verde'], pai=tr)
        tubo("papagaio_bico", (0.45, -0.18, 1.54), (0.45, -0.25, 1.49), 0.028, 0.008,
             C['laranja'], seg=10, pai=tr)
        for s in (-1, 1):
            esfera("papagaio_olho", (0.45+s*0.045, -0.175, 1.57), (0.013,)*3,
                   M['preto'], seg=10, aneis=8, pai=tr)
        caixa("papagaio_asa", (0.53, -0.06, 1.38), (0.025, 0.07, 0.10), C['azul'],
              rot=(0, 0, math.radians(14)), pai=tr)
        curva("papagaio_rabo", [(0.45, -0.02, 1.30), (0.47, 0.08, 1.06)],
              [0.035, 0.014], C['azul'], pai=tr)
        _saia(tr, M['camisa'], z_baixo=0.44, r_baixo=0.42, z_cima=0.88, r_cima=0.315)
        torus("casaco_barra_ouro", (0, 0, 0.47), 0.41, 0.024, M['ouro'],
              escala=(1, 0.80, 1), pai=tr)
        _cinto(M, p, C['marrom'], z=0.78)
        tubo("ancora_haste", (0.16, -0.29, 1.14), (0.16, -0.29, 0.94), 0.018, 0.018,
             M['ouro'], seg=10, pai=tr)
        torus("ancora_anel", (0.16, -0.29, 1.18), 0.035, 0.012, M['ouro'],
              rot=(math.radians(90), 0, 0), pai=tr)
        curva("ancora_curva", [(0.08, -0.29, 0.98), (0.16, -0.29, 0.90), (0.24, -0.29, 0.98)],
              [0.018, 0.018, 0.018], M['ouro'], pai=tr)
        _botas(M, p, M['preto'], altura=0.36, faixa=M['ouro'])
    elif arq == 'luna':
        # tanques maiores, mangueira ate o peito, traje volumoso, botas lunares
        for s in (-1, 1):
            disco("tanque_grande", (s*0.15, 0.50, 1.02), 0.105, 0.52, M['metal'],
                  rot=(0, 0, 0), pai=tr)
            esfera("tanque_tampa", (s*0.15, 0.50, 1.30), (0.09, 0.09, 0.06), C['laranja'], pai=tr)
            curva("mangueira_oxigenio", [(s*0.15, 0.44, 1.26), (s*0.34, 0.18, 1.30),
                                         (s*0.30, -0.16, 1.16), (s*0.10, -0.30, 1.06)],
                  [0.026, 0.026, 0.024, 0.022], C['cinza'], pai=tr)
        for lado in ('esq', 'dir'):
            for t in (0.3, 0.62):
                pos = P['ombro_' + lado].lerp(P['cotovelo_' + lado], t)
                s = 1 if lado == 'esq' else -1
                torus("anel_traje_" + lado, pos, 0.112, 0.024, C['laranja'],
                      rot=(math.radians(58), 0, s*math.radians(-22)), pai=p['ombro_' + lado])
            esfera("luva_astronauta_" + lado, P['mao_' + lado] + Vector((0, 0, -0.05)),
                   (0.095, 0.09, 0.10), M['branco'], pai=p['cotovelo_' + lado])
            pe = P['pe_' + lado]
            caixa("bota_lunar_" + lado, (pe.x, pe.y-0.04, 0.09), (0.125, 0.22, 0.11),
                  C['cinza'], pai=p['joelho_' + lado])
            tubo("bota_lunar_cano_" + lado, (pe.x, pe.y, 0.34), (pe.x, pe.y, 0.16),
                 0.112, 0.108, M['branco'], pai=p['joelho_' + lado])
        _cinto(M, p, C['laranja'], z=0.72, fivela=M['metal'])
        esfera("luz_capacete", (0.30, -0.18, 1.88), (0.045,)*3, C['amarelo'], pai=ca)
        caixa("estrela_peito", (-0.16, -0.29, 1.16), (0.045, 0.015, 0.045), C['amarelo'],
              rot=(0, 0, math.radians(45)), sub=1, pai=tr)
    elif arq == 'zumbi':
        # osso na mao, remendos por todo lado, parafuso no pescoco, sapato unico
        tubo("osso", (me.x+0.04, me.y-0.09, me.z+0.14), (me.x+0.12, me.y-0.09, me.z-0.20),
             0.036, 0.036, M['branco'], pai=p['cotovelo_esq'])
        for dx, dz in ((-0.02, 0.18), (0.07, 0.18), (0.06, -0.24), (0.15, -0.24)):
            esfera("osso_ponta", (me.x+dx, me.y-0.09, me.z+dz), (0.052,)*3,
                   M['branco'], pai=p['cotovelo_esq'])
        for (x, z, m, a) in ((-0.16, 1.02, C['amarelo'], 12), (0.15, 0.82, C['roxo'], -16),
                             (-0.05, 0.66, C['verde'], 24)):
            caixa("remendo_roupa", (x, -0.285, z), (0.085, 0.018, 0.085), m,
                  rot=(0, 0, math.radians(a)), sub=1, pai=tr)
            for i in range(3):
                tubo("remendo_costura", (x-0.07+i*0.07, -0.30, z+0.075),
                     (x-0.05+i*0.07, -0.30, z+0.045), 0.006, 0.006, M['preto'],
                     seg=6, pai=tr)
        for lado in ('esq', 'dir'):
            jo = P['joelho_' + lado]
            caixa("remendo_joelho_" + lado, (jo.x, jo.y-0.115, jo.z), (0.075, 0.02, 0.075),
                   C['bege'] if lado == 'esq' else C['roxo'],
                   rot=(0, 0, math.radians(14)), sub=1, pai=p['joelho_' + lado])
        for s in (-1, 1):
            disco("parafuso_pescoco", (s*0.24, 0, 1.34), 0.045, 0.09, M['metal'],
                  rot=(0, math.radians(90), 0), pai=tr)
        pe = P['pe_dir']
        _meia_alta(M, p, C['bege'])
        caixa("sapato_unico", (pe.x, pe.y-0.04, 0.085), (0.11, 0.20, 0.09),
              C['marrom'], pai=p['joelho_dir'])
        caixa("rasgo_manga", (-0.40, -0.08, 0.78), (0.07, 0.05, 0.09), M['pele'],
              pai=p['cotovelo_dir'])
    elif arq == 'rei':
        # cetro grande, manto longo com arminho, faixa diagonal, botas
        tubo("cetro", (me.x+0.07, me.y-0.06, me.z-0.24), (me.x+0.07, me.y-0.06, me.z+0.50),
             0.032, 0.032, M['ouro'], pai=p['cotovelo_esq'])
        esfera("cetro_joia", (me.x+0.07, me.y-0.06, me.z+0.62), (0.09, 0.08, 0.11),
               C['vermelho'], pai=p['cotovelo_esq'])
        torus("cetro_coroa", (me.x+0.07, me.y-0.06, me.z+0.52), 0.065, 0.022, M['ouro'],
              pai=p['cotovelo_esq'])
        _capa(tr, M['bone'], largura=0.42, z_topo=1.26, z_baixo=0.30, y=0.40, barra=M['branco'])
        for i in range(6):
            esfera("arminho_pinta", (-0.32+i*0.13, 0.47, 0.40), (0.022, 0.012, 0.030),
                   M['preto'], seg=10, aneis=8, pai=tr)
        caixa("faixa_rei", (0, -0.275, 0.98), (0.32, 0.02, 0.075), M['acento'],
              rot=(0, 0, math.radians(28)), sub=1, pai=tr)
        _cinto(M, p, M['ouro'], z=0.72, fivela=C['vermelho'])
        _botas(M, p, C['marrom'], altura=0.34, faixa=M['ouro'])
        for s in (-1, 1):
            esfera("ombreira_rei", (s*0.33, 0, 1.22), (0.12, 0.13, 0.09), M['ouro'], pai=tr)
    elif arq == 'coelho':
        # cenoura grande, monoculo, colete, relogio de bolso
        tubo("cenoura_mao", (me.x+0.02, me.y-0.04, me.z+0.12), (me.x+0.06, me.y-0.05, me.z-0.20),
             0.055, 0.008, C['laranja'], pai=p['cotovelo_esq'])
        for a in (-0.5, 0.0, 0.5):
            curva("cenoura_folha", [(me.x+0.02, me.y-0.04, me.z+0.13),
                                    (me.x+0.02+0.09*math.sin(a), me.y-0.04, me.z+0.28)],
                  [0.020, 0.008], C['verde'], pai=p['cotovelo_esq'])
        torus("monoculo", (0.135, -0.31, 1.65), 0.075, 0.011, M['ouro'],
              rot=(math.radians(90), 0, 0), pai=ca)
        curva("monoculo_corrente", [(0.20, -0.29, 1.60), (0.28, -0.18, 1.42), (0.24, -0.20, 1.24)],
              [0.007, 0.007, 0.007], M['ouro'], pai=ca)
        for s in (-1, 1):
            caixa("colete", (s*0.145, -0.265, 0.98), (0.135, 0.018, 0.23), C['roxo'],
                  rot=(0, 0, s*math.radians(6)), sub=1, pai=tr)
            esfera("colete_botao", (s*0.06, -0.30, 1.02), (0.022, 0.012, 0.022),
                   M['ouro'], pai=tr)
        disco("relogio_coelho", (-0.17, -0.29, 0.82), 0.055, 0.025, M['ouro'], pai=tr)
        disco("relogio_coelho_mostrador", (-0.17, -0.305, 0.82), 0.040, 0.010, M['branco'], pai=tr)
        _botas(M, p, M['preto'], altura=0.26)
    elif arq == 'dj':
        # vinil na mao, corrente com pingente, faixas neon, caixa de som nas costas
        disco("vinil_mao", (me.x+0.06, me.y-0.05, me.z+0.04), 0.17, 0.018, M['preto'],
              pai=p['cotovelo_esq'])
        disco("vinil_mao_centro", (me.x+0.06, me.y-0.065, me.z+0.04), 0.06, 0.020,
              C['rosa_choque'], pai=p['cotovelo_esq'])
        torus("corrente_dj", (0, -0.06, 1.26), 0.185, 0.020, M['ouro'],
              escala=(1, 0.85, 1), pai=tr)
        disco("pingente_dj", (0, -0.29, 1.10), 0.055, 0.022, M['ouro'], pai=tr)
        for lado in ('esq', 'dir'):
            s = 1 if lado == 'esq' else -1
            for t in (0.32, 0.60):
                pos = P['ombro_' + lado].lerp(P['cotovelo_' + lado], t)
                torus("faixa_neon_" + lado, pos, 0.108, 0.020,
                      C['ciano'] if t < 0.5 else C['rosa_choque'],
                      rot=(math.radians(58), 0, s*math.radians(-22)), pai=p['ombro_' + lado])
            jo = P['joelho_' + lado]
            caixa("bolso_cargo_" + lado, (jo.x+s*0.11, jo.y-0.02, jo.z+0.16),
                  (0.045, 0.09, 0.09), M['calca_d'], pai=p['perna_' + lado])
        caixa("caixa_som_costas", (0.06, 0.44, 0.98), (0.21, 0.09, 0.30), M['preto'], pai=tr)
        disco("alto_falante", (0.06, 0.50, 1.06), 0.11, 0.03, C['ciano'],
              rot=(math.radians(90), 0, 0), pai=tr)
        disco("alto_falante2", (0.06, 0.50, 0.80), 0.07, 0.03, C['rosa_choque'],
              rot=(math.radians(90), 0, 0), pai=tr)
        _botas(M, p, M['tenis'], altura=0.24, faixa=C['ciano'])
    elif arq == 'lili':
        # luvas ainda maiores com punho, faixa com nos, shorts, meia de luta
        for lado in ('esq', 'dir'):
            esfera("luva_grande_" + lado, P['mao_' + lado] + Vector((0, -0.01, -0.07)),
                   (0.14, 0.13, 0.15), M['acento'], pai=p['cotovelo_' + lado])
            a = P['cotovelo_' + lado].lerp(P['mao_' + lado], 0.58)
            b = P['cotovelo_' + lado].lerp(P['mao_' + lado], 0.80)
            tubo("luva_punho_" + lado, a, b, 0.098, 0.104, M['branco'],
                 pai=p['cotovelo_' + lado])
        for s in (-1, 1):
            curva("faixa_no", [(s*0.10, 0.24, 1.86), (s*0.24, 0.38, 1.66), (s*0.20, 0.42, 1.44)],
                  [0.040, 0.036, 0.022], M['bone'], pai=ca)
        caixa("top_luta", (0, -0.24, 1.10), (0.27, 0.07, 0.11), M['acento'], pai=tr)
        _bermuda(M, p, C['roxo'], barra=M['ouro'], larga=0.15)
        _meia_alta(M, p, M['branco'], faixa=C['vermelho'])
        torus("cinturao_grande", (0, 0, 0.70), 0.325, 0.055, M['ouro'],
              escala=(1, 0.79, 1), pai=tr)
        disco("cinturao_placa_grande", (0, -0.29, 0.70), 0.095, 0.035, M['ouro'], pai=tr)
        esfera("cinturao_joia", (0, -0.315, 0.70), (0.038, 0.018, 0.038), C['vermelho'], pai=tr)
    elif arq == 'vampiro':
        # capa enorme com forro vermelho, gola alta, morcego nas costas
        _capa(tr, M['bone_d'], largura=0.44, z_topo=1.30, z_baixo=0.26, y=0.42, barra=C['vermelho'])
        caixa("capa_forro", (0, 0.385, 0.78), (0.38, 0.02, 0.46), C['vermelho'], pai=tr)
        for s in (-1, 1):
            caixa("gola_alta", (s*0.24, 0.14, 1.48), (0.11, 0.035, 0.30), M['bone'],
                  rot=(math.radians(-16), 0, s*math.radians(-20)), pai=tr)
            caixa("asa_morcego", (s*0.20, 0.50, 1.12), (0.20, 0.02, 0.09), M['preto'],
                  rot=(0, 0, s*math.radians(24)), sub=1, pai=tr)
        esfera("morcego_corpo", (0, 0.50, 1.10), (0.07, 0.04, 0.09), M['preto'], pai=tr)
        for s in (-1, 1):
            tubo("morcego_orelha", (s*0.035, 0.50, 1.18), (s*0.05, 0.50, 1.28),
                 0.018, 0.005, M['preto'], seg=8, pai=tr)
        caixa("faixa_vampiro", (0, -0.275, 0.98), (0.30, 0.018, 0.07), C['vermelho'],
              rot=(0, 0, math.radians(-24)), sub=1, pai=tr)
        disco("medalhao_vampiro2", (0.10, -0.29, 1.10), 0.045, 0.022, M['ouro'], pai=tr)
        _botas(M, p, M['preto'], altura=0.36, faixa=C['vermelho'])
        for lado in ('esq', 'dir'):
            esfera("luva_branca_" + lado, P['mao_' + lado] + Vector((0, 0, -0.05)),
                   (0.082, 0.075, 0.09), M['branco'], pai=p['cotovelo_' + lado])
    elif arq == 'alien':
        # terceiro olho, propulsor nas costas, botas prateadas, cinto de luz
        esfera("terceiro_olho", (0, -0.30, 1.88), (0.045, 0.025, 0.06), M['preto'], pai=ca)
        esfera("terceiro_olho_brilho", (-0.015, -0.325, 1.91), (0.013,)*3, M['branco'],
               seg=10, aneis=8, pai=ca)
        caixa("propulsor_costas", (0.06, 0.44, 1.00), (0.20, 0.10, 0.30), M['metal'], pai=tr)
        for s in (-1, 1):
            tubo("propulsor_bocal", (0.06+s*0.11, 0.46, 0.88), (0.06+s*0.11, 0.46, 0.68),
                 0.055, 0.085, M['metal'], seg=16, pai=tr)
            esfera("propulsor_luz", (0.06+s*0.11, 0.46, 0.66), (0.055, 0.05, 0.04),
                   C['ciano'], pai=tr)
        _cinto(M, p, C['ciano'], z=0.72, fivela=C['amarelo'])
        for lado in ('esq', 'dir'):
            pe = P['pe_' + lado]
            caixa("bota_prata_" + lado, (pe.x, pe.y-0.04, 0.09), (0.115, 0.21, 0.10),
                  M['metal'], pai=p['joelho_' + lado])
            tubo("bota_prata_cano_" + lado, (pe.x, pe.y, 0.32), (pe.x, pe.y, 0.16),
                 0.105, 0.10, M['metal'], pai=p['joelho_' + lado])
            esfera("luva_alien_" + lado, P['mao_' + lado] + Vector((0, 0, -0.06)),
                   (0.085, 0.075, 0.105), M['pele'], pai=p['cotovelo_' + lado])
        disco("emblema_planeta", (0, -0.30, 0.86), 0.065, 0.025, C['verde'], pai=tr)
        torus("anel_planeta", (0, -0.31, 0.86), 0.095, 0.014, C['amarelo'],
              rot=(math.radians(75), 0, math.radians(-18)), pai=tr)
    elif arq == 'bombeira':
        # extintor na mao, mangueira enrolada nas costas, botas com faixa
        disco("extintor", (me.x+0.04, me.y-0.03, me.z-0.04), 0.075, 0.30, C['vermelho'],
              rot=(0, 0, 0), pai=p['cotovelo_esq'])
        disco("extintor_faixa", (me.x+0.04, me.y-0.03, me.z-0.04), 0.078, 0.09, M['branco'],
              rot=(0, 0, 0), pai=p['cotovelo_esq'])
        tubo("extintor_mangueira", (me.x+0.04, me.y-0.03, me.z+0.12),
             (me.x+0.14, me.y-0.10, me.z+0.20), 0.018, 0.014, M['preto'],
             pai=p['cotovelo_esq'])
        tubo("extintor_bico", (me.x+0.14, me.y-0.10, me.z+0.20),
             (me.x+0.20, me.y-0.13, me.z+0.16), 0.026, 0.038, M['preto'],
             pai=p['cotovelo_esq'])
        torus("mangueira_enrolada", (0.06, 0.46, 0.98), 0.20, 0.055, C['bege'],
              rot=(math.radians(90), 0, 0), pai=tr)
        torus("mangueira_enrolada2", (0.06, 0.47, 0.98), 0.125, 0.045, C['bege'],
              rot=(math.radians(90), 0, 0), pai=tr)
        disco("mangueira_bocal", (0.26, 0.46, 0.82), 0.045, 0.12, M['ouro'],
              rot=(math.radians(35), 0, 0), pai=tr)
        _botas(M, p, M['preto'], altura=0.38, faixa=C['amarelo'])
        _cinto(M, p, C['marrom'], z=0.70)
        for lado in ('esq', 'dir'):
            esfera("luva_bombeira_" + lado, P['mao_' + lado] + Vector((0, 0, -0.05)),
                   (0.09, 0.085, 0.10), C['amarelo'], pai=p['cotovelo_' + lado])
    elif arq == 'capivara_jogavel':
        # colete refletivo, apito no pescoco, lanterna, oculos de guarda
        for s in (-1, 1):
            caixa("colete_guarda", (s*0.16, -0.26, 0.98), (0.13, 0.035, 0.26),
                  C['amarelo'], pai=tr)
            caixa("colete_faixa_v", (s*0.16, -0.285, 0.98), (0.045, 0.015, 0.26),
                  C['cinza'], sub=1, pai=tr)
        caixa("colete_faixa_h", (0, -0.285, 0.84), (0.30, 0.015, 0.05), C['cinza'],
              sub=1, pai=tr)
        curva("cordao_apito_guarda", [(-0.10, -0.24, 1.26), (0, -0.32, 1.08), (0.10, -0.24, 1.26)],
              [0.011, 0.011, 0.011], C['vermelho'], pai=tr)
        caixa("apito_guarda", (0, -0.335, 1.03), (0.065, 0.03, 0.038), M['metal'],
              rot=(0, 0, math.radians(-8)), sub=1, pai=tr)
        disco("lanterna", (me.x+0.03, me.y-0.04, me.z-0.02), 0.05, 0.20, M['preto'],
              rot=(math.radians(18), 0, 0), pai=p['cotovelo_esq'])
        disco("lanterna_lente", (me.x+0.03, me.y-0.075, me.z+0.075), 0.062, 0.05,
              C['amarelo'], rot=(math.radians(18), 0, 0), pai=p['cotovelo_esq'])
        for s in (-1, 1):
            disco("oculos_guarda", (s*0.175, -0.345, 1.70), 0.068, 0.025, M['preto'], pai=ca)
        tubo("oculos_guarda_ponte", (-0.11, -0.35, 1.72), (0.11, -0.35, 1.72),
             0.012, 0.012, M['preto'], seg=8, pai=ca)
        _cinto(M, p, C['marrom'], z=0.68)
        caixa("radio_cinto", (-0.32, -0.06, 0.70), (0.045, 0.07, 0.11), M['preto'], pai=tr)
        tubo("radio_antena", (-0.32, -0.06, 0.76), (-0.34, -0.06, 0.94), 0.008, 0.006,
             M['preto'], seg=8, pai=tr)
        _botas(M, p, C['marrom'], altura=0.30)
    elif arq == 'papainoel':
        # sino na mao, oculos redondos, luvas vermelhas
        _sino(M, p['cotovelo_esq'], (me.x+0.10, me.y-0.08, me.z-0.10), 1.45)
        for s in (-1, 1):
            torus("oculos_noel", (s*0.118, -0.30, 1.60), 0.082, 0.010, M['ouro'],
                  rot=(math.radians(90), 0, 0), pai=ca)
        tubo("oculos_noel_ponte", (-0.04, -0.305, 1.63), (0.04, -0.305, 1.63),
             0.009, 0.009, M['ouro'], seg=8, pai=ca)
        for lado in ('esq', 'dir'):
            esfera("luva_noel_" + lado, P['mao_' + lado] + Vector((0, 0, -0.05)),
                   (0.095, 0.09, 0.105), C['vermelho'], pai=p['cotovelo_' + lado])
        esfera("saco_maior", (0.10, 0.44, 0.86), (0.38, 0.24, 0.42), M['moch'], pai=tr)
    elif arq == 'maquinista':
        # lampiao na mao direita, cinto de ferramentas, faixa no quepe
        caixa("lampiao", (md.x-0.03, md.y-0.04, md.z-0.10), (0.085, 0.085, 0.12),
              M['preto'], pai=p['cotovelo_dir'])
        caixa("lampiao_vidro", (md.x-0.03, md.y-0.04, md.z-0.10), (0.065, 0.065, 0.09),
              C['amarelo'], pai=p['cotovelo_dir'])
        torus("lampiao_alca", (md.x-0.03, md.y-0.04, md.z+0.06), 0.055, 0.012,
              M['metal'], rot=(math.radians(90), 0, 0), pai=p['cotovelo_dir'])
        _cinto(M, p, C['marrom'], z=0.66, r=0.33)
        caixa("bolsa_ferramentas", (-0.33, 0.02, 0.62), (0.06, 0.11, 0.13), C['marrom'], pai=tr)
        tubo("martelo_cabo", (-0.33, 0.02, 0.70), (-0.35, 0.02, 0.88), 0.018, 0.018,
             C['madeira'], pai=tr)
        caixa("martelo_cabeca", (-0.35, 0.02, 0.90), (0.07, 0.045, 0.045), M['metal'],
              sub=1, pai=tr)
    elif arq == 'lia':
        # bolsa carteiro transversal, faixa refletiva, relogio de pulso
        caixa("bolsa_carteiro", (-0.34, 0.10, 0.78), (0.07, 0.16, 0.20), C['marrom'], pai=tr)
        caixa("bolsa_tampa", (-0.36, 0.10, 0.90), (0.05, 0.17, 0.09), M['acento'], pai=tr)
        curva("bolsa_alca", [(-0.30, 0.02, 0.94), (-0.05, -0.28, 1.10), (0.24, -0.16, 1.24)],
              [0.024, 0.024, 0.024], C['marrom'], pai=tr)
        torus("faixa_refletiva_lia", (0, 0, 0.94), 0.318, 0.026, C['amarelo'],
              escala=(1, 0.79, 1), pai=tr)
        pos = P['cotovelo_dir'].lerp(P['mao_dir'], 0.55)
        torus("relogio_pulso", pos, 0.082, 0.020, M['ouro'],
              rot=(math.radians(55), 0, math.radians(20)), pai=p['cotovelo_dir'])
        _botas(M, p, C['marrom'], altura=0.28, faixa=M['ouro'])
    elif arq == 'elfo':
        # meias listradas, luvas, lenco listrado, sininho na mao direita
        for lado in ('esq', 'dir'):
            pe = P['pe_' + lado]
            for i, z in enumerate((0.32, 0.26, 0.20)):
                torus("meia_listrada_" + lado, (pe.x, pe.y, z), 0.096, 0.022,
                      M['branco'] if i % 2 == 0 else C['vermelho'],
                      pai=p['joelho_' + lado])
            esfera("luva_elfo_" + lado, P['mao_' + lado] + Vector((0, 0, -0.05)),
                   (0.082, 0.075, 0.09), C['verde'], pai=p['cotovelo_' + lado])
        torus("lenco_elfo", (0, 0, 1.30), 0.20, 0.050, C['vermelho'],
              escala=(1, 0.85, 1), pai=tr)
        caixa("lenco_elfo_ponta", (0.17, -0.20, 1.10), (0.055, 0.025, 0.13), C['vermelho'], pai=tr)
        caixa("lenco_elfo_listra", (0.17, -0.225, 1.06), (0.057, 0.012, 0.03), M['branco'],
              sub=1, pai=tr)
        _sino(M, p['cotovelo_dir'], (md.x-0.03, md.y-0.04, md.z-0.04), 1.0)
    elif arq == 'boneco_neve':
        # lenco maior listrado (nome sem prefixo cachecol p/ aparecer no render)
        torus("lenco_neve_grande", (0, 0, 1.34), 0.25, 0.075, C['vermelho'],
              escala=(1, 0.88, 1), pai=tr)
        caixa("lenco_neve_ponta", (0.20, -0.24, 1.04), (0.07, 0.03, 0.20), C['vermelho'], pai=tr)
        for z in (1.12, 0.98):
            caixa("lenco_neve_listra", (0.20, -0.27, z), (0.072, 0.012, 0.035), M['branco'],
                  sub=1, pai=tr)
        for s in (-1, 1):
            tubo("sobrancelha_carvao", (s*0.07, -0.325, 1.85), (s*0.19, -0.31, 1.87),
                 0.014, 0.014, M['preto'], seg=8, pai=ca)
    elif arq == 'rena':
        # arreio com sinos, manta xadrez nas costas, cauda curta
        torus("arreio", (0, 0, 1.02), 0.32, 0.038, C['vermelho'], escala=(1, 0.80, 1), pai=tr)
        for i in range(5):
            a = -0.8 + i*0.4
            esfera("sino_arreio", (0.30*math.sin(a), -0.26*math.cos(a), 0.98),
                   (0.040,)*3, M['ouro'], pai=tr)
        caixa("manta_costas", (0.06, 0.40, 0.96), (0.28, 0.06, 0.34), C['verde'], pai=tr)
        caixa("manta_listra", (0.06, 0.44, 0.96), (0.28, 0.02, 0.07), C['vermelho'],
              sub=1, pai=tr)
        caixa("manta_listra2", (0.06, 0.44, 0.96), (0.07, 0.02, 0.34), C['amarelo'],
              sub=1, pai=tr)
        esfera("cauda_rena", (0, 0.34, 0.68), (0.09, 0.09, 0.11), M['branco'], pai=tr)
        _meia_alta(M, p, C['marrom'])
    elif arq == 'ano_novo_2026':
        # balao dourado na mao direita, oculos de festa, confete nos ombros
        curva("balao_corda", [(md.x-0.02, md.y-0.03, md.z-0.02), (md.x-0.10, md.y-0.05, md.z+0.35),
                              (md.x-0.06, md.y-0.04, md.z+0.62)],
              [0.008, 0.008, 0.008], M['branco'], pai=p['cotovelo_dir'])
        esfera("balao", (md.x-0.06, md.y-0.04, md.z+0.92), (0.20, 0.18, 0.24),
               M['ouro'], pai=p['cotovelo_dir'])
        tubo("balao_no", (md.x-0.06, md.y-0.04, md.z+0.68), (md.x-0.06, md.y-0.04, md.z+0.62),
             0.030, 0.012, M['ouro'], seg=10, pai=p['cotovelo_dir'])
        for s in (-1, 1):
            esfera("oculos_festa", (s*0.118, -0.29, 1.62), (0.085, 0.03, 0.075),
                   C['rosa_choque'], pai=ca)
            esfera("oculos_festa_lente", (s*0.118, -0.315, 1.62), (0.055, 0.02, 0.048),
                   M['preto'], pai=ca)
            for i in range(4):
                esfera("confete_ombro", (s*(0.24+i*0.03), -0.10+i*0.05, 1.24),
                       (0.028, 0.02, 0.014),
                       [C['rosa_choque'], C['ciano'], C['amarelo'], C['verde']][i],
                       seg=10, aneis=8, pai=tr)
        tubo("oculos_festa_ponte", (-0.05, -0.30, 1.64), (0.05, -0.30, 1.64),
             0.012, 0.012, C['rosa_choque'], seg=8, pai=ca)
        _cinto(M, p, M['ouro'], z=0.72)
    elif arq == 'sereia':
        # saia de escamas (cauda), concha na mao, pulseiras de perola, nadadeira dupla
        _saia(tr, M['calca'], z_baixo=0.46, r_baixo=0.36, z_cima=0.86, r_cima=0.30)
        for i in range(8):
            a = -1.2 + i*0.34
            esfera("escama_saia", (0.36*math.sin(a), -0.30*math.cos(a), 0.56),
                   (0.05, 0.02, 0.04),
                   [C['ciano'], C['azul'], C['verde']][i % 3], seg=12, aneis=8, pai=tr)
        esfera("concha_mao", (me.x+0.03, me.y-0.05, me.z-0.02), (0.10, 0.05, 0.11),
               C['rosa'], pai=p['cotovelo_esq'])
        for i in range(3):
            tubo("concha_risco", (me.x-0.04+i*0.05, me.y-0.10, me.z+0.06),
                 (me.x-0.02+i*0.04, me.y-0.10, me.z-0.09), 0.009, 0.009,
                 C['rosa_choque'], seg=8, pai=p['cotovelo_esq'])
        for lado in ('esq', 'dir'):
            pos = P['cotovelo_' + lado].lerp(P['mao_' + lado], 0.62)
            s = 1 if lado == 'esq' else -1
            torus("pulseira_perola_" + lado, pos, 0.078, 0.022, M['branco'],
                  rot=(math.radians(55), 0, s*math.radians(-20)), pai=p['cotovelo_' + lado])
        caixa("nadadeira2", (0.30, 0.52, 0.16), (0.18, 0.025, 0.11), M['acento'],
              rot=(0, math.radians(20), math.radians(-16)), pai=tr)
    elif arq == 'cavaleiro':
        # tabardo com cruz, botas/luvas de metal, cinto de couro
        caixa("tabardo", (0, -0.27, 0.88), (0.20, 0.035, 0.34), M['branco'], pai=tr)
        caixa("tabardo_cruz_v", (0, -0.31, 0.92), (0.045, 0.015, 0.26), C['vermelho'],
              sub=1, pai=tr)
        caixa("tabardo_cruz_h", (0, -0.31, 1.00), (0.15, 0.015, 0.045), C['vermelho'],
              sub=1, pai=tr)
        _botas(M, p, M['metal'], altura=0.36, faixa=C['vermelho'])
        _cinto(M, p, C['couro'], z=0.68, r=0.32)
        for lado in ('esq', 'dir'):
            esfera("luva_metal_" + lado, P['mao_' + lado] + Vector((0, 0, -0.05)),
                   (0.09, 0.085, 0.10), M['metal'], pai=p['cotovelo_' + lado])
            jo = P['joelho_' + lado]
            esfera("joelheira_metal_" + lado, (jo.x, jo.y-0.11, jo.z), (0.09, 0.05, 0.09),
                   M['metal'], pai=p['joelho_' + lado])
    elif arq == 'bruxinha':
        # vestido rodado, livro de magia na mao direita, meia listrada
        _saia(tr, M['camisa'], z_baixo=0.40, r_baixo=0.44, z_cima=0.88, r_cima=0.30)
        torus("vestido_barra", (0, 0, 0.43), 0.43, 0.024, M['ouro'],
              escala=(1, 0.80, 1), pai=tr)
        caixa("livro_magia", (md.x-0.04, md.y-0.05, md.z-0.04), (0.13, 0.045, 0.17),
              C['roxo'], rot=(0, 0, math.radians(10)), pai=p['cotovelo_dir'])
        caixa("livro_paginas", (md.x-0.04, md.y-0.085, md.z-0.04), (0.115, 0.02, 0.15),
              M['branco'], rot=(0, 0, math.radians(10)), sub=1, pai=p['cotovelo_dir'])
        esfera("livro_estrela", (md.x-0.04, md.y-0.10, md.z-0.04), (0.045, 0.015, 0.045),
               M['ouro'], seg=10, aneis=8, pai=p['cotovelo_dir'])
        for lado in ('esq', 'dir'):
            pe = P['pe_' + lado]
            for i, z in enumerate((0.34, 0.27, 0.20)):
                torus("meia_bruxa_" + lado, (pe.x, pe.y, z), 0.096, 0.024,
                      C['roxo'] if i % 2 == 0 else M['branco'], pai=p['joelho_' + lado])
            curva("bota_ponta_" + lado, [(pe.x, pe.y-0.16, 0.07), (pe.x, pe.y-0.28, 0.10),
                                         (pe.x, pe.y-0.30, 0.17)],
                  [0.055, 0.042, 0.020], M['preto'], pai=p['joelho_' + lado])
    elif arq == 'heroi':
        # capa ainda maior, ombreiras, raios nas botas, punhos dourados
        _capa(tr, M['bone'], largura=0.44, z_topo=1.28, z_baixo=0.24, y=0.44, barra=M['bone_d'])
        for s in (-1, 1):
            esfera("ombreira_heroi", (s*0.34, 0, 1.23), (0.13, 0.14, 0.10), M['bone'], pai=tr)
            esfera("ombreira_raio", (s*0.42, -0.06, 1.23), (0.035, 0.03, 0.06), C['amarelo'], pai=tr)
        for lado in ('esq', 'dir'):
            a = P['cotovelo_' + lado].lerp(P['mao_' + lado], 0.40)
            b = P['cotovelo_' + lado].lerp(P['mao_' + lado], 0.52)
            tubo("punho_ouro_" + lado, a, b, 0.100, 0.098, M['ouro'], pai=p['cotovelo_' + lado])
            pe = P['pe_' + lado]
            s = 1 if lado == 'esq' else -1
            caixa("asa_bota_" + lado, (pe.x+s*0.12, pe.y+0.02, 0.30), (0.025, 0.10, 0.07),
                  C['amarelo'], rot=(0, 0, s*math.radians(-24)), sub=1, pai=p['joelho_' + lado])
    elif arq == 'panda':
        # cesta de bambu nas costas, lenco verde, sandalia
        caixa("cesta_bambu", (0.06, 0.44, 0.92), (0.24, 0.12, 0.30), C['bege'], pai=tr)
        for i, dx in enumerate((-0.12, 0.0, 0.12)):
            tubo("bambu_cesta", (0.06+dx, 0.46, 1.05), (0.06+dx*1.4, 0.48, 1.42),
                 0.032, 0.028, C['verde'], pai=tr)
            caixa("folha_cesta", (0.06+dx*1.4+0.07, 0.48, 1.44), (0.085, 0.012, 0.028),
                  C['verde'], rot=(0, 0, math.radians(-26)), sub=1, pai=tr)
        torus("lenco_panda", (0, 0, 1.30), 0.21, 0.048, C['verde'],
              escala=(1, 0.85, 1), pai=tr)
        caixa("lenco_panda_ponta", (-0.16, -0.22, 1.12), (0.055, 0.025, 0.12), C['verde'], pai=tr)
        for lado in ('esq', 'dir'):
            pe = P['pe_' + lado]
            caixa("sandalia_panda_" + lado, (pe.x, pe.y-0.04, 0.045), (0.11, 0.21, 0.045),
                  C['bege'], pai=p['joelho_' + lado])
    elif arq == 'farao':
        # saia plissada branca/ouro, ankh na mao direita, sandalia dourada
        _saia(tr, M['camisa'], z_baixo=0.50, r_baixo=0.40, z_cima=0.84, r_cima=0.31)
        for i in range(7):
            a = -1.1 + i*0.37
            tubo("saia_plissado", (0.30*math.sin(a), -0.24*math.cos(a), 0.82),
                 (0.39*math.sin(a), -0.31*math.cos(a), 0.52), 0.016, 0.016,
                 M['ouro'], seg=8, pai=tr)
        _cinto(M, p, M['ouro'], z=0.86, r=0.32, fivela=C['azul'])
        torus("ankh_anel", (md.x-0.03, md.y-0.05, md.z+0.16), 0.065, 0.020, M['ouro'],
              rot=(math.radians(90), 0, 0), pai=p['cotovelo_dir'])
        tubo("ankh_haste", (md.x-0.03, md.y-0.05, md.z+0.10), (md.x-0.03, md.y-0.05, md.z-0.16),
             0.020, 0.020, M['ouro'], pai=p['cotovelo_dir'])
        tubo("ankh_bracos", (md.x-0.12, md.y-0.05, md.z+0.02), (md.x+0.06, md.y-0.05, md.z+0.02),
             0.018, 0.018, M['ouro'], pai=p['cotovelo_dir'])
        for lado in ('esq', 'dir'):
            pe = P['pe_' + lado]
            caixa("sandalia_ouro_" + lado, (pe.x, pe.y-0.04, 0.045), (0.105, 0.20, 0.045),
                  M['ouro'], pai=p['joelho_' + lado])
            torus("tornozeleira_ouro_" + lado, (pe.x, pe.y, 0.20), 0.098, 0.020,
                  M['ouro'], pai=p['joelho_' + lado])


PERSONAGENS = [
 dict(arquivo="zeca", vestir=v_zeca, cores=dict(pele=(0.78,0.45,0.26),camisa=(0.15,0.76,0.09),calca=(0.06,0.18,0.40),bone=(0.92,0.09,0.08),mochila=(0.96,0.47,0.04),cabelo=(0.20,0.09,0.04),tenis=(0.92,0.10,0.09),acento=(0.98,0.80,0.10))),
 dict(arquivo="bia", vestir=v_bia, cores=dict(pele=(0.40,0.23,0.14),camisa=(0.98,0.55,0.10),calca=(0.55,0.20,0.75),bone=(0.10,0.85,0.75),mochila=(0.95,0.35,0.65),cabelo=(0.85,0.20,0.55),tenis=(0.20,0.90,0.50),acento=(0.10,0.85,0.75),iris=(0.78,0.48,0.12))),
 dict(arquivo="robo", vestir=v_robo, olhos='visor', cores=dict(pele=(0.80,0.83,0.87),camisa=(0.65,0.70,0.75),calca=(0.40,0.45,0.50),bone=(0.85,0.20,0.20),mochila=(0.30,0.85,0.40),cabelo=(0.25,0.30,0.35),tenis=(0.85,0.20,0.20),acento=(0.30,0.90,1.00))),
 dict(arquivo="nina", vestir=v_nina, cores=dict(pele=(0.94,0.73,0.56),camisa=(0.16,0.16,0.24),calca=(0.12,0.12,0.20),bone=(0.16,0.16,0.24),mochila=(0.85,0.12,0.15),cabelo=(0.08,0.06,0.10),tenis=(0.16,0.16,0.24),acento=(0.85,0.12,0.15),iris=(0.16,0.10,0.08))),
 dict(arquivo="rafa", vestir=v_rafa, cores=dict(pele=(0.84,0.57,0.38),camisa=(0.98,0.80,0.12),calca=(0.20,0.45,0.85),bone=(0.12,0.12,0.16),mochila=(0.20,0.80,0.85),cabelo=(0.48,0.28,0.12),tenis=(0.12,0.12,0.16),acento=(0.95,0.35,0.65),iris=(0.30,0.55,0.25))),
 dict(arquivo="capitao", vestir=v_capitao, cores=dict(pele=(0.93,0.68,0.52),camisa=(0.15,0.45,0.95),calca=(0.90,0.90,0.92),bone=(0.08,0.15,0.40),mochila=(0.90,0.25,0.30),cabelo=(0.45,0.25,0.10),tenis=(0.98,0.55,0.15),acento=(0.98,0.80,0.16),iris=(0.20,0.45,0.85))),
 dict(arquivo="luna", vestir=v_luna, cores=dict(pele=(0.50,0.30,0.18),camisa=(0.92,0.93,0.96),calca=(0.85,0.87,0.92),bone=(0.92,0.93,0.96),mochila=(0.95,0.47,0.04),cabelo=(0.12,0.07,0.05),tenis=(0.85,0.20,0.20),acento=(0.15,0.45,0.95))),
 dict(arquivo="zumbi", vestir=v_zumbi, cores=dict(pele=(0.55,0.72,0.45),camisa=(0.45,0.30,0.65),calca=(0.25,0.30,0.28),bone=(0.30,0.30,0.34),mochila=(0.55,0.40,0.20),cabelo=(0.15,0.35,0.20),tenis=(0.35,0.35,0.38),acento=(0.85,0.75,0.30),iris=(0.85,0.75,0.20))),
 dict(arquivo="rei", vestir=v_rei, cores=dict(pele=(0.78,0.50,0.32),camisa=(0.55,0.18,0.75),calca=(0.85,0.12,0.15),bone=(0.85,0.12,0.15),mochila=(0.98,0.80,0.16),cabelo=(0.16,0.09,0.05),tenis=(0.35,0.20,0.10),acento=(0.98,0.80,0.16))),
 dict(arquivo="coelho", vestir=v_coelho, olhos='especial', cores=dict(pele=(0.92,0.90,0.88),camisa=(0.14,0.14,0.20),calca=(0.14,0.14,0.20),bone=(0.92,0.90,0.88),mochila=(0.35,0.20,0.10),cabelo=(0.85,0.83,0.80),tenis=(0.10,0.10,0.12),acento=(0.85,0.12,0.15),iris=(0.85,0.25,0.35))),
 dict(arquivo="dj", vestir=v_dj, cores=dict(pele=(0.36,0.21,0.13),camisa=(0.12,0.12,0.30),calca=(0.16,0.16,0.24),bone=(0.12,0.12,0.16),mochila=(0.85,0.20,0.75),cabelo=(0.20,0.95,0.90),tenis=(0.20,0.95,0.90),acento=(0.95,0.35,0.85))),
 dict(arquivo="lili", vestir=v_lili, cores=dict(pele=(0.66,0.40,0.26),camisa=(0.85,0.12,0.20),calca=(0.95,0.95,0.96),bone=(0.85,0.12,0.20),mochila=(0.15,0.45,0.95),cabelo=(0.10,0.06,0.05),tenis=(0.85,0.12,0.20),acento=(0.85,0.12,0.20),iris=(0.15,0.60,0.35))),
 dict(arquivo="vampiro", vestir=v_vampiro, cores=dict(pele=(0.95,0.86,0.80),camisa=(0.20,0.12,0.30),calca=(0.12,0.10,0.16),bone=(0.45,0.08,0.14),mochila=(0.45,0.08,0.14),cabelo=(0.08,0.06,0.10),tenis=(0.10,0.08,0.12),acento=(0.85,0.08,0.18),iris=(0.85,0.10,0.15))),
 dict(arquivo="alien", vestir=v_alien, olhos='visor', cores=dict(pele=(0.45,0.85,0.45),camisa=(0.55,0.58,0.65),calca=(0.40,0.43,0.50),bone=(0.55,0.58,0.65),mochila=(0.30,0.90,1.00),cabelo=(0.45,0.85,0.45),tenis=(0.85,0.88,0.92),acento=(0.30,0.90,1.00))),
 dict(arquivo="bombeira", vestir=v_bombeira, cores=dict(pele=(0.94,0.70,0.54),camisa=(0.85,0.45,0.10),calca=(0.25,0.25,0.30),bone=(0.92,0.15,0.10),mochila=(0.85,0.75,0.55),cabelo=(0.72,0.30,0.10),tenis=(0.15,0.15,0.18),acento=(0.98,0.85,0.20),iris=(0.15,0.55,0.65))),
 dict(arquivo="capivara_jogavel", vestir=v_capivara, olhos='especial', cores=dict(pele=(0.62,0.42,0.26),camisa=(0.98,0.80,0.10),calca=(0.15,0.35,0.65),bone=(0.12,0.35,0.90),mochila=(0.20,0.70,0.35),cabelo=(0.62,0.42,0.26),tenis=(0.35,0.22,0.12),acento=(0.98,0.85,0.20))),
 dict(arquivo="papainoel", vestir=v_papainoel, cores=dict(pele=(0.96,0.72,0.58),camisa=(0.82,0.10,0.12),calca=(0.82,0.10,0.12),bone=(0.82,0.10,0.12),mochila=(0.12,0.55,0.25),cabelo=(0.96,0.96,0.98),tenis=(0.08,0.08,0.10),acento=(0.98,0.76,0.16),iris=(0.25,0.50,0.90))),
 dict(arquivo="maquinista", vestir=v_maquinista, cores=dict(pele=(0.90,0.64,0.48),camisa=(0.78,0.16,0.14),calca=(0.18,0.34,0.62),bone=(0.16,0.32,0.62),mochila=(0.45,0.28,0.16),cabelo=(0.68,0.66,0.62),tenis=(0.38,0.23,0.13),acento=(0.98,0.76,0.16),iris=(0.35,0.20,0.10))),
 dict(arquivo="elfo", vestir=v_elfo, cores=dict(pele=(0.96,0.72,0.56),camisa=(0.10,0.62,0.30),calca=(0.85,0.15,0.20),bone=(0.10,0.62,0.30),mochila=(0.85,0.15,0.20),cabelo=(0.85,0.55,0.20),tenis=(0.10,0.55,0.28),acento=(0.98,0.80,0.16),iris=(0.20,0.60,0.35))),
 dict(arquivo="boneco_neve", vestir=v_boneco_neve, olhos='especial', cores=dict(pele=(0.96,0.97,1.00),camisa=(0.94,0.96,1.00),calca=(0.88,0.92,1.00),bone=(0.12,0.12,0.20),mochila=(0.85,0.15,0.20),cabelo=(0.96,0.97,1.00),tenis=(0.85,0.15,0.20),acento=(0.85,0.15,0.20))),
 dict(arquivo="rena", vestir=v_rena, olhos='especial', cores=dict(pele=(0.62,0.42,0.26),camisa=(0.10,0.55,0.30),calca=(0.55,0.36,0.20),bone=(0.85,0.12,0.18),mochila=(0.98,0.80,0.16),cabelo=(0.55,0.36,0.20),tenis=(0.22,0.14,0.10),acento=(0.85,0.12,0.18))),
 dict(arquivo="ano_novo_2026", vestir=v_ano_novo, cores=dict(pele=(0.72,0.46,0.30),camisa=(0.10,0.10,0.28),calca=(0.95,0.95,0.96),bone=(0.55,0.20,0.85),mochila=(0.85,0.20,0.55),cabelo=(0.16,0.09,0.05),tenis=(0.98,0.80,0.16),acento=(0.98,0.80,0.16),iris=(0.35,0.20,0.10))),
 dict(arquivo="sereia", vestir=v_sereia, cores=dict(pele=(0.55,0.34,0.22),camisa=(0.10,0.75,0.75),calca=(0.10,0.65,0.70),bone=(0.98,0.55,0.20),mochila=(0.95,0.45,0.65),cabelo=(0.85,0.25,0.35),tenis=(0.15,0.85,0.80),acento=(0.98,0.80,0.16),iris=(0.10,0.55,0.60))),
 dict(arquivo="cavaleiro", vestir=v_cavaleiro, cores=dict(pele=(0.88,0.62,0.44),camisa=(0.62,0.66,0.72),calca=(0.45,0.48,0.55),bone=(0.72,0.76,0.82),mochila=(0.85,0.15,0.20),cabelo=(0.30,0.18,0.08),tenis=(0.40,0.43,0.50),acento=(0.85,0.15,0.20),iris=(0.25,0.40,0.75))),
 dict(arquivo="bruxinha", vestir=v_bruxinha, cores=dict(pele=(0.94,0.70,0.54),camisa=(0.38,0.18,0.62),calca=(0.20,0.12,0.35),bone=(0.30,0.14,0.50),mochila=(0.95,0.55,0.15),cabelo=(0.55,0.25,0.75),tenis=(0.15,0.10,0.25),acento=(0.98,0.80,0.16),iris=(0.45,0.25,0.75))),
 dict(arquivo="heroi", vestir=v_heroi, cores=dict(pele=(0.78,0.50,0.32),camisa=(0.12,0.35,0.90),calca=(0.85,0.15,0.20),bone=(0.85,0.15,0.20),mochila=(0.98,0.80,0.16),cabelo=(0.12,0.07,0.05),tenis=(0.85,0.15,0.20),acento=(0.98,0.80,0.16),iris=(0.20,0.35,0.75))),
 dict(arquivo="panda", vestir=v_panda, olhos='especial', cores=dict(pele=(0.97,0.96,0.94),camisa=(0.15,0.15,0.20),calca=(0.15,0.15,0.20),bone=(0.35,0.78,0.38),mochila=(0.35,0.78,0.38),cabelo=(0.10,0.10,0.12),tenis=(0.15,0.15,0.20),acento=(0.35,0.78,0.38))),
 dict(arquivo="farao", vestir=v_farao, cores=dict(pele=(0.72,0.46,0.28),camisa=(0.96,0.92,0.85),calca=(0.15,0.35,0.85),bone=(0.15,0.35,0.85),mochila=(0.98,0.80,0.16),cabelo=(0.10,0.06,0.05),tenis=(0.98,0.80,0.16),acento=(0.98,0.80,0.16),iris=(0.25,0.15,0.08))),
 dict(arquivo="lia", vestir=v_lia, cores=dict(pele=(0.42,0.25,0.16),camisa=(0.05,0.42,0.45),calca=(0.42,0.26,0.16),bone=(0.05,0.42,0.45),mochila=(0.78,0.50,0.16),cabelo=(0.10,0.06,0.05),tenis=(0.98,0.80,0.10),acento=(0.98,0.76,0.16),iris=(0.20,0.10,0.06))),
]

if __name__ == "__main__":
    alvos = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    for cfg in PERSONAGENS:
        if alvos and cfg['arquivo'] not in alvos: continue
        construir(cfg)
        cena_render(os.path.join(REN, cfg['arquivo']+".png"))
        exportar(cfg)
    print("FIM29")
