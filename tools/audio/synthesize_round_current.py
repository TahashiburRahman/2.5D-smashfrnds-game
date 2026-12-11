# SPDX-License-Identifier: GPL-3.0-only
"""Render Round Current from oscillators and deterministic noise, not audio files."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

HERE = Path(__file__).resolve().parent
RATE, BPM, BARS = 44_100, 132, 16
BEAT = 60 / BPM
N = round(BARS * 4 * BEAT * RATE)
rng = np.random.default_rng(20261211)
mix = np.zeros((N, 2), np.float64)
twopi = 2 * np.pi

def time(seconds):
    return np.arange(round(RATE * seconds)) / RATE

def roll_in(t, sec=.002):
    return np.minimum(t/sec, 1.0)**1.5

def band_noise(t, low, high):
    noise = rng.standard_normal(len(t))
    return sosfilt(butter(2, (low, high), btype="band", fs=RATE, output="sos"), noise)

def place(beat, wave, gain=1, pan=0):
    # Any event tail that crosses the boundary wraps rather than being chopped.
    i = (round(beat * BEAT * RATE) + np.arange(len(wave))) % N
    mix[i, 0] += wave * gain * np.sqrt((1-pan)/2)
    mix[i, 1] += wave * gain * np.sqrt((1+pan)/2)

def low_skin():
    t = time(.22)
    phi = twopi * (65*t + .96*(1-np.exp(-t/.018)))
    return roll_in(t) * (.85*np.sin(phi)*np.exp(-t/.076)
        +.19*np.sin(1.69*phi+.19)*np.exp(-t/.048)
        +.12*band_noise(t, 220, 940)*np.exp(-t/.022)) * (1-np.minimum(t/.22,1)**9)

def high_skin():
    t = time(.16)
    phi = twopi * (240*t + .29*(1-np.exp(-t/.010)))
    return roll_in(t,.0012)*(.42*np.sin(phi)*np.exp(-t/.048)
        +.18*np.sin(phi*1.74)*np.exp(-t/.037)
        +.58*band_noise(t,690,2720)*np.exp(-t/.023)) * (1-np.minimum(t/.16,1)**9)

def rim():
    t = time(.071)
    return roll_in(t,.0014)*(.46*np.sin(twopi*835*t)+.27*band_noise(t,1700,4800))*np.exp(-t/.015)*(1-np.minimum(t/.071,1)**9)

def hz(midi):
    return 440 * 2**((midi-69)/12)

def bass(midi, seconds):
    t = time(seconds)
    v = twopi * hz(midi) * t
    env = roll_in(t,.013)*np.minimum((seconds-t)/.045,1.0)**1.25 * (.80+.20*np.exp(-t/.08))
    harmonics = np.sin(v)+.23*np.sin(v*2)+.19*np.sin(v*3)+.065*np.sin(v*5)
    return np.tanh(harmonics * 1.18) * env

def stab(midis):
    t = time(.38)
    m = np.zeros_like(t)
    for midi in midis:
        p = twopi*hz(midi)*t
        m += (.58*np.sin(p+.05*np.sin(twopi*4*t))+.15*np.sin(p*2.004)+.09*np.sin(p*3.01))*np.exp(-t/.105)
    return m/len(midis) * roll_in(t,.012) * (1-np.minimum(t/.38,1)**8)

def spark(midi):
    t = time(.25)
    p = twopi*hz(midi)*t
    return (np.sin(p+.30*np.exp(-t/.032)*np.sin(p*2.02))+.19*np.sin(p*2.001))*roll_in(t,.008)*np.exp(-t/.064)*(1-np.minimum(t/.25,1)**6)

# E-flat minor bass movement with asymmetrical fills, varied every fourth bar.
roots = [39,39,35,37, 39,42,35,37, 39,39,35,37, 39,42,35,37]
for bar, root in enumerate(roots):
    b = bar*4
    doubles = [(0,.95),(1.50,.70),(2,.91),(3.25,.69)]
    if bar % 4 == 1:
        doubles = [(0,.96),(1.25,.65),(2.50,.84),(3.50,.72)]
    if bar % 4 == 3:
        doubles = [(0,.95),(1.50,.67),(2.75,.88),(3.50,.68)]
    for s,g in doubles:
        place(b+s,low_skin(),.39*g,-.08)
    high = [(.5,.46),(1,.85),(1.75,.56),(2.5,.53),(3,.94),(3.75,.51)]
    if bar in (3,7,11,15):
        high[-1:] = [(3.5,.51),(3.75,.74),(3.875,.45)]
    for i,(s,g) in enumerate(high):
        place(b+s+(0.009 if i%2==0 else -0.005),high_skin(),.22*g,.18 if i%2 else .28)
    for i,s in enumerate([.75,2.25] if bar%2 else [.75,2.75]):
        place(b+s,rim(),.068, -.47 if i else .46)
    basses = [(0,root,.51),(.75,root,.49),(1.75,root+7,.28),(2.25,root,.60),(3.25,root+12,.35)]
    if bar%4==3:
        basses = [(0,root,.52),(.75,root+7,.40),(1.5,root,.61),(2.75,root,.49),(3.5,root-2,.28)]
    for s,n,dur in basses:
        place(b+s+.028,bass(n,dur*BEAT),.219)
    if bar % 4 in (0,2) and bar != 8:
        for j,s in enumerate([1.25,3.50] if bar%4==0 else [2.875]):
            tone=stab((root+24,root+31,root+34))
            place(b+s,tone,.137 if j==0 else .09,-.22)
            place(b+s+.375,tone,.040,.41)
    if bar in (1,5,9,13):
        notes=[(2.0,66),(2.5,70),(3.25,68)] if bar<8 else [(1.75,73),(2.5,70),(3.0,66)]
        for i,(s,n) in enumerate(notes):
            wave=spark(n)
            place(b+s,wave,.076,.24)
            place(b+s+.50,wave,.025,-.36)
    if bar in (3,7,11,15):
        tone=stab((root+24,root+29,root+33))
        place(b+1.0,tone,.106,.27)
        place(b+1.5,tone,.043,-.37)

# Discontinuous toggles and compression are avoided; delay taps are circular.
dry = mix.copy()
for ms,gain in [(28,.045),(44,.032),(61,.020)]:
    mix += np.roll(dry[:,::-1],round(ms*RATE/1000),axis=0) * gain
mix = np.tanh(1.06 * mix)
mix -= mix.mean(axis=0,keepdims=True)
mix *= (10 ** (-5.8/20)) / np.max(np.abs(mix))
target=HERE.parents[1]/"assets"/"audio"/"battle"/"round-current.ogg"
target.parent.mkdir(parents=True,exist_ok=True)
subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(RATE),"-ac","2","-i","pipe:0",
   "-map_metadata","-1","-c:a","libvorbis","-q:a","4","-metadata","title=Round Current",
   "-metadata","comment=Original synthesized score for SmashFrnds; no external audio source material.",
   str(target)], input=np.asarray(mix,dtype="<f4").tobytes(), check=True)
decoded = subprocess.check_output(["ffmpeg","-v","error","-i",str(target),"-f","f32le","-acodec","pcm_f32le","pipe:1"])
a = np.frombuffer(decoded,"<f4").reshape(-1,2)
jump = np.max(np.abs(a[0]-a[-1])); typical = np.percentile(np.abs(np.diff(a,axis=0)),95)
print(f"Source={N} samples. Decoded={len(a)} samples. Duration={len(a)/RATE:.6f} s.")
print(f"True sample peak={20*np.log10(np.max(np.abs(a))):.2f} dBFS. Seam jump={jump:.6f}, 95th percentile within-loop sample difference={typical:.6f}.")
assert len(a)==N and jump<typical and np.max(np.abs(a)) < .63
