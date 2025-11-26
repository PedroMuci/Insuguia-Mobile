<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class UserController extends Controller
{
    public function searchByName(Request $request)
    {
        try {
            $name = trim($request->query('name', ''));

            if ($name === '') {
                return response()->json([], 200);
            }

            $users = User::where('tipo', 'paciente')
                ->where('nome', 'LIKE', '%' . $name . '%')
                ->select('id', 'nome', 'email', 'sexo', 'idade', 'status')
                ->orderBy('nome')
                ->limit(20)
                ->get();

            return response()->json($users, 200);

        } catch (\Throwable $e) {
            Log::error('Erro em searchByName: ' . $e->getMessage());
            return response()->json([
                'error' => 'Erro interno ao buscar usuários.'
            ], 500);
        }
    }
}
