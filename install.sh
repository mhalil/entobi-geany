
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/geany"

echo "=== Entobi Geany Kurulumu ==="

# 1. Entobi derleyicisini bul
ENTOBI_BIN="$(command -v entobi || true)"

if [[ -z "$ENTOBI_BIN" ]]; then
    echo "HATA: Entobi derleyicisi bulunamadı."
    echo "Önce Entobi derleyicisini kurup PATH'e ekleyin."
    exit 1
fi

echo "Entobi: $ENTOBI_BIN"

# 2. Geany kontrolü
if ! command -v geany >/dev/null 2>&1; then
    echo "HATA: Geany bulunamadı."
    exit 1
fi

echo "Geany: $(geany --version 2>&1 | head -n 1)"

# 3. LSP Client kontrolü
LSP_PLUGIN=""
for path in /usr/lib/geany/lsp.so /usr/lib64/geany/lsp.so; do
    if [[ -f "$path" ]]; then
        LSP_PLUGIN="$path"
        break
    fi
done

if [[ -n "$LSP_PLUGIN" ]]; then
    echo "LSP Client: bulundu ($LSP_PLUGIN)"
else
    echo "UYARI: LSP Client bulunamadı."
    echo "Temel Geany desteği kurulacak; LSP etkinleştirilemeyecek."
fi

# 4. Geany klasörlerini oluştur
mkdir -p "$CFG/filedefs"

# 5. Dosya türü tanımını kur
cp "$ROOT/filedefs/filetypes.Entobi.conf" "$CFG/filedefs/"

# 6. Python ile kullanıcı yapılandırmalarını güvenli güncelle
python3 - "$ROOT" "$CFG" "$ENTOBI_BIN" "$LSP_PLUGIN" <<'PYTHON'
import sys
import re
import shutil
from pathlib import Path

root = Path(sys.argv[1])
cfg = Path(sys.argv[2])
entobi = sys.argv[3]
lsp_plugin = sys.argv[4]

def backup(path):
    if path.exists():
        shutil.copy2(path, path.with_name(path.name + ".bak"))

def sections(text):
    matches = list(re.finditer(r"(?m)^\[([^\]]+)\]\s*$", text))
    result = []
    for i, match in enumerate(matches):
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        result.append((match.group(1), match.start(), end))
    return result

def update_section(path, section, content, preserve_unknown=False):
    text = path.read_text(encoding="utf-8") if path.exists() else ""
    backup(path)

    managed = {
        line.split("=", 1)[0].strip()
        for line in content.splitlines()
        if "=" in line and not line.lstrip().startswith("#")
    }

    matches = sections(text)
    output = []
    cursor = 0
    found = False

    for name, start, end in matches:
        output.append(text[cursor:start])
        block = text[start:end]

        if name == section:
            if not found:
                if preserve_unknown:
                    old_lines = block.splitlines()[1:]
                    preserved = []

                    for line in old_lines:
                        stripped = line.strip()

                        if (
                            not stripped
                            or stripped.startswith("#")
                            or "=" not in stripped
                        ):
                            if stripped.startswith("#"):
                                preserved.append(line)
                            continue

                        key = stripped.split("=", 1)[0].strip()

                        if key not in managed:
                            preserved.append(line)

                    new_block = (
                        f"[{section}]\n"
                        + "\n".join(preserved)
                        + ("\n" if preserved else "")
                        + content.rstrip()
                        + "\n"
                    )
                else:
                    new_block = f"[{section}]\n{content.rstrip()}\n"

                output.append(new_block)
                found = True
            # Yinelenen bölümler eklenmez.
        else:
            output.append(block)

        cursor = end

    output.append(text[cursor:])

    if not found:
        if text and not text.endswith("\n"):
            output.append("\n")
        output.append(f"\n[{section}]\n{content.rstrip()}\n")

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(output), encoding="utf-8")

# Dosya uzantıları
ext = cfg / "filetype_extensions.conf"
text = ext.read_text(encoding="utf-8") if ext.exists() else ""
backup(ext)

if not re.search(r"(?m)^\[Extensions\]\s*$", text):
    text += "\n[Extensions]\n"

if not re.search(r"(?m)^Entobi=", text):
    text = re.sub(
        r"(?m)^\[Extensions\]\s*$",
        "[Extensions]\nEntobi=*.ent;",
        text,
        count=1
    )

if not re.search(r"(?m)^\[Groups\]\s*$", text):
    text += "\n[Groups]\n"

group = re.search(r"(?m)^Programming=(.*)$", text)

if group:
    values = [
        item.strip()
        for item in group.group(1).split(";")
        if item.strip()
    ]

    if "Entobi" not in values:
        values.append("Entobi")

    new_value = ";".join(values) + ";"

    text = (
        text[:group.start(1)]
        + new_value
        + text[group.end(1):]
    )
else:
    text = re.sub(
        r"(?m)^\[Groups\]\s*$",
        "[Groups]\nProgramming=Entobi;",
        text,
        count=1
    )

ext.parent.mkdir(parents=True, exist_ok=True)
ext.write_text(text, encoding="utf-8")

# Snippets: Entobi bölümünü güncelle
source = (root / "snippets.conf").read_text(encoding="utf-8")
snippet_match = re.search(r"(?ms)^\[Entobi\]\s*$.*?(?=^\[|\Z)", source)
if snippet_match:
    snippet_content = snippet_match.group(0).strip()
    update_section(cfg / "snippets.conf", "Entobi",
                   snippet_content.split("\n", 1)[1])

# LSP yapılandırması
if lsp_plugin:
    lsp = cfg / "plugins" / "lsp" / "lsp.conf"
    # Boş dosya oluşturma; mevcut dosyayı koru.
    cmd = "'" + entobi.replace("'", "'\\''") + "' sunucu"
    content = f"""cmd={cmd}
lang_id_mappings=entobi;*.ent
use_without_project=true
use_outside_project_dir=true
formatting_options={{ "tabSize": 4, "insertSpaces": true }}"""

    update_section(lsp, "Entobi", content, preserve_unknown=True)
    print("LSP yapılandırması güncellendi.")
else:
    print("LSP yapılandırması atlandı.")

print("Geany dosyaları güncellendi.")
PYTHON

echo
echo "=== Kurulum tamamlandı ==="
echo "Geany'yi kapatıp yeniden açın."
