# ZIM RUNNER - 16 personagens originais sobre base CC0 (Boy Base Body Mesh, Mint).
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
def esfera(nome, loc, escala, material, seg=28, aneis=20, pai=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=aneis, location=loc)
    o = bpy.context.active_object; o.name = nome; o.scale = escala
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def caixa(nome, loc, escala, material, rot=(0,0,0), sub=2, pai=None):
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
def tubo(nome, a, b, r1, r2, material, seg=28, pai=None):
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
        tubo(nome, pontos[i], pontos[i+1], raios[i], raios[i+1], material, seg=20, pai=pai)
        esfera(nome+"_j", pontos[i+1], (raios[i+1],)*3, material, seg=20, aneis=14, pai=pai)
def torus(nome, loc, maior, menor, material, rot=(0,0,0), escala=(1,1,1), pai=None):
    bpy.ops.mesh.primitive_torus_add(major_segments=32, minor_segments=10,
        major_radius=maior, minor_radius=menor, location=loc)
    o = bpy.context.active_object; o.name = nome; o.rotation_euler = rot; o.scale = escala
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    for p in o.data.polygons: p.use_smooth = True
    if pai: parentar(o, pai)
    return o
def lathe(nome, perfil, material, seg=40, escala_y=0.78, pai=None, centro=(0,0)):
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
    bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=raio, depth=esp, location=loc, rotation=rot)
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

def construir(cfg):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear()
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

    # rosto expressivo
    if cfg.get('olhos') != 'visor':
        for s in (-1,1):
            esfera("olho_branco", (s*0.115,-0.252,1.585), (0.056,0.034,0.070), branco, pai=cabeca)
            esfera("iris", (s*0.115,-0.280,1.588), (0.041,0.019,0.054), iris, pai=cabeca)
            esfera("pupila", (s*0.115,-0.294,1.592), (0.021,0.010,0.029), preto, pai=cabeca)
            esfera("brilho", (s*0.099,-0.302,1.622), (0.011,0.006,0.011), branco, seg=16, aneis=12, pai=cabeca)
            caixa("sobrancelha", (s*0.12,-0.258,1.702), (0.076,0.018,0.020), cabelo, rot=(0,0,s*math.radians(-9)), pai=cabeca)
            esfera("bochecha", (s*0.19,-0.208,1.468), (0.056,0.026,0.041), blush, pai=cabeca)
        esfera("nariz", (0,-0.285,1.520), (0.030,0.026,0.034), pele, pai=cabeca)
        esfera("boca_fundo", (0,-0.256,1.420), (0.094,0.030,0.052), boca_m, pai=cabeca)
        caixa("dentes", (0,-0.284,1.446), (0.066,0.011,0.017), branco, sub=1, pai=cabeca)
        esfera("lingua", (0,-0.280,1.396), (0.050,0.017,0.022), lingua, pai=cabeca)

    # cabelo + chapeu + extras por personagem
    cfg['vestir'](M, pivos, cfg)
    # gorro/cachecol de Natal (o jogo liga/desliga)
    gorro = esfera("gorro_mesh", (0,0.03,1.86), (0.30,0.29,0.24), mat("gorro",(0.85,0.10,0.12),0.5), pai=cabeca)
    torus("gorro_borda", (0,0,1.76), 0.29, 0.055, branco, escala=(1,0.92,1), pai=cabeca)
    esfera("gorro_pompom", (0.16,0.10,2.06), (0.075,)*3, branco, pai=cabeca)
    torus("cachecol_mesh", (0,0,1.30), 0.20, 0.062, mat("cachecol",(0.85,0.10,0.12),0.55), escala=(1,0.85,1), pai=tronco)
    caixa("cachecol_ponta", (0.16,-0.20,1.12), (0.055,0.025,0.11), mat("cachecol",(0.85,0.10,0.12),0.55), pai=tronco)

    for o in bpy.data.objects:
        if o.name.startswith(('gorro','cachecol')): o.hide_render = True
    # decimate leve nas partes da base (visual preservado, arquivo leve)
    for o in list(bpy.data.objects):
        if o.type=='MESH' and o.name.endswith('_mesh') and len(o.data.polygons) > 3800:
            mod = o.modifiers.new("leve", 'DECIMATE'); mod.ratio = 3800.0/len(o.data.polygons)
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
    o = esfera("cabelo_massa", (0,0.06,topo), escala, M['cabelo'], seg=40, aneis=28, pai=cabeca)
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
    o = esfera("bone_mesh", (0,0.045,1.85), (0.335,0.325,0.245), M['bone'], seg=40, aneis=28, pai=cabeca)
    bm = bmesh.new(); bm.from_mesh(o.data)
    rem = [f for f in bm.faces if (o.matrix_world @ f.calc_center_median()).z < 1.80]
    bmesh.ops.delete(bm, geom=rem, context='FACES_ONLY'); bm.to_mesh(o.data); bm.free()
    sol = o.modifiers.new("espessura",'SOLIDIFY'); sol.thickness = 0.016
    bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier=sol.name)
    caixa("bone_aba", (0,0.41,1.80), (0.20,0.17,0.018), M['bone'], rot=(math.radians(14),0,0), pai=cabeca)
    caixa("bone_tira", (0,-0.285,1.845), (0.13,0.020,0.032), M['bone_d'], sub=1, pai=cabeca)
    for i in range(5):
        esfera("bone_furo", (-0.08+i*0.04,-0.308,1.845), (0.009,0.006,0.009), M['preto'], seg=12, aneis=8, pai=cabeca)
    esfera("bone_botao", (0,0.045,2.09), (0.035,0.035,0.022), M['bone_d'], pai=cabeca)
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
    cabelo_massa(M,p['cabeca'],topo=1.70)
    for s in (-1,1):  # maria-chiquinha grafiteira
        curva("chiquinha",[(s*0.26,0.02,1.86),(s*0.42,0.06,1.72),(s*0.44,0.08,1.50)],[0.085,0.075,0.045],M['cabelo'],pai=p['cabeca'])
        esfera("xuxinha",(s*0.27,0.02,1.87),(0.045,)*3,M['acento'],pai=p['cabeca'])
    mechas_onduladas(M,p['cabeca'])
    bone_virado(M,p['cabeca'])
    detalhes_moletom(M,p['tronco'],logo=False)
    caixa("spray",(0.30,0.30,0.86),(0.05,0.05,0.11),M['acento'],pai=p['tronco'])
    disco("spray_tampa",(0.30,0.30,0.99),0.045,0.05,M['metal'],rot=(0,0,0),pai=p['tronco'])
def v_robo(M,p,cfg):
    caixa("bone_mesh",(0,0,1.66),(0.30,0.27,0.30),M['bone'],pai=p['cabeca'])  # cabeca lata
    caixa("visor",(0,-0.27,1.62),(0.21,0.03,0.085),M['preto'],pai=p['cabeca'])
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
    cabelo_massa(M,p['cabeca'],topo=1.72)
    curva("rabo_ninja",[(0,0.28,1.88),(0.10,0.44,1.66),(0.06,0.46,1.40)],[0.07,0.06,0.03],M['cabelo'],pai=p['cabeca'])
    caixa("bone_mesh",(0,-0.19,1.42),(0.26,0.12,0.10),M['bone'],pai=p['cabeca'])  # mascara
    caixa("faixa",(0,-0.24,1.80),(0.30,0.10,0.055),M['acento'],pai=p['cabeca'])
    for s in (-1,1):
        curva("faixa_ponta",[(s*0.28,0.10,1.80),(s*0.42,0.30,1.66),(s*0.40,0.36,1.48)],[0.035,0.03,0.018],M['acento'],pai=p['cabeca'])
    torus("cinto",(0,0,0.68),0.30,0.035,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
    caixa("katana_cabo",(0.24,0.34,1.24),(0.025,0.025,0.14),M['preto'],rot=(0,math.radians(35),0),pai=p['tronco'])
def v_rafa(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66,escala=(0.33,0.31,0.30))
    for i,x in enumerate([-0.18,-0.06,0.06,0.18]):  # topete skatista
        curva("topete",[(x,-0.14,1.88),(x*1.2,-0.24,1.98),(x*1.35,-0.20,2.06)],[0.05,0.042,0.018],M['cabelo_l'] if i%2 else M['cabelo'],pai=p['cabeca'])
    bone_virado(M,p['cabeca']); detalhes_moletom(M,p['tronco'],logo=False)
    caixa("skate",(0.10,0.40,0.92),(0.11,0.035,0.42),M['acento'],rot=(0,math.radians(12),0),pai=p['tronco'])
    for dz in (-0.28,0.28):
        disco("roda_skate",(0.10,0.445,0.92+dz),0.045,0.04,M['branco'],rot=(0,math.radians(90),0),pai=p['tronco'])
def v_capitao(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66)
    disco("bone_mesh",(0,0,1.90),0.30,0.10,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    caixa("bone_aba_frente",(0,-0.32,1.86),(0.20,0.13,0.018),M['bone_d'],pai=p['cabeca'])
    disco("ancora",(0,-0.27,1.92),0.055,0.02,M['ouro'],pai=p['cabeca'])
    curva("barba",[( -0.16,-0.20,1.44),(0,-0.27,1.34),(0.16,-0.20,1.44)],[0.07,0.085,0.07],M['cabelo'],pai=p['cabeca'])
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
    cabelo_massa(M,p['cabeca'],topo=1.70,escala=(0.32,0.30,0.30))
    caixa("mochila_oxigenio",(0,0.34,0.98),(0.26,0.14,0.34),M['branco'],pai=p['tronco'])
    for s in (-1,1):
        disco("tanque",(s*0.13,0.47,1.0),0.085,0.42,M['metal'],rot=(0,0,0),pai=p['tronco'])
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
    esfera("olho_caido",(0.115,-0.27,1.56),(0.045,0.02,0.045),M['branco'],pai=p['cabeca'])
def v_rei(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.64)
    disco("bone_mesh",(0,0,1.94),0.27,0.13,M['ouro'],rot=(0,0,0),pai=p['cabeca'])
    for i in range(8):
        a=2*math.pi*i/8
        tubo("coroa_ponta",(0.24*math.cos(a),0.24*math.sin(a),1.98),(0.27*math.cos(a),0.27*math.sin(a),2.16),0.045,0.012,M['ouro'],pai=p['cabeca'])
        esfera("coroa_joia",(0.265*math.cos(a),0.265*math.sin(a),2.02),(0.028,)*3,mat("joia",(0.9,0.15,0.3) if i%2 else (0.2,0.5,1.0),0.2),pai=p['cabeca'])
    caixa("capa",(0,0.34,0.92),(0.34,0.05,0.44),M['bone'],pai=p['tronco'])
    torus("gola_fofa",(0,0,1.26),0.24,0.075,M['branco'],escala=(1,0.85,1),pai=p['tronco'])
    disco("medalhao",(0,-0.29,1.06),0.07,0.025,M['ouro'],pai=p['tronco'])
def v_coelho(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.64,escala=(0.33,0.30,0.29))
    for s in (-1,1):
        caixa("bone_mesh" if s<0 else "orelha_coelho",(s*0.14,0.02,2.18),(0.075,0.035,0.34),M['pele'],rot=(0,s*math.radians(8),0),pai=p['cabeca'])
        caixa("orelha_dentro",(s*0.14,-0.025,2.18),(0.042,0.016,0.26),mat("rosa",(0.96,0.62,0.70),0.5),rot=(0,s*math.radians(8),0),pai=p['cabeca'])
    caixa("dentes_coelho",(0,-0.30,1.36),(0.035,0.012,0.05),M['branco'],sub=1,pai=p['cabeca'])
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
        disco("fone",(s*0.34,0,1.60),0.11,0.07,M['bone'],rot=(0,math.radians(90),0),pai=p['cabeca'])
        disco("fone_luz",(s*0.385,0,1.60),0.07,0.02,M['acento'],rot=(0,math.radians(90),0),pai=p['cabeca'])
    caixa("oculos_dj",(0,-0.28,1.60),(0.24,0.025,0.065),M['preto'],pai=p['cabeca'])
    disco("disco_vinil",(0,-0.29,0.94),0.11,0.02,M['preto'],pai=p['tronco'])
    disco("disco_centro",(0,-0.305,0.94),0.04,0.022,M['acento'],pai=p['tronco'])
def v_lili(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.70)
    curva("rabo_lutadora",[(0,0.26,1.86),(0.14,0.42,1.62),(0.10,0.44,1.36)],[0.085,0.07,0.04],M['cabelo'],pai=p['cabeca'])
    caixa("bone_mesh",(0,-0.22,1.80),(0.29,0.09,0.06),M['bone'],pai=p['cabeca'])
    for lado in ('esq','dir'):
        esfera("luva_"+lado,P['mao_'+lado]+Vector((0,0,-0.06)),(0.105,0.105,0.115),M['acento'],pai=p['cotovelo_'+lado])
    torus("cinturao",(0,0,0.68),0.30,0.045,M['ouro'],escala=(1,0.78,1),pai=p['tronco'])
    disco("cinturao_placa",(0,-0.27,0.68),0.075,0.03,M['ouro'],pai=p['tronco'])
def v_vampiro(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.72,escala=(0.34,0.31,0.32))
    caixa("bone_mesh",(0,-0.24,1.84),(0.10,0.06,0.10),M['cabelo'],rot=(0,0,math.radians(45)),pai=p['cabeca'])  # bico viuva
    for s in (-1,1):
        tubo("presa",(s*0.05,-0.30,1.44),(s*0.05,-0.305,1.36),0.016,0.004,M['branco'],seg=10,pai=p['cabeca'])
        caixa("gola_vampiro",(s*0.26,0.16,1.34),(0.10,0.04,0.24),M['bone'],rot=(math.radians(-20),0,s*math.radians(-24)),pai=p['tronco'])
    caixa("capa_vampiro",(0,0.35,0.90),(0.36,0.045,0.46),M['bone_d'],pai=p['tronco'])
    disco("medalhao_vampiro",(0,-0.29,1.08),0.06,0.025,mat("rubi",(0.85,0.08,0.18),0.2),pai=p['tronco'])
def v_alien(M,p,cfg):
    esfera("cabeca_alien",(0,0,1.66),(0.36,0.33,0.36),M['pele'],pai=p['cabeca'])
    for s in (-1,1):
        esfera("olho_alien",(s*0.14,-0.27,1.62),(0.085,0.035,0.115),M['preto'],pai=p['cabeca'])
        esfera("brilho_alien",(s*0.11,-0.305,1.68),(0.02,0.01,0.02),M['branco'],pai=p['cabeca'])
        curva("antena_alien",[(s*0.16,0,1.96),(s*0.26,0,2.16)],[0.018,0.014],M['pele'],pai=p['cabeca'])
        esfera("antena_ponta",(s*0.27,0,2.19),(0.045,)*3,M['acento'],pai=p['cabeca'])
    caixa("bone_mesh",(0,0,1.30),(0.20,0.16,0.05),M['bone'],pai=p['tronco'])  # gola traje
    disco("emblema_alien",(0,-0.30,1.02),0.075,0.025,M['acento'],pai=p['tronco'])
def v_bombeira(M,p,cfg):
    cabelo_massa(M,p['cabeca'],topo=1.66)
    curva("rabo_bombeira",[(0.1,0.26,1.80),(0.24,0.40,1.58),(0.20,0.42,1.34)],[0.075,0.06,0.035],M['cabelo'],pai=p['cabeca'])
    esfera("bone_mesh",(0,0,1.84),(0.36,0.35,0.24),M['bone'],pai=p['cabeca'])
    disco("bone_aba_redonda",(0,0,1.78),0.42,0.035,M['bone'],rot=(0,0,0),pai=p['cabeca'])
    disco("distintivo",(0,-0.33,1.86),0.07,0.025,M['ouro'],pai=p['cabeca'])
    for z in (1.08,0.86):
        torus("faixa_refletiva",(0,0,z),0.315,0.028,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
    tubo("mangueira",(0.30,0.28,1.05),(0.34,0.30,0.72),0.045,0.045,mat("mangueira",(0.85,0.75,0.55),0.6),pai=p['tronco'])
def v_capivara(M,p,cfg):
    # capivara jogavel: focinho, orelhas, chapeu de guarda, colete
    caixa("focinho",(0,-0.30,1.46),(0.17,0.13,0.13),mat("focinho",(0.72,0.52,0.34),0.55),pai=p['cabeca'])
    for s in (-1,1):
        esfera("narina",(s*0.065,-0.425,1.50),(0.028,0.016,0.028),M['preto'],pai=p['cabeca'])
        esfera("orelha_capivara",(s*0.24,0.02,1.90),(0.075,0.05,0.075),M['pele'],pai=p['cabeca'])
        esfera("orelha_dentro_c",(s*0.24,-0.03,1.90),(0.045,0.025,0.045),mat("rosa",(0.96,0.62,0.70),0.5),pai=p['cabeca'])
        for i in range(3):
            tubo("bigode",(s*0.14,-0.40,1.46-i*0.035),(s*0.34,-0.44,1.44-i*0.04),0.005,0.003,M['preto'],seg=6,pai=p['cabeca'])
    caixa("dentinhos",(0,-0.42,1.34),(0.045,0.014,0.055),M['branco'],sub=1,pai=p['cabeca'])
    esfera("bone_mesh",(0,0.02,1.86),(0.34,0.33,0.20),M['bone'],pai=p['cabeca'])
    caixa("bone_aba_guarda",(0,-0.36,1.80),(0.20,0.14,0.018),M['bone_d'],pai=p['cabeca'])
    disco("distintivo_guarda",(0,-0.31,1.90),0.055,0.02,M['ouro'],pai=p['cabeca'])
    torus("colete_faixa",(0,0,0.94),0.32,0.04,M['acento'],escala=(1,0.78,1),pai=p['tronco'])
    curva("rabo_capivara",[(0,0.28,0.66),(0.08,0.44,0.52)],[0.05,0.03],M['pele'],pai=p['tronco'])

PERSONAGENS = [
 dict(arquivo="zeca", vestir=v_zeca, cores=dict(pele=(0.78,0.45,0.26),camisa=(0.15,0.76,0.09),calca=(0.06,0.18,0.40),bone=(0.92,0.09,0.08),mochila=(0.96,0.47,0.04),cabelo=(0.20,0.09,0.04),tenis=(0.92,0.10,0.09),acento=(0.98,0.80,0.10))),
 dict(arquivo="bia", vestir=v_bia, cores=dict(pele=(0.55,0.33,0.20),camisa=(0.98,0.55,0.10),calca=(0.55,0.20,0.75),bone=(0.10,0.85,0.75),mochila=(0.95,0.35,0.65),cabelo=(0.85,0.20,0.55),tenis=(0.20,0.90,0.50),acento=(0.10,0.85,0.75))),
 dict(arquivo="robo", vestir=v_robo, olhos='visor', cores=dict(pele=(0.80,0.83,0.87),camisa=(0.65,0.70,0.75),calca=(0.40,0.45,0.50),bone=(0.85,0.20,0.20),mochila=(0.30,0.85,0.40),cabelo=(0.25,0.30,0.35),tenis=(0.85,0.20,0.20),acento=(0.30,0.90,1.00))),
 dict(arquivo="nina", vestir=v_nina, cores=dict(pele=(0.88,0.62,0.44),camisa=(0.16,0.16,0.24),calca=(0.12,0.12,0.20),bone=(0.16,0.16,0.24),mochila=(0.85,0.12,0.15),cabelo=(0.08,0.06,0.10),tenis=(0.16,0.16,0.24),acento=(0.85,0.12,0.15))),
 dict(arquivo="rafa", vestir=v_rafa, cores=dict(pele=(0.72,0.46,0.30),camisa=(0.98,0.80,0.12),calca=(0.20,0.45,0.85),bone=(0.12,0.12,0.16),mochila=(0.20,0.80,0.85),cabelo=(0.30,0.16,0.07),tenis=(0.12,0.12,0.16),acento=(0.95,0.35,0.65))),
 dict(arquivo="capitao", vestir=v_capitao, cores=dict(pele=(0.88,0.65,0.48),camisa=(0.15,0.45,0.95),calca=(0.90,0.90,0.92),bone=(0.08,0.15,0.40),mochila=(0.90,0.25,0.30),cabelo=(0.45,0.25,0.10),tenis=(0.98,0.55,0.15),acento=(0.98,0.80,0.16))),
 dict(arquivo="luna", vestir=v_luna, cores=dict(pele=(0.62,0.38,0.24),camisa=(0.92,0.93,0.96),calca=(0.85,0.87,0.92),bone=(0.92,0.93,0.96),mochila=(0.95,0.47,0.04),cabelo=(0.12,0.07,0.05),tenis=(0.85,0.20,0.20),acento=(0.15,0.45,0.95))),
 dict(arquivo="zumbi", vestir=v_zumbi, cores=dict(pele=(0.55,0.72,0.45),camisa=(0.45,0.30,0.65),calca=(0.25,0.30,0.28),bone=(0.30,0.30,0.34),mochila=(0.55,0.40,0.20),cabelo=(0.15,0.35,0.20),tenis=(0.35,0.35,0.38),acento=(0.85,0.75,0.30),iris=(0.85,0.75,0.20))),
 dict(arquivo="rei", vestir=v_rei, cores=dict(pele=(0.78,0.50,0.32),camisa=(0.55,0.18,0.75),calca=(0.85,0.12,0.15),bone=(0.85,0.12,0.15),mochila=(0.98,0.80,0.16),cabelo=(0.16,0.09,0.05),tenis=(0.35,0.20,0.10),acento=(0.98,0.80,0.16))),
 dict(arquivo="coelho", vestir=v_coelho, cores=dict(pele=(0.92,0.90,0.88),camisa=(0.14,0.14,0.20),calca=(0.14,0.14,0.20),bone=(0.92,0.90,0.88),mochila=(0.35,0.20,0.10),cabelo=(0.85,0.83,0.80),tenis=(0.10,0.10,0.12),acento=(0.85,0.12,0.15),iris=(0.85,0.25,0.35))),
 dict(arquivo="dj", vestir=v_dj, cores=dict(pele=(0.45,0.28,0.18),camisa=(0.12,0.12,0.30),calca=(0.16,0.16,0.24),bone=(0.12,0.12,0.16),mochila=(0.85,0.20,0.75),cabelo=(0.20,0.95,0.90),tenis=(0.20,0.95,0.90),acento=(0.95,0.35,0.85))),
 dict(arquivo="lili", vestir=v_lili, cores=dict(pele=(0.66,0.40,0.26),camisa=(0.85,0.12,0.20),calca=(0.95,0.95,0.96),bone=(0.85,0.12,0.20),mochila=(0.15,0.45,0.95),cabelo=(0.10,0.06,0.05),tenis=(0.85,0.12,0.20),acento=(0.85,0.12,0.20))),
 dict(arquivo="vampiro", vestir=v_vampiro, cores=dict(pele=(0.92,0.80,0.72),camisa=(0.20,0.12,0.30),calca=(0.12,0.10,0.16),bone=(0.45,0.08,0.14),mochila=(0.45,0.08,0.14),cabelo=(0.08,0.06,0.10),tenis=(0.10,0.08,0.12),acento=(0.85,0.08,0.18),iris=(0.85,0.10,0.15))),
 dict(arquivo="alien", vestir=v_alien, olhos='visor', cores=dict(pele=(0.45,0.85,0.45),camisa=(0.55,0.58,0.65),calca=(0.40,0.43,0.50),bone=(0.55,0.58,0.65),mochila=(0.30,0.90,1.00),cabelo=(0.45,0.85,0.45),tenis=(0.85,0.88,0.92),acento=(0.30,0.90,1.00))),
 dict(arquivo="bombeira", vestir=v_bombeira, cores=dict(pele=(0.80,0.52,0.34),camisa=(0.85,0.45,0.10),calca=(0.25,0.25,0.30),bone=(0.92,0.15,0.10),mochila=(0.85,0.75,0.55),cabelo=(0.35,0.18,0.08),tenis=(0.15,0.15,0.18),acento=(0.98,0.85,0.20))),
 dict(arquivo="capivara_jogavel", vestir=v_capivara, cores=dict(pele=(0.62,0.42,0.26),camisa=(0.98,0.80,0.10),calca=(0.15,0.35,0.65),bone=(0.12,0.35,0.90),mochila=(0.20,0.70,0.35),cabelo=(0.62,0.42,0.26),tenis=(0.35,0.22,0.12),acento=(0.98,0.85,0.20))),
]

if __name__ == "__main__":
    alvos = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    for cfg in PERSONAGENS:
        if alvos and cfg['arquivo'] not in alvos: continue
        construir(cfg)
        cena_render(os.path.join(REN, cfg['arquivo']+".png"))
        exportar(cfg)
    print("FIM16")
