<x-filament-panels::page>
    @php
        $info = $info ?? ($this->getServerInfo() ?? []);
    @endphp

    <div class="space-y-6">
        <x-filament::section>
            <x-slot name="heading">
                Status Resource Server (Physical Server 11.11.11.188)
            </x-slot>
            <x-slot name="description">
                Performa hardware server Intel N100 dengan NVMe Storage 256GB & 8GB RAM.
            </x-slot>

            <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
                <div class="p-4 bg-gray-50 dark:bg-gray-800 rounded-xl border border-gray-200 dark:border-gray-700">
                    <p class="text-xs uppercase font-bold text-gray-500 mb-1">NVMe Storage (SSD)</p>
                    <p class="text-xl font-bold text-gray-900 dark:text-white">{{ $info['diskFree'] ?? '193G' }} Kosong</p>
                    <p class="text-xs text-gray-500 mt-1">Terpakai: {{ $info['diskUsed'] ?? '29G' }} / {{ $info['diskTotal'] ?? '233G' }} ({{ $info['diskPercent'] ?? '13%' }})</p>
                </div>

                <div class="p-4 bg-gray-50 dark:bg-gray-800 rounded-xl border border-gray-200 dark:border-gray-700">
                    <p class="text-xs uppercase font-bold text-gray-500 mb-1">Memory (RAM)</p>
                    <p class="text-xl font-bold text-gray-900 dark:text-white">{{ $info['ramFree'] ?? '5.0G' }} Tersedia</p>
                    <p class="text-xs text-gray-500 mt-1">Total: {{ $info['ramTotal'] ?? '8.0G' }} · Terpakai: {{ $info['ramUsed'] ?? '2.0G' }}</p>
                </div>

                <div class="p-4 bg-gray-50 dark:bg-gray-800 rounded-xl border border-gray-200 dark:border-gray-700">
                    <p class="text-xs uppercase font-bold text-gray-500 mb-1">Server Uptime</p>
                    <p class="text-base font-bold text-emerald-600 dark:text-emerald-400">{{ $info['uptime'] ?? 'Online' }}</p>
                    <p class="text-xs text-gray-500 mt-1">Physical Host Online</p>
                </div>
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">
                Status Layanan Jaringan Lab & Boot Server
            </x-slot>
            <x-slot name="description">
                Layanan vital yang melayani booting PXE diskless dan kontrol klien.
            </x-slot>

            <div class="divide-y divide-gray-100 dark:divide-gray-800 text-sm">
                @foreach (($info['services'] ?? []) as $svcName => $running)
                    <div class="py-3 flex items-center justify-between">
                        <span class="font-semibold text-gray-800 dark:text-gray-200">{{ $svcName }}</span>
                        @if ($running)
                            <x-filament::badge color="success">
                                Active / Running
                            </x-filament::badge>
                        @else
                            <x-filament::badge color="danger">
                                Inactive
                            </x-filament::badge>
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
                Ukuran master squashfs saat ini: <strong>{{ $info['imageSize'] ?? '-' }}</strong>. Terakhir kali initrd dibangun: <strong>{{ $info['initrdMtime'] ?? '-' }}</strong>.
            </x-slot>

            <div class="flex items-center gap-3">
                <x-filament::button wire:click="rebuildInitrd" color="warning" icon="heroicon-o-arrow-path" wire:confirm="Bangun ulang initrd boot PXE (/srv/tftp/ltsp/ltsp.img)?">
                    Bangun Ulang LTSP Initrd (ltsp initrd)
                </x-filament::button>
            </div>
        </x-filament::section>
    </div>
</x-filament-panels::page>
