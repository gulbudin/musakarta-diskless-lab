<x-filament-panels::page>
    <style>
        /* 1. TOP STATS GRID */
        .overview-stats-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        @media (min-width: 640px) {
            .overview-stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }
        @media (min-width: 1024px) {
            .overview-stats-grid {
                grid-template-columns: repeat(4, minmax(0, 1fr));
            }
        }

        .overview-stat-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 18px 20px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: transform 0.15s ease, box-shadow 0.15s ease;
        }
        .overview-stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 10px rgba(0,0,0,0.06);
        }
        .dark .overview-stat-card {
            background: #18181b;
            border-color: #27272a;
        }

        .overview-stat-top {
            display: flex;
            align-items: center;
            gap: 14px;
        }
        .overview-stat-icon {
            width: 46px;
            height: 46px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .overview-stat-content {
            flex: 1;
            min-width: 0;
        }
        .overview-stat-title-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 6px;
            margin-bottom: 4px;
        }
        .overview-stat-title {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
        }
        .dark .overview-stat-title {
            color: #a1a1aa;
        }
        .overview-stat-val {
            font-size: 16px;
            font-weight: 800;
            color: #0f172a;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .dark .overview-stat-val {
            color: #f8fafc;
        }
        .overview-stat-sub {
            margin-top: 14px;
            padding-top: 10px;
            border-top: 1px solid #f1f5f9;
            font-size: 11px;
            color: #64748b;
        }
        .dark .overview-stat-sub {
            border-color: #27272a;
            color: #71717a;
        }

        /* 2. ECOSYSTEM GRID */
        .overview-eco-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 20px;
        }
        @media (min-width: 1024px) {
            .overview-eco-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }
        }

        .overview-eco-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 16px;
            padding: 20px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            gap: 16px;
            box-shadow: 0 1px 2px rgba(0,0,0,0.02);
        }
        .dark .overview-eco-card {
            background: #18181b;
            border-color: #27272a;
        }

        /* 3. TOOLBAR */
        .overview-toolbar {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 14px 18px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            margin-bottom: 24px;
        }
        .dark .overview-toolbar {
            background: #18181b;
            border-color: #27272a;
        }

        /* 4. CLIENTS GRID */
        .overview-clients-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 18px;
        }
        @media (min-width: 640px) {
            .overview-clients-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }
        @media (min-width: 1024px) {
            .overview-clients-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }
        }
        @media (min-width: 1280px) {
            .overview-clients-grid {
                grid-template-columns: repeat(4, minmax(0, 1fr));
            }
        }

        .overview-client-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: all 0.2s ease;
        }
        .overview-client-card:hover {
            border-color: #14b8a6;
            box-shadow: 0 6px 16px rgba(20,184,166,0.12);
            transform: translateY(-2px);
        }
        .dark .overview-client-card {
            background: #18181b;
            border-color: #27272a;
        }

        .overview-client-head {
            padding: 12px 14px;
            background: #f8fafc;
            border-bottom: 1px solid #f1f5f9;
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 8px;
            min-height: 56px;
        }
        .dark .overview-client-head {
            background: #27272a/50;
            border-color: #27272a;
        }

        .overview-client-thumb {
            position: relative;
            width: 100%;
            aspect-ratio: 16 / 9;
            background: #020617;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
        }
        .overview-client-thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }
        .overview-client-card:hover .overview-client-thumb img {
            transform: scale(1.04);
        }

        .overview-client-foot {
            padding: 10px 12px;
            background: #ffffff;
            border-top: 1px solid #f1f5f9;
        }
        .dark .overview-client-foot {
            background: #18181b;
            border-color: #27272a;
        }
        .overview-action-btn-group {
            display: grid;
            grid-template-columns: repeat(6, minmax(0, 1fr));
            gap: 4px;
        }
        .overview-action-btn-group button,
        .overview-action-btn-group .fi-btn {
            padding-left: 2px !important;
            padding-right: 2px !important;
            font-size: 11px !important;
        }
    </style>

    <div wire:poll.10s class="space-y-6">
        {{-- 1. STATS OVERVIEW CARDS (4 COLUMNS GRID) --}}
        <div class="overview-stats-grid">
            {{-- Card 1: Server Master --}}
            <div class="overview-stat-card">
                <div class="overview-stat-top">
                    <div class="overview-stat-icon bg-teal-50 dark:bg-teal-950/50 text-teal-600 dark:text-teal-400">
                        <x-filament::icon icon="heroicon-o-server-stack" class="w-6 h-6" />
                    </div>
                    <div class="overview-stat-content">
                        <div class="overview-stat-title-row">
                            <span class="overview-stat-title">Server Lab</span>
                            <x-filament::badge color="success" size="sm">Online</x-filament::badge>
                        </div>
                        <div class="overview-stat-val">{{ $serverIp ?? '11.11.11.188' }}</div>
                    </div>
                </div>
                <div class="overview-stat-sub">
                    NFS + NGINX + iPXE Ready · Intel N100
                </div>
            </div>

            {{-- Card 2: Master Image OS --}}
            <div class="overview-stat-card">
                <div class="overview-stat-top">
                    <div class="overview-stat-icon bg-sky-50 dark:bg-sky-950/50 text-sky-600 dark:text-sky-400">
                        <x-filament::icon icon="heroicon-o-circle-stack" class="w-6 h-6" />
                    </div>
                    <div class="overview-stat-content">
                        <div class="overview-stat-title-row">
                            <span class="overview-stat-title">Master Image</span>
                            @if ($imageReady)
                                <x-filament::badge color="success" size="sm">Siap</x-filament::badge>
                            @else
                                <x-filament::badge color="danger" size="sm">Error</x-filament::badge>
                            @endif
                        </div>
                        <div class="overview-stat-val" style="font-size: 13px;" title="lab-master-apps.img">lab-master-apps.img</div>
                    </div>
                </div>
                <div class="overview-stat-sub">
                    Format SquashFS LZ4 (Silent Instant Boot)
                </div>
            </div>

            {{-- Card 3: Status PC Klien --}}
            <div class="overview-stat-card">
                <div class="overview-stat-top">
                    <div class="overview-stat-icon bg-indigo-50 dark:bg-indigo-950/50 text-indigo-600 dark:text-indigo-400">
                        <x-filament::icon icon="heroicon-o-computer-desktop" class="w-6 h-6" />
                    </div>
                    <div class="overview-stat-content">
                        <div class="overview-stat-title-row">
                            <span class="overview-stat-title">Klien Lab</span>
                            @if ($onlineCount > 0)
                                <x-filament::badge color="success" size="sm">{{ $onlineCount }} Online</x-filament::badge>
                            @else
                                <x-filament::badge color="gray" size="sm">Standby</x-filament::badge>
                            @endif
                        </div>
                        <div class="overview-stat-val">{{ $onlineCount }} / {{ $totalClients }} Aktif</div>
                    </div>
                </div>
                <div class="overview-stat-sub">
                    {{ $offlineCount }} PC dalam kondisi standby / offline
                </div>
            </div>

            {{-- Card 4: Integrasi Veyon --}}
            <div class="overview-stat-card">
                <div class="overview-stat-top">
                    <div class="overview-stat-icon bg-amber-50 dark:bg-amber-950/50 text-amber-600 dark:text-amber-400">
                        <x-filament::icon icon="heroicon-o-video-camera" class="w-6 h-6" />
                    </div>
                    <div class="overview-stat-content">
                        <div class="overview-stat-title-row">
                            <span class="overview-stat-title">Veyon Key</span>
                            <x-filament::badge color="success" size="sm">TCP 11100</x-filament::badge>
                        </div>
                        <div class="overview-stat-val">{{ $veyonKey }}</div>
                    </div>
                </div>
                <div class="overview-stat-sub">
                    Monitoring & Remote View Siswa (Active)
                </div>
            </div>
        </div>

        {{-- 2. ANBK & LAB APPLICATIONS ECOSYSTEM --}}
        <x-filament::section>
            <x-slot name="heading">
                <div class="flex items-center gap-2">
                    <x-filament::icon icon="heroicon-o-squares-2x2" class="w-5 h-5 text-teal-600 dark:text-teal-400" />
                    <span>Ekosistem Aplikasi Lab & Asesmen (ANBK, CBT & Praktikum)</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Pusat kendali asesmen resmi Kemendikbudristek, ujian mandiri sekolah, dan aplikasi pembelajaran komputer.
            </x-slot>

            <div class="overview-eco-grid">
                {{-- Column 1: ANBK Kemendikbud --}}
                <div class="overview-eco-card">
                    <div>
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                            <span style="font-size: 11px; font-weight: 700; text-transform: uppercase; color: #0d9488;">Pusmendik Kemendikbud</span>
                            <x-filament::badge color="info" size="sm">Asesmen Nasional</x-filament::badge>
                        </div>
                        <h4 style="font-size: 16px; font-weight: 700; color: #0f172a;" class="dark:text-white">ANBK & Exambro Client</h4>
                        <p style="font-size: 12px; color: #64748b; margin-top: 6px; line-height: 1.4;">
                            Aplikasi Safe ExamBrowser Kiosk Mode untuk ANBK Daring / Semi-Daring (CBT Sync).
                        </p>
                    </div>

                    <div style="padding-top: 12px; border-top: 1px solid #e2e8f0;" class="dark:border-white/10 space-y-2">
                        <a href="https://anbk.kemdikbud.go.id" target="_blank" style="display: inline-flex; width: 100%; align-items: center; justify-content: center; gap: 6px; padding: 8px 12px; background: #0d9488; color: #ffffff; border-radius: 8px; font-size: 12px; font-weight: 600; text-decoration: none;">
                            <x-filament::icon icon="heroicon-o-arrow-top-right-on-square" class="w-4 h-4" />
                            <span>Buka Portal Resmi ANBK</span>
                        </a>
                        <div style="display: flex; align-items: center; justify-content: space-between; font-size: 11px; color: #64748b;">
                            <span>Moda: Daring / Semi-Daring</span>
                            <span style="font-family: monospace;">Token & Peserta</span>
                        </div>
                    </div>
                </div>

                {{-- Column 2: CBT Internal SMP Musakarta --}}
                <div class="overview-eco-card">
                    <div>
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                            <span style="font-size: 11px; font-weight: 700; text-transform: uppercase; color: #4f46e5;">Ujian Mandiri Sekolah</span>
                            <x-filament::badge color="primary" size="sm">Musakarta CBT</x-filament::badge>
                        </div>
                        <h4 style="font-size: 16px; font-weight: 700; color: #0f172a;" class="dark:text-white">Portal MyCBT & SPMB</h4>
                        <p style="font-size: 12px; color: #64748b; margin-top: 6px; line-height: 1.4;">
                            Luncurkan ujian sekolah atau tes seleksi murid baru serentak ke seluruh monitor siswa.
                        </p>
                    </div>

                    <div style="padding-top: 12px; border-top: 1px solid #e2e8f0;" class="dark:border-white/10 space-y-2">
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px;">
                            <x-filament::button size="sm" color="primary" icon="heroicon-o-academic-cap" wire:click="openMycbtAll">
                                Buka MyCBT
                            </x-filament::button>
                            <x-filament::button size="sm" color="success" icon="heroicon-o-arrow-right-circle" wire:click="openSpmbAll">
                                Buka SPMB
                            </x-filament::button>
                        </div>
                        <x-filament::button size="sm" color="warning" icon="heroicon-o-x-circle" wire:click="closeExambroAll" class="w-full">
                            Tutup ExamBrowser Siswa
                        </x-filament::button>
                    </div>
                </div>

                {{-- Column 3: Praktikum & Monitoring --}}
                <div class="overview-eco-card">
                    <div>
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                            <span style="font-size: 11px; font-weight: 700; text-transform: uppercase; color: #d97706;">Kurikulum Merdeka TIK</span>
                            <x-filament::badge color="warning" size="sm">Informatika</x-filament::badge>
                        </div>
                        <h4 style="font-size: 16px; font-weight: 700; color: #0f172a;" class="dark:text-white">Praktikum Coding & Kreatif</h4>
                        <p style="font-size: 12px; color: #64748b; margin-top: 6px; line-height: 1.4;">
                            Scratch 3, LibreOffice, GIMP, Inkscape, dan Geany Python siap digunakan siswa.
                        </p>
                    </div>

                    <div style="padding-top: 12px; border-top: 1px solid #e2e8f0;" class="dark:border-white/10 space-y-2">
                        <a href="/admin/veyon-integration" style="display: inline-flex; width: 100%; align-items: center; justify-content: center; gap: 6px; padding: 8px 12px; background: #0f172a; color: #ffffff; border-radius: 8px; font-size: 12px; font-weight: 600; text-decoration: none;">
                            <x-filament::icon icon="heroicon-o-video-camera" class="w-4 h-4" />
                            <span>Buka Pemantauan Veyon</span>
                        </a>
                        <div style="display: flex; align-items: center; justify-content: space-between; font-size: 11px; color: #64748b;">
                            <span>Scratch · Office · GIMP · Geany</span>
                            <span style="color: #10b981; font-weight: 700;">Terinstal di OS</span>
                        </div>
                    </div>
                </div>
            </div>
        </x-filament::section>

        {{-- 3. PROCTOR COMMAND TOOLBAR --}}
        <x-filament::section>
            <x-slot name="heading">
                <div class="flex items-center gap-2">
                    <x-filament::icon icon="heroicon-o-command-line" class="w-5 h-5 text-gray-500" />
                    <span>Aksi Cepat Pengawas Lab (Mass Control)</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Perintah serentak ke seluruh PC klien di laboratorium komputer.
            </x-slot>

            <div class="overview-toolbar">
                <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 8px;">
                    <x-filament::button size="sm" color="info" icon="heroicon-o-bolt" wire:click="wakeAll">
                        Nyalakan Semua PC (WOL)
                    </x-filament::button>

                    <x-filament::button size="sm" color="warning" icon="heroicon-o-lock-closed" wire:click="lockAll" wire:confirm="Kunci seluruh layar komputer lab?">
                        Kunci Semua Layar
                    </x-filament::button>

                    <x-filament::button size="sm" color="success" icon="heroicon-o-lock-open" wire:click="unlockAll">
                        Buka Kunci Semua
                    </x-filament::button>

                    <x-filament::button size="sm" color="primary" icon="heroicon-o-academic-cap" wire:click="openMycbtAll">
                        Buka MyCBT (Semua)
                    </x-filament::button>

                    <x-filament::button size="sm" color="success" icon="heroicon-o-arrow-right-circle" wire:click="openSpmbAll">
                        Buka SPMB (Semua)
                    </x-filament::button>

                    <x-filament::button size="sm" color="warning" icon="heroicon-o-x-circle" wire:click="closeExambroAll">
                        Tutup ExamBro (Semua)
                    </x-filament::button>
                </div>

                <div style="display: flex; align-items: center; gap: 8px;">
                    <x-filament::button size="sm" color="gray" icon="heroicon-o-arrow-path" wire:click="restartAll" wire:confirm="Restart seluruh PC klien di lab?">
                        Restart Semua
                    </x-filament::button>

                    <x-filament::button size="sm" color="danger" icon="heroicon-o-power" wire:click="shutdownAll" wire:confirm="Matikan seluruh PC klien di lab sekarang?">
                        Matikan Semua
                    </x-filament::button>
                </div>
            </div>
        </x-filament::section>

        {{-- 4. LIVE MONITORING GRID --}}
        <x-filament::section>
            <x-slot name="heading">
                <div class="flex items-center justify-between w-full">
                    <div class="flex items-center gap-2">
                        <x-filament::icon icon="heroicon-o-tv" class="w-5 h-5 text-gray-500" />
                        <span>Live Screen Monitoring Klien</span>
                    </div>
                    <div class="flex items-center gap-2 text-xs font-semibold text-gray-500">
                        <span class="relative flex h-2 w-2">
                            <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>
                            <span class="relative inline-flex rounded-full h-2 w-2 bg-emerald-500"></span>
                        </span>
                        <span>Auto-Refresh (10s)</span>
                    </div>
                </div>
            </x-slot>
            <x-slot name="description">
                Tangkapan layar monitor siswa diperbarui secara otomatis. Klik pada gambar untuk melihat tampilan layar penuh.
            </x-slot>

            <div class="overview-clients-grid">
                @forelse ($clients as $client)
                    <div class="overview-client-card">
                        {{-- Card Header --}}
                        <div class="overview-client-head">
                            <div style="min-width: 0; flex: 1;">
                                <h4 style="font-weight: 700; font-size: 14px; margin: 0; color: #0f172a;" class="dark:text-white">{{ $client['name'] }}</h4>
                                <p style="font-family: monospace; font-size: 11px; color: #64748b; margin: 3px 0 0 0; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                    {{ $client['ip'] }} · {{ $client['mac'] }}
                                </p>
                            </div>
                            <div style="flex-shrink: 0;">
                                @if ($client['online'])
                                    @if ($client['app'] === 'Layar Terkunci (Locked)')
                                        <x-filament::badge color="warning" size="sm" icon="heroicon-o-lock-closed">
                                            🔒 Terkunci
                                        </x-filament::badge>
                                    @elseif (str_contains($client['app'], 'ExamBrowser') || str_contains($client['app'], 'CBT') || str_contains($client['app'], 'Safe'))
                                        <x-filament::badge color="info" size="sm">
                                            ● {{ $client['app'] }}
                                        </x-filament::badge>
                                    @else
                                        <x-filament::badge color="success" size="sm">
                                            ● {{ $client['app'] }}
                                        </x-filament::badge>
                                    @endif
                                @else
                                    <x-filament::badge color="gray" size="sm">
                                        ○ Standby
                                    </x-filament::badge>
                                @endif
                            </div>
                        </div>

                        {{-- Screen Thumbnail --}}
                        <div class="overview-client-thumb">
                            @if ($client['online'])
                                <a href="/client-screen/{{ $client['ip'] }}?full=1" target="_blank" style="width: 100%; height: 100%; display: block;">
                                    <img src="/client-screen/{{ $client['ip'] }}?v={{ time() }}" 
                                         alt="Layar {{ $client['name'] }}" 
                                         loading="lazy" />
                                </a>
                            @else
                                <div style="display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; color: #64748b; padding: 16px;">
                                    <x-filament::icon icon="heroicon-o-computer-desktop" class="w-8 h-8 opacity-40" />
                                    <span style="font-size: 11px; font-weight: 500;">PC Belum Aktif</span>
                                </div>
                            @endif
                        </div>

                        {{-- Card Footer Actions --}}
                        <div class="overview-client-foot">
                            @if (!$client['online'])
                                <x-filament::button
                                    size="xs"
                                    color="info"
                                    icon="heroicon-o-bolt"
                                    wire:click="wakeClient('{{ $client['mac'] }}')"
                                    class="w-full">
                                    Nyalakan PC (WOL)
                                </x-filament::button>
                            @else
                                <div class="overview-action-btn-group">
                                    @if ($client['app'] === 'Layar Terkunci (Locked)')
                                        <x-filament::button
                                            size="xs"
                                            color="success"
                                            wire:click="unlockClient('{{ $client['ip'] }}')"
                                            title="Buka Kunci Layar">
                                            Buka
                                        </x-filament::button>
                                    @else
                                        <x-filament::button
                                            size="xs"
                                            color="warning"
                                            wire:click="lockClient('{{ $client['ip'] }}')"
                                            title="Kunci Layar Siswa">
                                            Kunci
                                        </x-filament::button>
                                    @endif

                                    <x-filament::button
                                        size="xs"
                                        color="primary"
                                        wire:click="openMycbtClient('{{ $client['ip'] }}')"
                                        title="Buka MyCBT">
                                        CBT
                                    </x-filament::button>

                                    <x-filament::button
                                        size="xs"
                                        color="success"
                                        wire:click="openSpmbClient('{{ $client['ip'] }}')"
                                        title="Buka SPMB">
                                        SPMB
                                    </x-filament::button>

                                    <x-filament::button
                                        size="xs"
                                        color="gray"
                                        wire:click="closeExambroClient('{{ $client['ip'] }}')"
                                        title="Tutup ExamBrowser">
                                        Tutup
                                    </x-filament::button>

                                    <x-filament::button
                                        size="xs"
                                        color="gray"
                                        wire:click="restartClient('{{ $client['ip'] }}')"
                                        wire:confirm="Restart {{ $client['name'] }}?"
                                        title="Restart PC">
                                        Reboot
                                    </x-filament::button>

                                    <x-filament::button
                                        size="xs"
                                        color="danger"
                                        wire:click="shutdownClient('{{ $client['ip'] }}')"
                                        wire:confirm="Matikan {{ $client['name'] }}?"
                                        title="Matikan PC">
                                        Off
                                    </x-filament::button>
                                </div>
                            @endif
                        </div>
                    </div>
                @empty
                    <div style="grid-column: 1 / -1; padding: 40px; text-align: center; background: #f8fafc; border: 2px dashed #e2e8f0; border-radius: 16px;">
                        <div style="display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px;">
                            <x-filament::icon icon="heroicon-o-computer-desktop" class="w-10 h-10 text-gray-400" />
                            <h4 style="font-weight: 700; color: #0f172a; font-size: 14px; margin: 0;">Belum Ada Klien Terdeteksi</h4>
                            <p style="font-size: 12px; color: #64748b; max-width: 380px; margin: 0;">
                                Pastikan kabel LAN PC klien terhubung ke switch jaringan lab dan PC telah dinyalakan melalui diskless iPXE boot.
                            </p>
                        </div>
                    </div>
                @endforelse
            </div>
        </x-filament::section>
    </div>
</x-filament-panels::page>
