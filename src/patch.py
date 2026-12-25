#!/usr/bin/env python3
"""Maakt een BPS-patch: patch.py <originele rom> <aangepaste rom> <uitvoer.bps>

De ROMs zijn even groot en er schuift niets op. In de patch staan dus alleen de gewijzigde bytes;
stukken die al ergens in de originele ROM staan, worden als verwijzing opgeslagen.
"""
import struct
import sys
import zlib


def getal(n):
    uit = bytearray()
    while True:
        x, n = n & 0x7F, n >> 7
        if not n:
            return bytes(uit) + bytes([x | 0x80])
        uit.append(x)
        n -= 1


def maak(bron, doel, buurt=(0x446000, 0x450000)):
    assert len(bron) == len(doel)
    uit = bytearray(b"BPS1" + getal(len(bron)) + getal(len(doel)) + getal(0))
    los, kopie, i, n = bytearray(), 0, 0, len(doel)
    stuk = bron[slice(*buurt)]

    def leeg():
        if los:
            uit.extend(getal(len(los) - 1 << 2 | 1) + los)
            los.clear()

    while i < n:
        gelijk = 0
        while i + gelijk < n and bron[i + gelijk] == doel[i + gelijk]:
            gelijk = min(n - i, gelijk + 4096) if bron[i + gelijk:i + gelijk + 4096] == doel[i + gelijk:i + gelijk + 4096] else gelijk + 1
        if gelijk >= 4 or i + gelijk == n and gelijk:
            leeg()
            uit += getal(gelijk - 1 << 2)
            i += gelijk
            continue
        lengte, plek = 0, -1
        while i + lengte < n:
            p = stuk.find(doel[i:i + lengte + 1])
            if p < 0:
                break
            lengte, plek = lengte + 1, p
        if lengte >= 8:
            leeg()
            verschil = plek + buurt[0] - kopie
            uit += getal(lengte - 1 << 2 | 2) + getal(abs(verschil) << 1 | (verschil < 0))
            kopie = plek + buurt[0] + lengte
            i += lengte
        else:
            los.append(doel[i])
            i += 1
    leeg()
    uit += struct.pack("<II", zlib.crc32(bron), zlib.crc32(doel))
    return bytes(uit + struct.pack("<I", zlib.crc32(uit)))


if __name__ == "__main__":
    a, b = (open(p, "rb").read() for p in sys.argv[1:3])
    p = maak(a, b)
    open(sys.argv[3], "wb").write(p)
    print(sys.argv[3], len(p), "bytes")
