#!/usr/bin/env python3
import math, os

DEMO_DIR = os.path.expanduser("~/aura3d-aga-engine/demo_v1")
OUT_MESH = os.path.join(DEMO_DIR, "aura_showcase_meshes.i")
OUT_TEX  = os.path.join(DEMO_DIR, "uv_textures.bin")
OUT_PAL  = os.path.join(DEMO_DIR, "pal256.bin")
OUT_LUT  = os.path.join(DEMO_DIR, "shade_lut_v2.bin")

def build_palette_and_lut():
    ramps = [
        ((3, 6, 15),    (14, 24, 46)),     # 0: Kosmos (kolor 0 = gleboki granat)
        ((20, 26, 36),  (228, 240, 255)),  # 1: Polerowany Tytan / Chrom (16..31)
        ((36, 22, 6),   (255, 215, 90)),   # 2: Zloto / Mosiadz (32..47)
        ((6, 30, 40),   (90, 250, 255)),   # 3: Cyjan Plazmowy (48..63)
        ((32, 10, 14),  (255, 95, 110)),   # 4: Karmazyn Bojowy (64..79)
        ((40, 40, 48),  (255, 255, 255)),  # 5: Gwiazdy / Rozblyski (80..95)
    ]
    pal = bytearray(256 * 3)
    for r_idx, (c0, c1) in enumerate(ramps):
        for s in range(16):
            t = (s / 15.0) ** 1.12
            idx = r_idx * 16 + s
            pal[idx*3 + 0] = int(c0[0] + (c1[0] - c0[0]) * t)
            pal[idx*3 + 1] = int(c0[1] + (c1[1] - c0[1]) * t)
            pal[idx*3 + 2] = int(c0[2] + (c1[2] - c0[2]) * t)
    with open(OUT_PAL, "wb") as f:
        f.write(pal)

    lut = bytearray(16 * 256)
    for lvl in range(16):
        for px in range(256):
            if px == 0:
                lut[lvl * 256 + px] = 0
                continue
            ramp = px // 16
            base_s = px % 16
            shaded = min(15, max(1, int(round(base_s * (0.28 + 0.85 * (lvl / 15.0))))))
            lut[lvl * 256 + px] = ramp * 16 + shaded
    with open(OUT_LUT, "wb") as f:
        f.write(lut)

def build_textures():
    tex_bank = bytearray()
    # Tex 0: Plyty pancerza tytanowego ze spawami i nitami (ramp 1 = 16..31)
    t0 = bytearray(64 * 64)
    for y in range(64):
        for x in range(64):
            if x in (0, 31, 32, 63) or y in (0, 31, 32, 63):
                val = 18
            elif x in (1, 33) or y in (1, 33):
                val = 30
            elif (x in (4, 27, 36, 59)) and (y in (4, 27, 36, 59)):
                val = 31
            else:
                val = 23 + ((x ^ y) & 3)
            t0[y * 64 + x] = val
    tex_bank.extend(t0)

    # Tex 1: Zloto-cyjanowa matryca reaktora (ramp 2 = 32..47, ramp 3 = 48..63)
    t1 = bytearray(64 * 64)
    for y in range(64):
        for x in range(64):
            dx, dy = abs(x - 32), abs(y - 32)
            if x % 16 == 0 or y % 16 == 0:
                t1[y * 64 + x] = 62
            elif dx < 11 and dy < 11:
                t1[y * 64 + x] = 46
            else:
                t1[y * 64 + x] = 36 + ((x + y) & 7)
    tex_bank.extend(t1)

    # Tex 2: Karmazynowo-tytanowe pasy taktyczne (ramp 4 = 64..79)
    t2 = bytearray(64 * 64)
    for y in range(64):
        for x in range(64):
            if ((x + y) // 8) % 2 == 0:
                t2[y * 64 + x] = 74 + (x & 3)
            else:
                t2[y * 64 + x] = 24 + (y & 3)
    tex_bank.extend(t2)

    with open(OUT_TEX, "wb") as f:
        f.write(tex_bank)

def face_shade(v0, v1, v2):
    ux, uy, uz = v1[0]-v0[0], v1[1]-v0[1], v1[2]-v0[2]
    vx, vy, vz = v2[0]-v0[0], v2[1]-v0[1], v2[2]-v0[2]
    nx = uy * vz - uz * vy
    ny = uz * vx - ux * vz
    nz = ux * vy - uy * vx
    ln = math.sqrt(nx*nx + ny*ny + nz*nz) or 1.0
    nx, ny, nz = nx/ln, ny/ln, nz/ln
    lx, ly, lz = -0.45, -0.55, -0.70
    dot = max(0.0, nx*lx + ny*ly + nz*lz)
    spec = dot ** 3
    return min(15, max(2, int(round(3 + dot * 8 + spec * 4))))

def gen_trefoil(scale=22.0, r=11.0, nu=48, nv=10):
    verts, tris = [], []
    pts = []
    for i in range(nu):
        t = (2.0 * math.pi * i) / nu
        x = (math.sin(t) + 2.0 * math.sin(2.0 * t)) * scale
        y = (math.cos(t) - 2.0 * math.cos(2.0 * t)) * scale
        z = (-math.sin(3.0 * t)) * scale * 1.15
        pts.append((x, y, z))
    for i in range(nu):
        p_prev = pts[(i - 1) % nu]
        p_curr = pts[i]
        p_next = pts[(i + 1) % nu]
        tx, ty, tz = p_next[0]-p_prev[0], p_next[1]-p_prev[1], p_next[2]-p_prev[2]
        tl = math.sqrt(tx*tx + ty*ty + tz*tz) or 1.0
        tx, ty, tz = tx/tl, ty/tl, tz/tl
        ux, uy, uz = 0.0, 1.0, 0.0
        bx = ty * uz - tz * uy
        by = tz * ux - tx * uz
        bz = tx * uy - ty * ux
        bl = math.sqrt(bx*bx + by*by + bz*bz) or 1.0
        bx, by, bz = bx/bl, by/bl, bz/bl
        nx = by * tz - bz * ty
        ny = bz * tx - bx * tz
        nz = bx * ty - by * tx
        for j in range(nv):
            a = (2.0 * math.pi * j) / nv
            ca, sa = math.cos(a), math.sin(a)
            vx = p_curr[0] + r * (ca * nx + sa * bx)
            vy = p_curr[1] + r * (ca * ny + sa * by)
            vz = p_curr[2] + r * (ca * nz + sa * bz)
            verts.append((int(round(vx)), int(round(vy)), int(round(vz))))
    for i in range(nu):
        ni = (i + 1) % nu
        for j in range(nv):
            nj = (j + 1) % nv
            p0, p1, p2, p3 = i * nv + j, ni * nv + j, ni * nv + nj, i * nv + nj
            tid = 1 if (i % 6 == 0) else (2 if (i % 6 == 3) else 0)
            tris.append((p0, p2, p3, 2, 2, 61, 61, 2, 61, tid, face_shade(verts[p0], verts[p2], verts[p3])))
            tris.append((p0, p1, p2, 2, 2, 61, 2, 61, 61, tid, face_shade(verts[p0], verts[p1], verts[p2])))
    return verts, tris

def gen_torus(R=50.0, r=17.0, nu=28, nv=14):
    verts, tris = [], []
    for i in range(nu):
        u = (2.0 * math.pi * i) / nu
        cu, su = math.cos(u), math.sin(u)
        for j in range(nv):
            v = (2.0 * math.pi * j) / nv
            cv, sv = math.cos(v), math.sin(v)
            verts.append((int(round((R + r * cv) * cu)), int(round(r * sv)), int(round((R + r * cv) * su))))
    for i in range(nu):
        ni = (i + 1) % nu
        for j in range(nv):
            nj = (j + 1) % nv
            p0, p1, p2, p3 = i * nv + j, ni * nv + j, ni * nv + nj, i * nv + nj
            tid = 1 if (i % 7 == 0) else 0
            tris.append((p0, p2, p3, 2, 2, 61, 61, 2, 61, tid, face_shade(verts[p0], verts[p2], verts[p3])))
            tris.append((p0, p1, p2, 2, 2, 61, 2, 61, 61, tid, face_shade(verts[p0], verts[p1], verts[p2])))
    return verts, tris

def gen_starfighter():
    # Szczegolowy mysliwiec Aether Falcon 3D (kadlub, dziob, kabina, skrzydla delta, silniki)
    verts = [
        (0, -2, 82),     # 0: czubek dziobu
        (-10, -5, 42),   # 1: przedni kadlub L
        (10, -5, 42),    # 2: przedni kadlub P
        (10, 6, 42),     # 3: spod dziobu P
        (-10, 6, 42),    # 4: spod dziobu L
        (0, -13, 18),    # 5: szczyt kabiny
        (-16, -6, 8),    # 6: bok kadluba L
        (16, -6, 8),     # 7: bok kadluba P
        (16, 8, 8),      # 8: spod kadluba P
        (-16, 8, 8),     # 9: spod kadluba L
        (-68, 2, -28),   # 10: koncowka skrzydla L
        (68, 2, -28),    # 11: koncowka skrzydla P
        (-68, 5, -38),   # 12: tylna krawedz skrzydla L
        (68, 5, -38),    # 13: tylna krawedz skrzydla P
        (-18, -7, -46),  # 14: rufa gora L
        (18, -7, -46),   # 15: rufa gora P
        (18, 8, -46),    # 16: rufa dol P
        (-18, 8, -46),   # 17: rufa dol L
        (0, -28, -44),   # 18: statecznik pionowy szczyt
        (0, -7, -24),    # 19: statecznik przod
    ]
    raw_tris = [
        (0, 2, 1, 0), (0, 3, 2, 0), (0, 4, 3, 0), (0, 1, 4, 0),
        (1, 2, 5, 1), (2, 7, 5, 1), (5, 6, 1, 1), (5, 7, 15, 0),
        (5, 15, 14, 0), (5, 14, 6, 0),
        (2, 3, 8, 0), (2, 8, 7, 0), (1, 6, 9, 0), (1, 9, 4, 0),
        (4, 9, 8, 0), (4, 8, 3, 0),
        (7, 8, 16, 0), (7, 16, 15, 0), (6, 14, 17, 0), (6, 17, 9, 0),
        (9, 17, 16, 0), (9, 16, 8, 0),
        # Skrzydla delta (gora + dol)
        (6, 14, 12, 2), (6, 12, 10, 2), (10, 12, 9, 0), (12, 17, 9, 0),
        (7, 11, 13, 2), (7, 13, 15, 2), (11, 8, 13, 0), (13, 8, 16, 0),
        # Statecznik pionowy + dysze rufowe
        (19, 18, 14, 2), (19, 15, 18, 2),
        (14, 15, 16, 1), (14, 16, 17, 1),
    ]
    tris = []
    for i0, i1, i2, tid in raw_tris:
        sh = face_shade(verts[i0], verts[i1], verts[i2])
        tris.append((i0, i1, i2, 2, 2, 61, 2, 61, 61, tid, sh))
    return verts, tris

def gen_orb_core(R=18.0, nu=14, nv=8):
    verts, tris = [], []
    for j in range(nv + 1):
        phi = (math.pi * j) / nv
        sp, cp = math.sin(phi), math.cos(phi)
        for i in range(nu):
            theta = (2.0 * math.pi * i) / nu
            verts.append((int(round(R * sp * math.cos(theta))), int(round(R * cp)), int(round(R * sp * math.sin(theta)))))
    for j in range(nv):
        for i in range(nu):
            ni = (i + 1) % nu
            p0, p1, p2, p3 = j * nu + i, j * nu + ni, (j + 1) * nu + ni, (j + 1) * nu + i
            if j > 0:
                tris.append((p0, p1, p2, 2, 2, 61, 2, 61, 61, 1, face_shade(verts[p0], verts[p1], verts[p2])))
            if j < nv - 1:
                tris.append((p0, p2, p3, 2, 2, 61, 61, 2, 61, 1, face_shade(verts[p0], verts[p2], verts[p3])))
    return verts, tris

def write_mesh(f, name, verts, tris):
    f.write(f"{name}_vert_count equ {len(verts)}\n    cnop 0,4\n{name}_verts:\n")
    for vx, vy, vz in verts:
        f.write(f"    dc.w {vx},{vy},{vz}\n")
    f.write(f"{name}_uv_mesh:\n    dc.w {len(tris)}\n")
    for i0, i1, i2, u0, v0, u1, v1, u2, v2, tid, sh in tris:
        f.write(f"    dc.w {i0},{i1},{i2}\n    dc.b {u0},{v0},{u1},{v1},{u2},{v2}\n    dc.w {tid},{sh}\n")

build_palette_and_lut()
build_textures()
with open(OUT_MESH, "w", encoding="utf-8") as f:
    write_mesh(f, "trefoil3d", *gen_trefoil())
    write_mesh(f, "fighter3d", *gen_starfighter())
    write_mesh(f, "torus3d", *gen_torus())
    write_mesh(f, "orb3d", *gen_orb_core())
print("[OK] Wygenerowano 4 profesjonalne modele 3D (Trefoil, Mysliwiec Aether Falcon, Reaktor Torus, Rdzen)!")
