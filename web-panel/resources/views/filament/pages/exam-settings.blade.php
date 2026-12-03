<x-filament-panels::page>
    <style>
        .es-stack {
            display: flex;
            flex-direction: column;
            gap: 24px;
        }
        .es-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 20px;
        }
        @media (min-width: 768px) {
            .es-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }
        .es-field {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .es-label {
            font-size: 13px;
            font-weight: 600;
            color: #1e293b;
        }
        .dark .es-label {
            color: #e4e4e7;
        }
        .es-input {
            width: 100%;
            box-sizing: border-box;
            padding: 10px 14px;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            background: #ffffff;
            color: #0f172a;
            font-size: 13.5px;
            line-height: 1.4;
            outline: none;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .es-input:focus {
            border-color: #0d9488;
            box-shadow: 0 0 0 3px rgba(13, 148, 136, 0.15);
        }
        .es-input[readonly] {
            background: #f8fafc;
            color: #475569;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 12px;
        }
        .es-input-mono {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-weight: 700;
            color: #0f766e;
        }
        .dark .es-input {
            background: #18181b;
            border-color: #3f3f46;
            color: #f4f4f5;
        }
        .dark .es-input[readonly] {
            background: #27272a;
            color: #a1a1aa;
        }
        .dark .es-input-mono {
            color: #2dd4bf;
        }
        .es-help {
            font-size: 12px;
            color: #64748b;
            margin: 0;
        }
        .es-help code {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            background: #f1f5f9;
            color: #0f172a;
            padding: 2px 6px;
            border-radius: 5px;
            font-size: 11.5px;
        }
        .dark .es-help code {
            background: #27272a;
            color: #e4e4e7;
        }
        .es-badges {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 8px;
            margin-top: 8px;
        }
        .es-kiosk-row {
            margin-top: 18px;
            padding-top: 16px;
            border-top: 1px solid #e2e8f0;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }
        .dark .es-kiosk-row {
            border-color: #27272a;
        }
        .es-footer {
            display: flex;
            justify-content: flex-end;
        }
    </style>

    <form wire:submit.prevent="saveSettings" class="es-stack">
        <x-filament::section>
            <x-slot name="heading">
                URL Portal Ujian Resmi
            </x-slot>
            <x-slot name="description">
                Tentukan alamat web portal CBT dan SPMB yang akan otomatis dibuka oleh ExamBrowser.
            </x-slot>

            <div class="es-grid">
                <div class="es-field">
                    <label class="es-label">URL MyCBT Siswa</label>
                    <input type="text" wire:model="mycbtUrl" class="es-input" />
                    <p class="es-help">Disertai parameter validasi resmi <code>?client=musakarta_exambrowser</code></p>
                </div>

                <div class="es-field">
                    <label class="es-label">URL CBT Seleksi Masuk (SPMB)</label>
                    <input type="text" wire:model="spmbUrl" class="es-input" />
                    <p class="es-help">Portal seleksi murid baru SMP Muhammadiyah 1 Jakarta</p>
                </div>
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">
                Keamanan & Password Pengawas Ujian
            </x-slot>
            <x-slot name="description">
                Password khusus yang digunakan proktor/pengawas untuk keluar dari ujian bila siswa mencoba menutup paksa (Alt+F4).
            </x-slot>

            <div class="es-grid">
                <div class="es-field">
                    <label class="es-label">Password Pengawas Utama</label>
                    <input type="text" wire:model="proctorPassword" class="es-input es-input-mono" />
                    <p class="es-help">Standar sekolah: <code>musakarta2026</code></p>
                </div>

                <div class="es-field">
                    <label class="es-label">Password Pengawas Cadangan (Fallback)</label>
                    <input type="text" wire:model="fallbackPassword" class="es-input" style="font-family: monospace;" />
                    <p class="es-help">Standar cadangan: <code>musakarta2024</code></p>
                </div>
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">
                Identitas Browser Kiosk & Proteksi
            </x-slot>
            <x-slot name="description">
                Signature yang dikirimkan ke web portal agar ujian tidak terdeteksi sebagai browser biasa.
            </x-slot>

            <div>
                <div class="es-field">
                    <label class="es-label">User-Agent Emulation String</label>
                    <input type="text" wire:model="userAgent" readonly class="es-input" />
                    <div class="es-badges">
                        <x-filament::badge color="success">✓ Emulasi Windows 10</x-filament::badge>
                        <x-filament::badge color="success">✓ Token MusakartaExamBrowser</x-filament::badge>
                        <x-filament::badge color="success">✓ Safe Exam Browser (SEB) Signature</x-filament::badge>
                    </div>
                </div>

                <div class="es-kiosk-row">
                    <div>
                        <div style="font-size: 13.5px; font-weight: 700; color: #0f172a;" class="dark:text-white">Mode True Kiosk Fullscreen</div>
                        <p class="es-help" style="margin-top: 2px;">Mencegah siswa membuka tab lain, klik kanan, tombol minimize/close, dan shortcut sistem.</p>
                    </div>
                    <x-filament::badge color="success">Aktif Otomatis</x-filament::badge>
                </div>
            </div>
        </x-filament::section>

        <div class="es-footer">
            <x-filament::button type="submit" color="primary" icon="heroicon-o-check">
                Simpan & Terapkan Konfigurasi Ujian
            </x-filament::button>
        </div>
    </form>
</x-filament-panels::page>
