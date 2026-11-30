#!/bin/bash
TURBO=$(find /usr/share/applications -name "*turbowarp*.desktop" | head -n 1)
INK=$(find /usr/share/applications -name "*inkscape*.desktop" | head -n 1)

echo "Found Turbo: $TURBO"
echo "Found Inkscape: $INK"

for D in /home/labmaster/Desktop /home/tamu-lab/Desktop /etc/skel/Desktop; do
    mkdir -p "$D"
    if [ -n "$TURBO" ] && [ -f "$TURBO" ]; then
        cp -f "$TURBO" "$D/scratch3.desktop"
        sed -i 's/^Name=.*/Name=Scratch 3 (Coding)/g' "$D/scratch3.desktop"
        chmod +x "$D/scratch3.desktop"
    fi
    if [ -n "$INK" ] && [ -f "$INK" ]; then
        cp -f "$INK" "$D/inkscape.desktop"
        sed -i 's/^Name=.*/Name=Inkscape (Vektor)/g' "$D/inkscape.desktop"
        chmod +x "$D/inkscape.desktop"
    fi
    if [ -f "$D/gimp.desktop" ]; then
        sed -i 's/^Name=.*/Name=GIMP (Edit Foto)/g' "$D/gimp.desktop"
    fi
    if [ -f "$D/godot.desktop" ]; then
        sed -i 's/^Name=.*/Name=Godot Game Engine/g' "$D/godot.desktop"
    fi
    if [ -f "$D/blender.desktop" ]; then
        sed -i 's/^Name=.*/Name=Blender 3D/g' "$D/blender.desktop"
    fi
done

chown -R labmaster:labmaster /home/labmaster/Desktop 2>/dev/null || true
chown -R tamu-lab:tamu-lab /home/tamu-lab/Desktop 2>/dev/null || true

su - labmaster -c "DISPLAY=:0 pcmanfm-qt --reconfigure" 2>/dev/null || true
echo "DONE_FIX_ICONS"
