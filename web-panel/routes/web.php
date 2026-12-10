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
