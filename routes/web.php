<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\UsuarioController; // [cite: 31]

Route::get('/', [UsuarioController::class, 'formulario']); // [cite: 32]
Route::post('/procesar', [UsuarioController::class, 'procesar']); // [cite: 33]
