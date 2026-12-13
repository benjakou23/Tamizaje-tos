"""Calibra el filtro de tos (YAMNet): puntuación máxima de la clase Cough por audio.

Uso:
    python tool/calibrar_detector_tos.py <yamnet.tflite> <raíz> <wavs...>

Requiere numpy y ai-edge-litert. Los WAV deben ser mono a 16 kHz.
Ventanas de 15600 muestras con salto de 8000 (igual que lib/servicios/detector_tos.dart).
"""
import sys, wave, zipfile, glob, os
import numpy as np
from ai_edge_litert.interpreter import Interpreter
mp, root, *wavs = sys.argv[1:]
it=Interpreter(model_path=mp); it.allocate_tensors()
ii=it.get_input_details()[0]['index']; oo=it.get_output_details()[0]['index']
labels=zipfile.ZipFile(mp).read('yamnet_label_list.txt').decode().splitlines()
def leer(p):
    w=wave.open(p); assert w.getframerate()==16000 and w.getnchannels()==1, (p,w.getframerate(),w.getnchannels())
    return np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').astype(np.float32)/32768
def puntuar(x, hop=8000, n=15600):
    if len(x)<n: x=np.pad(x,(0,n-len(x)))
    out=[]
    for s in range(0, len(x)-n+1, hop):
        it.set_tensor(ii, x[s:s+n].astype(np.float32)); it.invoke(); out.append(it.get_tensor(oo)[0].copy())
    return np.array(out)
rng=np.random.default_rng(0); t=np.arange(16000*5)/16000
sint={}
sint['ruido_blanco']=0.05*rng.standard_normal(len(t))
sint['tono_440']=0.2*np.sin(2*np.pi*440*t)
c=np.zeros(len(t))
for k in range(0,len(t),6000):
    m=min(800,len(t)-k); c[k:k+m]+=0.5*rng.standard_normal(m)*np.exp(-np.arange(m)/120)
sint['aplausos_golpes']=c
sint['acorde']=0.1*sum(np.sin(2*np.pi*f*t) for f in [261.6,329.6,392])
sint['ruido_bajo_ventilador']=np.convolve(0.3*rng.standard_normal(len(t)),np.ones(40)/40,'same')
res=[]
for p in wavs: res.append((os.path.relpath(p,root), leer(p)))
for k,v in sint.items(): res.append(('sint:'+k, v.astype(np.float32)))
print(f"{'archivo':42s} maxTos  2a_mayor  ventanas>0.2  clase_top")
for nombre,x in res:
    sc=puntuar(x); tos=np.sort(sc[:,42])[::-1]
    top=labels[int(sc.max(0).argmax())]
    print(f"{nombre:42s} {tos[0]:.3f}  {tos[1] if len(tos)>1 else 0:.3f}    {int((tos>0.2).sum())}/{len(tos)}     {top}")
