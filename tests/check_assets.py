#!/usr/bin/env python3
"""Dependency-free asset contract checks from the repository root."""
import json, struct, zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CHAR = ROOT / 'assets/characters'
ANIM = CHAR / 'animations'

def png(path, expected, rgba=False):
    data = path.read_bytes()
    assert data[:8] == bytes.fromhex('89504e470d0a1a0a'), path
    offset = 8
    dimensions = None
    while offset < len(data):
        length, kind = struct.unpack_from('>I4s', data, offset)
        payload = data[offset+8:offset+8+length]
        crc, = struct.unpack_from('>I', data, offset+8+length)
        assert zlib.crc32(kind+payload) & 0xffffffff == crc, (path,kind)
        if kind == b'IHDR':
            dimensions = struct.unpack_from('>II',payload)
            if expected is not None:
                assert dimensions == expected, (path,dimensions,expected)
            if rgba:
                assert payload[9] == 6, path
        offset += length+12
        if kind == b'IEND':
            assert offset == len(data), path
            break
    else:
        raise AssertionError(f'No IEND: {path}')
    assert dimensions is not None
    print('PASS',path.relative_to(ROOT),dimensions)
    return dimensions

roster = json.loads((CHAR/'roster.json').read_text(encoding='utf-8'))
meta = json.loads((ANIM/'animations.json').read_text(encoding='utf-8'))
ids = {c['id'] for c in roster['characters']}
assert ids == {'blaze','meilin','aegis','dune','titan','nyx','volt','frost','thorn','shade'}
assert len(roster['characters']) == len(ids) == 10
assert {c['id'] for c in meta['fighters']} == ids
required_clips = {'idle','run','jump','fall','light_attack','heavy_attack','block','dodge','hit','knockout'}
for c in roster['characters']:
    png(CHAR/c['sprite'],tuple(c.get('canvas_px',roster['canvas_px'])),True)
for c in meta['fighters']:
    grid = c.get('grid',meta['grid'])
    cols,rows,w,h = [grid[k] for k in ['columns','rows','cell_width','cell_height']]
    assert all(isinstance(v,int) and v>0 for v in (cols,rows,w,h))
    assert cols*w<=4096 and rows*h<=4096, c['id']
    anchor = c.get('anchor_px',meta['anchor_px'])
    assert len(anchor)==2 and anchor[0]==w/2 and 0<=anchor[1]<=h, c['id']
    assert 0<c.get('display_cell_height',172.8)<=300
    clips = c.get('clips',meta['clips'])
    assert set(clips)==required_clips
    for name,clip in clips.items():
        assert clip['frames'] and all(isinstance(i,int) and 0<=i<cols*rows for i in clip['frames']), (c['id'],name)
        assert clip['fps']>0 and isinstance(clip['loop'],bool), name
    assert c['sheet'] == c['id']+'_animations.png'
    png(ANIM/c['sheet'],(cols*w,rows*h),True)
# Authored overscan: center crop to the current screen, not pre-stretch to 16:9.
for name in ['sunset_neon_rooftop_arena.png','forest_ruins_arena.png','golden_bazaar_sunset_arena.png']:
    png(ROOT/'assets/maps'/name,(1536,1024))
print('PASS roster, animation contract and 23 PNG images')
