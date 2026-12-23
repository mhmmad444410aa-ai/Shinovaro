"""Keep only used animations and repack KayKit GLBs. Pass source directory."""
import json,struct,sys,pathlib
names={'1H_Melee_Attack_Chop','1H_Melee_Attack_Slice_Diagonal','1H_Melee_Attack_Slice_Horizontal','1H_Melee_Attack_Stab','2H_Melee_Attack_Chop','2H_Melee_Attack_Spin','2H_Melee_Idle','Block','Blocking','Hit_A','Idle','Jump_Idle','Running_A','Dodge_Forward','Death_A','Interact'}
for model in ['Knight','Barbarian','Rogue_Hooded']:
    raw=(pathlib.Path(sys.argv[1])/(model+'.glb')).read_bytes()
    end=20+struct.unpack_from('<I',raw,12)[0]
    doc=json.loads(raw[20:end])
    source=raw[end+8:]
    doc['animations']=[a for a in doc['animations'] if a['name'] in names]
    accessors,views=doc['accessors'],doc['bufferViews']
    out=bytearray()
    doc['accessors']=[]
    doc['bufferViews']=[]
    remap={}
    def move(obj,key,view=False):
        old=obj[key]
        if (old,view) not in remap:
            dest=doc['bufferViews' if view else 'accessors']
            item=(views if view else accessors)[old]
            if view:
                offset=item.get('byteOffset',0)
                item['byteOffset']=len(out)
                out.extend(source[offset:offset+item['byteLength']])
                out.extend(bytes(-len(out)%4))
            else:
                move(item,'bufferView',True)
            remap[old,view]=len(dest)
            dest.append(item)
        obj[key]=remap[old,view]
    for m in doc['meshes']:
        for p in m['primitives']:
            move(p,'indices')
            for k in p['attributes']:move(p['attributes'],k)
    for s in doc['skins']:move(s,'inverseBindMatrices')
    for im in doc['images']:move(im,'bufferView',True)
    for a in doc['animations']:
        for s in a['samplers']:
            move(s,'input')
            move(s,'output')
    doc['buffers'][0]['byteLength']=len(out)
    data=json.dumps(doc,separators=(',',':')).encode()
    data+=b' '*(-len(data)%4)
    pathlib.Path('assets/rigs/'+model+'.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(data)+len(out)+28,len(data),b'JSON')+data+struct.pack('<I4s',len(out),b'BIN\0')+out)
