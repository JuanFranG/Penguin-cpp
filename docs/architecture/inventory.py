"""Regenerate the production-unit reading index from tracked and new, non-ignored Pascal sources."""
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parents[2]
paths = subprocess.check_output(["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z", "Source"], cwd=root)
files = {Path(name.decode()) for name in paths.split(b"\0") if name}
units = sorted(path for path in files if path.suffix in {".pas", ".lpr"}
               and not {"Tests", "Tools"}.intersection(path.parts))
by_name = {path.stem.lower(): path for path in units}
dependencies = {}
for path in units:
    source = (root / path).read_bytes().decode("latin1")
    # Ignore comments, directives and Pascal string literals. Include both
    # sides of conditional compilation so platform-specific units stay visible.
    source = re.sub(r"'(?:''|[^'])*'|\{[^}]*\}|\(\*.*?\*\)|//[^\n]*", " ", source, flags=re.S)
    clauses = re.findall(r"\buses\s+([^;]+);", source, flags=re.I)
    names = re.findall(r"\w+", " ".join(clauses).lower())
    dependencies[path] = sorted({by_name[name] for name in names if name in by_name})

rows = ["# Índice del código de producción", "",
        f"{len(units)} archivos Pascal del producto. Las dependencias son referencias internas en cláusulas uses, incluidas las condicionales. La lista no representa el orden de ejecución.",
        "", "Regenerar desde el repositorio con `python3 docs/architecture/inventory.py`.",
        "", "| Unidad | Formulario | Unidades del producto que importa |",
        "|---|---|---|"]
for path in units:
    form = path.with_suffix(".lfm")
    form_link = f"[{form.name}](../../{form})" if form in files else "—"
    imports = ", ".join(f"[{dep.stem}](../../{dep})" for dep in dependencies[path]) or "—"
    rows.append(f"| [{path}](../../{path}) | {form_link} | {imports} |")
(root / "docs/architecture/UNITS.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
