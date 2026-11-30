<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Response;

class ClientScreenController extends Controller
{
    public function getScreen($ip)
    {
        if (!filter_var($ip, FILTER_VALIDATE_IP, FILTER_FLAG_IPV4)) {
            abort(400, 'Invalid IP');
        }

        try {
            $resp = Http::timeout(1.5)->get("http://{$ip}:9898/screenshot");
            if ($resp->successful() && strlen($resp->body()) > 200) {
                return Response::make($resp->body(), 200, [
                    'Content-Type' => 'image/png',
                    'Cache-Control' => 'no-cache, no-store, must-revalidate',
                ]);
            }
        } catch (\Exception $e) {
            // Fallback placeholder
        }

        $svg = '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="360" viewBox="0 0 640 360">
            <rect width="640" height="360" fill="#0f172a"/>
            <rect width="640" height="48" fill="#1e293b"/>
            <text x="24" y="30" fill="#f8fafc" font-family="system-ui, sans-serif" font-size="14" font-weight="600">SMP MUHAMMADIYAH 1 JAKARTA - DISKLESS CLIENT</text>
            <circle cx="320" cy="160" r="32" fill="#334155"/>
            <polygon points="314,148 332,160 314,172" fill="#94a3b8"/>
            <text x="320" y="225" text-anchor="middle" fill="#e2e8f0" font-family="system-ui, sans-serif" font-size="16" font-weight="bold">Live Preview Tidak Tersedia</text>
            <text x="320" y="250" text-anchor="middle" fill="#64748b" font-family="system-ui, sans-serif" font-size="13">PC Klien (' . htmlspecialchars($ip) . ') sedang boot atau idle</text>
        </svg>';

        return Response::make($svg, 200, [
            'Content-Type' => 'image/svg+xml',
            'Cache-Control' => 'no-cache, no-store',
        ]);
    }
}
