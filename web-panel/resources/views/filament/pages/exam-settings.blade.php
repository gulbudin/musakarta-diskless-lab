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
        .es-mode-card {
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 16px;
            background: #f8fafc;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            gap: 12px;
        }
        .dark .es-mode-card {
            background: #18181b;
            border-color: #27272a;
        }
        .es-mode-card.is-active-linux {
            border-color: #0284c7;
            background: rgba(2, 132, 199, 0.06);
        }
        .es-mode-card.is-active-win {
            border-color: #059669;
            background: rgba(5, 150, 105, 0.08);
        }
        .es-btn-row {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 10px;
        }
        .es-mode-title {
            font-size: 14.5px;
            font-weight: 700;
            color: #0f172a;
        }
        .dark .es-mode-title {
            color: #f8fafc;
        }
    </style>

    <div class="es-stack">
        {{-- SECTION 1: DUAL-BOOT MODE SWITCHER (LINUX HARIAN <-> WINDOWS 10 ANBK) --}}
        <x-filament::section>
            <x-slot name="heading">
                Mode Boot Diskless Lab (Dual-Boot Linux &amp; Windows 10 ANBK)
            </x-slot>
            <x-slot name="description">
                Pilih sistem operasi yang otomatis dimuat seluruh PC klien saat dinyalakan melalui jaringan PXE.
            </x-slot>

            <div class="es-grid">
                <div class="es-mode-card {{ $bootMode === 'linux' ? 'is-active-linux' : '' }}">
                    <div>
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 8px;">
                            <strong class="es-mode-title">Linux Diskless Lab (Harian &amp; MyCBT)</strong>
                            @if ($bootMode === 'linux')
                                <x-filament::badge color="info">AKTIF SAAT INI</x-filament::badge>
                            @else
                                <x-filament::badge color="gray">Standby</x-filament::badge>
                            @endif
                        </div>
                        <p class="es-help" style="margin-top: 6px;">
                            Wallpaper Biru Navy • 14 aplikasi praktikum (Chrome, Blender, Godot, Scratch 3, LibreOffice, ExamBrowser MyCBT/SPMB). Boot super cepat &lt;30 detik.
                        </p>
                    </div>
                    <div class="es-btn-row">
                        <x-filament::button
                            size="sm"
                            :color="$bootMode === 'linux' ? 'info' : 'gray'"
                            icon="heroicon-o-computer-desktop"
                            wire:click="setBootMode('linux')"
                            :disabled="$bootMode === 'linux'">
                            Aktifkan Mode Linux Harian
                        </x-filament::button>
                    </div>
                </div>

                <div class="es-mode-card {{ $bootMode === 'windows-anbk' ? 'is-active-win' : '' }}">
                    <div>
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 8px;">
                            <strong class="es-mode-title">Windows 10 Pro 22H2 (Mode Ujian ANBK)</strong>
                            @if ($bootMode === 'windows-anbk')
                                <x-filament::badge color="success">AKTIF SAAT INI</x-filament::badge>
                            @elseif ($winImageReady)
                                <x-filament::badge color="gray">Siap ({{ $winImageSize }})</x-filament::badge>
                            @else
                                <x-filament::badge color="warning">Image Belum Ada</x-filament::badge>
                            @endif
                        </div>
                        <p class="es-help" style="margin-top: 6px;">
                            Wallpaper Biru Musakarta • iSCSI SAN Boot auto-reset bersih tiap restart, ramah RAM 4 GB (64 servis nonaktif), Veyon Master &amp; Lab Agent :9898 aktif.
                        </p>
                    </div>
                    <div class="es-btn-row">
                        <x-filament::button
                            size="sm"
                            :color="$bootMode === 'windows-anbk' ? 'success' : 'primary'"
                            icon="heroicon-o-window"
                            wire:click="setBootMode('windows-anbk')"
                            wire:confirm="Pindahkan mode boot seluruh PC klien berikutnya ke Windows 10 ANBK?"
                            :disabled="$bootMode === 'windows-anbk'">
                            Aktifkan Mode Windows ANBK
                        </x-filament::button>

                        <x-filament::button
                            size="sm"
                            color="warning"
                            icon="heroicon-o-arrow-path"
                            wire:click="resetAnbkWritebacks"
                            wire:confirm="Reset bersih seluruh 30 slot writeback Windows ANBK? Pastikan semua PC klien Windows sedang mati.">
                            Reset Snapshot ANBK
                        </x-filament::button>
                    </div>
                </div>
            </div>
        </x-filament::section>

        {{-- SECTION 2: UPLOAD & DISTRIBUSI OTOMATIS EXAMBROWSER ANBK --}}
        <x-filament::section>
            <x-slot name="heading">
                Distribusi Otomatis Exambrowser Client ANBK (Tanpa Bongkar Image)
            </x-slot>
            <x-slot name="description">
                Unggah paket Exambrowser Client ANBK 64-bit (.zip atau .exe) dari Kemendikdasmen. Seluruh PC Windows ANBK otomatis mengunduh &amp; memasangnya ke Desktop saat boot.
            </x-slot>

            <div class="es-grid">
                <div class="es-field">
                    <label class="es-label">Paket Aktif di Server (<code>/srv/tftp/anbk/</code>)</label>
                    <div class="es-mode-card" style="padding: 12px 14px; gap: 4px;">
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 8px;">
                            <span style="font-family: monospace; font-weight: 700; font-size: 13.5px; color: #0f766e;" class="dark:text-teal-400">
                                {{ $anbkPackageName }}
                            </span>
                            <x-filament::badge :color="$anbkPackageName !== 'Belum diunggah' ? 'success' : 'warning'">
                                {{ $anbkPackageName !== 'Belum diunggah' ? 'Tersedia di LAN' : 'Kosong' }}
                            </x-filament::badge>
                        </div>
                        <p class="es-help">{{ $anbkPackageInfo }}</p>
                    </div>

                    <div class="es-btn-row" style="margin-top: 8px;">
                        <x-filament::button size="sm" color="info" icon="heroicon-o-arrow-down-tray" wire:click="syncAnbkAll">
                            Sync ke Semua PC Windows
                        </x-filament::button>
                        <x-filament::button size="sm" color="success" icon="heroicon-o-play" wire:click="openAnbkAll">
                            Buka Exambrowser ANBK Serentak
                        </x-filament::button>
                    </div>
                </div>

                <form wire:submit.prevent="uploadAnbkPackage" class="es-field">
                    <label class="es-label">Unggah Versi Baru Exambrowser ANBK (<code>.zip</code> / <code>.exe</code>, maks 256 MB)</label>
                    <input type="file" wire:model="anbkUpload" accept=".zip,.exe" class="es-input" />
                    @error('anbkUpload')
                        <p style="font-size: 12px; color: #dc2626; margin: 0;">{{ $message }}</p>
                    @enderror
                    <div wire:loading wire:target="anbkUpload" style="font-size: 12px; color: #0d9488; font-weight: 600;">
                        Mengunggah file ke server...
                    </div>
                    <div class="es-btn-row" style="margin-top: 6px;">
                        <x-filament::button type="submit" size="sm" color="primary" icon="heroicon-o-cloud-arrow-up" wire:loading.attr="disabled">
                            Simpan Paket Exambrowser ANBK
                        </x-filament::button>
                    </div>
                </form>
            </div>
        </x-filament::section>

        {{-- SECTION 3: EXISTING CBT / SPMB CONFIG FORM --}}
        <form wire:submit.prevent="saveSettings" class="es-stack">
            <x-filament::section>
                <x-slot name="heading">
                    URL Portal Ujian Resmi (Linux MyCBT &amp; SPMB)
                </x-slot>
                <x-slot name="description">
                    Tentukan alamat web portal CBT dan SPMB yang akan otomatis dibuka oleh ExamBrowser Linux.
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
                    Keamanan &amp; Password Pengawas Ujian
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
                    Identitas Browser Kiosk &amp; Proteksi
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
                    Simpan &amp; Terapkan Konfigurasi Ujian
                </x-filament::button>
            </div>
        </form>
    </div>
</x-filament-panels::page>
