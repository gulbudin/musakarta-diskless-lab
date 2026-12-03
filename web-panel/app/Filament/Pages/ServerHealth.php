<?php

namespace App\Filament\Pages;

use Filament\Notifications\Notification;
use Filament\Pages\Page;
use BackedEnum;
use UnitEnum;

class ServerHealth extends Page
{
    protected static string | BackedEnum | null $navigationIcon = 'heroicon-o-server-stack';
    protected static string | UnitEnum | null $navigationGroup = 'Sistem & Server';
    protected static ?string $navigationLabel = 'Status Server LTSP';
    protected static ?int $navigationSort = 5;
    protected static ?string $title = 'Status Kesehatan & Layanan Server LTSP';
    protected string $view = 'filament.pages.server-health';

    protected function getViewData(): array
    {
        return [
            'info' => $this->getServerInfo(),
        ];
    }

    public function getServerInfo(): array
    {
        $net = LabOverview::detectNetwork();
        $df = @shell_exec("df -h / | tail -n 1") ?? '';
        $free = @shell_exec("free -h | grep Mem:") ?? '';
        $freeMb = @shell_exec("free -m | grep Mem:") ?? '';
        $uptime = @shell_exec("uptime -p 2>/dev/null || uptime") ?? '';
        $cpuModel = trim((string) @shell_exec("awk -F: '/model name/ {gsub(/^[ \t]+/, \"\", \$2); print \$2; exit}' /proc/cpuinfo 2>/dev/null"));
        $cpuCores = trim((string) @shell_exec("nproc 2>/dev/null")) ?: '4';
        $phpVer = PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION;

        $dfParts = preg_split('/\s+/', trim($df));
        $freeParts = preg_split('/\s+/', trim($free));
        $freeMbParts = preg_split('/\s+/', trim($freeMb));

        $diskPercentStr = $dfParts[4] ?? '0%';
        $diskPercentInt = (int) rtrim($diskPercentStr, '%');

        $ramTotalMb = max(1, (int) ($freeMbParts[1] ?? 1));
        $ramUsedMb = (int) ($freeMbParts[2] ?? 0);
        $ramPercentInt = min(100, (int) round(($ramUsedMb / $ramTotalMb) * 100));

        $services = [
            'NFS Server' => $this->isServiceRunning('nfs-server') || $this->isServiceRunning('nfs-kernel-server'),
            'DNS / DHCP (Dnsmasq)' => $this->isServiceRunning('dnsmasq'),
            'TFTP Boot (ltsp.img)' => file_exists('/srv/tftp/ltsp/ltsp.img'),
            'Web Server (Nginx)' => $this->isServiceRunning('nginx'),
            "PHP-FPM ({$phpVer})" => $this->isServiceRunning("php{$phpVer}-fpm") || $this->isServiceRunning('php8.3-fpm'),
        ];

        return [
            'serverIp' => $net['serverIp'],
            'hostname' => gethostname() ?: 'server-lab',
            'cpuModel' => $cpuModel ?: 'Linux Server CPU',
            'cpuCores' => $cpuCores,
            'uptime' => trim($uptime),
            'diskTotal' => $dfParts[1] ?? '-',
            'diskUsed' => $dfParts[2] ?? '-',
            'diskFree' => $dfParts[3] ?? '-',
            'diskPercent' => $diskPercentStr,
            'diskPercentInt' => $diskPercentInt,
            'ramTotal' => $freeParts[1] ?? '-',
            'ramUsed' => $freeParts[2] ?? '-',
            'ramFree' => $freeParts[6] ?? '-',
            'ramPercentInt' => $ramPercentInt,
            'services' => $services,
            'imageSize' => trim((string) @shell_exec("ls -lh /srv/ltsp/images/lab-master-apps.img 2>/dev/null | awk '{print \$5}'")) ?: 'Belum ada',
            'initrdMtime' => trim((string) @shell_exec("date -r /srv/tftp/ltsp/ltsp.img '+%d %b %Y, %H:%M:%S' 2>/dev/null")) ?: 'Belum ada',
        ];
    }

    private function isServiceRunning(string $service): bool
    {
        $status = @shell_exec("systemctl is-active {$service} 2>/dev/null");
        return trim((string) $status) === 'active';
    }

    public function rebuildInitrd(): void
    {
        @shell_exec("cd /root && ltsp initrd 2>/dev/null");
        Notification::make()
            ->title('LTSP Initrd Berhasil Dibangun Ulang')
            ->body('File boot /srv/tftp/ltsp/ltsp.img telah diperbarui.')
            ->success()
            ->send();
    }
}
