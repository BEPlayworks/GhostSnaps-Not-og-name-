"""Ghost Snaps art pass • Blender 4.3+. In a clean disposable session:
blender --background --factory-startup --python BuildCollection.py -- NewOutput
Set GS_ONLY=C01,G01 etc. for a subset. Never overwrites an output directory.
No network access or startup-file changes. The saved scene contains pose studies,
while the static glTFs are separate rigid pieces for importing into Studio.
"""
import bpy as b, math, os, sys, json, struct, zlib
from mathutils import Vector, Euler
from pathlib import Path
from math import pi, cos, sin, radians as rad
source=Path(__file__).resolve().parent
if '--' not in sys.argv or not b.app.background:
    raise RuntimeError('Use the background command in the file header in a new process.')
out=Path(sys.argv[sys.argv.index('--')+1]).resolve()
out.mkdir(parents=True,exist_ok=False)
for sub in ['Renders','Models']: (out/sub).mkdir()
items=json.loads((source/'Catalog.json').read_text())
ink='241B4B'; navy='363264'; white='FFFAFF'; lilac='A595FF'; pink='FF7098'; jade='25ECD5'; gold='FFBD27'; sun='FFF384'; ocean='3966ED'; ice='AEEDFF'; red='FC3954'; wine='7E2357'; plum='743DEC'; green='67D541'
pal=[]
def index(c):
    if c not in pal: pal.append(c)
    return pal.index(c)
def block(x,y,z,w,d,h,c,tilt=0,twist=0,roll=0,n=0,s=None):
    group=s or part
    vs,fs,cs=geo.setdefault(group,([],[],[]))
    off=len(vs)
    if n:
        pts=[(cos((i+.5)*pi*2/n),sin((i+.5)*pi*2/n)) for i in range(n)]
    else:
        pts=[(-1,-1),(1,-1),(1,1),(-1,1)]
    L=len(pts)
    rot=Euler((rad(roll),rad(tilt),rad(twist))).to_matrix()
    for v in [-1,1]:
        for a,t in pts:vs.append(rot@Vector((a*w/2,v*d/2,t*h/2))+Vector((x,y,z)))
    fs.extend([list(range(off,off+L)),list(range(off+L,off+2*L))[::-1]])
    fs.extend([(off+j,off+L+j,off+L+(j+1)%L,off+(j+1)%L) for j in range(L)])
    cs.extend([index(c)]*(2+L))
B=block
def ring(x,y,z,d,depth,c,n=16,s=None):B(x,y,z,d,depth,d,c,n=n,s=s)
def halo(z,c,r=1.18):
    for i in range(12):
        a=i*pi/6
        B(r*cos(a),r*.69*sin(a),z,r*.175,r*.355,.15,c,twist=30*i)
def jewel(x,y,z,c,size=.5):
    B(x,y,z,size,.16,size,ink,45);B(x,y-.08,z,size*.79,.12,size*.79,c,45)
    B(x-.04,y-.16,z+.09,.10,.05,.10,white,45)
def wings(i,c,tip):
    for k in [-1,1]:
        for j in range(3):
            x=k*(1.87+j*.38)
            B(x,.21+j*.145,2.56+j*.28,.62,.5,1.08+j*.19,c,k*(18+j*4))
            B(x+k*.22,.21+j*.145,3.04+j*.37,.56,.595,.32,tip,k*28)
def crown(c,hi=0):
    B(0,-.1,4.13,3,.99,.39,c)
    for j in range(-2,3):
        l=[1.04,.67,.82][abs(j)]+hi
        B(j*.62,-.08,4.18+l/2,.44,.85,l,c,j*7)
        B(j*.62+j*l*.058,-.08,4.17+l,.31,.6,.31,sun,j*7+45)
    jewel(0,-.65,4.31,red,.47)
def ghost(i,a,c):
    global part
    part='Spirit'
    wide=i in [15,18,24,25]
    eye=ice if i in [6,16,17,18,5] else ink
    B(0,0,2.52,3.54,2.34,2.54,a)
    B(0,0,3.9,3.02,1.97,.37,a)
    B(0,0,1.31,3.68,2.39,.49,c)
    for k in [-1,0,1]:
        B(k*1.27,.02,.93-.13*abs(k),.89,2.18,.56+.16*abs(k),c)
    # The repeating dimples are left to a tiled material on production LODs.
    for k in [-1,1]:
        x=k*.73
        B(x,-1.217,2.86,.51,.18,.78,eye,s='Eyes')
        B(x-.085,-1.322,3.04,.208,.048,.213,white,s='Eyes')
        B(x+.092,-1.322,2.64,.1,.048,.1,lilac,s='Eyes')
        B(k*.79,-1.219,3.448,.61,.13,.14,ink,-k*22 if wide or i in [3,6,12,17] else k*(10 if k==1 else 16),s='Eyes')
        B(k*1.19,-1.208,2.35,.52,.14,.19,pink)
        B(k*.184,-1.244,2.45,.14,.13,.16,eye)
    B(0,-1.25,2.36,.31,.14,.146,eye)
    for k in [-1,1]:
        name='Wave' if k==1 else 'Paw'
        x=k*(2.26 if not wide else 2.46)
        z=2.97 if k==1 and i in [1,3,13,19,26] else 1.92
        y=-.68
        if i==25:x,y,z=k*.86,-1.63,1.57
        q=gold if i==25 else a
        B(x,y,z,.85,.91,.84,q,k*9,s=name)
        B(x-k*.37,y-.29,z+.06,.34,.52,.37,q,k*9,s=name)
        if z>2.6:
            for j in (-1,0,1):B(x+j*.28,y,z+.48,.24,.62,.4-.07*abs(j),q,k*8,s=name)
        if wide:B(x,y,z-.35,.93,.96,.2,gold if i!=25 else plum,s=name)
    if i==1:
        for rr in (-.59,0,.59):
            for xx in range(-2,3):B(xx*.55,rr,4.126,.31,.31,.115,a)
        for k in [-1,1]:B(k*.75,-1.245,1.87,.14,.15,.89,plum,k*52)
        B(0,-1.49,1.48,1.64,.61,.98,ink)
        B(0,-1.84,1.47,1.55,.12,.72,plum)
        B(-.52,-1.55,2.03,.35,.34,.16,gold)
        for j,(diam,col) in enumerate([(.96,jade),(.77,ink),(.59,ocean)]):ring(.055,-1.95-j*.12,1.48,diam,.16,col)
        B(-.035,-2.28,1.57,.16,.045,.16,white)
        B(1.53,-1.23,1.66,.16,.1,.16,white,45)
    if i in [2,4,10,19,22]:
        for j in range(-2,3):
            B(j*.65,-.11,3.9+.18*(2-abs(j)),.73,1.96,.64,c if j%2 else a)
        if i==2 or i==4:
            B(-.15,0,4.89,.29,.4,.93,'795137',17)
            for k in [-1,1]:B(k*.44,0,4.85,.83,.49,.42,green if k==1 else '2FAD73',-k*31)
        if i==10:
            for j in [-1,0,1]:
                B(j*1.4,-1.23,3.78,.32,.22,.44 if j else .68,c)
                ring(j*.77,.07,4.9+.39*j,.5-.15*j,.47,green,8)
        if i==19:
            for j,col in enumerate([jade,red,white,gold,jade]):B((j-2)*.58,-1.13,4.16-abs(j-2)*.13,.31,.14,.17,col,28*(-1)**j)
        if i==22:
            for j in [-1,1]:B(j*1.36,-1.32,.4,.3,.4,.3,ocean,45)
    if i==3:
        B(0,0,4.43,2.18,1.59,.99,c);B(0,0,4.99,1.34,1.4,.32,navy)
        for j in [-1,1]: B(j*1.58,.09,3.29,.46,2.18,2.49,c)
        ring(2.32,-1.31,3.1,.88,.23,gold,8);ring(2.32,-1.47,3.1,.36,.08,navy,8)
        B(2.32,-1.36,2.18,.27,.24,1.47,gold);B(2.48,-1.36,1.6,.55,.25,.29,gold)
    if i in [5,9,14,18,21,23,24]:wings(i,c if i!=23 else white,ice if i not in [5,18,21] else lilac)
    if i==5:
        for k in [-1,1]:B(1.08*k,0,4.22,.69,.8,1.14,c,k*27)
    if i in [6,26]:
        name='Hat'; col=ink if i==6 else '98502D'
        z=4.66 if i==6 else 4.06
        B(0,0,z,4.49 if i==26 else 3.5,2.69,.22,col,s=name)
        B(0,0,z+.61,2.63,1.97,1.15,col,s=name)
        B(0,0,z+.33,2.71,2.02,.32,red,s=name)
        B(0,-1.22,1.84,3.5,.37,.42,red)
        B(-1.08,-1.31,1.38,.61,.26,.9,wine,-14)
        if i==26:
            ring(0,-1.52,1.68,.88,.155,ink,10)
            ring(0,-1.614,1.68,.78,.113,gold,10)
            for j in range(5):
                a=j*2*pi/5
                B(.21*sin(a),-1.694,1.68+.21*cos(a),.178,.102,.222,sun,j*72+45)
            ring(0,-1.742,1.68,.31,.084,sun,10)
            ring(0,-1.8,1.68,.20,.076,plum,10)
            jewel(.06,-1.07,4.54,gold,.36)
    if i in [7,11,13,14,15]:
        for j in [-1,0,1]:
            z=4.35+(.38 if j==0 else 0)
            B(j*.82,.13,z,.51,.74,1.61 if j==0 else 1.21,c,j*24)
            B(j*1.03,.12,z+.51,.43,.62,.43,sun if i==11 else ice,j*24+45)
        if i==7:
            for j in range(-3,4):B(j*.48,-1.27,1.85,.5,.34,.41,white if j%2 else ocean)
        if i==11:
            B(-2.32,-.9,1.2,.82,.56,1,ink);B(-2.32,-1.22,1.2,.59,.07,.67,sun)
        if i in [13,15]:
            for k in [-1,1]:
                B(k*2.04,.09,3.01,.88,1.29,.93,c,k*40)
                jewel(2.05*k,-.72,3.07,ice,.43)
    if i in [8,17,18]:
        B(0,0,4.04,3.99,2.61,.71,c)
        for k in [-1,1]:
            B(k*1.7,-.42,2.8,.58,1.92,2.37,c,k*8)
            B(k*1.52,-1.44,1.47,.67,.59,.68,white if i==8 else c,30)
        if i==18:B(-.74,-1.4,2.92,1.13,.17,.96,'FFD354',20);jewel(-.74,-1.53,2.92,red)
    if i in [9,12,21,24,25]:
        crown(gold if i not in [9,12] else c,.42 if i==25 else 0)
        B(0,.98,1.81,3.88,1.07,2.93,plum if i==25 else c)
        for k in [-1,1]:
            B(k*1.47,-1.04,1.78,.69,.59,.58,c if i!=25 else plum,-k*27)
            if i==12:B(k*1.56,-1.21,3.07,.3,.38,1.96,c)
        if i==21:ring(0,-.6,5.49,.69,.62,red)
    if i==16:
        for j in range(10):
            if j in [3,6]:continue
            t=j*pi/5;B(2.38*cos(t),.79,2.94+2.39*sin(t),.49,.5,1.23,lilac if j%2 else c,-36*j)
        jewel(0,-1.35,1.73,sun)
    if i==20:
        B(2.48,-1.25,2.35,.21,.21,2,white,12)
        for j,col in enumerate([red,white,red,white]):ring(2.78,-1.25-j*.12,3.76,1.65-j*.4,.2,col)
    if i==23:halo(4.61,gold)
def camera(i,a,c):
    global part
    part='Body'
    B(0,0,1.94,4.36,1.54,2.65,ink)
    B(0,-.06,2.04,4.43,1.58,2.16,a)
    B(0,0,3.18,4.31,1.48,.33,c)
    B(0,-.84,1.91,4.2,.2,1.27,navy)
    B(-1.68,-.47,1.99,.85,1.18,2.62,ink)
    for j in range(5):B(-1.73,-1.096,1.19+j*.29,.78,.14,.134,a if j%2 else c)
    B(-1.67,-.35,3.47,.56,.55,.22,c)
    B(0,-.1,3.51,1.51,1,.51,a)
    B(0,-.66,3.52,1.19,.23,.35,ink)
    B(0,-.79,3.52,.87,.1,.19,sun if i!=4 else jade)
    B(1.56,-.88,2.79,.68,.12,.33,white)
    for j in range(3):B(2.245,-.52+j*.44,2.35,.13,.21,.64,c,-8)
    lensZ=1.94
    x=.19
    for j,(size,d,col) in enumerate([(2.48,.26,ink),(2.25,.27,c),(2.04,.32,navy),(1.92,.12,ink),(1.73,.12,c),(1.5,.14,ink),(1.26,.12,plum),(.99,.11,ocean),(.73,.08,ink)]):
        if not j:y=-.82
        y-=d*.50
        ring(x,y,lensZ,size,d+.018,col,16,'Lens')
        y-=d*.50
    B(x-.28,y-.03,2.23,.34,.09,.29,white,s='Lens');B(x+.29,y-.05,1.68,.18,.075,.17,jade,s='Lens')
    if i==2:
        for k,col in enumerate([red,gold,green,ice,plum]):B(1.54+k*.133,-.982,1.82,.127,.16,1.28,col)
        B(0,0,.54,3.29,1.41,.34,a)
        B(0,-.76,.56,2.82,.17,.19,ink)
        B(0,-1.42,.45,2.37,1.24,.09,white,s='Print')
        B(0,-1.42,.51,2.09,.83,.07,ice,s='Print')
    if i==3:
        B(-.28,.07,4.08,2.36,.98,.74,ink);B(-.28,-.46,4.08,2.1,.14,.55,sun)
        for j in [-1,0,1]:B(-.28+j*.63,-.57,4.08,.48,.04,.4,white)
    if i in [4,7,9]:
        for k in [-1,1]:
            for j in range(5):
                ring(1.61*k,-.61+j*.28,3.77,.89,.29,c if j%2 else a,10)
            ring(k*1.61,-.81,3.77,.63,.14,ink if i!=9 else red,10)
            ring(k*1.61,-.9,3.77,.34,.08,c,10)
            if i==7:
                for j in range(3):B(k*(2.376+.207*j),0,1.96,.186,1,1.71,gold if j!=1 else jade)
    if i in [5,6,8,11]:
        for k in [-1,1]:
            for j in range(3):
                B(k*(2.51+j*.24),-.22+j*.155,1.33+j*.73,.42,.61,1.21,a if j==1 else c,k*(22 if i==6 else 37))
                B(k*(2.82+j*.24),-.22+j*.155,1.85+j*.73,.4,.697,.21,white,k*37)
    if i in [8,11]:
        for j in range(16):
            if i==8 and j%4==2:continue
            theta=j*pi/8
            B(x+1.43*cos(theta),-1.41,1.94+1.43*sin(theta),.38 if i==8 else .6,.23,.18,lilac if i==8 else gold,-j*22.5)
    if i==5:
        for k in [-1,1]:jewel(k*1.51,0,3.99,jade,.65)
    if i==10:
        wings(i,white,gold);halo(4.23,gold,1.53)
    if i==11:
        for j in [-1,0,1]:B(j*.51,0,3.99,.38,.56,.8 if not j else .56,gold,17*j)
        jewel(0,-.43,4.19,ice,.31)
data={}
for item in items:
    key=item['key'];geo={}
    if key[0]=='C':camera(int(key[1:]),item['base'],item['accent'])
    else:ghost({'E01':25,'X01':26}.get(key,int(key[1:])),item['base'],item['accent'])
    data[key]=geo
# Flat UV islands centered on 16x16 texel cells, a single color atlas per model.
def chunk(name,raw):
    a=name+raw
    return struct.pack('>I',len(raw))+a+struct.pack('>I',zlib.crc32(a))
assert len(pal)<256
pixels=b''.join(b'\x00'+b''.join(bytes.fromhex(pal[q] if q<len(pal) else ink)*16 for q in range((15-j//16)*16,(16-j//16)*16)) for j in range(256))
path=out/'Palette.png'
path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',256,256,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(pixels))+chunk(b'IEND',b''))
sc=b.data.scenes.new('Ghost Snaps • Portrait studio')
b.context.window.scene=sc
sc.world=b.data.worlds.new('Pearl')
sc.world.use_nodes=True
sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.63,.65,.94,1)
sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.46
mat=b.data.materials.new('GS Candy enamel')
mat.use_nodes=True
nt=mat.node_tree
tex=nt.nodes.new('ShaderNodeTexImage')
tex.image=b.data.images.load(str(path));tex.image.pack()
tex.location=(-560,220)
shader=nt.nodes.get('Principled BSDF')
shader.inputs['Roughness'].default_value=.35
nt.links.new(tex.outputs[0],shader.inputs['Base Color'])
sc.render.engine='CYCLES'
sc.cycles.samples=22
sc.cycles.use_denoising=False
sc.cycles.max_bounces=3
sc.render.film_transparent=True
sc.view_settings.view_transform='Standard'
sc.render.resolution_x=sc.render.resolution_y=512
sc.render.resolution_percentage=100
sc.render.image_settings.color_mode='RGBA'
sc.render.image_settings.file_format='PNG'
sc.render.fps=30;sc.frame_start=1;sc.frame_end=61
def aim(obj,p):obj.rotation_euler=(Vector(p)-obj.location).to_track_quat('-Z','Y').to_euler()
def fixture(dat,loc):
    ob=b.data.objects.new(dat.name,dat);sc.collection.objects.link(ob);ob.location=loc;return ob
cam=fixture(b.data.cameras.new('Portrait'),(6,-14,7))
sc.camera=cam
cam.data.type='ORTHO'
for ix,(loc,col,energy,sz) in enumerate([((-4,-5,9),(1,.91,.78),690,5),((5,-4,4),(.51,.77,1),310,4),((2,4,7),(.65,.78,1),1050,3)]):
    light=b.data.lights.new('Studio '+str(ix),'AREA')
    light.color=col;light.energy=energy*.71;light.shape='DISK';light.size=sz
    aim(fixture(light,loc),(0,0,2.5))
parts=[];picks=os.environ.get('GS_ONLY','').split(',')
for item in sorted(items,key=lambda item: (item['key'] not in ['G09','C06','C10','X01'],item['key'])):
    key=item['key']
    if picks!=[''] and key not in picks:continue
    col=b.data.collections.new(key+' '+item['name']);sc.collection.children.link(col)
    b.ops.object.select_all(action='DESELECT')
    start=len(parts)
    for name,(vs,fs,cs) in data[key].items():
        pivot=Vector(tuple((min(v[i] for v in vs)+max(v[i] for v in vs))/2 for i in range(3)))
        if name=='Wave':pivot.z-=.31
        mesh=b.data.meshes.new(key+'_'+name)
        mesh.from_pydata([v-pivot for v in vs],[],fs);mesh.update()
        uv=mesh.uv_layers.new()
        for face,q in zip(mesh.polygons,cs):
            for j,ix in enumerate(face.loop_indices):
                phi=2*pi*j/face.loop_total
                uv.data[ix].uv=((q%16+.5+.22*cos(phi))/16,(q//16+.5+.22*sin(phi))/16)
        mesh.materials.append(mat)
        ob=b.data.objects.new(mesh.name,mesh);col.objects.link(ob);ob.location=pivot
        ob.select_set(True);b.context.view_layer.objects.active=ob
        bev=ob.modifiers.new('One plane edge','BEVEL')
        bev.width=.032;bev.segments=1;bev.harden_normals=True;bev.use_clamp_overlap=True
        b.ops.object.modifier_apply(modifier=bev.name)
        parts.append(ob)
    b.context.view_layer.update()
    b.ops.export_scene.gltf(filepath=str(out/'Models'/(key+'.gltf')),export_format='GLTF_SEPARATE',use_selection=True,use_active_scene=True,export_animations=False,export_yup=True)
    points=[obj.matrix_world@v.co for obj in parts[start:] for v in obj.data.vertices]
    target=Vector((0,0,2.45))
    cam.location=target+Vector((6.9 if key[0]=='C' else 4.5,-15,5.65 if key[0]=='C' else 3.8))
    aim(cam,target)
    inv=cam.rotation_euler.to_matrix().transposed()
    screen=[inv@(v-target) for v in points]
    half=[(min(v[i] for v in screen)+max(v[i] for v in screen))/2 for i in range(2)]
    cam.location+=inv.transposed()@Vector((*half,0))
    cam.data.ortho_scale=2.24*max(abs(v[i]-half[i]) for v in screen for i in range(2))
    sc.render.filepath=str(out/'Renders'/(key+'.png'))
    if not os.environ.get('GS_RENDER_LIST') or key in os.environ['GS_RENDER_LIST'].split(','):
        b.ops.render.render(write_still=True)
    # All animation keys are absolute transforms reconstructed from the bind pose.
    for ob in parts[start:]:
        part=ob.name.split('_')[-1];loc=ob.location.copy()
        keys=[]
        if key=='G01' and part=='Wave':keys=[(1,0,0),(6,24,.08),(12,-14,.11),(18,19,.06),(25,0,0)]
        if key=='G01' and part=='Eyes':
            for f,h in [(1,1),(26,1),(28,.08),(30,1),(61,1)]:
                ob.scale.z=h;ob.keyframe_insert('scale',frame=f)
        if key=='X01' and part=='Hat':keys=[(1,0,0),(8,-13,.3),(15,-17,.21),(24,0,0)]
        if key=='E01' and part in ('Wave','Paw'):
            sign=1 if part=='Wave' else -1
            for f,x,z in [(1,0,0),(12,1.31,.41),(19,1.31,.23),(34,0,0)]:
                ob.location=loc+Vector((sign*x,0,z));ob.keyframe_insert('location',frame=f)
        if key=='E01' and part=='Spirit':
            # Parent the eyes to the body for bow playback after the rest export.
            eyes=next(q for q in parts[start:] if q.name.endswith('_Eyes'))
            eyes.parent=ob;eyes.matrix_parent_inverse=ob.matrix_world.inverted()
            for f,angle in [(1,0),(11,0),(18,12),(30,0)]:
                ob.rotation_euler.x=rad(angle);ob.keyframe_insert('rotation_euler',frame=f)
        for f,angle,dz in keys:
            ob.rotation_euler.y=rad(angle);ob.location.z=loc.z+dz
            ob.keyframe_insert('rotation_euler',frame=f);ob.keyframe_insert('location',frame=f)
        ob.hide_render=True
    sc.frame_set(1)
    col.hide_viewport=key!='G01'
    print('Finished',key,flush=True)
for ob in parts:
    if ob.name.startswith('G01_'):ob.hide_render=False
if any(o.name.startswith('G01_') for o in parts):
    cam.location=(4.5,-15,6.23);aim(cam,(0,0,2.36));cam.data.ortho_scale=6.94
for area in b.context.screen.areas:
    if area.type=='VIEW_3D':
        space=area.spaces.active;space.shading.color_type='TEXTURE';space.region_3d.view_location=(0,0,2.4);space.region_3d.view_distance=9
        space.region_3d.view_rotation=cam.rotation_euler.to_quaternion()
sc.render.filepath='//PosePreview.png'
# Keep the source scene on opening the file and show only the selected collection.
for col in sc.collection.children:
    col.hide_render=col.name[:3]!='G01'
    for ob in col.objects:ob.hide_render=False
for other in list(b.data.scenes):
    if other!=sc and not other.objects.get('G01_Spirit') and other.name=='Scene' and not b.data.filepath:
        # Only the unused factory scene in a fresh background process.
        if set(other.objects.keys())=={'Cube','Light','Camera'}: b.data.scenes.remove(other)

b.ops.wm.save_as_mainfile(filepath=str(out/'Collection.blend'))
