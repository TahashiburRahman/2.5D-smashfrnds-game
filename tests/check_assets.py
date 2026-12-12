#!/usr/bin/env python3
"""Dependency-free asset contract checks from the repository root."""
import hashlib, json, re, struct, zlib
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
# These are the playable slots for this release. Taal is loaded from the
# independently approved bundle and inserted at its stable LAN slot.
expected = [
    'blaze', 'meilin', 'aegis', 'dune', 'titan', 'nyx', 'volt', 'frost', 'thorn', 'shade',
    'taal', 'rivet', 'kheya', 'pivvi', 'jori', 'kiln', 'nuri', 'orrik', 'benu', 'ghum',
]
manifest = (ROOT/'scripts/roster_manifest.gd').read_text(encoding='utf-8')
manifest_ids = re.search(r'^const IDS := (\[[^\]]*\])', manifest, re.M)
manifest_taal_slot = re.search(r'^const TAAL_SLOT := (\d+)\s*$', manifest, re.M)
assert manifest_ids and json.loads(manifest_ids.group(1)) == expected
assert manifest_taal_slot and int(manifest_taal_slot.group(1)) == expected.index('taal')
expected_disk = [fighter_id for fighter_id in expected if fighter_id != 'taal']
assert [c['id'] for c in roster['characters']] == expected_disk
assert [c['id'] for c in meta['fighters']] == expected_disk
profiles = json.loads((CHAR/'combat_profiles.json').read_text(encoding='utf-8'))['fighters']
assert set(profiles) == set(expected_disk)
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
# The separate Taal loader expects reviewed RGBA art and this exact atlas
# grid/anchor. Validate the raw files, not just its approval metadata.
taal = ROOT/'extras/taal'
taal_art = taal/'art'
approval = json.loads((taal_art/'approved.json').read_text(encoding='utf-8'))
assert approval['id'] == 'taal'
for name, key, size in [
    ('taal.png', 'portrait_sha256', (512, 512)),
    ('taal_animations.png', 'atlas_sha256', (1024, 1024)),
]:
    path = taal_art/name
    png(path, size, True)
    assert hashlib.sha256(path.read_bytes()).hexdigest() == approval[key], path
taal_visuals = (taal/'taal_visuals.gd').read_text(encoding='utf-8')
assert re.search(r'"grid":\{"columns":4,"rows":4,"cell_width":256,"cell_height":256\}', taal_visuals)
assert re.search(r'"anchor_px":\[128,224\]', taal_visuals)

# Authored overscan: center crop to the current screen, not pre-stretch to 16:9.
for name in ['sunset_neon_rooftop_arena.png','forest_ruins_arena.png','golden_bazaar_sunset_arena.png']:
    png(ROOT/'assets/maps'/name,(1536,1024))
print(f'PASS {len(expected)} roster slots, {2 * len(expected) + 3} PNG images and animation contracts')
