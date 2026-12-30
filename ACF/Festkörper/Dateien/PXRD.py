from pathlib import Path
import matplotlib.pyplot as plt
import numpy as np

# Ordner des Skripts (mit Fallback auf den PXRD-Unterordner)
base_dir = Path(__file__).resolve().parent
data_dir = base_dir / "PXRD" if (base_dir / "PXRD").is_dir() else base_dir

output_dir = data_dir / "Graphen"
output_dir.mkdir(parents=True, exist_ok=True)

datasets = [
    {
        "title": "VSe",
        "exp_label": "VSe (Messung)",
        "exp_file": data_dir / "AC3_2026_B01_FelixLaurens_VSe_sum.xy",
        "sim_label": "VSe (ICSD 169871, simuliert)",
        "sim_file": data_dir / "ICSD_CollCode169871_VSe.xy",
        "exp_color": "tab:blue",
        "sim_color": "tab:cyan",
        "out_name": "pxrd_vse_uebereinander.png",
    },
    {
        "title": "VSe₂",
        "exp_label": "VSe₂ (Messung)",
        "exp_file": data_dir / "AC3_2026_B01_FelixLaurens_VSe2_sum.xy",
        "sim_label": "VSe₂ (ICSD 86520, simuliert)",
        "sim_file": data_dir / "ICSD_CollCode86520_VSe2.xy",
        "exp_color": "tab:orange",
        "sim_color": "tab:red",
        "out_name": "pxrd_vse2_uebereinander.png",
    },
]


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
    """Legt Messung und simulierte ICSD-Datei direkt übereinander in denselben Graphen."""
    exp_x, exp_y = load_xy(ds["exp_file"])
    sim_x, sim_y = load_xy(ds["sim_file"])

    exp_y_norm = normalize(exp_y)
    sim_y_norm = normalize(sim_y)

    fig, ax = plt.subplots(figsize=(10, 5.5), dpi=150)
    ax.plot(
        exp_x,
        exp_y_norm,
        label=ds["exp_label"],
        color=ds["exp_color"],
        linewidth=1.1,
        zorder=2,
    )
    ax.plot(
        sim_x,
        sim_y_norm,
        label=ds["sim_label"],
        color=ds["sim_color"],
        linewidth=1.1,
        linestyle="-",
        alpha=0.85,
        zorder=3,
    )

    ax.set_title(f"PXRD-Überlagerung: {ds['title']}")
    ax.set_xlabel(r"2$\theta$ / °")
    ax.set_ylabel("Normierte Intensität (a. u.)")
    ax.set_xlim(left=0)
    ax.set_ylim(bottom=0)
    ax.legend()
    ax.grid(True, linestyle="-", alpha=0.4)

    fig.tight_layout()
    fig.savefig(output_dir / ds["out_name"], dpi=300)


for ds in datasets:
    plot_overlay(ds)

plt.show()