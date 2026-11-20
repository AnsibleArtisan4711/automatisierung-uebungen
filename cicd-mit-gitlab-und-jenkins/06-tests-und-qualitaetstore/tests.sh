#!/usr/bin/env bash
# Modul 6: Tests und Qualitätstore in der Pipeline: unittest, Syntaxprüfung (py_compile, bash -n), Abbruch bei Fehler. Beispielprojekt wird im Skript erzeugt.
. "$(dirname "$0")/../lab.sh"
lab_up; export PYTHONDONTWRITEBYTECODE=1; P="$W/projekt"; mkdir -p "$P"; cd "$P"
cat > rechnen.py <<'PY'
def rabatt(preis, prozent):
    """Preis nach Rabatt in Prozent (0 bis 100)."""
    if not 0 <= prozent <= 100: raise ValueError("Prozent ausserhalb 0..100")
    return round(preis * (100 - prozent) / 100, 2)
PY
cat > test_rechnen.py <<'PY'
import unittest
from rechnen import rabatt
class T(unittest.TestCase):
    def test_zehn_prozent(self): self.assertEqual(rabatt(50, 10), 45.0)
    def test_null(self): self.assertEqual(rabatt(19.99, 0), 19.99)
    def test_hundert(self): self.assertEqual(rabatt(10, 100), 0.0)
    def test_fehler(self):
        with self.assertRaises(ValueError): rabatt(10, 101)
if __name__ == '__main__': unittest.main()
PY
cat > bauen.sh <<'B'
#!/usr/bin/env bash
set -e
tar czf paket.tgz rechnen.py
echo "Paket gebaut"
B
step "1. Stufe Syntax: Python übersetzen, Shell-Skript prüfen"
python3 -c "import ast,sys; [ast.parse(open(f).read(), f) for f in sys.argv[1:]]" rechnen.py test_rechnen.py && echo "Python-Syntax: ok"; bash -n bauen.sh && echo "bash -n: ok"
step "2. Stufe Test: unittest (ausführlich)"
python3 -m unittest -v 2>&1 | sed 's/in [0-9.]*s/in <Zeit>s/'
step "3. Ein Test schlägt fehl (absichtlicher Fehler in der Rechnung)"
sed -i 's/(100 - prozent)/(100 + prozent)/' rechnen.py
python3 -m unittest 2>&1 | grep -E '^(FAIL|AssertionError|Ran|FAILED|OK)' | sed 's/in [0-9.]*s/in <Zeit>s/'
python3 -m unittest >/dev/null 2>&1; echo "Rückgabecode: $?"
step "4. Qualitätstor: Pipeline bricht ab, wenn Tests fehlschlagen"
tor() { python3 -m unittest >/dev/null 2>&1 && echo "Tor Test: offen -> bauen" && bash bauen.sh || echo "Tor Test: GESCHLOSSEN -> kein Paket"; }
tor; ls paket.tgz 2>/dev/null || echo "Kein Paket vorhanden"
step "5. Fehler beheben, Pipeline läuft durch"
sed -i 's/(100 + prozent)/(100 - prozent)/' rechnen.py; tor; ls paket.tgz
step "6. Mindestanzahl Tests als Tor"
n=$(grep -c 'def test_' test_rechnen.py); echo "Anzahl Tests: $n (Mindestanzahl 3: $([ $n -ge 3 ] && echo erfüllt || echo nicht erfüllt))"
