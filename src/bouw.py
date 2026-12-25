#!/usr/bin/env python3
"""Bouwt beide ROMs met rumble, versie 2 (A en B), uit de originele Metroid - Zero Mission (USA).

Gebruik:  python3 bouw.py <originele rom> <uitvoermap>
Nodig:    arm-none-eabi-as/ld/objcopy/nm in het PATH (of zet TOOLCHAIN=...).
"""
import hashlib
import os
import struct
import subprocess
import sys
import tempfile

import titel

ORIGINEEL_SHA1 = "5de8536afe1f0078ee6fe1089f890e8c7aa0a6e8"
ROM = 0x08000000
CODE_ADRES = 0x087F7800   # vrije ruimte: 0x087F7734 t/m 0x087FFFFF is 0xFF
CODE_MAX = 0x087FD000     # verder niet: de EZ-Flash-kernel zet zijn addon achteraan

# sectie: (adres, bytes die er in het origineel horen te staan)
HAKEN = {
    ".hook_ingang":     (0x08000000, "2e0000ea"),
    ".hook_header":     (0x080000C0, None),
    ".hook_agbmain":    (0x080004B4, "0149"),
    ".hook_softreset":  (0x08000804, "70b54e46454660b4"),
    ".hook_geluid":     (0x08003FAC, "70b5000409040c0c"),
    ".hook_projectile": (0x0804EDE4, "f0b54f464646c0b4"),
    ".hook_vblank":     (0x0808CAA8, "990a0008"),
}
HEADER_LENGTE = 0x34      # 0xC0-0xF3; de adressen vanaf 0xF4 blijven staan

VERSIES = {
    "Metroid ZM Rumble 2 A.gba": b"BMXE",
    "Metroid ZM Rumble 2 B.gba": b"V49E",
}


def assembleer(bron):
    """Geeft {sectie: bytes} van rumble.s, gelinkt op de echte adressen."""
    tc = os.environ.get("TOOLCHAIN", "arm-none-eabi-")
    with tempfile.TemporaryDirectory() as tmp:
        p = lambda naam: os.path.join(tmp, naam)
        plekken = dict(HAKEN, **{".text": (CODE_ADRES, None)})
        with open(p("link.ld"), "w") as f:
            f.write("SECTIONS {\n")
            for sectie, (adres, _) in sorted(plekken.items(), key=lambda s: s[1][0]):
                f.write(f"  {sectie} {adres:#x} : {{ *({sectie}) }}\n")
            f.write("  /DISCARD/ : { *(*) }\n}\n")
        subprocess.check_call([tc + "as", bron, "-o", p("rumble.o")])
        subprocess.check_call([tc + "ld", "-T", p("link.ld"), p("rumble.o"), "-o", p("rumble.elf")])
        uit = {}
        for sectie in plekken:
            subprocess.check_call([tc + "objcopy", "-O", "binary", "-j", sectie,
                                   p("rumble.elf"), p("deel.bin")])
            with open(p("deel.bin"), "rb") as f:
                uit[sectie] = f.read()
        return uit


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], "rb") as f:
        origineel = f.read()
    if hashlib.sha1(origineel).hexdigest() != ORIGINEEL_SHA1:
        sys.exit("Dit is niet de juiste ROM (SHA-1 klopt niet).")

    delen = assembleer(os.path.join(os.path.dirname(os.path.abspath(__file__)), "rumble.s"))
    rom = bytearray(origineel)

    for sectie, (adres, verwacht) in HAKEN.items():
        data, plek = delen[sectie], adres - ROM
        if sectie == ".hook_header":
            assert len(data) == HEADER_LENGTE, f"header is {len(data)} bytes"
        else:
            verwacht = bytes.fromhex(verwacht)
            assert len(data) == len(verwacht), sectie
            assert rom[plek:plek + len(data)] == verwacht, sectie
        rom[plek:plek + len(data)] = data

    code, plek = delen[".text"], CODE_ADRES - ROM
    assert CODE_ADRES + len(code) <= CODE_MAX
    assert set(rom[plek - 0x40:CODE_MAX - ROM]) == {0xFF}, "vrije ruimte is niet leeg"
    rom[plek:plek + len(code)] = code
    assert CODE_ADRES + len(code) <= titel.NIEUW
    lengte = titel.pas_toe(rom)
    assert titel.NIEUW + lengte <= CODE_MAX
    print(f"titelscherm RUMBLE MISSION: {lengte} bytes")

    os.makedirs(sys.argv[2], exist_ok=True)
    for naam, spelcode in VERSIES.items():
        rom[0xAC:0xB0] = spelcode
        rom[0xBD] = -(sum(rom[0xA0:0xBD]) + 0x19) & 0xFF
        with open(os.path.join(sys.argv[2], naam), "wb") as f:
            f.write(rom)
        print(f"{naam}: spelcode {spelcode.decode()}, checksum {rom[0xBD]:#04x}, "
              f"{len(code)} bytes nieuwe code, SHA-1 {hashlib.sha1(rom).hexdigest()}")


if __name__ == "__main__":
    main()
