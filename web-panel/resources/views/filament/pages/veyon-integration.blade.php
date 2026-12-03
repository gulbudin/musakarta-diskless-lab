<x-filament-panels::page>
    @php
        $status = $status ?? [];
    @endphp

    <style>
        .vi-stack {
            display: flex;
            flex-direction: column;
            gap: 24px;
            width: 100%;
            box-sizing: border-box;
        }
        .veyon-stats-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 16px;
            width: 100%;
            box-sizing: border-box;
        }
        @media (min-width: 640px) {
            .veyon-stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }
        @media (min-width: 1100px) {
            .veyon-stats-grid {
                grid-template-columns: repeat(4, minmax(0, 1fr));
            }
        }

        .veyon-stat-card {
            box-sizing: border-box;
            min-width: 0;
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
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
            gap: 12px;
            min-width: 0;
        }
        .veyon-stat-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .veyon-stat-body {
            flex: 1;
            min-width: 0;
        }
        .veyon-stat-title {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #64748b;
            margin-bottom: 5px;
        }
        .dark .veyon-stat-title {
            color: #a1a1aa;
        }
        .veyon-stat-sub {
            margin-top: 12px;
            padding-top: 10px;
            border-top: 1px solid #f1f5f9;
            font-size: 11.5px;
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
            gap: 10px;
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
            box-sizing: border-box;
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
            padding: 11px 14px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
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
            padding: 12px 14px;
            border-bottom: 1px solid #f1f5f9;
            font-size: 13px;
            color: #1e293b;
            vertical-align: middle;
        }
        .dark .veyon-table td {
            border-color: #27272a;
            color: #f4f4f5;
        }
        .veyon-table tr:hover td {
            background: #fafafa;
        }
        .dark .veyon-table tr:hover td {
            background: rgba(39, 39, 42, 0.5);
        }
        .veyon-table tr:last-child td {
            border-bottom: none;
        }

        .veyon-pc-cell {
            display: inline-flex;
            align-items: center;
            gap: 10px;
        }
        .veyon-pc-icon-box {
            width: 34px;
            height: 34px;
            border-radius: 8px;
            background: #f0fdfa;
            color: #0d9488;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .veyon-actions-cell {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: flex-end;
            gap: 6px;
        }
    </style>

    <div class="vi-stack">
        {{-- STATS OVERVIEW CARDS --}}
        <div class="veyon-stats-grid">
            {{-- Card 1 --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon" style="background: #f0fdfa; color: #0d9488;">
                        <x-filament::icon icon="heroicon-o-video-camera" class="w-5 h-5" />
                    </div>
                    <div class="veyon-stat-body">
                        <div class="veyon-stat-title">Veyon Master</div>
                        @if ($status['hasMaster'] ?? false)
                            <x-filament::badge color="success" size="sm">Siap & Terpasang</x-filament::badge>
                        @else
                            <x-filament::badge color="danger" size="sm">Belum Terpasang</x-filament::badge>
                        @endif
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Versi {{ $status['version'] ?? '4.7.5' }} · Server {{ $status['serverIp'] ?? '-' }}
                </div>
            </div>

            {{-- Card 2 --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon" style="background: #fffbeb; color: #d97706;">
                        <x-filament::icon icon="heroicon-o-key" class="w-5 h-5" />
                    </div>
                    <div class="veyon-stat-body">
                        <div class="veyon-stat-title">Kunci Otentikasi</div>
                        @if (($status['hasPrivKey'] ?? false) && ($status['hasPubKey'] ?? false))
                            <x-filament::badge color="success" size="sm">{{ $status['keyName'] ?? 'musakarta' }} (Valid)</x-filament::badge>
                        @else
                            <x-filament::badge color="warning" size="sm">{{ $status['keyName'] ?? 'musakarta' }} (Parsial)</x-filament::badge>
                        @endif
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Private & Public Key (RSA 4096-bit)
                </div>
            </div>

            {{-- Card 3 --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon" style="background: #f0f9ff; color: #0284c7;">
                        <x-filament::icon icon="heroicon-o-signal" class="w-5 h-5" />
                    </div>
                    <div class="veyon-stat-body">
                        <div class="veyon-stat-title">Port Layanan Klien</div>
                        <div style="display: flex; align-items: center; gap: 8px; font-family: monospace; font-size: 16px; font-weight: 800; color: #0f172a;" class="dark:text-white">
                            <span>TCP {{ $status['port'] ?? 11100 }}</span>
                            <span style="display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #10b981;"></span>
                        </div>
                    </div>
                </div>
                <div class="veyon-stat-sub">
                    Layanan otomatis aktif di seluruh klien LTSP
                </div>
            </div>

            {{-- Card 4 --}}
            <div class="veyon-stat-card">
                <div class="veyon-stat-top">
                    <div class="veyon-stat-icon" style="background: #eef2ff; color: #4f46e5;">
                        <x-filament::icon icon="heroicon-o-computer-desktop" class="w-5 h-5" />
                    </div>
                    <div class="veyon-stat-body">
                        <div class="veyon-stat-title">Klien Terdaftar</div>
                        <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 6px;">
                            <span style="font-size: 16px; font-weight: 800; color: #0f172a;" class="dark:text-white">{{ $status['totalComputers'] ?? 0 }} PC</span>
                            @if (($status['onlineCount'] ?? 0) > 0)
                                <x-filament::badge color="success" size="sm">{{ $status['onlineCount'] }} Live</x-filament::badge>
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
                <div style="display: flex; align-items: center; gap: 8px;">
                    <x-filament::icon icon="heroicon-o-queue-list" class="w-5 h-5 text-gray-500" />
                    <span>Pemetaan Ruangan & Komputer Veyon</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Daftar komputer yang telah dikonfigurasi ke dalam direktori Veyon Master. Proktor dan guru dapat memantau layar seluruh siswa secara serentak.
            </x-slot>

            <div>
                <div class="veyon-toolbar">
                    <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 8px;">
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

                    <div>
                        <x-filament::button wire:click="mountAction('launchMaster')" icon="heroicon-o-arrow-top-right-on-square" size="sm" color="warning" outlined>
                            Buka Veyon Master di Server
                        </x-filament::button>
                    </div>
                </div>

                <div class="veyon-table-wrap">
                    <table class="veyon-table">
                        <thead>
                            <tr>
                                <th>Komputer</th>
                                <th>Ruangan</th>
                                <th>IP & MAC Address</th>
                                <th style="text-align: center;">Status (11100)</th>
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
                                        <x-filament::badge color="info" size="sm">{{ $c['location'] }}</x-filament::badge>
                                    </td>
                                    <td>
                                        <div style="font-family: monospace; font-size: 12.5px; font-weight: 700; color: #0f172a;" class="dark:text-white">{{ $c['host'] }}</div>
                                        <div style="font-family: monospace; font-size: 11px; color: #64748b;">{{ $c['mac'] }}</div>
                                    </td>
                                    <td style="text-align: center;">
                                        @if ($c['online'])
                                            <x-filament::badge color="success" icon="heroicon-o-check-circle" size="sm">Live</x-filament::badge>
                                        @else
                                            <x-filament::badge color="gray" icon="heroicon-o-minus-circle" size="sm">Offline</x-filament::badge>
                                        @endif
                                    </td>
                                    <td>
                                        <div class="veyon-actions-cell">
                                            <x-filament::button size="xs" color="gray" icon="heroicon-o-bolt" wire:click="wakeComputer('{{ $c['mac'] }}')" title="Nyalakan via Wake-on-LAN">
                                                WOL
                                            </x-filament::button>

                                            <x-filament::button size="xs" color="gray" icon="heroicon-o-arrow-path" wire:click="testConnection('{{ $c['host'] }}')" title="Tes Port 11100">
                                                Tes
                                            </x-filament::button>

                                            <x-filament::button size="xs" color="danger" icon="heroicon-o-trash" wire:click="removeComputer('{{ $c['name'] }}')" wire:confirm="Hapus {{ $c['name'] }} dari daftar Veyon?" title="Hapus dari Veyon">
                                                Hapus
                                            </x-filament::button>
                                        </div>
                                    </td>
                                </tr>
                            @empty
                                <tr>
                                    <td colspan="5" style="text-align: center; padding: 36px 20px;">
                                        <div style="display: flex; flex-direction: column; align-items: center; gap: 8px;">
                                            <x-filament::icon icon="heroicon-o-computer-desktop" class="w-10 h-10 text-gray-400" />
                                            <div style="font-weight: 700; font-size: 14px; color: #1e293b;">Belum Ada Komputer Terdaftar di Veyon</div>
                                            <p style="font-size: 12px; color: #64748b; max-width: 380px; margin: 0 0 8px 0;">
                                                Klik tombol <strong>Sinkronkan Klien Lab</strong> untuk memetakan seluruh PC klien secara otomatis.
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

        {{-- USER GUIDE --}}
        <x-filament::section collapsible collapsed>
            <x-slot name="heading">
                <div style="display: flex; align-items: center; gap: 8px;">
                    <x-filament::icon icon="heroicon-o-information-circle" class="w-5 h-5 text-teal-600" />
                    <span>Panduan Penggunaan Veyon Master untuk Proktor & Guru</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Petunjuk praktis menggunakan Veyon Master dari server utama atau dari laptop guru.
            </x-slot>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 18px; font-size: 13px; color: #475569;">
                <div style="padding: 16px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px;">
                    <div style="font-weight: 700; color: #0f172a; margin-bottom: 8px;">1. Memantau dari Server Lab Fisik</div>
                    <ul style="margin: 0; padding-left: 18px; line-height: 1.7; font-size: 12.5px;">
                        <li>Buka <strong>Veyon Master</strong> dari Desktop server atau tombol di atas.</li>
                        <li>Centang ruangan <strong>Lab Komputer</strong> di panel kiri.</li>
                        <li>Klik ganda thumbnail siswa untuk remote control / bantuan.</li>
                    </ul>
                </div>

                <div style="padding: 16px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px;">
                    <div style="font-weight: 700; color: #0f172a; margin-bottom: 8px;">2. Memantau dari Laptop Guru</div>
                    <ul style="margin: 0; padding-left: 18px; line-height: 1.7; font-size: 12.5px;">
                        <li>Klik <strong>Unduh Public Key (.pem)</strong> di atas.</li>
                        <li>Buka <strong>Veyon Configurator</strong> &rarr; <strong>Authentication Keys</strong> &rarr; <strong>Import key</strong> dengan nama <code>musakarta</code>.</li>
                        <li>Buka <strong>Veyon Master</strong> dan pantau seluruh layar siswa.</li>
                    </ul>
                </div>
            </div>
        </x-filament::section>
    </div>
</x-filament-panels::page>
