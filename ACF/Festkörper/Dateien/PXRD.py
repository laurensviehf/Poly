from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter
import numpy as np

# LaTeX-typische Schriftart (Computer Modern / Serif) ohne externe TeX-Installation
plt.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Computer Modern Roman", "CMU Serif", "DejaVu Serif"],
    "mathtext.fontset": "cm",
    "axes.formatter.use_locale": False,
})

# Ordner des Skripts (mit Fallback auf den PXRD-Unterordner)
base_dir = Path(__file__).resolve().parent
data_dir = base_dir / "PXRD" if (base_dir / "PXRD").is_dir() else base_dir

output_dir = data_dir / "Graphen"
output_dir.mkdir(parents=True, exist_ok=True)

datasets = [
    {
        "exp_label": "VSe (Messung)",
        "exp_file": data_dir / "AC3_2026_B01_FelixLaurens_VSe_sum.xy",
        "exp_color": "tab:blue",
        "sims": [
            {
                "label": "VSe (ICSD 169871, berechnet)",
                "file": data_dir / "ICSD_CollCode169871_VSe.xy",
                "color": "tab:cyan",
                "linestyle": "-",
                "zorder": 3,
            },
            {
                "label": r"$\mathrm{V_3Se_4}$ (ICSD 604387, berechnet)",
                "file": data_dir / "ICSD_CollCode604387_V3Se4.xy",
                "color": "tab:green",
                "linestyle": "-",
                "zorder": 4,
            },
        ],
        "out_name": "pxrd_vse_uebereinander.png",
    },
    {
        "exp_label": r"$\mathrm{VSe_2}$ (Messung)",
        "exp_file": data_dir / "AC3_2026_B01_FelixLaurens_VSe2_sum.xy",
        "exp_color": "tab:orange",
        "sims": [
            {
                "label": r"$\mathrm{VSe_2}$ (ICSD 86520, berechnet)",
                "file": data_dir / "ICSD_CollCode86520_VSe2.xy",
                "color": "tab:red",
                "linestyle": "-",
                "zorder": 3,
            },
        ],
        "out_name": "pxrd_vse2_uebereinander.png",
    },
]


def comma_formatter(val: float, _pos: int) -> str:
    """Formatiert Tick-Beschriftungen mit Komma statt Punkt."""
    if np.isclose(val, 0.0):
        return "0"
    text = f"{val:.4f}".rstrip("0").rstrip(".")
    return text.replace(".", ",")


def load_xy(path: Path) -> tuple[np.ndarray, np.ndarray]:
    """Lädt zweispaltige PXRD-Daten (2Theta, Intensität) aus einer .xy-Datei."""
    if not path.exists():
        raise FileNotFoundError(f"Datei nicht gefunden: {path}")

    rows: list[tuple[float, float]] = []
    with path.open("r", encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith(("#", ";", "%")):
                continue
            parts = line.replace(",", ".").replace(";", " ").split()
            if len(parts) < 2:
                continue
            try:
                x, y = float(parts[0]), float(parts[1])
                rows.append((x, y))
            except ValueError:
                continue

    if not rows:
        raise ValueError(f"Keine gültigen Zahlenwerte in {path} gefunden.")

    data = np.asarray(rows, dtype=float)
    return data[:, 0], data[:, 1]


def normalize(y: np.ndarray) -> np.ndarray:
    max_val = np.max(y)
    return y / max_val if max_val != 0 else y


def plot_overlay(ds: dict) -> None:
    """Legt Messung und eine oder mehrere simulierte ICSD-Dateien übereinander."""
    exp_x, exp_y = load_xy(ds["exp_file"])
    exp_y_norm = normalize(exp_y)

    fig, ax = plt.subplots(figsize=(10, 5.5), dpi=150)
    ax.plot(
        exp_x,
        exp_y_norm,
        label=ds["exp_label"],
        color=ds["exp_color"],
        linewidth=1.1,
        zorder=2,
    )

    for sim in ds["sims"]:
        sim_x, sim_y = load_xy(sim["file"])
        sim_y_norm = normalize(sim_y)
        ax.plot(
            sim_x,
            sim_y_norm,
            label=sim["label"],
            color=sim["color"],
            linewidth=1.1,
            linestyle=sim["linestyle"],
            alpha=0.85,
            zorder=sim["zorder"],
        )

    ax.set_xlabel(r"$2\theta$ / °")
    ax.set_ylabel("Normierte Intensität (a. u.)")
    ax.set_xlim(0, 90)
    ax.set_ylim(bottom=0)
    ax.xaxis.set_major_formatter(FuncFormatter(comma_formatter))
    ax.yaxis.set_major_formatter(FuncFormatter(comma_formatter))
    ax.legend(frameon=False)

    fig.tight_layout()
    fig.savefig(output_dir / ds["out_name"], dpi=300)


for ds in datasets:
    plot_overlay(ds)

plt.show()