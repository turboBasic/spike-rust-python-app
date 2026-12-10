import sys
import tomllib
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt

with Path(sys.argv[1]).open("rb") as source:
    data = tomllib.load(source)

figure, axes = plt.subplots()
axes.plot(data["x"], data["y"])
axes.set_title(data["title"])
figure.savefig(sys.argv[2])
