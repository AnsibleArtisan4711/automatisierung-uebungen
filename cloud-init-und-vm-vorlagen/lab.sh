#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe (P23). Echt ausgeführt (Ubuntu 24.04, ohne systemd): cloud-init 26.2 (nur "schema", "devel
# render", "devel net-convert", "devel make-mime"), cloud-localds, genisoimage/isoinfo, qemu-img. NICHT ausgeführt: ein echter Start
# einer VM mit cloud-init, Hyper-V, Proxmox, Sysprep, Packer. Dateien liegen unter /tmp/p23 (kein Eingriff in das System).
W=/tmp/p23; P=$W/proj
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }
lab_down() { rm -rf "$W"; }
lab_up() { lab_down; mkdir -p "$P"; }
trap 'lab_down >/dev/null 2>&1' EXIT
