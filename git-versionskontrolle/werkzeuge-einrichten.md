# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026. Getestet mit Git 2.43.0 unter Ubuntu 24.04 im Container.*

## Übungssystem

- Linux (Ubuntu 24.04 LTS oder ähnlich), WSL oder die Git Bash unter Windows (unter Windows nicht getestet). **Git ab Version 2.32** (wegen `GIT_CONFIG_GLOBAL`); für SSH-Signaturen ab 2.34.
- Ein normaler Benutzer, ein Texteditor und ein Terminal.

## Pakete

| Werkzeug | Gebraucht in | Hinweis |
|---|---|---|
| `git` | alle Module | `git --version` |
| GnuPG (`gpg`) | 07, 08 | für die ausgeführte Signatur-Variante |
| Git LFS (`git lfs version`) | 10, 12 | Paket `git-lfs` |
| `git subtree` | 12 | liegt Git meist bei (`git help subtree`) |
| Python 3 | 11 | nur für die Entscheidungsmatrix |
| OpenSSH (`ssh-keygen`) | 07, 08 | nur für die SSH-Variante, die nicht ausgeführt wurde |
| `git filter-repo` | 08, 12 | nur als Hinweis, nicht ausgeführt |
| Subversion (`svn`, `git svn`) | 12 | nur als Hinweis, nicht ausgeführt |

Installation unter Debian und Ubuntu zum Beispiel mit `sudo apt install git git-lfs gnupg python3`.

## Vorgehen

1. Jede Übung beginnt mit einer **Vorbereitung**: Sie legt `~/uebungNN` an und setzt `GIT_CONFIG_GLOBAL` auf eine Datei in diesem Ordner. So bleibt deine echte `~/.gitconfig` unberührt. Die Variable gilt nur in der Shell, in der du sie gesetzt hast.
2. Alle Repositories der Übungen liegen unter `~/uebungNN`. Nach der Übung kannst du den Ordner löschen.
3. Für Modul 04 und 09 bis 12 legst du „Server“ als lokale Bare-Repositories an; ein Konto bei einer Plattform ist nicht nötig.

## Testdaten

Namen, Adressen (`example.invalid`), Token und Schlüssel sind erfunden. Die GPG-Schlüssel der Module 07 und 08 sind Wegwerfschlüssel in einem eigenen `GNUPGHOME`.

## Aufräumen

`rm -r ~/uebungNN` für jedes Modul, das du ausprobiert hast. Die Variable `GIT_CONFIG_GLOBAL` verschwindet, wenn du das Terminal schließt.
