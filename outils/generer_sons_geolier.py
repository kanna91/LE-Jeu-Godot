# Sons du geôlier fabriqués par calcul (2026-12-28) : pas lourds, trousseau de clés et cœur qui bat (scène de la cachette),
# 44,1 kHz mono 16 bits.
import numpy as np, wave, os
R=44100; rng=np.random.default_rng(7)
def ecrire(nom,x):
    x=x/np.max(np.abs(x))*0.85
    w=wave.open(nom,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
    w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def passe_bas(x,f):
    X=np.fft.rfft(x); k=np.fft.rfftfreq(len(x),1/R); return np.fft.irfft(X/(1+(k/f)**4),len(x))
def echo(x,duree,force):
    n=int(duree*R); t=np.arange(n)/R; ir=rng.normal(size=n)*np.exp(-t*5.5/duree); ir=passe_bas(ir,2200); ir/=np.sqrt((ir**2).sum())
    N=len(x)+n; h=np.fft.irfft(np.fft.rfft(x,N)*np.fft.rfft(ir,N),N); y=np.zeros(N); y[:len(x)]=x; return y+force*h
def pas(n=5,ecart=0.78):
    x=np.zeros(int((n*ecart+0.5)*R))
    for k in range(n):
        d=int((k*ecart+rng.uniform(-.02,.02)+.03)*R); t=np.arange(int(.42*R))/R
        f=62+rng.uniform(-5,5)
        coup=np.sin(2*np.pi*(f*t+38*(1-np.exp(-t*30))/30))*np.exp(-t*13)
        choc=passe_bas(rng.normal(size=len(t)),700)*np.exp(-t*45)*2.2
        racle=passe_bas(rng.normal(size=len(t)),2600)*np.exp(-((t-.17)/.05)**2)*.12
        x[d:d+len(t)]+=(coup+choc+racle)*(1 if k%2 else .85)
    return echo(x,1.1,.55)
def cles(duree=2.0):
    x=np.zeros(int((duree+.6)*R))
    for secousse in (0.0,.5,.95,1.5):
        for _ in range(rng.integers(6,10)):
            d=int((secousse+abs(rng.normal(0,.07)))*R); t=np.arange(int(.38*R))/R; base=rng.uniform(2300,4200)
            s=sum(a*np.sin(2*np.pi*base*m*t+rng.uniform(0,6))*np.exp(-t*q) for m,a,q in((1,1,16),(1.53,.7,22),(2.31,.55,30),(2.92,.3,42)))
            x[d:d+len(t)]+=s*rng.uniform(.25,1)
    return echo(x,.9,.3)
def coeur():  # un battement : deux coups sourds
    x=np.zeros(int(.6*R))
    for d,f,force in ((.02,52,1),(.24,44,.7)):
        d=int(d*R); t=np.arange(int(.3*R))/R
        x[d:d+len(t)]+=force*np.sin(2*np.pi*(f*t+14*(1-np.exp(-t*40))/40))*np.exp(-t*20)*np.minimum(1,t*300)
    return passe_bas(x,260)
os.makedirs('audio/sons',exist_ok=True); ecrire('audio/sons/pas_lourds.wav',pas()); ecrire('audio/sons/cles.wav',cles()); ecrire('audio/sons/coeur.wav',coeur())
