<x-filament-panels::page>
    @php
        $info = $info ?? ($this->getServerInfo() ?? []);
        $diskPct = (int) ($info['diskPercentInt'] ?? 0);
        $ramPct = (int) ($info['ramPercentInt'] ?? 0);
    @endphp

    <style>
        .sh-stack {
            display: flex;
            flex-direction: column;
            gap: 24px;
        }
        .sh-resource-grid {
            display: grid;
            grid-template-columns: repeat(1, minmax(0, 1fr));
            gap: 16px;
        }
        @media (min-width: 768px) {
            .sh-resource-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }
        }
        .sh-res-card {
            box-sizing: border-box;
            padding: 18px 20px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            gap: 12px;
        }
        .dark .sh-res-card {
            background: #18181b;
            border-color: #27272a;
        }
        .sh-res-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
        }
        .sh-res-badge {
            flex-shrink: 0;
            white-space: nowrap;
        }
        .sh-res-label {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
            margin: 0;
        }
        .dark .sh-res-label {
            color: #a1a1aa;
        }
        .sh-res-value {
            font-size: 22px;
            font-weight: 800;
            color: #0f172a;
            margin: 0;
            line-height: 1.2;
        }
        .dark .sh-res-value {
            color: #f8fafc;
        }
        .sh-res-sub {
            font-size: 12px;
            color: #64748b;
            margin: 0;
        }
        .dark .sh-res-sub {
            color: #a1a1aa;
        }
        .sh-bar-track {
            width: 100%;
            height: 7px;
            background: #e2e8f0;
            border-radius: 999px;
            overflow: hidden;
        }
        .dark .sh-bar-track {
            background: #27272a;
        }
        .sh-bar-fill {
            height: 100%;
            border-radius: 999px;
            transition: width 0.3s ease;
        }
        .sh-service-list {
            display: flex;
            flex-direction: column;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            overflow: hidden;
            background: #ffffff;
        }
        .dark .sh-service-list {
            border-color: #27272a;
            background: #18181b;
        }
        .sh-service-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 13px 18px;
            border-bottom: 1px solid #f1f5f9;
        }
        .sh-service-row:last-child {
            border-bottom: none;
        }
        .dark .sh-service-row {
            border-color: #27272a;
        }
        .sh-service-name {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 13.5px;
            font-weight: 600;
            color: #1e293b;
        }
        .dark .sh-service-name {
            color: #f4f4f5;
        }
        .sh-dot {
            width: 9px;
            height: 9px;
            border-radius: 50%;
            flex-shrink: 0;
        }
        .sh-ltsp-grid {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            padding: 14px 18px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
        }
        .dark .sh-ltsp-grid {
            background: #18181b;
            border-color: #27272a;
        }
    </style>

    <div wire:poll.15s class="sh-stack">
        <x-filament::section>
            <x-slot name="heading">
                Status Resource Server ({{ $info['hostname'] ?? 'Server Lab' }} · {{ $info['serverIp'] ?? '-' }})
            </x-slot>
            <x-slot name="description">
                {{ $info['cpuModel'] ?? 'Linux Server' }} ({{ $info['cpuCores'] ?? '-' }} Core) · Storage {{ $info['diskTotal'] ?? '-' }} · RAM {{ $info['ramTotal'] ?? '-' }}.
            </x-slot>

            <div class="sh-resource-grid">
                {{-- Storage --}}
                <div class="sh-res-card">
                    <div class="sh-res-head">
                        <p class="sh-res-label">Storage (SSD)</p>
                        <div class="sh-res-badge">
                            <x-filament::badge color="{{ $diskPct > 85 ? 'danger' : 'info' }}" size="sm">{{ $info['diskPercent'] ?? '0%' }}</x-filament::badge>
                        </div>
                    </div>
                    <p class="sh-res-value">{{ $info['diskFree'] ?? '-' }} Kosong</p>
                    <div>
                        <div class="sh-bar-track">
                            <div class="sh-bar-fill" style="width: {{ $diskPct }}%; background: {{ $diskPct > 85 ? '#ef4444' : '#0ea5e9' }};"></div>
                        </div>
                        <p class="sh-res-sub" style="margin-top: 6px;">Terpakai: {{ $info['diskUsed'] ?? '-' }} dari {{ $info['diskTotal'] ?? '-' }}</p>
                    </div>
                </div>

                {{-- Memory --}}
                <div class="sh-res-card">
                    <div class="sh-res-head">
                        <p class="sh-res-label">Memory (RAM)</p>
                        <div class="sh-res-badge">
                            <x-filament::badge color="{{ $ramPct > 85 ? 'warning' : 'success' }}" size="sm">{{ $ramPct }}% Terpakai</x-filament::badge>
                        </div>
                    </div>
                    <p class="sh-res-value">{{ $info['ramFree'] ?? '-' }} Tersedia</p>
                    <div>
                        <div class="sh-bar-track">
                            <div class="sh-bar-fill" style="width: {{ $ramPct }}%; background: {{ $ramPct > 85 ? '#f59e0b' : '#10b981' }};"></div>
                        </div>
                        <p class="sh-res-sub" style="margin-top: 6px;">Total: {{ $info['ramTotal'] ?? '-' }} · Terpakai: {{ $info['ramUsed'] ?? '-' }}</p>
                    </div>
                </div>

                {{-- Uptime --}}
                <div class="sh-res-card">
                    <div class="sh-res-head">
                        <p class="sh-res-label">Server Uptime</p>
                        <div class="sh-res-badge">
                            <x-filament::badge color="success" size="sm">Online</x-filament::badge>
                        </div>
                    </div>
                    <p class="sh-res-value" style="font-size: 18px; color: #059669;">{{ $info['uptime'] ?? 'Online' }}</p>
                    <p class="sh-res-sub">Host: <strong>{{ $info['hostname'] ?? '-' }}</strong> ({{ $info['serverIp'] ?? '-' }})</p>
                </div>
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">
                Status Layanan Jaringan Lab & Boot Server
            </x-slot>
            <x-slot name="description">
                Layanan vital yang melayani booting PXE diskless, NFS root, dan Web Panel kontrol klien.
            </x-slot>

            <div class="sh-service-list">
                @foreach (($info['services'] ?? []) as $svcName => $running)
                    <div class="sh-service-row">
                        <div class="sh-service-name">
                            <span class="sh-dot" style="background: {{ $running ? '#10b981' : '#ef4444' }};"></span>
                            <span>{{ $svcName }}</span>
                        </div>
                        @if ($running)
                            <x-filament::badge color="success" size="sm">Active / Running</x-filament::badge>
                        @else
                            <x-filament::badge color="danger" size="sm">Inactive</x-filament::badge>
                        @endif
                    </div>
                @endforeach
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">
                Pemeliharaan LTSP Boot Image
            </x-slot>
            <x-slot name="description">
                Kelola image SquashFS klien dan bangun ulang initrd boot PXE jika ada pembaruan skrip klien.
            </x-slot>

            <div class="sh-ltsp-grid">
                <div style="display: flex; flex-direction: column; gap: 4px; font-size: 13px; color: #475569;">
                    <div>Master SquashFS (<code>lab-master-apps.img</code>): <strong style="color: #0f172a;">{{ $info['imageSize'] ?? '-' }}</strong></div>
                    <div>Terakhir kali <code>ltsp.img</code> dibangun: <strong style="color: #0f172a;">{{ $info['initrdMtime'] ?? '-' }}</strong></div>
                </div>
                <x-filament::button wire:click="rebuildInitrd" color="warning" icon="heroicon-o-arrow-path" wire:confirm="Bangun ulang initrd boot PXE (/srv/tftp/ltsp/ltsp.img)?">
                    Bangun Ulang LTSP Initrd (ltsp initrd)
                </x-filament::button>
            </div>
        </x-filament::section>
    </div>
</x-filament-panels::page>
