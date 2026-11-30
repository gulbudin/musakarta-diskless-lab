import tkinter as tk
from tkinter import messagebox

def prompt_pw():
    root = tk.Tk()
    root.title("Musakarta ExamBrowser - Akses Pengawas")
    root.attributes("-topmost", True)
    root.geometry("420x240")
    root.resizable(False, False)
    root.configure(bg="#f8fafc")

    # Center on screen
    root.update_idletasks()
    w = 420
    h = 240
    x = (root.winfo_screenwidth() // 2) - (w // 2)
    y = (root.winfo_screenheight() // 2) - (h // 2)
    root.geometry(f"{w}x{h}+{x}+{y}")

    root.lift()
    root.focus_force()

    result = {"success": False}

    # Header frame
    header = tk.Frame(root, bg="#1e3a8a", height=50)
    header.pack(fill="x")
    title_lbl = tk.Label(header, text="AKSES PENGAWAS UJIAN", font=("Arial", 12, "bold"), fg="white", bg="#1e3a8a")
    title_lbl.pack(pady=12)

    # Content
    body = tk.Frame(root, bg="#f8fafc", padx=20, pady=15)
    body.pack(fill="both", expand=True)

    lbl = tk.Label(body, text="Masukkan Password Pengawas untuk keluar:", font=("Arial", 10), bg="#f8fafc", fg="#334155")
    lbl.pack(anchor="w", pady=(0, 8))

    entry = tk.Entry(body, show="•", font=("Arial", 12), width=28, relief="solid", bd=1)
    entry.pack(fill="x", ipady=4, pady=(0, 15))
    entry.focus_set()

    err_lbl = tk.Label(body, text="", font=("Arial", 9), fg="#dc2626", bg="#f8fafc")
    err_lbl.pack(anchor="w", pady=(0, 5))

    btn_frame = tk.Frame(body, bg="#f8fafc")
    btn_frame.pack(fill="x", side="bottom")

    def on_ok(event=None):
        pw = entry.get().strip()
        if pw in ("musakarta2026", "musakarta2024"):
            result["success"] = True
            root.destroy()
        else:
            err_lbl.config(text="Password salah! Akses ditolak.")
            entry.delete(0, tk.END)

    def on_cancel(event=None):
        result["success"] = False
        root.destroy()

    btn_ok = tk.Button(btn_frame, text="OK / Keluar", font=("Arial", 10, "bold"), bg="#2563eb", fg="white", padx=15, pady=4, relief="flat", command=on_ok)
    btn_ok.pack(side="right", padx=(5, 0))

    btn_cancel = tk.Button(btn_frame, text="Batal", font=("Arial", 10), bg="#e2e8f0", fg="#475569", padx=15, pady=4, relief="flat", command=on_cancel)
    btn_cancel.pack(side="right")

    entry.bind("<Return>", on_ok)
    root.bind("<Escape>", on_cancel)

    root.grab_set()
    root.mainloop()

    return result["success"]

if __name__ == "__main__":
    import sys
    res = prompt_pw()
    print("SUCCESS" if res else "CANCELLED")
    sys.exit(0 if res else 1)
