<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\ClientScreenController;

Route::get('/', function () {
    return redirect('/admin');
});

Route::get('/client-screen/{ip}', [ClientScreenController::class, 'getScreen']);
