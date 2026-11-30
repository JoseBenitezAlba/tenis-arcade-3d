# Generate a REALISTIC rigged + walk-animated human using MakeHuman (the MPFB 2 Blender add-on),
# headless — optionally with a real skin TEXTURE and a distinct body. Run with:
#
#   blender --background --python scripts/blender/make-human.py -- <mpfb2.zip> <output.glb> [skin.mhmat] [macro=val ...]
#
# Macro overrides shape the body (all 0..1): gender (0 female → 1 male), age (0 child → 1 old),
# muscle, weight, height, proportions, and race weights asian/caucasian/african. Examples:
#   ... human.glb skin.mhmat gender=1.0 height=0.6 muscle=0.6 caucasian=1.0   # an adult man
#   ... kid.glb   skin.mhmat age=0.16                                          # a child
#
# Get the MPFB 2 add-on zip (free/open-source, MakeHuman Community):
#   curl -L https://files.makehumancommunity.org/plugins/mpfb2-latest.zip -o mpfb2.zip
#   (mirror list: https://static.makehumancommunity.org/mpfb/downloads.html)
#
# For a real skin, also grab the CC0 "system assets" pack and pass one of its skins:
#   curl -L https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip -o skins.zip
#   unzip skins.zip 'skins/*' -d assets
#   ... -- mpfb2.zip human.glb assets/skins/young_caucasian_female_special_suit/young_caucasian_female_special_suit.mhmat
#
# create_human() gives a CC0 realistic human; we add the bundled "game_engine" rig and a simple
# walk. With a skin, set_character_skin(..., skin_type="GAMEENGINE") bakes a single diffuse map that
# glTF exports as a base-color texture — exactly what vsim's loadGltfRig + software renderer sample.
import bpy, sys, importlib, math, os, mathutils

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[-2:]
zip_path = next(a for a in argv if a.endswith(".zip"))
out = next(a for a in argv if a.endswith(".glb") or a.endswith(".gltf"))
skin = next((a for a in argv if a.endswith(".mhmat")), None)
clothes = [a for a in argv if a.endswith(".mhclo")]  # garments fitted + rigged to the same skeleton
walk_bvh = next((a for a in argv if a.endswith(".bvh")), None)  # retarget this mocap as the "walk" clip
MAX_TEX = 1024  # downscale every diffuse to keep the bundled GLB small
RACES = {"asian", "caucasian", "african"}
overrides = {}  # macro body shape, e.g. {"gender": 1.0, "age": 0.16, "caucasian": 1.0}
for a in argv:
    if "=" in a and not a.endswith((".zip", ".glb", ".gltf", ".mhmat")):
        k, v = a.split("=", 1)
        overrides[k.strip()] = float(v)
MAX_TEX = int(overrides.pop("tex")) if "tex" in overrides else MAX_TEX  # tex=512 for a leaner GLB
want_mouth = bool(overrides.pop("mouth", 0))  # mouth=1 adds a "mouthOpen" morph target for lip-sync

# start from an empty scene (drop Blender's default Cube/Camera/Light so the GLB is just the human)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()

try:
    bpy.ops.extensions.package_install_files(filepath=zip_path, enable_on_install=True, repo="user_default")
except Exception as e:
    print("install note:", repr(e))
base = next((m for m in list(sys.modules) if m.endswith(".mpfb") or m == "mpfb"), None)
if not base: raise SystemExit("MPFB not loaded")
HumanService = importlib.import_module(base + ".services.humanservice").HumanService
if overrides:
    TargetService = importlib.import_module(base + ".services.targetservice").TargetService
    macro = TargetService.get_default_macro_info_dict()
    if any(k in RACES for k in overrides):  # naming a race zeroes the unspecified ones
        macro["race"] = {r: 0.0 for r in RACES}
    for k, v in overrides.items():
        (macro["race"] if k in RACES else macro)[k] = v
    tot = sum(macro["race"].values()) or 1.0
    for r in macro["race"]: macro["race"][r] /= tot   # race weights must sum to 1
    print("MACRO:", macro)
    human = HumanService.create_human(macro_detail_dict=macro)
else:
    human = HumanService.create_human()
HumanService.add_builtin_rig(human, "game_engine")
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
print("BONES:", [b.name for b in arm.data.bones])

# --- real clothing (optional): fit each garment to the body and copy skin weights onto the SAME
# game_engine rig, so it exports as an extra skinned mesh that vsim's multi-mesh loader picks up. ---
for mhclo in clothes:
    HumanService.add_mhclo_asset(mhclo, human, material_type="MAKESKIN", subdiv_levels=0,
                                 set_up_rigging=True, interpolate_weights=True,
                                 import_subrig=False, import_weights=False)
    print("CLOTHES:", os.path.basename(mhclo))

# MakeHuman stores the macro body (gender/age/build) as shape keys (glTF morph targets), but vsim
# reads only the base mesh — so bake the current shape-key mix into the vertices and drop the keys,
# making the distinct body the exported geometry.
if human.data.shape_keys:
    mix = human.shape_key_add(name="_bake", from_mix=True)
    coords = [v.co.copy() for v in mix.data]
    bpy.context.view_layer.objects.active = human
    bpy.ops.object.shape_key_remove(all=True)
    for i, v in enumerate(human.data.vertices):
        v.co = coords[i]
    print("baked", len(coords), "verts (shape keys applied)")

# --- mouth-open morph (optional): load MakeHuman's jaw-drop target as a shape key named "mouthOpen".
# Done AFTER baking the macro keys, so it's the only remaining shape key → one named glTF morph target. ---
if want_mouth:
    TargetService = importlib.import_module(base + ".services.targetservice").TargetService
    data_dir = os.path.join(os.path.dirname(sys.modules[base].__file__), "data")
    jaw = os.path.join(data_dir, "targets", "chin", "chin-jaw-drop-incr.target.gz")
    bpy.context.view_layer.objects.active = human
    TargetService.load_target(human, jaw, weight=0.0, name="mouthOpen")
    print("MORPH: mouthOpen <-", os.path.basename(jaw))

# --- real skin texture (optional): GAMEENGINE bakes one diffuse map glTF exports as base color ---
if skin:
    HumanService.set_character_skin(skin, human, skin_type="GAMEENGINE")
    print("SKIN:", os.path.basename(skin))
    # R3.2: bake NORMAL + ROUGHNESS from the MPFB material graph so the glTF carries the
    # full PBR map set (vsim's loader + renderers already sample normal/metallicRoughness).
    try:
        bpy.context.scene.render.engine = 'CYCLES'
        bpy.context.scene.cycles.samples = 8
        body = human if human.type == 'MESH' else next(o for o in bpy.data.objects if o.type == 'MESH' and o.data.materials)
        bpy.ops.object.select_all(action='DESELECT')
        mat = body.data.materials[0]
        nt = mat.node_tree
        bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
        size = min(MAX_TEX, 1024)
        for pass_type, img_name in (("NORMAL", "baked_normal"), ("ROUGHNESS", "baked_rough")):
            img = bpy.data.images.new(img_name, size, size)
            tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
            nt.nodes.active = tex
            bpy.context.view_layer.objects.active = body
            body.select_set(True)
            bpy.ops.object.bake(type=pass_type, use_selected_to_active=False)
            if pass_type == "NORMAL":
                img.colorspace_settings.name = 'Non-Color'
                nrm = nt.nodes.new("ShaderNodeNormalMap")
                nt.links.new(tex.outputs["Color"], nrm.inputs["Color"])
                nt.links.new(nrm.outputs["Normal"], bsdf.inputs["Normal"])
            else:
                img.colorspace_settings.name = 'Non-Color'
                nt.links.new(tex.outputs["Color"], bsdf.inputs["Roughness"])
        print("PBR BAKE: normal + roughness attached")
    except Exception as e:
        print("PBR BAKE skipped:", e)

# export without animation
for o in bpy.data.objects: o.select_set(True)
for _o in bpy.data.objects:
    for _m in list(_o.modifiers):
        if _m.type=='MASK': print("MASKMOD",_o.name,_m.name)
        if _m.type=='MASK' and 'helper' not in _m.name.lower() and 'base' not in _m.name.lower(): _o.modifiers.remove(_m)
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=False, export_yup=True, export_apply=True)
print("EXPORTED", out)
