extends RefCounted
## Authored silhouette beats for Block, Dodge, Light. Sampled from the combat
## clock, not an independent tween. Uses existing atlas poses/clip IDs, so the
## selected poses are already representable by the Wi-Fi snapshot format.
const TRACKS := {
	"porter":[[[&"idle",1],[&"block",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"heavy_attack",2],[&"run",0],[&"idle",1]]],
	"encore":[[[&"heavy_attack",0],[&"heavy_attack",1],[&"light_attack",0]], [[&"light_attack",1]],
		[[&"light_attack",2],[&"idle",1],[&"idle",0]]],
	"tail":[[[&"idle",0],[&"dodge",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"heavy_attack",2],[&"block",0],[&"idle",1]]],
	# Stretch, flick and recoil. The last third of the ribbon is the threat.
	"bobbin":[[[&"idle",1],[&"light_attack",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"block",0],[&"light_attack",2],[&"idle",1]]],
	# Raise both handles, close the lid, settle after the unprotected clap.
	"kiln_seal":[[[&"block",0],[&"heavy_attack",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"idle",1],[&"light_attack",2],[&"idle",0]]],
	# A small folded silhouette blooms in both directions. No blindness or flight.
	"wingflash":[[[&"light_attack",1],[&"block",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"idle",0],[&"block",0],[&"idle",1]]],
	# Curtain Bounce: coil, extend close to the floor, recoil into a high knee.
	"spring":[[[&"idle",1],[&"run",2],[&"heavy_attack",0]], [[&"heavy_attack",1],[&"light_attack",1]],
		[[&"run",0],[&"light_attack",2],[&"idle",0]]],
	# Lift the buoy overhead, drive it out, reel the arm back.
	"lifeline":[[[&"idle",1],[&"block",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"light_attack",1],[&"block",0],[&"idle",1]]],
	# Overhaul: brace, sink the mitt, drive up, then lower into stance.
	"jack":[[[&"block",0],[&"idle",1],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"light_attack",2],[&"heavy_attack",2],[&"idle",0]]],
	# Cinder Brake: lower into the lunge, commit with the broad fiery strike.
	"lunge":[[[&"idle",1],[&"dodge",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"run",3],[&"heavy_attack",2],[&"idle",0]]],
	# Silk Turn: open guard, gather the turn and release a clean leading palm.
	"palm":[[[&"block",0],[&"heavy_attack",0],[&"light_attack",0]], [[&"light_attack",1]],
		[[&"light_attack",2],[&"run",2],[&"idle",1]]],
	# Bell Gate: show the held shield before the separate shield-drive pose.
	"shield":[[[&"idle",1],[&"block",0],[&"block",0]], [[&"light_attack",1]],
		[[&"heavy_attack",2],[&"idle",1],[&"idle",0]]],
	# Dune Wake: brace and draw; release once, then let the moving wake read
	# while the archer remains in a post-shot pose.
	"sand":[[[&"idle",1],[&"light_attack",0],[&"heavy_attack",0]],
		[[&"heavy_attack",1],[&"heavy_attack",2],[&"heavy_attack",2],[&"light_attack",0]],
		[[&"light_attack",2],[&"idle",0],[&"idle",1]]],
	# Anchor Drop: Titan's clear double-arm raise and authored ground slam.
	"ring":[[[&"idle",1],[&"heavy_attack",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"dodge",0],[&"heavy_attack",2],[&"idle",1]]],
	# Cut Frame: compact low advance, short single slash, deceleration step.
	"slice":[[[&"dodge",0],[&"run",0],[&"run",2],[&"light_attack",0]], [[&"light_attack",1]],
		[[&"run",1],[&"light_attack",2],[&"idle",0]]],
	# Circuit Rung: show the charge before Volt's full arm extension.
	"pillar":[[[&"idle",0],[&"light_attack",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"heavy_attack",2],[&"light_attack",2],[&"idle",1]]],
	# Still Air: the hand gathers ice, releases it once and stays braced as
	# the shard line travels; no repeated attack pose during recovery.
	"shard":[[[&"block",0],[&"heavy_attack",0],[&"heavy_attack",0]],
		[[&"heavy_attack",1],[&"light_attack",0],[&"light_attack",0],[&"idle",1]],
		[[&"light_attack",2],[&"idle",1],[&"idle",0]]],
	# Briar Hinge: rooted preparation, broad fan, uncoil back to stance.
	"fan":[[[&"block",0],[&"light_attack",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"heavy_attack",2],[&"run",0],[&"idle",0]]],
	# Lantern Snuff: read the evasive retreat/dart before the single cut.
	"feint":[[[&"dodge",0],[&"dodge",0],[&"run",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"light_attack",2],[&"heavy_attack",2],[&"idle",1]]],
	# Closing Beat: drum ready, lift for the accent, strike, lower and stop.
	"pulse":[[[&"idle",1],[&"light_attack",0],[&"heavy_attack",0]], [[&"heavy_attack",1]],
		[[&"light_attack",2],[&"idle",1],[&"idle",0]]],
}

static func sample(move: Dictionary, elapsed: float) -> Dictionary:
	var track: Array = TRACKS.get(str(move.get("kind","")),[])
	if track.is_empty():
		return {"clip":&"idle","frame":0}
	var windup := float(move.windup)
	var active := float(move.active)
	var stage := 0
	var progress := elapsed/maxf(windup,0.001)
	if elapsed >= windup+active:
		stage = 2
		progress = (elapsed-windup-active)/maxf(float(move.recovery),0.001)
	elif elapsed >= windup:
		stage = 1
		progress = (elapsed-windup)/maxf(active,0.001)
	var beats: Array = track[stage]
	var pose: Array = beats[clampi(floori(progress*beats.size()),0,beats.size()-1)]
	return {"clip":pose[0],"frame":pose[1]}
