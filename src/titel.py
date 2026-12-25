#!/usr/bin/env python3
"""Maakt van "ZERO MISSION" op het titelscherm "RUMBLE MISSION".

R, M, E en MISSION worden uit de originele ROM zelf geknipt; alleen de U, B en L staan hier als tekening.
Tekens: . = doorzichtig, 1 = zwart, 3/4 = donkere rand, 8/9 = zachte hoekjes, a-d = de letter zelf (verloopt van boven naar beneden).
"""
import struct

GFX = 0x4470E0            # ingepakte tegels van het logo
VERWIJZING = 0x77604      # hier staat het adres van die tegels
NIEUW = 0x087F8000        # nieuwe tegels: vrije ruimte achter de rumble-code
RIJEN = range(79, 96)     # beeldlijnen van de onderste regel
X_OUD, X_NIEUW = 50, 39   # linkerkant van de oude en de nieuwe regel
GLINSTER = 0x77086        # movs r1, #x*4 >> 2: op deze x gaat de glinstering langs de laatste N omlaag
GLINSTER_X = (184, 196)   # oud, nieuw

U_BOVEN = ["4444444444", "aaa3443aaa", "bbb3443bbb", "bbb3443bbb", "bbb3443bbb"]
B = """44444444431 aaaaaaaa943 bbbbbbbbb94 bbbbbbbbbb9 bbba3333bbb ccca4444ccc ccccccccc94 cccccccccc9
       ddda3333ddd ddda4444ddd dddddddddd9 ddddddddd94 44444444444 33333333333 11111111111""".split()
L = """4444431111 aaa9431111 bbba431111 bbba431111 bbba431111 ccca431111 ccca431111 ccca431111
       ddda431111 ddda444444 dddddddd94 ddddddddd9 4444444444 3333333333 1111111111""".split()
E_RAND = "11. 11. 311 431 431 431 431 431 431 431 431 431 431 331 111".split()
TEKENS = ".123456789abcdef"


def uitpakken(b, o):
    n = b[o + 1] | b[o + 2] << 8 | b[o + 3] << 16
    assert b[o] == 0x10
    o += 4
    uit = bytearray()
    while len(uit) < n:
        vlag = b[o]
        o += 1
        for i in range(8):
            if len(uit) >= n:
                break
            if vlag & 0x80 >> i:
                a = b[o] << 8 | b[o + 1]
                o += 2
                for _ in range((a >> 12) + 3):
                    uit.append(uit[-(a & 0xFFF) - 1])
            else:
                uit.append(b[o])
                o += 1
    return uit


def inpakken(d):
    """LZ77 zoals de BIOS het wil; afstand minstens 2, want er wordt rechtstreeks in VRAM uitgepakt."""
    uit = bytearray(struct.pack("<I", len(d) << 8 | 0x10))
    i = 0
    while i < len(d):
        vlag, blok = 0, bytearray()
        for bit in range(8):
            if i >= len(d):
                break
            lengte = afstand = 0
            for m in range(18, 2, -1):
                if i + m > len(d):
                    continue
                j = d.rfind(d[i:i + m], max(0, i - 4096), i + m - 2)
                if j >= 0:
                    lengte, afstand = m, i - j
                    break
            if lengte:
                vlag |= 0x80 >> bit
                blok += struct.pack(">H", lengte - 3 << 12 | afstand - 1)
                i += lengte
            else:
                blok.append(d[i])
                i += 1
        uit.append(vlag)
        uit += blok
    return bytes(uit) + bytes(-len(uit) % 4)


def plek(x, y):
    return ((y // 8 - 5) * 32 + x // 8) * 32 + y % 8 * 4 + x % 8 // 2, 4 * (x & 1)


def lees(gfx, x, y):
    o, s = plek(x, y)
    return TEKENS[gfx[o] >> s & 15]


def regels(gfx):
    """De nieuwe onderste regel, als tekst per beeldlijn."""
    oud = ["".join(lees(gfx, x, y) for x in range(X_OUD, X_OUD + 136)) for y in RIJEN]
    uit = []
    for n, r in enumerate(oud):
        if n > 14:        # alleen het pootje van de R steekt hier nog uit
            uit.append("..." + r[29:54])
            continue
        tussen = {0: "11", 1: "14", 2: "34"}.get(n, r[40:42])
        rand = {0: "14"}.get(n, tussen)
        u = U_BOVEN[n] if n < len(U_BOVEN) else r[42:52]
        um = "44" if n == 0 else "43" if n < 5 else r[119:121]
        streep = r[28]
        regel = r[56:59] + r[29:40] + rand + u + um + r[59:73] + B[n] + streep + L[n] + streep + r[17:28] + E_RAND[n] + "."
        uit.append(regel + r[56:134])
        assert len(regel) == 80, (n, len(regel))
    return uit


def pas_toe(rom):
    gfx = uitpakken(rom, GFX)
    nieuw = regels(gfx)
    for y, regel in zip(RIJEN, nieuw):
        for x in range(240):
            i = x - X_NIEUW
            o, s = plek(x, y)
            gfx[o] = gfx[o] & ~(15 << s) | TEKENS.index(regel[i] if 0 <= i < len(regel) else ".") << s
    data = inpakken(bytes(gfx))
    assert uitpakken(data, 0) == gfx
    p = NIEUW - 0x08000000
    assert set(rom[p:p + len(data)]) == {0xFF}, "vrije ruimte is niet leeg"
    rom[p:p + len(data)] = data
    assert rom[VERWIJZING:VERWIJZING + 4] == struct.pack("<I", 0x08000000 + GFX)
    rom[VERWIJZING:VERWIJZING + 4] = struct.pack("<I", NIEUW)
    assert rom[GLINSTER:GLINSTER + 2] == bytes((GLINSTER_X[0], 0x21))
    rom[GLINSTER] = GLINSTER_X[1]
    return len(data)


if __name__ == "__main__":
    import sys
    g = uitpakken(open(sys.argv[1], "rb").read(), GFX)
    print("\n".join(regels(g)))
