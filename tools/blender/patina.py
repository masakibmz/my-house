"""Tileable material studies. Generated from independent octave fields in Blender."""
import bpy
import numpy as np
from studio import ROOT

def make():
    out=ROOT/'assets'/'patina'
    out.mkdir(exist_ok=True,parents=True)
    rng=np.random.default_rng(219775)
    n=1024
    y,x=np.mgrid[0:n,0:n].astype(np.float32)/n
    def field(h,w=None,warp=0):
        w=w or h
        seed=rng.standard_normal((h,w)).astype(np.float32)
        u=x*w; v=(y+warp)*h
        a=np.floor(u).astype(int)%w; b=np.floor(v).astype(int)%h
        c=(a+1)%w; d=(b+1)%h
        u%=1; v%=1
        u=u*u*(3.-2.*u); v=v*v*(3.-2.*v)
        return (seed[b,a]*(1-u)+seed[b,c]*u)*(1-v)+(seed[d,a]*(1-u)+seed[d,c]*u)*v
    def write(name,value,tone):
        tex=bpy.data.images.new(name,n,n,alpha=False,float_buffer=True)
        pixels=np.ones((n,n,4),dtype=np.float32)
        for channel in range(3):
            pixels[:,:,channel]=np.clip(value*tone[channel],.095,1)**2.2
        tex.pixels.foreach_set(pixels.ravel())
        tex.filepath_raw=str(out/(name+'.png'))
        tex.file_format='PNG'
        tex.save()
        print('PATINA',name,flush=True)
    dust=field(960); fine=field(310); pat=field(5)*.47+field(17)*.31+field(51)*.22
    grain=field(89)*.29+field(176)*.31+fine*.4
    pits=np.maximum(.0,grain+.25*dust-.73)
    wash=field(6,67)*.5+field(14,203)*.4
    write('plaster',.933+pat*.051+grain*.046+dust*.028-.21*pits+.026*wash,(1,.988,.973))
    warp=.009*field(4,5)+.002*field(21,16)
    lines=field(176,9,warp)*.36+field(430,23,warp)*.315+field(64,6,warp)*.325
    knots=np.abs(np.cos((y+warp)*337+field(15,5)*1.41))
    write('wood_plank',.912+.156*lines+grain*.048+.07*pat-.147*np.maximum(0,knots-.68)-.123*pits,(1,.963,.932))
    write('roof_tile',.923+.077*grain+.029*dust+.064*pat+.042*wash-.22*pits,(.997,.995,1.))
    write('stone_wall',.895+grain*.153+dust*.061+.101*pat-.31*pits+.033*wash,(1,.991,.962))
    write('paint',.948+grain*.034+.048*pat-.177*pits+.035*wash,(1,.99,.969))
