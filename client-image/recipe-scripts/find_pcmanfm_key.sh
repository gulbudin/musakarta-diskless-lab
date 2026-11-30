#!/bin/bash
strings /usr/lib/*/libfm-qt*.so* /usr/bin/pcmanfm-qt 2>/dev/null | grep -i "prompt" | head -n 30 > /tmp/keys.txt
strings /usr/lib/*/libfm-qt*.so* /usr/bin/pcmanfm-qt 2>/dev/null | grep -i "Trust" | head -n 30 >> /tmp/keys.txt
strings /usr/lib/*/libfm-qt*.so* /usr/bin/pcmanfm-qt 2>/dev/null | grep -i "launch" | head -n 30 >> /tmp/keys.txt
cat /tmp/keys.txt
