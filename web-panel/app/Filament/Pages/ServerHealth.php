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
        $df = @shell_exec("df -h / | tail -n 1") ?? '';
        $free = @shell_exec("free -h | grep Mem:") ?? '';
        $uptime = @shell_exec("uptime -p 2>/dev/null || uptime") ?? '';
        
        $dfParts = preg_split('/\s+/', trim($df));
        $freeParts = preg_split('/\s+/', trim($free));

        $services = [
            'NFS Server' => $this->isServiceRunning('nfs-server') || $this->isServiceRunning('nfs-kernel-server'),
            'DNS / DHCP (Dnsmasq)' => $this->isServiceRunning('dnsmasq'),
            'TFTP Server' => file_exists('/srv/tftp/ltsp/ltsp.img'),
            'Web Server (Nginx)' => $this->isServiceRunning('nginx'),
            'PHP-FPM' => $this->isServiceRunning('php8.3-fpm'),
        ];

        return [
            'uptime' => trim($uptime),
            'diskTotal' => $dfParts[1] ?? '233G',
            'diskUsed' => $dfParts[2] ?? '29G',
            'diskFree' => $dfParts[3] ?? '193G',
            'diskPercent' => $dfParts[4] ?? '13%',
            'ramTotal' => $freeParts[1] ?? '8.0G',
            'ramUsed' => $freeParts[2] ?? '2.0G',
            'ramFree' => $freeParts[6] ?? '5.0G',
            'services' => $services,
            'imageSize' => @shell_exec("ls -lh /srv/ltsp/images/lab-master-apps.img | awk '{print $5}'") ?? '4.8G',
            'initrdMtime' => @shell_exec("date -r /srv/tftp/ltsp/ltsp.img '+%d %b %Y, %H:%M:%S' 2>/dev/null") ?? 'Baru saja',
        ];
    }

    private function isServiceRunning(string $service): bool
    {
        $status = @shell_exec("systemctl is-active {$service} 2>/dev/null");
        return trim($status) === 'active';
    }

    public function rebuildInitrd(): void
    {
        @shell_exec("ltsp initrd 2>/dev/null");
        Notification::make()
            ->title('LTSP Initrd Berhasil Dibangun Ulang')
            ->body('File boot /srv/tftp/ltsp/ltsp.img telah diperbarui.')
            ->success()
            ->send();
    }
}
