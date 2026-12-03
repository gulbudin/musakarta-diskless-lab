<x-filament-panels::page>
    <style>
        .cm-stack {
            display: flex;
            flex-direction: column;
            gap: 24px;
            width: 100%;
            box-sizing: border-box;
        }
        .cm-toolbar {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 12px 16px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
        }
        .dark .cm-toolbar {
            background: #18181b;
            border-color: #27272a;
        }
        .cm-table-wrap {
            width: 100%;
            overflow-x: auto;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            background: #ffffff;
            box-sizing: border-box;
        }
        .dark .cm-table-wrap {
            border-color: #27272a;
            background: #18181b;
        }

        .cm-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            text-align: left;
        }
        .cm-table th {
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
        .dark .cm-table th {
            background: #27272a;
            color: #a1a1aa;
            border-color: #3f3f46;
        }
        .cm-table td {
            padding: 11px 14px;
            border-bottom: 1px solid #f1f5f9;
            font-size: 13px;
            color: #1e293b;
            vertical-align: middle;
        }
        .dark .cm-table td {
            border-color: #27272a;
            color: #f4f4f5;
        }
        .cm-table tr:hover td {
            background: #fafafa;
        }
        .dark .cm-table tr:hover td {
            background: rgba(39, 39, 42, 0.5);
        }
        .cm-table tr:last-child td {
            border-bottom: none;
        }

        .cm-pc-cell {
            display: inline-flex;
            align-items: center;
            gap: 10px;
        }
        .cm-pc-icon-box {
            width: 34px;
            height: 34px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .cm-actions-cell {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: flex-end;
            gap: 5px;
        }
    </style>

    <div wire:poll.10s class="cm-stack">
        {{-- QUICK CONTROL TOOLBAR --}}
        <x-filament::section>
            <x-slot name="heading">
                <div style="display: flex; align-items: center; gap: 8px;">
                    <x-filament::icon icon="heroicon-o-command-line" class="w-5 h-5 text-gray-500" />
                    <span>Aksi Kontrol Massal PC Klien</span>
                </div>
            </x-slot>
            <x-slot name="description">
                Kirim instruksi serentak ke seluruh komputer siswa di lab (WOL, Kunci Layar, MyCBT, SPMB, Restart, Matikan).
            </x-slot>

            <div class="cm-toolbar">
                <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 8px;">
                    <x-filament::button wire:click="wakeAll" color="info" size="sm" icon="heroicon-o-bolt">
                        Nyalakan Semua (WOL)
                    </x-filament::button>

                    <x-filament::button wire:click="lockAll" color="warning" size="sm" icon="heroicon-o-lock-closed" wire:confirm="Kunci seluruh layar komputer lab?">
                        Kunci Semua Layar
                    </x-filament::button>

                    <x-filament::button wire:click="unlockAll" color="success" size="sm" icon="heroicon-o-lock-open">
                        Buka Kunci Semua
                    </x-filament::button>

                    <x-filament::button wire:click="openMycbtAll" color="primary" size="sm" icon="heroicon-o-academic-cap">
                        Buka MyCBT
                    </x-filament::button>

                    <x-filament::button wire:click="openSpmbAll" color="success" size="sm" icon="heroicon-o-arrow-right-circle">
                        Buka SPMB
                    </x-filament::button>

                    <x-filament::button wire:click="closeExambroAll" color="gray" size="sm" icon="heroicon-o-x-circle">
                        Tutup ExamBro
                    </x-filament::button>
                </div>

                <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 8px;">
                    <x-filament::button wire:click="restartAll" color="gray" size="sm" icon="heroicon-o-arrow-path" wire:confirm="Restart semua PC klien lab?">
                        Restart Semua
                    </x-filament::button>

                    <x-filament::button wire:click="shutdownAll" color="danger" size="sm" icon="heroicon-o-power" wire:confirm="Matikan semua PC klien lab?">
                        Matikan Semua
                    </x-filament::button>
                </div>
            </div>
        </x-filament::section>

        {{-- CLIENTS TABLE --}}
        <x-filament::section>
            <x-slot name="heading">
                <div style="display: flex; align-items: center; justify-content: space-between; width: 100%; gap: 12px;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                        <x-filament::icon icon="heroicon-o-table-cells" class="w-5 h-5 text-gray-500" />
                        <span>Daftar Seluruh PC Klien Lab</span>
                    </div>
                    <span style="font-size: 12px; font-weight: 500; color: #64748b;">
                        Auto-refresh tiap 10 detik
                    </span>
                </div>
            </x-slot>

            <div class="cm-table-wrap">
                <table class="cm-table">
                    <thead>
                        <tr>
                            <th>Komputer</th>
                            <th>IP & MAC Address</th>
                            <th>Aktivitas Terdeteksi</th>
                            <th style="text-align: right;">Aksi Cepat</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($clients as $c)
                            <tr>
                                <td>
                                    <div class="cm-pc-cell">
                                        <div class="cm-pc-icon-box" style="background: {{ $c['online'] ? ($c['app'] === 'Layar Terkunci (Locked)' ? '#fef3c7; color: #d97706;' : '#ecfdf5; color: #059669;') : '#f1f5f9; color: #94a3b8;' }};">
                                            @if ($c['app'] === 'Layar Terkunci (Locked)')
                                                <x-filament::icon icon="heroicon-o-lock-closed" class="w-5 h-5" />
                                            @else
                                                <x-filament::icon icon="heroicon-o-computer-desktop" class="w-5 h-5" />
                                            @endif
                                        </div>
                                        <div>
                                            <div style="font-weight: 700; color: #0f172a;" class="dark:text-white">{{ $c['name'] }}</div>
                                            <div style="font-size: 11px; color: #64748b;">Klien Diskless</div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div style="font-family: monospace; font-size: 12.5px; font-weight: 700; color: #0f172a;" class="dark:text-white">{{ $c['ip'] }}</div>
                                    <div style="font-family: monospace; font-size: 11px; color: #64748b;">{{ $c['mac'] }}</div>
                                </td>
                                <td>
                                    @if ($c['online'])
                                        @if ($c['app'] === 'Layar Terkunci (Locked)')
                                            <x-filament::badge color="warning" size="sm">🔒 Layar Terkunci</x-filament::badge>
                                        @elseif (str_contains($c['app'], 'ExamBrowser') || str_contains($c['app'], 'CBT') || str_contains($c['app'], 'Safe'))
                                            <x-filament::badge color="info" size="sm">● {{ $c['app'] }}</x-filament::badge>
                                        @else
                                            <x-filament::badge color="success" size="sm">● {{ $c['app'] }}</x-filament::badge>
                                        @endif
                                    @else
                                        <x-filament::badge color="gray" size="sm">○ Standby / Offline</x-filament::badge>
                                    @endif
                                </td>
                                <td>
                                    <div class="cm-actions-cell">
                                        @if (!$c['online'])
                                            <x-filament::button wire:click="wakeClient('{{ $c['mac'] }}')" size="xs" color="info" icon="heroicon-o-bolt">
                                                Nyalakan (WOL)
                                            </x-filament::button>
                                        @else
                                            @if ($c['app'] === 'Layar Terkunci (Locked)')
                                                <x-filament::button wire:click="unlockClient('{{ $c['ip'] }}')" size="xs" color="success" title="Buka Kunci Layar">
                                                    Buka
                                                </x-filament::button>
                                            @else
                                                <x-filament::button wire:click="lockClient('{{ $c['ip'] }}')" size="xs" color="warning" title="Kunci Layar Siswa">
                                                    Kunci
                                                </x-filament::button>
                                            @endif

                                            <x-filament::button wire:click="openMycbtClient('{{ $c['ip'] }}')" size="xs" color="primary" title="Buka MyCBT">
                                                CBT
                                            </x-filament::button>

                                            <x-filament::button wire:click="openSpmbClient('{{ $c['ip'] }}')" size="xs" color="success" title="Buka SPMB">
                                                SPMB
                                            </x-filament::button>

                                            <x-filament::button wire:click="closeExambroClient('{{ $c['ip'] }}')" size="xs" color="gray" title="Tutup ExamBrowser">
                                                Tutup
                                            </x-filament::button>

                                            <x-filament::button wire:click="restartClient('{{ $c['ip'] }}')" size="xs" color="gray" wire:confirm="Restart {{ $c['name'] }}?" title="Restart">
                                                Reboot
                                            </x-filament::button>

                                            <x-filament::button wire:click="shutdownClient('{{ $c['ip'] }}')" size="xs" color="danger" wire:confirm="Matikan {{ $c['name'] }}?" title="Matikan">
                                                Off
                                            </x-filament::button>
                                        @endif
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="4" style="text-align: center; padding: 32px 16px; color: #64748b;">
                                    Belum ada PC klien yang terdeteksi di jaringan lab.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </x-filament::section>
    </div>
</x-filament-panels::page>
