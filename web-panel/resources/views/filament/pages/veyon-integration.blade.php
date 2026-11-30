<x-filament-panels::page>
    @php
        $status = $status ?? [];
    @endphp

    <style>
        .veyon-stats-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 16px;
        }
        @media (min-width: 640px) {
            .veyon-stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }
        @media (min-width: 1024px) {
            .veyon-stats-grid {
                grid-template-columns: repeat(4, minmax(0, 1fr));
            }
        }

        .veyon-stat-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 16px 18px;
            box-shadow: 0 1px 2px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .dark .veyon-stat-card {
            background: #18181b;
            border-color: #27272a;
        }

        .veyon-stat-top {
            display: flex;
            align-items: center;
            gap: 14px;
        }
        .veyon-stat-icon {
            width: 44px;
            height: 44px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .veyon-stat-title {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
            margin-bottom: 3px;
        }
        .dark .veyon-stat-title {
            color: #a1a1aa;
        }
        .veyon-stat-sub {
            margin-top: 12px;
            padding-top: 10px;
            border-top: 1px solid #f1f5f9;
            font-size: 11px;
            color: #64748b;
        }
        .dark .veyon-stat-sub {
            border-color: #27272a;
            color: #71717a;
        }

        .veyon-toolbar {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 16px;
            padding: 12px 16px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
        }
        .dark .veyon-toolbar {
            background: #18181b;
            border-color: #27272a;
        }

        .veyon-table-wrap {
            width: 100%;
            overflow-x: auto;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            background: #ffffff;
        }
        .dark .veyon-table-wrap {
            border-color: #27272a;
            background: #18181b;
        }

        .veyon-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            text-align: left;
        }
        .veyon-table th {
            background: #f8fafc;
            padding: 12px 18px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
            border-bottom: 1px solid #e2e8f0;
            white-space: nowrap;
        }
        .dark .veyon-table th {
            background: #27272a;
            color: #a1a1aa;
            border-color: #3f3f46;
        }
        .veyon-table td {
            padding: 14px 18px;
            border-bottom: 1px solid #f1f5f9;
            font-size: 13px;
            color: #1e293b;
            vertical-align: middle;
            white-space: nowrap;
        }
        .dark .veyon-table td {
            border-color: #27272a;
            color: #f4f4f5;
        }
        .veyon-table tr:hover td {
            background: #fafafa;
        }
        .dark .veyon-table tr:hover td {
            background: #27272a/50;
        }
        .veyon-table tr:last-child td {
            border-bottom: none;
        }

        .veyon-pc-cell {
            display: inline-flex;
            align-items: center;
            gap: 12px;
        }
        .veyon-pc-icon-box {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            background: #f0fdfa;
            color: #0d9488;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .dark .veyon-pc-icon-box {
            background: #134e4a/30;
            color: #2dd4bf;
        }
        .veyon-actions-cell {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 8px;
        }
    </style>

    <div class="space-y-6">
        {{-- STATS OVERVIEW CARDS --}}
        <div class="veyon-stats-grid">
            {{-- Card 1: Veyon Master Server --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon bg-teal-50 dark:bg-teal-950/50 text-teal-600 dark:text-teal-400">
                        <x-filament::icon icon="heroicon-o-video-camera" class="w-6 h-6" />
                    </div>
                    <div>
                        <div class="veyon-stat-title">Veyon Master Server</div>
                        <div class="flex items-center gap-2">
                            @if ($status['hasMaster'] ?? false)
                                <x-filament::badge color="success" size="sm">Siap & Terpasang</x-filament::badge>
                            @else
                                <x-filament::badge color="danger" size="sm">Belum Terpasang</x-filament::badge>
                            @endif
                        </div>
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Versi {{ $status['version'] ?? '4.7.5' }} · Server 11.11.11.188
                </div>
            </div>

            {{-- Card 2: Kunci Otentikasi --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon bg-amber-50 dark:bg-amber-950/50 text-amber-600 dark:text-amber-400">
                        <x-filament::icon icon="heroicon-o-key" class="w-6 h-6" />
                    </div>
                    <div>
                        <div class="veyon-stat-title">Kunci Otentikasi</div>
                        <div class="flex items-center gap-2">
                            @if (($status['hasPrivKey'] ?? false) && ($status['hasPubKey'] ?? false))
                                <x-filament::badge color="success" size="sm">{{ $status['keyName'] ?? 'musakarta' }} (Valid)</x-filament::badge>
                            @else
                                <x-filament::badge color="warning" size="sm">{{ $status['keyName'] ?? 'musakarta' }} (Parsial)</x-filament::badge>
                            @endif
                        </div>
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Private & Public Key (RSA 4096-bit)
                </div>
            </div>

            {{-- Card 3: Port Layanan Klien --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon bg-sky-50 dark:bg-sky-950/50 text-sky-600 dark:text-sky-400">
                        <x-filament::icon icon="heroicon-o-signal" class="w-6 h-6" />
                    </div>
                    <div>
                        <div class="veyon-stat-title">Port Layanan Klien</div>
                        <div class="flex items-center gap-2 font-mono text-base font-bold text-gray-900 dark:text-white">
                            <span>TCP {{ $status['port'] ?? 11100 }}</span>
                            <span class="inline-block w-2 h-2 rounded-full bg-emerald-500"></span>
                        </div>
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Layanan otomatis aktif di seluruh klien LTSP
                </div>
            </div>

            {{-- Card 4: Status Komputer --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon bg-indigo-50 dark:bg-indigo-950/50 text-indigo-600 dark:text-indigo-400">
                        <x-filament::icon icon="heroicon-o-computer-desktop" class="w-6 h-6" />
                    </div>
                    <div>
                        <div class="veyon-stat-title">Klien Terdaftar</div>
                        <div class="flex items-center gap-2">
                            <span class="text-base font-bold text-gray-900 dark:text-white">{{ $status['totalComputers'] ?? 0 }} PC</span>
                            @if (($status['onlineCount'] ?? 0) > 0)
                                <x-filament::badge color="success" size="sm">{{ $status['onlineCount'] }} Online</x-filament::badge>
                            @else
                                <x-filament::badge color="gray" size="sm">Offline</x-filament::badge>
                            @endif
                        </div>
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Ruangan: Lab Komputer SMP Musakarta
                </div>
            </div>
        </div>

        {{-- MAIN SECTION: TABLE KOMPUTER VEYON --}}
        <x-filament::section>
            <x-slot name="heading">
                <div class="flex items-center gap-2">
                    <x-filament::icon icon="heroicon-o-queue-list" class="w-5 h-5 text-gray-500" />
                    <span>Pemetaan Ruangan & Komputer Veyon</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Daftar komputer yang telah dikonfigurasi ke dalam direktori Veyon Master. Proktor dan guru dapat memantau thumbnail layar seluruh siswa secara serentak.
            </x-slot>

            <div class="space-y-4">
                {{-- Quick Actions Toolbar --}}
                <div class="veyon-toolbar">
                    <div class="flex flex-wrap items-center gap-2.5">
                        <x-filament::button wire:click="syncComputers" icon="heroicon-o-arrow-path" size="sm" color="primary">
                            Sinkronkan Klien Lab
                        </x-filament::button>

                        <x-filament::button wire:click="mountAction('addComputer')" icon="heroicon-o-plus" size="sm" color="success">
                            Tambah Komputer
                        </x-filament::button>

                        <x-filament::button wire:click="mountAction('downloadPublicKey')" icon="heroicon-o-arrow-down-tray" size="sm" color="info">
                            Unduh Public Key (.pem)
                        </x-filament::button>
                    </div>

                    <div class="flex items-center gap-2">
                        <x-filament::button wire:click="mountAction('launchMaster')" icon="heroicon-o-arrow-top-right-on-square" size="sm" color="warning" outlined>
                            Buka Veyon Master di Server
                        </x-filament::button>
                    </div>
                </div>

                {{-- Styled Table --}}
                <div class="veyon-table-wrap">
                    <table class="veyon-table">
                        <thead>
                            <tr>
                                <th>Nama Komputer</th>
                                <th>Ruangan / Lab</th>
                                <th>Alamat IP / Host</th>
                                <th>MAC Address</th>
                                <th style="text-align: center;">Status Veyon (11100)</th>
                                <th style="text-align: right;">Aksi Proktor</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse (($status['computers'] ?? []) as $c)
                                <tr>
                                    <td>
                                        <div class="veyon-pc-cell">
                                            <div class="veyon-pc-icon-box">
                                                <x-filament::icon icon="heroicon-o-computer-desktop" class="w-4 h-4" />
                                            </div>
                                            <span style="font-weight: 700; color: #0f172a;" class="dark:text-white">{{ $c['name'] }}</span>
                                        </div>
                                    </td>
                                    <td>
                                        <x-filament::badge color="info" size="sm">
                                            {{ $c['location'] }}
                                        </x-filament::badge>
                                    </td>
                                    <td style="font-family: monospace; font-size: 12px; font-weight: 600;">
                                        {{ $c['host'] }}
                                    </td>
                                    <td style="font-family: monospace; font-size: 12px; color: #64748b;">
                                        {{ $c['mac'] }}
                                    </td>
                                    <td style="text-align: center;">
                                        @if ($c['online'])
                                            <x-filament::badge color="success" icon="heroicon-o-check-circle" size="sm">
                                                Live / Terhubung
                                            </x-filament::badge>
                                        @else
                                            <x-filament::badge color="gray" icon="heroicon-o-minus-circle" size="sm">
                                                Offline / Standby
                                            </x-filament::badge>
                                        @endif
                                    </td>
                                    <td>
                                        <div class="veyon-actions-cell">
                                            <x-filament::button
                                                size="xs"
                                                color="gray"
                                                icon="heroicon-o-bolt"
                                                wire:click="wakeComputer('{{ $c['mac'] }}')"
                                                title="Nyalakan via Wake-on-LAN">
                                                WOL
                                            </x-filament::button>

                                            <x-filament::button
                                                size="xs"
                                                color="gray"
                                                icon="heroicon-o-arrow-path"
                                                wire:click="testConnection('{{ $c['host'] }}')"
                                                title="Tes Port 11100">
                                                Tes
                                            </x-filament::button>

                                            <x-filament::button
                                                size="xs"
                                                color="danger"
                                                icon="heroicon-o-trash"
                                                wire:click="removeComputer('{{ $c['name'] }}')"
                                                wire:confirm="Hapus {{ $c['name'] }} dari daftar Veyon?"
                                                title="Hapus dari Veyon">
                                                Hapus
                                            </x-filament::button>
                                        </div>
                                    </td>
                                </tr>
                            @empty
                                <tr>
                                    <td colspan="6" style="text-align: center; padding: 40px 20px;">
                                        <div style="display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px;">
                                            <x-filament::icon icon="heroicon-o-computer-desktop" class="w-10 h-10 text-gray-400" />
                                            <div style="font-weight: 700; font-size: 14px; color: #1e293b;">Belum Ada Komputer Terdaftar di Veyon</div>
                                            <p style="font-size: 12px; color: #64748b; max-width: 380px; margin: 0 0 12px 0;">
                                                Klik tombol <strong>Sinkronkan Klien Lab</strong> di atas untuk memetakan seluruh PC klien lab secara otomatis.
                                            </p>
                                            <x-filament::button wire:click="syncComputers" size="sm" icon="heroicon-o-arrow-path" color="primary">
                                                Sinkronkan Sekarang
                                            </x-filament::button>
                                        </div>
                                    </td>
                                </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </x-filament::section>

        {{-- USER GUIDE & INSTRUCTIONS --}}
        <x-filament::section collapsible collapsed>
            <x-slot name="heading">
                <div class="flex items-center gap-2">
                    <x-filament::icon icon="heroicon-o-information-circle" class="w-5 h-5 text-teal-600 dark:text-teal-400" />
                    <span>Panduan Penggunaan Veyon Master untuk Proktor & Guru</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Petunjuk praktis menggunakan Veyon Master dari server utama atau langsung dari laptop pribadi guru/pengawas.
            </x-slot>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px;" class="text-sm text-gray-600 dark:text-gray-300">
                <div style="padding: 16px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px;" class="dark:bg-white/5 dark:border-white/10 space-y-3">
                    <div class="flex items-center gap-2 font-bold text-gray-900 dark:text-white">
                        <span style="display: inline-flex; align-items: center; justify-content: center; width: 22px; height: 22px; border-radius: 50%; background: #ccfbf1; color: #0f766e; font-size: 11px; font-weight: 700;">1</span>
                        <span>Memantau Langsung dari Server Lab Fisik</span>
                    </div>
                    <ul class="list-disc list-inside space-y-1.5 text-xs text-gray-600 dark:text-gray-400">
                        <li>Klik tombol <strong>Buka Veyon Master di Server</strong> pada panel di atas, atau buka terminal server fisik dan ketik: <code class="px-1.5 py-0.5 rounded bg-gray-200 dark:bg-gray-800 text-teal-700 dark:text-teal-300 font-mono">veyon-master</code>.</li>
                        <li>Di panel sebelah kiri, centang ruangan <strong>Lab Komputer</strong>.</li>
                        <li>Seluruh layar siswa yang aktif akan langsung muncul dalam bentuk thumbnail kotak-kotak real-time.</li>
                        <li>Guru dapat mengklik dua kali pada thumbnail PC siswa untuk melakukan remote control atau membantu siswa.</li>
                    </ul>
                </div>

                <div style="padding: 16px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px;" class="dark:bg-white/5 dark:border-white/10 space-y-3">
                    <div class="flex items-center gap-2 font-bold text-gray-900 dark:text-white">
                        <span style="display: inline-flex; align-items: center; justify-content: center; width: 22px; height: 22px; border-radius: 50%; background: #fef3c7; color: #b45309; font-size: 11px; font-weight: 700;">2</span>
                        <span>Memantau dari Laptop Pribadi Guru (Wi-Fi)</span>
                    </div>
                    <ul class="list-disc list-inside space-y-1.5 text-xs text-gray-600 dark:text-gray-400">
                        <li>Unduh file kunci publik dengan mengklik tombol <strong>Unduh Public Key (.pem)</strong> di atas.</li>
                        <li>Instal <strong>Veyon</strong> di laptop Windows/Mac guru, lalu buka <strong>Veyon Configurator</strong>.</li>
                        <li>Buka menu <strong>Authentication Keys</strong> &rarr; klik <strong>Import key</strong> &rarr; pilih berkas <code class="px-1.5 py-0.5 rounded bg-gray-200 dark:bg-gray-800 text-amber-700 dark:text-amber-300 font-mono">musakarta_veyon_public_key.pem</code>.</li>
                        <li>Beri nama key: <code class="px-1.5 py-0.5 rounded bg-gray-200 dark:bg-gray-800 text-amber-700 dark:text-amber-300 font-mono">musakarta</code> (harus sama persis).</li>
                        <li>Buka aplikasi <strong>Veyon Master</strong> di laptop guru. Layar seluruh siswa di lab sekarang dapat dipantau langsung dari meja guru tanpa kabel!</li>
                    </ul>
                </div>
            </div>

            <div style="margin-top: 16px; padding: 12px 16px; background: #f0fdfa; border: 1px solid #99f6e4; border-radius: 12px;" class="dark:bg-teal-950/40 dark:border-teal-800/50 flex items-center justify-between text-xs text-teal-800 dark:text-teal-300">
                <div class="flex items-center gap-2">
                    <x-filament::icon icon="heroicon-o-shield-check" class="w-5 h-5 text-teal-600" />
                    <span>Fitur Veyon: <strong>Kunci Layar (Lock Screen)</strong>, <strong>Siaran Layar Guru (Demo Broadcast)</strong>, <strong>Kirim Pesan Teks</strong>, dan <strong>Remote Control Penuh</strong>.</span>
                </div>
            </div>
        </x-filament::section>
    </div>
</x-filament-panels::page>
