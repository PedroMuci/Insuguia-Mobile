<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\PacienteController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\PrescricaoController;

Route::get('/hello', fn() => response()->json(['message' => 'API funcionando!']));

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware(['auth:sanctum'])->group(function () {

    Route::get('/user', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/users/search', [UserController::class, 'searchByName']);

    Route::post('/pacientes', [PacienteController::class, 'store']);
    Route::get('/pacientes', [PacienteController::class, 'index']);
    Route::get('/pacientes/{paciente}', [PacienteController::class, 'show']);
    Route::put('/pacientes/{paciente}', [PacienteController::class, 'update']);
    Route::delete('/pacientes/{paciente}', [PacienteController::class, 'destroy']);

    Route::get('/prescricoes', [PrescricaoController::class, 'index']);
    Route::get('/prescricoes/minhas', [PrescricaoController::class, 'minhasPrescricoes']);
    Route::get('/pacientes/{paciente}/prescricao', [PrescricaoController::class, 'show']);
    Route::post('/pacientes/{paciente}/calcular-prescricao', [PrescricaoController::class, 'calcular']);
    Route::delete('/prescricoes/{prescricao}', [PrescricaoController::class, 'destroy']);
});