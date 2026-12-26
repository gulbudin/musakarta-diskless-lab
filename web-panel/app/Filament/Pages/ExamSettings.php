<?php

namespace App\Filament\Pages;

use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Livewire\WithFileUploads;
use BackedEnum;
use UnitEnum;

class ExamSettings extends Page
{
    use WithFileUploads;

    protected static string | BackedEnum | null $navigationIcon = 'heroicon-o-academic-cap';
    protected static string | UnitEnum | null $navigationGroup = 'Pengaturan Ujian';
    protected static ?string $navigationLabel = 'Konfigurasi CBT & ANBK';
    protected static ?int $navigationSort = 3;
    protected static ?string $title = 'Konfigurasi Portal CBT, Dual-Boot & ANBK';
    protected string $view = 'filament.pages.exam-settings';

    public string $mycbtUrl = 'https://mycbt.smpmusakarta.sch.id/student/login?client=musakarta_exambrowser&v=v3.8.14';
    public string $spmbUrl = 'https://cbtspmb.smpmusakarta.sch.id/';
    public string $proctorPassword = 'musakarta2026';
    public string $fallbackPassword = 'musakarta2024';
    public string $appVersion = '3.8.14';
    public string $userAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36 MusakartaExamBrowser/3.8.14 SEB/3.4.1';

    // Dual-Boot & Windows ANBK state
    public string $bootMode = 'linux';
    public bool $winImageReady = false;
    public string $winImageSize = '-';
    public string $anbkPackageName = 'Belum diunggah';
    public string $anbkPackageInfo = 'Unggah file .zip atau .exe Exambrowser Client ANBK agar seluruh PC Windows otomatis menariknya saat boot.';
    public $anbkUpload = null;

    public function mount(): void
    {
        $configFile = '/opt/musakarta-exambrowser/school_config.json';
        if (file_exists($configFile)) {
            $data = json_decode((string) @file_get_contents($configFile), true) ?? [];
            $this->mycbtUrl = $data['mycbt_url'] ?? $this->mycbtUrl;
            $this->spmbUrl = $data['spmb_url'] ?? $this->spmbUrl;
            $this->appVersion = $data['app_version'] ?? $this->appVersion;
            if (!empty($data['fallback_passwords'])) {
                $this->proctorPassword = $data['fallback_passwords'][0] ?? $this->proctorPassword;
                $this->fallbackPassword = $data['fallback_passwords'][1] ?? $this->fallbackPassword;
            }
        }

        $this->refreshAnbkStatus();
    }

    public function refreshAnbkStatus(): void
    {
        $modeFile = '/etc/ltsp/boot-mode';
        $this->bootMode = file_exists($modeFile) ? trim((string) @file_get_contents($modeFile)) : 'linux';
        if (!in_array($this->bootMode, ['linux', 'windows-anbk'], true)) {
            $this->bootMode = 'linux';
        }

        $winImg = '/srv/windows-anbk/win10-anbk-master.raw';
        $this->winImageReady = file_exists($winImg);
        $this->winImageSize = $this->winImageReady
            ? sprintf('%.1f GB', filesize($winImg) / (1024 * 1024 * 1024))
            : 'Belum diunggah';

        $anbkDir = '/srv/tftp/anbk';
        $zipPath = "{$anbkDir}/exambro-anbk.zip";
        $exePath = "{$anbkDir}/Exambrowser.exe";
        if (file_exists($zipPath)) {
            $this->anbkPackageName = 'exambro-anbk.zip';
            $this->anbkPackageInfo = sprintf(
                '%.2f MB • Diperbarui %s',
                filesize($zipPath) / (1024 * 1024),
                date('d M Y, H:i', filemtime($zipPath))
            );
        } elseif (file_exists($exePath)) {
            $this->anbkPackageName = 'Exambrowser.exe';
            $this->anbkPackageInfo = sprintf(
                '%.2f MB • Diperbarui %s',
                filesize($exePath) / (1024 * 1024),
                date('d M Y, H:i', filemtime($exePath))
            );
        } else {
            $this->anbkPackageName = 'Belum diunggah';
            $this->anbkPackageInfo = 'Unggah file .zip atau .exe Exambrowser Client ANBK agar seluruh PC Windows otomatis menariknya saat boot.';
        }
    }

    public function setBootMode(string $mode): void
    {
        if (!in_array($mode, ['linux', 'windows-anbk'], true)) {
            return;
        }

        if ($mode === 'windows-anbk' && !file_exists('/srv/windows-anbk/win10-anbk-master.raw')) {
            Notification::make()
                ->title('Image Master Windows 10 ANBK Belum Tersedia')
                ->body('Unggah win10-anbk-master.raw ke /srv/windows-anbk/ terlebih dahulu sebelum mengaktifkan mode Windows ANBK.')
                ->warning()
                ->send();
            return;
        }

        $arg = escapeshellarg($mode);
        @shell_exec("sudo -n /usr/local/bin/musakarta-boot-mode {$arg} 2>&1");
        $this->refreshAnbkStatus();

        $label = $mode === 'windows-anbk' ? 'Windows 10 ANBK (iSCSI)' : 'Linux Diskless (Harian)';
        Notification::make()
            ->title("Mode Boot Lab Diubah: {$label}")
            ->body('Seluruh PC klien yang dinyalakan / di-restart berikutnya akan langsung boot ke mode ini.')
            ->success()
            ->send();
    }

    public function resetAnbkWritebacks(): void
    {
        if (!file_exists('/srv/windows-anbk/win10-anbk-master.raw')) {
            Notification::make()
                ->title('Image Windows ANBK Belum Ada')
                ->warning()
                ->send();
            return;
        }

        @shell_exec('sudo -n /usr/local/bin/musakarta-anbk-iscsi reset-all 30 2>&1');
        @unlink(storage_path('app/anbk_iscsi_slots.json'));

        Notification::make()
            ->title('Seluruh Snapshot Windows ANBK Di-Reset Bersih')
            ->body('30 slot iSCSI Windows ANBK kembali bersih 100% seperti baru (zero sisa file/pengaturan siswa).')
            ->success()
            ->send();
    }

    public function uploadAnbkPackage(): void
    {
        $this->validate([
            'anbkUpload' => 'required|file|max:262144',
        ], [
            'anbkUpload.required' => 'Pilih file Exambrowser ANBK (.zip atau .exe) terlebih dahulu.',
            'anbkUpload.max' => 'Ukuran file maksimal 256 MB.',
        ]);

        $ext = strtolower($this->anbkUpload->getClientOriginalExtension());
        if (!in_array($ext, ['zip', 'exe'], true)) {
            Notification::make()
                ->title('Format File Tidak Didukung')
                ->body('Unggah file arsip .zip (disarankan) atau installer/executable .exe Exambrowser ANBK.')
                ->danger()
                ->send();
            return;
        }

        $anbkDir = '/srv/tftp/anbk';
        if (!is_dir($anbkDir)) {
            @mkdir($anbkDir, 0755, true);
        }

        // Remove previous package so clients always pull the newly uploaded format cleanly
        @unlink("{$anbkDir}/exambro-anbk.zip");
        @unlink("{$anbkDir}/Exambrowser.exe");

        $targetName = $ext === 'zip' ? 'exambro-anbk.zip' : 'Exambrowser.exe';
        $targetPath = "{$anbkDir}/{$targetName}";

        $tmpPath = $this->anbkUpload->getRealPath();
        if (!$tmpPath || !@copy($tmpPath, $targetPath)) {
            Notification::make()
                ->title('Gagal Menyimpan File ke /srv/tftp/anbk/')
                ->body('Pastikan direktori /srv/tftp/anbk dimiliki oleh www-data.')
                ->danger()
                ->send();
            return;
        }
        @chmod($targetPath, 0644);
        $this->anbkUpload = null;
        $this->refreshAnbkStatus();

        Notification::make()
            ->title("Paket {$targetName} Berhasil Diunggah")
            ->body('Seluruh PC Windows ANBK akan otomatis mengunduhnya saat boot, atau klik "Sync ke Semua PC Windows" sekarang.')
            ->success()
            ->send();
    }

    public function syncAnbkAll(): void
    {
        $overview = new LabOverview();
        $overview->syncAnbkAll();
    }

    public function openAnbkAll(): void
    {
        $overview = new LabOverview();
        $overview->openAnbkAll();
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
