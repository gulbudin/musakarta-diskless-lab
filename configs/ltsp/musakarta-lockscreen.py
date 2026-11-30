#!/usr/bin/env python3
import tkinter as tk
import socket
import datetime
import os

try:
    hostname = socket.gethostname()
except Exception:
    hostname = "PC-Klien"

now_str = datetime.datetime.now().strftime("%H:%M:%S")

root = tk.Tk()
root.title("Layar Dikunci - SMP Muhammadiyah 1 Jakarta")
root.configure(bg="#0B192C")

# Set fullscreen & always on top
root.attributes("-fullscreen", True)
root.attributes("-topmost", True)

# Disable closing
root.protocol("WM_DELETE_WINDOW", lambda: None)
root.bind("<Escape>", lambda e: "break")
root.bind("<Alt-F4>", lambda e: "break")
root.bind("<Alt-Tab>", lambda e: "break")

try:
    root.grab_set()
except Exception:
    pass

# Main container
frame = tk.Frame(root, bg="#0B192C")
frame.place(relx=0.5, rely=0.5, anchor=tk.CENTER)

# Lock Icon
icon_label = tk.Label(
    frame,
    text="🔒",
    font=("Segoe UI", 64),
    fg="#F59E0B",
    bg="#0B192C"
)
icon_label.pack(pady=(0, 10))

# Title
title_label = tk.Label(
    frame,
    text="LAYAR KOMPUTER DIKUNCI",
    font=("Segoe UI", 28, "bold"),
    fg="#FFFFFF",
    bg="#0B192C"
)
title_label.pack(pady=(0, 5))

# School Name
school_label = tk.Label(
    frame,
    text="LABORATORIUM KOMPUTER — SMP MUHAMMADIYAH 1 JAKARTA",
    font=("Segoe UI", 14, "bold"),
    fg="#38BDF8",
    bg="#0B192C"
)
school_label.pack(pady=(0, 25))

# Message Box / Card
card_frame = tk.Frame(frame, bg="#1E293B", padx=30, pady=20, highlightbackground="#334155", highlightthickness=1)
card_frame.pack(fill=tk.X, pady=(0, 25))

msg_label = tk.Label(
    card_frame,
    text="Layar komputer ini sedang dikunci oleh Pengawas / Guru Lab.\nHarap dengarkan dan perhatikan penjelasan di depan kelas.",
    font=("Segoe UI", 13),
    fg="#E2E8F0",
    bg="#1E293B",
    justify=tk.CENTER,
    wraplength=600
)
msg_label.pack()

# Info footer
info_label = tk.Label(
    frame,
    text=f"Host: {hostname}   |   Status: Sesi Terkunci ({now_str})",
    font=("Segoe UI", 11),
    fg="#94A3B8",
    bg="#0B192C"
)
info_label.pack()

root.mainloop()
