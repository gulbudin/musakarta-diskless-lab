<x-filament-panels::page>
    <form wire:submit.prevent="saveSettings" class="space-y-6">
        <x-filament::section>
            <x-slot name="heading">
                URL Portal Ujian Resmi
            </x-slot>
            <x-slot name="description">
                Tentukan alamat web portal CBT dan SPMB yang akan otomatis dibuka oleh ExamBrowser.
            </x-slot>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                    <label class="block text-sm font-semibold mb-1 text-gray-700 dark:text-gray-200">
                        URL MyCBT Siswa
                    </label>
                    <input type="text" wire:model="mycbtUrl" class="w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900 text-sm focus:ring-primary-500 focus:border-primary-500" />
                    <p class="text-xs text-gray-500 mt-1">Disertai parameter validasi resmi <code>?client=musakarta_exambrowser</code></p>
                </div>

                <div>
                    <label class="block text-sm font-semibold mb-1 text-gray-700 dark:text-gray-200">
                        URL CBT Seleksi Masuk (SPMB)
                    </label>
                    <input type="text" wire:model="spmbUrl" class="w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900 text-sm focus:ring-primary-500 focus:border-primary-500" />
                    <p class="text-xs text-gray-500 mt-1">Portal seleksi murid baru SMP Muhammadiyah 1 Jakarta</p>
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

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                    <label class="block text-sm font-semibold mb-1 text-gray-700 dark:text-gray-200">
                        Password Pengawas Utama
                    </label>
                    <input type="text" wire:model="proctorPassword" class="w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900 text-sm font-mono font-bold text-primary-600 focus:ring-primary-500 focus:border-primary-500" />
                    <p class="text-xs text-gray-500 mt-1">Standar sekolah: <code>musakarta2026</code></p>
                </div>

                <div>
                    <label class="block text-sm font-semibold mb-1 text-gray-700 dark:text-gray-200">
                        Password Pengawas Cadangan (Fallback)
                    </label>
                    <input type="text" wire:model="fallbackPassword" class="w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900 text-sm font-mono text-gray-600 focus:ring-primary-500 focus:border-primary-500" />
                    <p class="text-xs text-gray-500 mt-1">Standar cadangan: <code>musakarta2024</code></p>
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

            <div class="space-y-4">
                <div>
                    <label class="block text-sm font-semibold mb-1 text-gray-700 dark:text-gray-200">
                        User-Agent Emulation String
                    </label>
                    <input type="text" wire:model="userAgent" readonly class="w-full rounded-lg border-gray-300 dark:border-gray-700 bg-gray-50 dark:bg-gray-800 text-xs font-mono text-gray-600" />
                    <div class="flex items-center gap-2 mt-2">
                        <x-filament::badge color="success">
                            ✓ Emulasi Windows 10
                        </x-filament::badge>
                        <x-filament::badge color="success">
                            ✓ Token MusakartaExamBrowser
                        </x-filament::badge>
                        <x-filament::badge color="success">
                            ✓ Safe Exam Browser (SEB) Signature
                        </x-filament::badge>
                    </div>
                </div>

                <div class="border-t border-gray-100 dark:border-gray-800 pt-4 flex items-center justify-between">
                    <div>
                        <p class="text-sm font-semibold text-gray-800 dark:text-gray-200">Mode True Kiosk Fullscreen</p>
                        <p class="text-xs text-gray-500">Mencegah siswa membuka tab lain, klik kanan, tombol minimize/close, dan shortcut sistem.</p>
                    </div>
                    <x-filament::badge color="success">
                        Aktif Otomatis
                    </x-filament::badge>
                </div>
            </div>
        </x-filament::section>

        <div class="flex justify-end">
            <x-filament::button type="submit" color="primary" icon="heroicon-o-check">
                Simpan & Terapkan Konfigurasi Ujian
            </x-filament::button>
        </div>
    </form>
</x-filament-panels::page>
