import bpy, sys
argv=sys.argv[sys.argv.index('--')+1:]
inp,out,ratio=argv[0],argv[1],float(argv[2])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=inp)
# merge tiny detail materials into nearest kept names to cut material count
merge={'blush':'pele','boca':'preto','garrafa':'acento','refletivo':'branco','guarda_azul_sombra':'guarda_azul','capivara_sombra':'capivara','focinho':'capivara'}
for ob in bpy.context.scene.objects:
    if ob.type!='MESH': continue
    for i,slot in enumerate(ob.material_slots):
        if slot.material and slot.material.name.split('.')[0] in merge:
            tgt=merge[slot.material.name.split('.')[0]]
            m=bpy.data.materials.get(tgt)
            if m: slot.material=m
    # remove duplicate material slots remapping indices
    # decimate
    bpy.context.view_layer.objects.active=ob
    mod=ob.modifiers.new('dec','DECIMATE'); mod.ratio=ratio; mod.use_collapse_triangulate=True
    try: bpy.ops.object.modifier_apply(modifier=mod.name)
    except Exception as e: print('decimate fail',ob.name,e)
# purge unused
bpy.ops.outliner.orphans_purge(do_local_ids=True,do_linked_ids=True,do_recursive=True)
tris=sum(len(p.vertices)-2 for ob in bpy.context.scene.objects if ob.type=='MESH' for p in ob.data.polygons)
print('TRIS_APROX',tris,'MATERIAIS',len(bpy.data.materials),'OBJETOS',len(bpy.context.scene.objects))
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_apply=True)
