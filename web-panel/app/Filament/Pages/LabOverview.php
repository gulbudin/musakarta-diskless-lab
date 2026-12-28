<?php

namespace App\Filament\Pages;

use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Pages\Dashboard;
use Illuminate\Http\Client\Pool;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use BackedEnum;
use UnitEnum;

class LabOverview extends Dashboard
{
    protected static string | UnitEnum | null $navigationGroup = 'Pemantauan';
    protected static string | BackedEnum | null $navigationIcon = 'heroicon-o-home';
    protected static ?string $navigationLabel = 'Dashboard Lab';
    protected static ?int $navigationSort = 1;

    protected string $view = 'filament.pages.lab-overview';

    public function getTitle(): string
    {
        return 'Kontrol & Monitoring Lab Diskless';
    }

    public static function getNavigationLabel(): string
    {
        return 'Dashboard Lab';
    }

    public static function detectNetwork(): array
    {
        return Cache::remember('lab_network_info', 60, function () {
            $serverIp = '';
            // Prefer dedicated lab interface configured in dnsmasq (critical for 2-NIC servers/VMs)
            $labIface = trim((string) @shell_exec("grep -hE '^interface=' /etc/dnsmasq.d/*.conf 2>/dev/null | head -n1 | cut -d= -f2"));
            if ($labIface !== '' && preg_match('/^[a-zA-Z0-9._-]+$/', $labIface)) {
                $ifaceIp = trim((string) @shell_exec("ip -4 addr show dev " . escapeshellarg($labIface) . " 2>/dev/null | awk '/inet / {sub(/\\/.*/, \"\", \$2); print \$2; exit}'"));
                if (filter_var($ifaceIp, FILTER_VALIDATE_IP)) {
                    $serverIp = $ifaceIp;
                }
            }
            if ($serverIp === '') {
                $serverIp = trim((string) @shell_exec("ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if(\$i==\"src\") print \$(i+1)}' | head -n1"));
            }
            if (empty($serverIp) || !filter_var($serverIp, FILTER_VALIDATE_IP)) {
                $serverIp = trim((string) @shell_exec("hostname -I 2>/dev/null | awk '{print \$1}'"));
            }
            if (empty($serverIp) || !filter_var($serverIp, FILTER_VALIDATE_IP)) {
                $serverIp = '192.168.20.186';
            }

            $gatewayIp = trim((string) @shell_exec("ip -4 route 2>/dev/null | awk '/default/ {print \$3; exit}'"));
            $parts = explode('.', $serverIp);
            $prefix = count($parts) === 4 ? "{$parts[0]}.{$parts[1]}.{$parts[2]}." : '192.168.20.';
            $broadcast = rtrim($prefix, '.') . '.255';

            if (empty($gatewayIp)) {
                $gatewayIp = rtrim($prefix, '.') . '.1';
            }

            return [
                'serverIp' => $serverIp,
                'gatewayIp' => $gatewayIp,
                'prefix' => $prefix,
                'broadcast' => $broadcast,
            ];
        });
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('wakeAll')
                ->label('Nyalakan Semua PC (WOL)')
                ->icon('heroicon-o-bolt')
                ->color('info')
                ->action(fn () => $this->wakeAll()),

            Action::make('lockAll')
                ->label('Kunci Semua Layar')
                ->icon('heroicon-o-lock-closed')
                ->color('warning')
                ->requiresConfirmation()
                ->modalHeading('Kunci Seluruh Layar PC Klien?')
                ->modalDescription('Layar seluruh PC siswa yang sedang aktif akan dikunci dengan tampilan instruksi pengawas lab.')
                ->action(fn () => $this->lockAll()),

            Action::make('unlockAll')
                ->label('Buka Kunci Semua')
                ->icon('heroicon-o-lock-open')
                ->color('success')
                ->action(fn () => $this->unlockAll()),

            Action::make('openMycbtAll')
                ->label('Luncurkan MyCBT')
                ->icon('heroicon-o-academic-cap')
                ->color('primary')
                ->action(fn () => $this->openMycbtAll()),

            Action::make('openSpmbAll')
                ->label('Luncurkan SPMB')
                ->icon('heroicon-o-arrow-right-circle')
                ->color('success')
                ->action(fn () => $this->openSpmbAll()),

            Action::make('closeAll')
                ->label('Tutup ExamBro (Semua)')
                ->icon('heroicon-o-x-circle')
                ->color('gray')
                ->action(fn () => $this->closeExambroAll()),

            Action::make('shutdownAll')
                ->label('Matikan Semua PC')
                ->icon('heroicon-o-power')
                ->color('danger')
                ->requiresConfirmation()
                ->modalHeading('Matikan Seluruh PC Klien Lab?')
                ->modalDescription('Perintah shutdown akan dikirim ke seluruh PC siswa yang sedang menyala.')
                ->action(fn () => $this->shutdownAll()),
        ];
    }

    public function getClients(bool $fresh = false): array
    {
        if ($fresh) {
            Cache::forget('lab_clients_snapshot');
        }

        return Cache::remember('lab_clients_snapshot', 3, function () {
            $net = self::detectNetwork();
            $serverIp = $net['serverIp'];
            $gatewayIp = $net['gatewayIp'];
            $prefix = $net['prefix'];
            $broadcast = $net['broadcast'];

            $ips = [];

            // 1. Check NFS mounts from rmtab (fast local file read)
            if (file_exists('/var/lib/nfs/rmtab')) {
                $rmtab = file('/var/lib/nfs/rmtab', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
                foreach ($rmtab as $line) {
                    if (preg_match('/^(\d+\.\d+\.\d+\.\d+):/', trim($line), $m)) {
                        $ip = $m[1];
                        if ($ip !== $serverIp && $ip !== $gatewayIp && $ip !== $broadcast) {
                            $ips[$ip] = 'DISKLESS';
                        }
                    }
                }
            }

            // 2. Fallback to showmount only if rmtab yielded nothing
            if (empty($ips)) {
                $showmount = @shell_exec('showmount -a 2>/dev/null');
                if ($showmount) {
                    foreach (explode("\n", $showmount) as $line) {
                        if (preg_match('/(\d+\.\d+\.\d+\.\d+):/', $line, $m)) {
                            $ip = $m[1];
                            if ($ip !== $serverIp && $ip !== $gatewayIp && $ip !== $broadcast) {
                                $ips[$ip] = 'DISKLESS';
                            }
                        }
                    }
                }
            }

            // 3. Match MAC from ARP table & discover lab clients in same subnet
            $arpMacs = [];
            if (file_exists('/proc/net/arp')) {
                $lines = file('/proc/net/arp', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
                foreach (array_slice($lines, 1) as $line) {
                    $parts = preg_split('/\s+/', trim($line));
                    if (isset($parts[0], $parts[3]) && $parts[3] !== '00:00:00:00:00:00') {
                        $arpMacs[$parts[0]] = strtoupper($parts[3]);
                    }
                }
            }

            foreach ($arpMacs as $ip => $mac) {
                if (str_starts_with($ip, $prefix) &&
                    $ip !== $gatewayIp &&
                    $ip !== $serverIp &&
                    $ip !== $broadcast) {
                    if (!isset($ips[$ip]) || $ips[$ip] === 'DISKLESS') {
                        $ips[$ip] = $mac;
                    }
                }
            }

            uksort($ips, 'strnatcmp');

            // 4. Probe ALL candidate IPs concurrently in parallel (curl_multi via Http::pool)
            $responses = [];
            if (!empty($ips)) {
                $responses = Http::pool(function (Pool $pool) use ($ips) {
                    $reqs = [];
                    foreach ($ips as $ip => $_mac) {
                        $reqs[$ip] = $pool->as($ip)
                            ->connectTimeout(0.2)
                            ->timeout(0.5)
                            ->get("http://{$ip}:9898/status");
                    }
                    return $reqs;
                });
            }

            $rawClients = [];
            foreach ($ips as $ip => $fallbackMac) {
                $online = false;
                $app = 'Standby / Offline';
                $hostname = '';
                $mac = $arpMacs[$ip] ?? ($fallbackMac !== 'DISKLESS' ? $fallbackMac : '-');

                $resp = $responses[$ip] ?? null;
                if ($resp instanceof Response && $resp->successful()) {
                    $online = true;
                    $data = $resp->json();
                    $app = $data['app'] ?? 'Desktop Aktif';
                    if (!empty($data['hostname'])) {
                        $hostname = strtoupper($data['hostname']);
                    }
                }

                $rawClients[] = [
                    'name' => $hostname,
                    'ip' => $ip,
                    'mac' => $mac,
                    'online' => $online,
                    'app' => $app,
                ];
            }

            // Deduplicate by MAC address (keep online IP over stale PXE/DHCP IP for same MAC)
            $byMac = [];
            $noMac = [];
            foreach ($rawClients as $c) {
                $mac = $c['mac'];
                if ($mac !== '-' && $mac !== '00:00:00:00:00:00') {
                    if (!isset($byMac[$mac])) {
                        $byMac[$mac] = $c;
                    } elseif ($c['online'] && !$byMac[$mac]['online']) {
                        $byMac[$mac] = $c;
                    }
                } else {
                    $noMac[] = $c;
                }
            }

            $merged = array_merge(array_values($byMac), $noMac);

            // Sort: Online clients first, then numerically by IP
            usort($merged, function ($a, $b) {
                if ($a['online'] !== $b['online']) {
                    return $a['online'] ? -1 : 1;
                }
                return strnatcmp($a['ip'], $b['ip']);
            });

            // Assign sequential fallback PC names for offline clients without hostname
            $clients = [];
            $counter = 1;
            foreach ($merged as $c) {
                if (empty($c['name'])) {
                    $c['name'] = sprintf('PC-%02d', $counter);
                }
                $clients[] = $c;
                $counter++;
            }

            return $clients;
        });
    }

    protected function broadcastToOnline(string $path): int
    {
        $onlineIps = [];
        foreach ($this->getClients() as $c) {
            if (!empty($c['online']) && !empty($c['ip'])) {
                $onlineIps[] = $c['ip'];
            }
        }
        if (empty($onlineIps)) {
            return 0;
        }

        $responses = Http::pool(function (Pool $pool) use ($onlineIps, $path) {
            $reqs = [];
            foreach ($onlineIps as $ip) {
                $reqs[$ip] = $pool->as($ip)
                    ->connectTimeout(0.8)
                    ->timeout(2.5)
                    ->post("http://{$ip}:9898{$path}", ['ok' => true]);
            }
            return $reqs;
        });

        $count = 0;
        foreach ($responses as $resp) {
            if ($resp instanceof Response && $resp->successful()) {
                $count++;
            }
        }
        Cache::forget('lab_clients_snapshot');
        return $count;
    }

    public function getViewData(): array
    {
        $net = self::detectNetwork();
        $clients = $this->getClients();
        $onlineCount = collect($clients)->where('online', true)->count();
        $totalClients = count($clients);
        $offlineCount = $totalClients - $onlineCount;

        $imageFile = '/srv/ltsp/images/lab-master-apps.img';
        $imageReady = file_exists($imageFile);

        $veyonKey = file_exists('/etc/veyon/keys/public/musakarta/key') ? 'Aktif' : 'Belum Ada';
        $cpuCores = trim((string) @shell_exec('nproc 2>/dev/null')) ?: '4';
        $ramTotal = trim((string) @shell_exec("free -h 2>/dev/null | awk '/Mem:/ {print \$2}'")) ?: '8Gi';

        return [
            'clients' => $clients,
            'onlineCount' => $onlineCount,
            'offlineCount' => $offlineCount,
            'totalClients' => $totalClients,
            'totalCount' => $totalClients,
            'imageReady' => $imageReady,
            'imageStatus' => $imageReady ? 'Siap' : 'Belum Ada',
            'veyonKey' => $veyonKey,
            'serverIp' => $net['serverIp'],
            'serverSpec' => "{$cpuCores} Core · {$ramTotal} RAM",
        ];
    }

    // === MASS ACTIONS ===
    public function wakeAll(): void
    {
        $broadcast = escapeshellarg(self::detectNetwork()['broadcast']);
        $count = 0;
        foreach ($this->getClients() as $c) {
            if (!empty($c['mac']) && $c['mac'] !== '-' && $c['mac'] !== 'DISKLESS' && $c['mac'] !== '00:00:00:00:00:00') {
                $mac = escapeshellarg($c['mac']);
                @shell_exec("wakeonlan -i {$broadcast} {$mac} 2>/dev/null");
                $count++;
            }
        }
        Notification::make()
            ->title("Sinyal Wake-on-LAN Terkirim")
            ->body("Mengirim paket Magic Packet ke {$count} komputer lab.")
            ->success()
            ->send();
    }

    public function lockAll(): void
    {
        $count = $this->broadcastToOnline('/lock');
        Notification::make()
            ->title("Layar Seluruh Klien Dikunci")
            ->body("Perintah lock screen terkirim ke {$count} komputer lab aktif.")
            ->warning()
            ->send();
    }

    public function unlockAll(): void
    {
        $count = $this->broadcastToOnline('/unlock');
        Notification::make()
            ->title("Kunci Seluruh Layar Dibuka")
            ->body("Perintah unlock screen terkirim ke {$count} komputer lab.")
            ->success()
            ->send();
    }

    public function openSpmbAll(): void
    {
        $count = $this->broadcastToOnline('/open/spmb');
        Notification::make()
            ->title("SPMB CBT Diluncurkan")
            ->body("Perintah buka portal SPMB terkirim ke {$count} klien aktif.")
            ->success()
            ->send();
    }

    public function openMycbtAll(): void
    {
        $count = $this->broadcastToOnline('/open/mycbt');
        Notification::make()
            ->title("MyCBT Siswa Diluncurkan")
            ->body("Perintah buka portal MyCBT terkirim ke {$count} klien aktif.")
            ->success()
            ->send();
    }

    public function syncAnbkAll(): void
    {
        $count = $this->broadcastToOnline('/sync-anbk');
        Notification::make()
            ->title("Sync Exambrowser ANBK Terkirim")
            ->body("Perintah sinkronisasi paket ANBK dari server terkirim ke {$count} klien aktif.")
            ->info()
            ->send();
    }

    public function openAnbkAll(): void
    {
        $count = $this->broadcastToOnline('/open/anbk');
        Notification::make()
            ->title("Exambrowser ANBK Diluncurkan")
            ->body("Perintah buka Exambrowser ANBK terkirim serentak ke {$count} klien aktif.")
            ->success()
            ->send();
    }

    public function closeExambroAll(): void
    {
        $count = $this->broadcastToOnline('/close');
        Notification::make()
            ->title("ExamBrowser Ditutup")
            ->body("ExamBrowser berhasil ditutup di {$count} klien. Desktop kembali normal.")
            ->warning()
            ->send();
    }

    public function restartAll(): void
    {
        $count = $this->broadcastToOnline('/restart');
        Notification::make()
            ->title("Perintah Restart Terkirim")
            ->body("Restart terkirim ke {$count} PC klien.")
            ->danger()
            ->send();
    }

    public function shutdownAll(): void
    {
        $count = $this->broadcastToOnline('/shutdown');
        Notification::make()
            ->title("Perintah Shutdown Terkirim")
            ->body("Perintah matikan daya terkirim ke {$count} PC klien.")
            ->danger()
            ->send();
    }

    // === INDIVIDUAL ACTIONS ===
    public function wakeClient(string $mac): void
    {
        if (!empty($mac) && $mac !== '-' && $mac !== 'DISKLESS' && $mac !== '00:00:00:00:00:00') {
            $broadcast = escapeshellarg(self::detectNetwork()['broadcast']);
            $macArg = escapeshellarg($mac);
            @shell_exec("wakeonlan -i {$broadcast} {$macArg} 2>/dev/null");
            Notification::make()->title("Sinyal Wake-on-LAN Terkirim ({$mac})")->success()->send();
        } else {
            Notification::make()->title("Alamat MAC belum terdeteksi")->warning()->send();
        }
    }

    public function lockClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/lock", ['ok' => true]);
            Notification::make()->title("Layar {$ip} Berhasil Dikunci")->warning()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal mengunci {$ip}")->danger()->send();
        }
    }

    public function unlockClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/unlock", ['ok' => true]);
            Notification::make()->title("Kunci Layar {$ip} Dibuka")->success()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal membuka kunci {$ip}")->danger()->send();
        }
    }

    public function openSpmbClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/open/spmb", ['ok' => true]);
            Notification::make()->title("SPMB dibuka di {$ip}")->success()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal menghubungi {$ip}")->danger()->send();
        }
    }

    public function openMycbtClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/open/mycbt", ['ok' => true]);
            Notification::make()->title("MyCBT dibuka di {$ip}")->success()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal menghubungi {$ip}")->danger()->send();
        }
    }

    public function closeExambroClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/close", ['ok' => true]);
            Notification::make()->title("ExamBrowser ditutup di {$ip}")->warning()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal menghubungi {$ip}")->danger()->send();
        }
    }

    public function restartClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/restart", ['ok' => true]);
            Notification::make()->title("Restart dikirim ke {$ip}")->danger()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal menghubungi {$ip}")->danger()->send();
        }
    }

    public function shutdownClient(string $ip): void
    {
        try {
            Http::timeout(2.5)->post("http://{$ip}:9898/shutdown", ['ok' => true]);
            Notification::make()->title("Shutdown dikirim ke {$ip}")->danger()->send();
        } catch (\Exception $e) {
            Notification::make()->title("Gagal menghubungi {$ip}")->danger()->send();
        }
    }
}
