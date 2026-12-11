"""Generate the original SmashFrnds 'Coinlight' menu loop with no external samples."""
import subprocess
import wave
from pathlib import Path
import numpy as np

RATE, BPM = 48000, 112
BEAT = 60 / BPM
N = round(32 * BEAT * RATE)
rng = np.random.default_rng(724176)
mix = np.zeros((N, 2))

def put(beat, y, amplitude, pan=0):
    i = (round(beat * BEAT * RATE) + np.arange(len(y))) % N
    mix[i, 0] += y * amplitude * np.sqrt(1-pan)
    mix[i, 1] += y * amplitude * np.sqrt(1+pan)

def clock(seconds):
    return np.arange(round(seconds*RATE)) / RATE

def envelope(t, attack, release):
    return np.minimum(1, t/attack)*np.minimum(1, (len(t)-1-np.arange(len(t)))/(release*RATE))

def note(beat, midi, seconds, vol, timbre, pan=0):
    t = clock(seconds)
    p = 2*np.pi*440*2**((midi-69)/12)*t
    if timbre == 'bass':
        s = np.sin(p) + .27*np.sin(2*p) + .13*np.sin(3*p)
        s *= np.exp(-4*t)
    else:
        s = np.sin(p + .40*np.exp(-9*t)*np.sin(2*p)) + .14*np.sin(3*p)
        s *= np.exp(-6*t)
    put(beat, s*envelope(t,.014,.045), vol, pan)

# Eight hand-composed bars: minor sway, one answer phrase, then a clean pickup.
roots = [42, 42, 38, 38, 45, 45, 40, 40]
chords = [(54,61,69),(54,61,71),(50,57,66),(50,57,64),
          (57,64,71),(57,64,73),(52,59,66),(52,59,68)]
motifs = [(66,69,73),(71,None,69),(66,64,61),(64,None,None),
          (69,71,73),(76,None,73),(71,68,66),(None,64,68)]
for bar, (root, chord, motif) in enumerate(zip(roots, chords, motifs)):
    b = bar*4
    for beat, midi, dur, vol in [(0,root,.38,.10),(1.5,root+12,.19,.057),
                                  (2.5,root,.35,.082),(3.5,root+7,.18,.05)]:
        note(b+beat,midi,dur,vol,'bass')
    for i,midi in enumerate(chord):
        note(b+.75+.125*i,midi,.49,.021,'chip',(-.45,0,.45)[i])
        note(b+2.75+.125*i,midi,.39,.013,'chip',(.35,0,-.35)[i])
    for i,(beat,midi) in enumerate(zip((.25,1.75,3.25),motif)):
        if midi is not None:
            note(b+beat,midi,.46,.038,'chip',(-.30,.12,.30)[i])
    for beat in (0,2.5):
        t = clock(.19)
        p = 2*np.pi*(51*t+2.1*(1-np.exp(-35*t)))
        put(b+beat,np.sin(p)*np.exp(-22*t)*envelope(t,.005,.02), .115)
    for beat in (1,3):
        t = clock(.12)
        noise = rng.normal(0,.7,t.size)
        knock = .55*np.sin(2*np.pi*174*t)*np.exp(-52*t)
        put(b+beat,(knock+.38*noise*np.exp(-40*t))*envelope(t,.005,.023),.040)
    for index, beat in enumerate((.5,1.5,2.25,3.5)):
        t = clock(.055)
        raw = rng.normal(0,.75,t.size)
        noise = raw - np.roll(raw,2)
        put(b+beat,noise*np.exp(-75*t)*envelope(t,.003,.009),.015,(-1)**index*.31)

# Circular delays keep the same tails at the first sample as at any bar boundary.
mix += .10*np.roll(mix[:,::-1],round(.75*BEAT*RATE),axis=0)
mix += .04*np.roll(mix[:,::-1],round(1.50*BEAT*RATE),axis=0)
mix -= np.mean(mix,axis=0)
mix *= .030 / np.sqrt(np.mean(mix*mix))  # RMS about -30.46 dBFS
assert np.max(np.abs(mix)) < .3
out = Path.cwd()
with wave.open(str(out/'coinlight.wav'),'wb') as w:
    w.setparams((2,2,RATE,0,'NONE','not compressed'))
    w.writeframes(np.rint(mix*32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg','-nostdin','-v','error','-y','-i',str(out/'coinlight.wav'),
                '-c:a','libvorbis','-q:a','5',str(out/'smashfrnds-coinlight.ogg')],check=True)
