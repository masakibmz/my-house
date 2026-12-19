"""Run with blender --background --factory-startup --python-exit-code 1 --python tools/blender/build.py [-- sakura ivy ...]."""
import sys
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).parent.resolve()))
from studio import Studio, DEST
import botany

def build(name,factory=Studio):
    if name=='patina':
        import patina
        patina.make()
        return
    k=factory(name)
    if name in ('revetment','lantern'):
        import harbour
        if name=='revetment': harbour.revetment(k)
        else: harbour.lantern(k)
        k.export(12,.16)
    elif name in ('sakura','tree'):
        botany.tree(k, name=='sakura')
        k.export(7,.235)
    elif name in ('pot','bush','ivy'):
        if name=='ivy': botany.vine(k)
        else: botany.hydrangea(k,name=='pot')
        k.export(10,.115)
    elif name=='porch':
        import machiya
        machiya.porch(k)
        k.export(12,.15)
    elif name in ('shop','plaster','hip','gable','dormer','lattice'):
        import machiya
        machiya.build(k,name)
        k.export(18,.251)
    else:
        import street
        street.build(k,name)
        k.export(16,.16)

full='ivy bush pot sakura tree shop plaster lattice hip gable dormer cafe cloth noren neon sign train cycle revetment lantern porch patina'
if __name__ == '__main__':
    DEST.mkdir(exist_ok=True,parents=True)
    targets=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    for name in targets or full.split():
        build(name)
