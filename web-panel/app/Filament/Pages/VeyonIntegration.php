<?php

namespace App\Filament\Pages;

use Filament\Actions\Action;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use BackedEnum;
use UnitEnum;
use Symfony\Component\HttpFoundation\StreamedResponse;

class VeyonIntegration extends Page
{
    protected static string | BackedEnum | null $navigationIcon = 'heroicon-o-video-camera';
    protected static string | UnitEnum | null $navigationGroup = 'Manajemen Lab';
    protected static ?string $navigationLabel = 'Integrasi Veyon';
    protected static ?int $navigationSort = 4;
    protected static ?string $title = 'Integrasi Veyon Classroom Management';
    protected string $view = 'filament.pages.veyon-integration';

    protected function getViewData(): array
    {
        return [
            'status' => $this->getVeyonStatus(),
        ];
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('sync')
                ->label('Sinkronkan Klien Lab')
                ->icon('heroicon-o-arrow-path')
                ->color('primary')
                ->action(fn () => $this->syncComputers()),

            Action::make('addComputer')
                ->label('Tambah PC Manual')
                ->icon('heroicon-o-plus')
                ->color('success')
                ->form([
                    TextInput::make('name')
                        ->label('Nama Komputer')
                        ->placeholder('Contoh: PC-01')
                        ->required(),
                    TextInput::make('host')
                        ->label('Alamat IP / Host')
                        ->placeholder('Contoh: 11.11.11.193')
                        ->required(),
                    TextInput::make('mac')
                        ->label('MAC Address (Opsional)')
                        ->placeholder('Contoh: 08:00:27:ca:a9:55'),
                    TextInput::make('location')
                        ->label('Nama Ruangan')
                        ->default('Lab Komputer')
                        ->required(),
                ])
                ->action(function (array $data) {
                    $name = escapeshellarg(trim($data['name']));
                    $host = escapeshellarg(trim($data['host']));
                    $mac = !empty($data['mac']) ? escapeshellarg(strtolower(trim($data['mac']))) : "''";
                    $room = escapeshellarg(trim($data['location'] ?? 'Lab Komputer'));

                    @shell_exec("sudo -n /usr/bin/veyon-cli networkobjects add location {$room} 2>/dev/null || true");
                    @shell_exec("sudo -n /usr/bin/veyon-cli networkobjects add computer {$name} {$host} {$mac} {$room} 2>/dev/null || true");

                    Notification::make()
                        ->title("Komputer Ditambahkan")
                        ->body("Komputer {$data['name']} ({$data['host']}) berhasil didaftarkan ke Veyon.")
                        ->success()
                        ->send();
                }),

            Action::make('downloadPublicKey')
                ->label('Unduh Public Key (.pem)')
                ->icon('heroicon-o-arrow-down-tray')
                ->color('info')
                ->action(function () {
                    $keyPath = '/etc/veyon/keys/public/musakarta/key';
                    if (!file_exists($keyPath)) {
                        Notification::make()
                            ->title('Kunci Publik Tidak Ditemukan')
                            ->body('Pastikan pasangan kunci musakarta telah digenerate di server.')
                            ->danger()
                            ->send();
                        return null;
                    }

                    return response()->streamDownload(function () use ($keyPath) {
                        echo file_get_contents($keyPath);
                    }, 'musakarta_veyon_public_key.pem', [
                        'Content-Type' => 'application/x-pem-file',
                    ]);
                }),

            Action::make('launchMaster')
                ->label('Buka Veyon Master')
                ->icon('heroicon-o-arrow-top-right-on-square')
                ->color('warning')
                ->action(function () {
                    @shell_exec('DISPLAY=:0 nohup /usr/bin/veyon-master >/dev/null 2>&1 &');
                    Notification::make()
                        ->title('Veyon Master Dijalankan')
                        ->body('Aplikasi Veyon Master telah dibuka pada layar server utama (Display :0).')
                        ->success()
                        ->send();
                }),

            Action::make('clearObjects')
                ->label('Reset Daftar')
                ->icon('heroicon-o-trash')
                ->color('danger')
                ->requiresConfirmation()
                ->modalHeading('Kosongkan Semua Komputer Veyon?')
                ->modalDescription('Apakah Anda yakin ingin menghapus seluruh pemetaan komputer dan ruangan di Veyon? Anda dapat melakukan sinkronisasi ulang kapan saja.')
                ->action(function () {
                    @shell_exec('sudo -n /usr/bin/veyon-cli networkobjects clear 2>/dev/null || true');
                    Notification::make()
                        ->title('Daftar Veyon Dikosongkan')
                        ->body('Seluruh objek komputer dan lokasi berhasil dihapus.')
                        ->warning()
                        ->send();
                }),
        ];
    }

    public function getVeyonStatus(): array
    {
        $hasMaster = file_exists('/usr/bin/veyon-master');
        $hasPrivKey = file_exists('/etc/veyon/keys/private/musakarta/key');
        $hasPubKey = file_exists('/etc/veyon/keys/public/musakarta/key');
        $rawVersion = @shell_exec('/usr/bin/veyon-cli -v 2>&1') ?? '4.7.5';
        $version = trim(explode("\n", $rawVersion)[0] ?? '4.7.5');

        $computers = $this->getVeyonComputers();
        $onlineCount = 0;
        foreach ($computers as $c) {
            if ($c['online']) {
                $onlineCount++;
            }
        }

        return [
            'serverIp' => LabOverview::detectNetwork()['serverIp'],
            'hasMaster' => $hasMaster,
            'version' => $version,
            'keyName' => 'musakarta',
            'hasPrivKey' => $hasPrivKey,
            'hasPubKey' => $hasPubKey,
            'port' => 11100,
            'computers' => $computers,
            'totalComputers' => count($computers),
            'onlineCount' => $onlineCount,
            'offlineCount' => count($computers) - $onlineCount,
        ];
    }

    public function getVeyonComputers(): array
    {
        $output = @shell_exec('sudo -n /usr/bin/veyon-cli networkobjects list 2>&1') ?? '';
        $computers = [];
        $currentLocation = 'Lab Komputer';

        foreach (explode("\n", $output) as $line) {
            $trimmed = trim($line);
            if (empty($trimmed)) continue;

            if (preg_match('/^Location\s+"([^"]+)"/', $trimmed, $m)) {
                $currentLocation = $m[1];
                continue;
            }

            if (preg_match('/^Computer\s+"([^"]+)"\s+\(host address:\s+"([^"]*)"(?:\s+MAC address:\s+"([^"]*)")?\)/', $trimmed, $m)) {
                $name = $m[1];
                $host = $m[2] ?? '';
                $mac = !empty($m[3]) ? strtoupper($m[3]) : '-';

                // Check connectivity to Veyon service (TCP 11100) with quick 0.15s probe
                $isOnline = false;
                if (!empty($host) && filter_var($host, FILTER_VALIDATE_IP)) {
                    $fp = @fsockopen($host, 11100, $errno, $errstr, 0.15);
                    if ($fp) {
                        $isOnline = true;
                        fclose($fp);
                    }
                }

                $computers[] = [
                    'name' => $name,
                    'location' => $currentLocation,
                    'host' => $host,
                    'mac' => $mac,
                    'online' => $isOnline,
                ];
            }
        }

        return $computers;
    }

    public function syncComputers(): void
    {
        $overview = new LabOverview();
        $rawClients = $overview->getClients();

        // Deduplicate by IP
        $uniqueClients = [];
        foreach ($rawClients as $c) {
            $ip = $c['ip'] ?? '';
            if (!empty($ip) && filter_var($ip, FILTER_VALIDATE_IP)) {
                $uniqueClients[$ip] = $c;
            }
        }

        // Sort by IP numerically
        uksort($uniqueClients, 'strnatcmp');

        // Clear existing objects to prevent duplicates and stale entries
        @shell_exec("sudo -n /usr/bin/veyon-cli networkobjects clear 2>/dev/null || true");
        @shell_exec("sudo -n /usr/bin/veyon-cli networkobjects add location 'Lab Komputer' 2>/dev/null || true");

        $count = 0;
        $idx = 1;
        foreach ($uniqueClients as $ip => $c) {
            $hostname = (!empty($c['name']) && !str_starts_with($c['name'], 'PC-')) 
                ? strtoupper($c['name']) 
                : sprintf('PC-%02d', $idx);

            $nameArg = escapeshellarg($hostname);
            $ipArg = escapeshellarg($ip);
            $mac = (!empty($c['mac']) && $c['mac'] !== 'DISKLESS' && $c['mac'] !== '00:00:00:00:00:00') 
                ? escapeshellarg(strtolower($c['mac'])) 
                : "''";

            @shell_exec("sudo -n /usr/bin/veyon-cli networkobjects add computer {$nameArg} {$ipArg} {$mac} 'Lab Komputer' 2>/dev/null || true");
            $count++;
            $idx++;
        }

        Notification::make()
            ->title("Sinkronisasi Veyon Selesai")
            ->body("{$count} komputer lab berhasil dipetakan ke ruangan 'Lab Komputer' secara berurutan tanpa duplikasi.")
            ->success()
            ->send();
    }

    public function wakeComputer(string $mac): void
    {
        if (!empty($mac) && $mac !== '-' && $mac !== '00:00:00:00:00:00') {
            $broadcast = escapeshellarg(LabOverview::detectNetwork()['broadcast']);
            $macArg = escapeshellarg($mac);
            @shell_exec("wakeonlan -i {$broadcast} {$macArg} 2>/dev/null");
            Notification::make()
                ->title("Sinyal Wake-on-LAN Terkirim")
                ->body("Target MAC: {$mac}")
                ->success()
                ->send();
        } else {
            Notification::make()
                ->title("MAC Address Tidak Tersedia")
                ->body("Komputer ini tidak memiliki MAC address yang valid untuk Wake-on-LAN.")
                ->warning()
                ->send();
        }
    }

    public function removeComputer(string $name): void
    {
        $nameArg = escapeshellarg($name);
        @shell_exec("sudo -n /usr/bin/veyon-cli networkobjects remove {$nameArg} 2>/dev/null || true");
        Notification::make()
            ->title("Komputer Dihapus")
            ->body("{$name} telah dihapus dari direktori Veyon.")
            ->warning()
            ->send();
    }

    public function testConnection(string $host): void
    {
        $isOnline = false;
        if (!empty($host)) {
            $fp = @fsockopen($host, 11100, $errno, $errstr, 0.4);
            if ($fp) {
                $isOnline = true;
                fclose($fp);
            }
        }

        if ($isOnline) {
            Notification::make()
                ->title("Koneksi Veyon Aktif")
                ->body("PC di IP {$host} merespons dengan baik pada port 11100.")
                ->success()
                ->send();
        } else {
            Notification::make()
                ->title("Veyon Belum Merespons")
                ->body("Port 11100 pada IP {$host} belum terbuka atau komputer sedang mati.")
                ->danger()
                ->send();
        }
    }
}
