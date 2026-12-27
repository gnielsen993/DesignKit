"""Compare the resolved Stack sample colors in SpectrumColors.csv. Standard library only."""
import csv
import itertools
import math
from functools import lru_cache
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODES = ("light", "dark")
WEIGHTS = (0.40, 0.20, 0.30, 0.10)  # ground, card, accent, ink


@lru_cache(None)
def oklab(rgb):
    def linear(value):
        x = value / 255
        return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4

    r, g, b = map(linear, bytes.fromhex(rgb))
    l = (0.4122214708*r + 0.5363325363*g + 0.0514459929*b) ** (1/3)
    m = (0.2119034982*r + 0.6806995451*g + 0.1073969566*b) ** (1/3)
    s = (0.0883024619*r + 0.2817188376*g + 0.6299787005*b) ** (1/3)
    return (0.2104542553*l + 0.793617785*m - 0.0040720468*s,
            1.9779984951*l - 2.428592205*m + 0.4505937099*s,
            0.0259040371*l + 0.7827717662*m - 0.808675766*s)


def score(first, second, omit_lightness=False):
    start = 1 if omit_lightness else 0
    return sum(100 * weight * math.dist(oklab(a)[start:], oklab(b)[start:])
               for weight, a, b in zip(WEIGHTS, first, second, strict=True))


def main():
    palettes = {}
    with (ROOT / "SpectrumColors.csv").open() as source:
        rows = csv.reader(source)
        next(rows)
        for family, name, mode, *colors in rows:
            assert mode in MODES and mode not in palettes.setdefault(name, {})
            palettes[name][mode] = colors
    assert all(set(p) == set(MODES) for p in palettes.values())
    with (ROOT / "SpectrumPairs.csv").open("w", newline="") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow(["First", "Second", "Light", "Dark", "Light without L", "Dark without L", "Review"])
        for a, b in itertools.combinations(palettes, 2):
            values = [score(palettes[a][mode], palettes[b][mode], omit)
                      for omit in (False, True) for mode in MODES]
            day, night, hue_day, hue_night = values
            flags = []
            if max(day, night) <= 5:
                flags.append("Both")
            elif min(day, night) <= 3:
                flags.append("Light" if day < night else "Dark")
            if max(hue_day, hue_night) <= 2:
                flags.append("Similar color")
            writer.writerow([a, b, *(f"{v:.3f}" for v in values), " + ".join(flags) or "-"])


if __name__ == "__main__":
    main()
