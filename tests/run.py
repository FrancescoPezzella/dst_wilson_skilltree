# /// script
# requires-python = ">=3.12,<3.14"
# dependencies = ["lupa"]
# ///
"""Testrunner voor de mod. Gebruik vanuit de modmap:

    uv run tests/run.py              alle tests
    uv run tests/run.py --snapshot   leg het huidige gedrag opnieuw vast

De tests draaien in Lua 5.1 en lezen vanilla-code rechtstreeks uit scripts.zip.
Staat de mod niet in de mods-map van DST, zet dan DST_SCRIPTS op het pad naar scripts.zip.
"""
import os
import struct
import subprocess
import sys
import zipfile
from pathlib import Path

import lupa.lua51 as lupa

TESTS = Path(__file__).resolve().parent
MOD = TESTS.parent
ZIP = Path(os.environ.get("DST_SCRIPTS", MOD.parent.parent / "data/databundles/scripts.zip"))
SNAPSHOT = TESTS / "snapshot.txt"
CODERING = "latin-1"  # behoudt elke byte, ook in vreemde vanilla-strings

vanilla = zipfile.ZipFile(ZIP)
vanilla_namen = set(vanilla.namelist())

# Exacte hoofdletters zijn belangrijk: Linux-servers zijn daar streng op, Windows niet.
mod_bestanden = set(
    subprocess.run(
        ["git", "ls-files", "-co", "--exclude-standard"],
        cwd=MOD, check=True, capture_output=True, text=True,
    ).stdout.splitlines()
)


def lees_mod(pad):
    if pad not in mod_bestanden or not (MOD / pad).is_file():
        return None
    return (MOD / pad).read_bytes().decode(CODERING).replace("\r\n", "\n")


def lees_vanilla(pad):
    return vanilla.read(pad).decode(CODERING) if pad in vanilla_namen else None


def nieuwe_lua():
    lua = lupa.LuaRuntime(encoding=CODERING)
    g = lua.globals()
    g.lees_mod, g.lees_vanilla = lees_mod, lees_vanilla
    lua.execute(lees_mod("tests/omgeving.lua"))
    return lua


# --- Globals uit Lua 5.1-bytecode halen ------------------------------------------

class Bytecode:
    """Leest de uitvoer van string.dump en verzamelt gelezen en geschreven globals."""

    def __init__(self, data):
        self.d, self.p = data, 12
        self.int, self.size_t = data[7], data[8]
        self.gelezen, self.geschreven = {}, set()
        self.functie()

    def neem(self, n):
        self.p += n
        return self.d[self.p - n:self.p]

    def getal(self, n=None):
        return int.from_bytes(self.neem(n or self.int), "little")

    def tekst(self):
        return self.neem(self.getal(self.size_t))[:-1].decode(CODERING)

    def functie(self):
        self.tekst()
        self.getal(), self.getal()
        self.neem(4)
        code = struct.unpack("<%dI" % (n := self.getal()), self.neem(4 * n))
        constanten = []
        for _ in range(self.getal()):
            soort = self.getal(1)
            constanten.append(
                self.getal(1) if soort == 1 else self.neem(8) if soort == 3
                else self.tekst() if soort == 4 else None)
        for _ in range(self.getal()):
            self.functie()
        regels = [self.getal() for _ in range(self.getal())]
        for _ in range(self.getal()):
            self.tekst(), self.getal(), self.getal()
        for _ in range(self.getal()):
            self.tekst()
        for i, instructie in enumerate(code):
            op, naam = instructie & 0x3F, instructie >> 14
            if op == 5:
                self.gelezen.setdefault(constanten[naam], regels[i])
            elif op == 7:
                self.geschreven.add(constanten[naam])


def test_globals():
    """Elke global moet bestaan in de omgeving waarin het bestand draait."""
    import re
    lua = lupa.LuaRuntime(encoding=None)
    dump = lua.eval("function(s, n) return string.dump(assert(loadstring(s, n))) end")
    code = {p: Bytecode(dump((MOD / p).read_bytes(), p.encode()))
            for p in sorted(mod_bestanden)
            if p.endswith(".lua") and not p.startswith("tests/") and p != "modinfo.lua"
            and (MOD / p).is_file()}

    modenv = set(re.findall(r"env\.(\w+)\s*=", lees_vanilla("scripts/modutil.lua")))
    mods = lees_vanilla("scripts/mods.lua")
    begin = mods.index("local env =")
    modenv |= set(re.findall(r"^\s*(\w+)\s*=", mods[begin:mods.index("env.env = env")], re.M))
    modenv |= {"modimport", "env"}
    for p, b in code.items():
        if not p.startswith("scripts/"):
            modenv |= b.geschreven

    spel = set("""
        Asset CreateEntity EQUIPSLOTS MakeInventoryPhysics Prefab RADIANS STRINGS SpawnPrefab
        TheGenericKV TheWorld TUNING ipairs math pairs print require table
    """.split())

    fouten = []
    for p, b in code.items():
        in_spel = p.startswith("scripts/")
        fouten += [f"{p}:{r}: onbekende global '{n}'" for n, r in b.gelezen.items()
                   if n not in (spel if in_spel else modenv)]
        if in_spel:
            fouten += [f"{p}: schrijft global '{n}' (vergeten local?)" for n in b.geschreven]
    assert not fouten, "\n".join(fouten)


def test_snapshot():
    """Recepten, craftingvolgorde, teksten, tuning, assets en hooks blijven gelijk."""
    import difflib
    nieuw = nieuwe_lua().eval("momentopname()")
    if "--snapshot" in sys.argv:
        SNAPSHOT.write_bytes(nieuw.encode(CODERING))
    oud = SNAPSHOT.read_bytes().decode(CODERING).replace("\r\n", "\n")
    verschil = list(difflib.unified_diff(
        oud.splitlines(), nieuw.splitlines(), "vastgelegd", "nu", lineterm="", n=0))
    assert not verschil, "\n".join(verschil)


def main():
    tests = [("globals", test_globals), ("snapshot", test_snapshot)]
    for pad in sorted(TESTS.glob("test_*.lua")):
        try:
            lua = nieuwe_lua()
        except lupa.LuaError as fout:
            def test_laden(fout=fout):
                raise fout
            tests.append((f"{pad.stem[5:]}: mod laden", test_laden))
            continue
        for naam, fn in sorted(lua.execute(lees_mod(f"tests/{pad.name}")).items()):
            tests.append((f"{pad.stem[5:]}: {naam}", fn))
    mislukt = 0
    for naam, fn in tests:
        try:
            fn()
            print("  OK    ", naam)
        except (AssertionError, lupa.LuaError) as fout:
            mislukt += 1
            print("  FOUT  ", naam, "\n          " + str(fout).replace("\n", "\n          "))
    print(f"\n{len(tests) - mislukt} geslaagd, {mislukt} mislukt")
    return 1 if mislukt else 0


if __name__ == "__main__":
    sys.exit(main())
