<?php

namespace App\Filament\Pages;

use Filament\Notifications\Notification;
use Filament\Pages\Page;
use BackedEnum;
use UnitEnum;

class ExamSettings extends Page
{
    protected static string | BackedEnum | null $navigationIcon = 'heroicon-o-academic-cap';
    protected static string | UnitEnum | null $navigationGroup = 'Pengaturan Ujian';
    protected static ?string $navigationLabel = 'Konfigurasi CBT';
    protected static ?int $navigationSort = 3;
    protected static ?string $title = 'Konfigurasi Portal & Keamanan Ujian';
    protected string $view = 'filament.pages.exam-settings';

    public string $mycbtUrl = 'https://mycbt.smpmusakarta.sch.id/student/login?client=musakarta_exambrowser&v=v3.8.14';
    public string $spmbUrl = 'https://cbtspmb.smpmusakarta.sch.id/';
    public string $proctorPassword = 'musakarta2026';
    public string $fallbackPassword = 'musakarta2024';
    public string $appVersion = '3.8.14';
    public string $userAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36 MusakartaExamBrowser/3.8.14 SEB/3.4.1';

    public function mount(): void
    {
        $configFile = '/opt/musakarta-exambrowser/school_config.json';
        if (file_exists($configFile)) {
            $data = json_decode(file_get_contents($configFile), true) ?? [];
            $this->mycbtUrl = $data['mycbt_url'] ?? $this->mycbtUrl;
            $this->spmbUrl = $data['spmb_url'] ?? $this->spmbUrl;
            $this->appVersion = $data['app_version'] ?? $this->appVersion;
            if (!empty($data['fallback_passwords'])) {
                $this->proctorPassword = $data['fallback_passwords'][0] ?? $this->proctorPassword;
                $this->fallbackPassword = $data['fallback_passwords'][1] ?? $this->fallbackPassword;
            }
        }
    }

    public function saveSettings(): void
    {
        $configFile = '/opt/musakarta-exambrowser/school_config.json';
        $data = [
            'school_name' => 'SMP MUHAMMADIYAH 1 JAKARTA',
            'app_name' => 'Musakarta ExamBrowser',
            'app_version' => $this->appVersion,
            'mycbt_url' => $this->mycbtUrl,
            'spmb_url' => $this->spmbUrl,
            'config_api_url' => 'https://mycbt.smpmusakarta.sch.id/api/exambrowser/config',
            'fallback_passwords' => [$this->proctorPassword, $this->fallbackPassword]
        ];

        @file_put_contents($configFile, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES));

        // Copy to client image configuration directory if present
        @copy($configFile, '/etc/ltsp/school_config.json');

        Notification::make()
            ->title('Konfigurasi Ujian Berhasil Disimpan')
            ->body('Seluruh klien akan menggunakan alamat dan password pengawas terbaru.')
            ->success()
            ->send();
    }
}
