from pathlib import Path
import matplotlib.pyplot as plt
import numpy as np

# Pfade zu den PXRD-Datendateien
files = {
    "VSe": Path(
        r"D:\Dokumente\Uni laptop\Chemie\Poly\ACF\Festkörper\Dateien\PXRD\AC3_2026_B01_FelixLaurens_VSe_sum.xy"
    ),
    "VSe2": Path(
        r"D:\Dokumente\Uni laptop\Chemie\Poly\ACF\Festkörper\Dateien\PXRD\AC3_2026_B01_FelixLaurens_VSe2_sum.xy"
    ),
}

# Zielordner für die gespeicherten Graphen (relativ zum PXRD-Ordner)
output_dir = files["VSe"].parent / "Graphen"
output_dir.mkdir(parents=True, exist_ok=True)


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


def plot_pxrd(label: str, path: Path, output_path: Path, color: str) -> None:
    """Erzeugt, speichert und zeigt einen einzelnen PXRD-Graphen."""
    two_theta, intensity = load_xy(path)

    fig, ax = plt.subplots(figsize=(10, 5.2), dpi=150)
    ax.plot(two_theta, intensity, label=label, color=color, linewidth=1.0)

    ax.set_title(f"PXRD: {label}")
    ax.set_xlabel(r"2$\theta$ / °")
    ax.set_ylabel("Intensität (a. u.)")
    ax.set_xlim(left=0)
    ax.legend()
    ax.grid(True, linestyle="--", alpha=0.4)

    fig.tight_layout()
    fig.savefig(output_path, dpi=300)


plot_pxrd("VSe", files["VSe"], output_dir / "pxrd_vse.png", color="tab:blue")
plot_pxrd("VSe₂", files["VSe2"], output_dir / "pxrd_vse2.png", color="tab:orange")

plt.show()