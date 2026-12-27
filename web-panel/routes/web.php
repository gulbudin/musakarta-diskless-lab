<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\ClientScreenController;
use App\Models\User;

Route::get('/', function () {
    return redirect('/admin');
});

// Strict localhost-only auto-login for the server's Desktop shortcut (blocked for all LAN/remote IPs)
Route::get('/admin/local-autologin', function (Request $request) {
    $remoteAddr = $_SERVER['REMOTE_ADDR'] ?? '';
    if (!in_array($remoteAddr, ['127.0.0.1', '::1'], true)) {
        abort(403, 'Auto-login hanya diizinkan dari desktop server lokal.');
    }

    $user = User::where('email', 'admin@smpmusakarta.sch.id')->first()
        ?? User::where('email', 'admin@musakarta.sch.id')->first()
        ?? User::first();

    if (!$user) {
        return redirect('/admin/login');
    }

    Auth::login($user, true);
    $request->session()->regenerate();

    return redirect('/admin');
});

Route::get('/client-screen/{ip}', [ClientScreenController::class, 'getScreen']);

// Dynamic per-MAC iSCSI slot allocator for Windows 10 ANBK Diskless (slots 01..30)
Route::get('/anbk/slot.ipxe', function (Request $request) {
    $mac = strtolower(preg_replace('/[^a-f0-9:-]/i', '', (string) $request->query('mac', '')));
    $reqHost = $request->getHost();
    if (filter_var($reqHost, FILTER_VALIDATE_IP, FILTER_FLAG_IPV4) && $reqHost !== '127.0.0.1') {
        $serverIp = $reqHost;
    } else {
        $net = \App\Filament\Pages\LabOverview::detectNetwork();
        $serverIp = $net['serverIp'];
    }
    $iqnPrefix = 'iqn.2026-12.id.sch.smpmusakarta';
    $maxSlots = 30;

    $mapFile = storage_path('app/anbk_iscsi_slots.json');
    $map = [];
    if (file_exists($mapFile)) {
        $map = json_decode((string) @file_get_contents($mapFile), true) ?: [];
    }

    $slotNum = 1;
    if ($mac !== '') {
        if (isset($map[$mac])) {
            $slotNum = (int) $map[$mac];
        } else {
            $used = array_values($map);
            for ($i = 1; $i <= $maxSlots; $i++) {
                if (!in_array($i, $used, true)) {
                    $slotNum = $i;
                    break;
                }
            }
            $map[$mac] = $slotNum;
            @file_put_contents($mapFile, json_encode($map, JSON_PRETTY_PRINT), LOCK_EX);
        }
    }

    $slotStr = sprintf('%02d', $slotNum);
    $iqn = "{$iqnPrefix}:anbk-pc-{$slotStr}";

    // Auto-reset this client's ephemeral dm-snapshot on every PXE boot (true DeepFreeze/diskless clean start!)
    if ($mac !== '' && $request->query('noreset') !== '1') {
        $lockFile = storage_path("app/anbk-slot-{$slotStr}.lock");
        @shell_exec('/usr/bin/flock -w 10 ' . escapeshellarg($lockFile) . ' sudo -n /usr/local/bin/musakarta-anbk-iscsi reset ' . escapeshellarg($slotStr) . ' >/dev/null 2>&1');
    }

    $script = implode("\n", [
        '#!ipxe',
        "echo =======================================================",
        "echo   MUSAKARTA WINDOWS 10 ANBK - SLOT #{$slotStr} (AUTO-RESET)",
        "echo   Target: {$iqn}",
        "echo =======================================================",
        'set keep-san 1',
        ":retry_san",
        "sanboot iscsi:{$serverIp}:::0:{$iqn} || goto wait_san",
        ":wait_san",
        "echo Gagal konek iSCSI slot {$slotStr}, mencoba ulang dalam 3 detik...",
        "sleep 3",
        "goto retry_san",
        "",
    ]);

    return response($script, 200, ['Content-Type' => 'text/plain; charset=utf-8']);
});
