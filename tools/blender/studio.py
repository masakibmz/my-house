"""Workshop coordinates are in Godot metres (+Y up, +Z facing the lens).
The Blender meshes use a right-handed change of basis, not a mirror.
A material ending in _dye carries a neutral wash for runtime palette changes.
"""
import bpy
import bmesh
from math import pi, sin, cos, sqrt, tau
import random as r
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from functools import lru_cache
from pathlib import Path
import numpy as np
from array import array
from time import perf_counter

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / 'assets' / 'models'
X, Y, Z = V((1,0,0)), V((0,1,0)), V((0,0,1))
R, U, pick = r.random, r.uniform, r.choice

@lru_cache(None)
def pigment(hexcode):
    return tuple((int(hexcode[i:i+2],16)/255.)**2.2 for i in (0,2,4))

def col(c, gain=1.):
    if isinstance(c,str):
        c = pigment(c)
    return tuple(x*gain for x in c)

def frame(n):
    a = n.cross(Y if abs(n.y)<.92 else Z).normalized()
    return a, n.cross(a).normalized()

class Studio:
    def __init__(self, name, *, blank=True):
        if blank:
            bpy.ops.wm.read_factory_settings(use_empty=True)
        self.name=name
        r.seed(6173 + sum((i+19)*ord(s) for i,s in enumerate(name)))
        self.start=perf_counter()
        self.v=[]; self.f=[]; self.colors=[]
        self.smooth=[]; self.mat=[]; self.names={}
        self.rounded=[]

    def patch(self, pts, faces, color, mat, smooth=False, tones=None):
        base=len(self.v)
        self.v.extend((p[0],-p[2],p[1]) for p in pts)
        self.f.extend(tuple(base+i for i in face) for face in faces)
        self.mat.extend([self.names.setdefault(mat,len(self.names))]*len(faces))
        self.smooth.extend([smooth]*len(faces))
        c = col(color)
        if tones is None:
            self.colors.extend([c]*len(pts))
        else:
            self.colors.extend(col(c,i) for i in tones)

    def box(self,x,y,z,w,h,d,color,mat="wood_plank",bevel=.009,tilt=0,wear=.0):
        # Fine irregularity in the edges of individual hand-cut boards.
        pts=[]
        for k in (-1,1):
            for j in (-1,1):
                for i in (-1,1):
                    a,b = w*.5*i,h*.5*j
                    pts.append((x+a*cos(tilt)-b*sin(tilt)+U(-wear,wear),
                                y+b*cos(tilt)+a*sin(tilt)+U(-wear,wear),z+d*.5*k+U(-wear,wear)))
        faces=[(0,2,3,1),(4,5,7,6),(0,4,6,2),(1,3,7,5),(2,6,7,3),(0,1,5,4)]
        if bevel:
            self.rounded.append((len(self.v),min(bevel,.44*min(w,h,d))))
        self.patch(pts,faces,color,mat,tones=[U(.82,1.03) if wear else 1. for _ in pts])

    def rail(self,points,radii,c,m='metal',n=8,rough=0):
        points=list(map(V,points))
        if isinstance(radii,(int,float)):
            radii=[radii]*len(points)
        pts=[]; faces=[]; tones=[]
        a=frame((points[1]-points[0]).normalized())[0]
        rib = [U(1-rough,1+rough) for _ in range(n)]
        for i,p in enumerate(points):
            t=(points[min(len(points)-1,i+1)]-points[max(0,i-1)]).normalized()
            b=t.cross(a).normalized(); a=b.cross(t).normalized()
            for j in range(n):
                phi = (j+.13*i*rough)*tau/n
                pts.append(p+(a*cos(phi)+b*sin(phi))*radii[i]*rib[j]*U(1-rough*.25,1+rough*.25))
                tones.append(U(.91-rough,1.02+rough)*rib[j])
                if i:
                    q=i*n+j; w=i*n+(j+1)%n
                    faces.append((q-n,w-n,w,q))
        faces.extend([tuple(reversed(range(n))),tuple(range(len(pts)-n,len(pts)))])
        self.patch(pts,faces,c,m,True,tones)

    def rod(self,p,q,rad,c,m='metal',n=10):
        self.rail([p,q],rad,c,m,n)

    def loft(self,rings,c,m='paint',n=24):
        # Surface of revolution from bottom to top, with optional offsets in each ring.
        pts=[]; faces=[]
        for i,(x,y,z,rad) in enumerate(rings):
            for j in range(n):
                phi=tau*j/n
                pts.append((x+rad*cos(phi),y,z-rad*sin(phi)))
                if i:
                    q=i*n+j; w=i*n+(j+1)%n
                    faces.append((q-n,w-n,w,q))
        faces.extend([tuple(reversed(range(n))),tuple(range(len(pts)-n,len(pts)))])
        self.patch(pts,faces,c,m,True)

    def export(self,samples=10,distance=.22):
        me=bpy.data.meshes.new(self.name)
        me.from_pydata(self.v,[],self.f)
        for mat_name in self.names:
            mat=bpy.data.materials.new(mat_name)
            mat.diffuse_color=(1.,1.,1.,1.)
            me.materials.append(mat)
        me.polygons.foreach_set('material_index',array('i',self.mat))
        me.polygons.foreach_set('use_smooth',np.array(self.smooth,dtype=bool))
        rgba=me.color_attributes.new(name='Pigment',type='FLOAT_COLOR',domain='POINT')
        colors=np.ones((len(self.v),4),dtype=np.float32)
        colors[:,:3]=self.colors
        rgba.data.foreach_set('color',colors.ravel())
        me.update()
        if self.rounded:
            bm=bmesh.new()
            bm.from_mesh(me)
            bm.verts.ensure_lookup_table()
            groups={}
            for offset,d in self.rounded:
                groups.setdefault(round(d,4),[]).extend(bm.verts[offset+i] for i in range(8))
            paint=bm.verts.layers.float_color['Pigment']
            for width,verts in groups.items():
                edges=set(e for v in verts for e in v.link_edges)
                cut=bmesh.ops.bevel(bm,geom=list(edges)+verts,offset=width,segments=2,profile=.53,
                                    affect='EDGES',harden_normals=False,clamp_overlap=True)
                for v in cut['verts']:
                    if R()<.62:
                        f=U(1.,1.29)
                        rgba=v[paint]
                        for j in range(3):
                            rgba[j]=min(1,rgba[j]*f+.008)
            bm.to_mesh(me); bm.free()
            me.update()
        obj=bpy.data.objects.new(self.name,me)
        bpy.context.collection.objects.link(obj)
        bpy.context.view_layer.objects.active=obj
        obj.select_set(True)
        self.bake(me,samples,distance)
        # A stable UV frame for glTF tangents. Patina itself uses triplanar projection.
        if self.name not in ('tree','sakura','ivy','pot','bush'):
            layer=me.uv_layers.new(name='Workshop')
            for poly in me.polygons:
                tangent,bitangent=frame(poly.normal)
                for li in poly.loop_indices:
                    p=me.vertices[me.loops[li].vertex_index].co
                    layer.data[li].uv=(tangent.dot(p),bitangent.dot(p))
        me.color_attributes.active_color_index=0
        me.color_attributes.render_color_index=0
        self.publish(obj)

    def publish(self,obj):
        me=obj.data
        bpy.ops.export_scene.gltf(filepath=str(DEST/(self.name+'.glb')),export_format='GLB',
            export_yup=True,export_materials='EXPORT',export_vertex_color='ACTIVE',
            export_all_vertex_colors=False,export_texcoords=True,export_normals=True,
            export_animations=False,export_cameras=False,export_lights=False,export_extras=False)
        print('BUILT',self.name,len(me.vertices),'verts',len(me.loop_triangles),'tris',
              round(perf_counter()-self.start,2),'s',flush=True)

    def bake(self,me,samples,distance):
        """Cosine hemisphere visibility, soft distance falloff, baked into linear COLOR_0."""
        bm=bmesh.new()
        bm.from_mesh(me)
        bm.normal_update()
        tree=BVHTree.FromBMesh(bm)
        pigment_layer=bm.verts.layers.float_color['Pigment']
        golden=2.39996323
        rays=[]
        for i in range(samples):
            radius=sqrt((i+.5)/samples)
            rays.append((cos(i*golden)*radius,sin(i*golden)*radius,sqrt(1-radius**2)))
        for vert in bm.verts:
            normal=vert.normal
            a,b=frame(normal)
            org=vert.co+normal*.0008
            occ=0.
            for x,y,z in rays:
                d=tree.ray_cast(org,a*x+b*y+normal*z,distance)[3]
                if d is not None:
                    occ+=(1-d/distance)**1.25
            f=(1.-.78*occ/samples)
            rgba=vert[pigment_layer]
            for j in range(3):
                rgba[j]=min(1,max(.0003,rgba[j]*f))
        bm.to_mesh(me)
        bm.free()
        me.update()
