"""Optional Blender workbench. Keeps the pre-glTF mesh polygons and AO attribute."""
import sys
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).parent.resolve()))
from build import build
from studio import ROOT, Studio, V, pigment, bpy
import re

# Each entry can be linked or appended from the .blend into another scene.
layout = {
    '01   /   Spring': [('sakura',-4.6,7),('tree',.05,7),('bush',3.3,7),('pot',4.67,7),('ivy',6.03,7)],
    '02   /   Kawara': [('hip',-4.6,2.45),('gable',0,2.45),('dormer',4.6,2.45)],
    '03   /   Timber': [('shop',-4.6,-.9),('plaster',0,-.9),('lattice',4.6,-.9)],
    '04   /   Signs': [('porch',-5.,-2.65),('cloth',-2.34,-2.65),('noren',-.706,-2.65),
                       ('cafe',1.42,-2.65),('neon',3.428,-2.65),('sign',4.48,-2.65),('lantern',5.52,-2.65)],
    '05   /   Harbour': [('train',-2.31,-4.59),('cycle',2.36,-4.59),('revetment',0,-5.32)]
}
codes = dict(re.findall(r'"(\w+)": \["([0-9a-f]{6})"',(ROOT/'scripts/data/catalog.gd').read_text('utf8')))
aliases={'lantern':'lamp','hip':'gable','dormer':'gable','porch':'wood','cafe':'wood','lattice':'wood','cycle':'blue'}
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name='Harukawa  /  1:1 asset workbench'
scene.unit_settings.system='METRIC'
finished=[]

class Editable(Studio):
    def __init__(self,name):
        super().__init__(name,blank=False)

    def publish(self,obj):
        obj.location=(east,north,.57 if self.name=='revetment' else 0.)
        obj['model_id']=self.name
        for coll in list(obj.users_collection):
            coll.objects.unlink(obj)
        group.objects.link(obj)
        obj.asset_mark()
        obj.asset_data.description='Harukawa Diorama / '+self.name+' / vertex AO'
        for tag,idx in self.names.items():
            m=obj.data.materials[idx]
            m.name=self.name+' / '+tag
            m['workshop_surface']=tag
            nodes=m.node_tree.nodes
            links=m.node_tree.links
            shader=nodes.get('Principled BSDF')
            color=nodes.new('ShaderNodeVertexColor')
            color.layer_name='Pigment'
            color.location=(-740,220)
            tint=nodes.new('ShaderNodeMixRGB')
            tint.blend_type='MULTIPLY'
            tint.location=(-461,220)
            tint.inputs[0].default_value=1.
            dye=codes.get(aliases.get(self.name,self.name),'ffffff') if tag.endswith('_dye') else 'ffffff'
            tint.inputs[2].default_value=(*pigment(dye),1.)
            links.new(color.outputs['Color'],tint.inputs[1])
            links.new(tint.outputs[0],shader.inputs['Base Color'])
            shader.inputs['Roughness'].default_value=.36 if tag in ('metal','paint') else .68
            if tag=='glass':
                shader.inputs['Alpha'].default_value=.12
                shader.inputs['Roughness'].default_value=.14
            if tag in ('neon','bulb','lantern_dye'):
                shader.inputs['Emission Color'].default_value=(1,.32,.097,1)
                shader.inputs['Emission Strength'].default_value=.54
        obj.select_set(False)
        finished.append(self.name)
        print("EDITABLE",self.name,flush=True)

for name,assets in layout.items():
    group=bpy.data.collections.new(name)
    scene.collection.children.link(group)
    for item,east,north in assets:
        build(item,Editable)
assert len(finished)==21
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        view=area.spaces.active
        view.overlay.show_overlays=False
        view.shading.color_type='VERTEX'
        view.shading.show_cavity=True
        view.region_3d.view_rotation=V((.136,.79,-.79)).to_track_quat('-Z','Y')
        view.region_3d.view_location=(0,0,.77)
        view.region_3d.view_distance=21.
        view.region_3d.view_perspective='ORTHO'
bpy.context.preferences.filepaths.save_version=0
file=ROOT/'artifacts'/'atelier'/'Harukawa-Atelier.blend'
file.parent.mkdir(exist_ok=True,parents=True)
bpy.ops.wm.save_as_mainfile(filepath=str(file),compress=True)
