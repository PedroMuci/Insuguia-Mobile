<?php

namespace App\Http\Controllers;

use App\Models\Paciente;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class PacienteController extends Controller
{
    public function index()
    {
        $pacientes = Paciente::with('user')->get()->map(function ($paciente) {
            return [
                'id' => $paciente->id,
                'user_id' => $paciente->user_id,
                'nome' => $paciente->user->nome ?? 'Sem nome',
                'email' => $paciente->user->email ?? '',
                'sexo' => $paciente->user->sexo ?? '',
                'idade' => $paciente->user->idade ?? '',
                'peso' => $paciente->peso,
                'altura' => $paciente->altura,
                'creatinina' => $paciente->creatinina,
                'local_internacao' => $paciente->local_internacao,
                'uso_corticoide' => $paciente->uso_corticoide,
                'dispositivo' => $paciente->dispositivo,
                'created_by' => $paciente->created_by,
                'created_at' => $paciente->created_at,
                'updated_at' => $paciente->updated_at,
            ];
        });

        return response()->json($pacientes);
    }

    public function store(Request $request)
    {
        if ($request->user()->tipo !== 'medico') {
            return response()->json(['error' => 'Acesso negado'], 403);
        }

        $isModoB = $request->has('user_id') && $request->user_id !== null;

        if ($isModoB) {
            $validator = Validator::make($request->all(), [
                'user_id' => 'required|exists:users,id',
                'peso' => 'nullable|numeric',
                'altura' => 'nullable|numeric',
                'creatinina' => 'nullable|numeric',
                'local_internacao' => 'nullable|string',
                'uso_corticoide' => 'boolean',
                'dispositivo' => 'nullable|string',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            $user = User::find($request->user_id);

            if ($user->tipo !== 'paciente') {
                return response()->json([
                    'error' => 'Somente usuários do tipo paciente podem ser vinculados.'
                ], 400);
            }

            if ($user->status !== 'ativo') {
                $user->status = 'ativo';
                $user->save();
            }

            $paciente = Paciente::updateOrCreate(
                ['user_id' => $user->id],
                [
                    'peso' => $request->peso,
                    'altura' => $request->altura,
                    'creatinina' => $request->creatinina,
                    'local_internacao' => $request->local_internacao,
                    'uso_corticoide' => $request->uso_corticoide ?? false,
                    'dispositivo' => $request->dispositivo,
                    'created_by' => $request->user()->id,
                ]
            );

            return response()->json([
                'success' => true,
                'message' => 'Paciente vinculado com sucesso.',
                'user' => $user,
                'paciente' => $paciente,
            ], 201);
        }

        $validator = Validator::make($request->all(), [
            'nome' => 'required|string',
            'sexo' => 'required|string',
            'idade' => 'required|integer',
            'email' => 'required|email', 
            'peso' => 'nullable|numeric',
            'altura' => 'nullable|numeric',
            'creatinina' => 'nullable|numeric',
            'local_internacao' => 'nullable|string',
            'uso_corticoide' => 'boolean',
            'dispositivo' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = User::where('email', $request->email)->first();

        if ($user) {
            $user->update([
                'nome' => $request->nome,
                'sexo' => $request->sexo,
                'idade' => $request->idade,
                'tipo' => 'paciente',
                'status' => 'ativo',  
            ]);

            $message = 'Paciente atualizado com sucesso (conta existente).';
        } else {
            $user = User::create([
                'nome' => $request->nome,
                'email' => $request->email,
                'password' => Hash::make('123456'),
                'tipo' => 'paciente',
                'status' => 'ativo',
                'sexo' => $request->sexo,
                'idade' => $request->idade,
            ]);

            $message = 'Paciente criado com sucesso (nova conta).';
        }

        $paciente = Paciente::updateOrCreate(
            ['user_id' => $user->id],
            [
                'peso' => $request->peso,
                'altura' => $request->altura,
                'creatinina' => $request->creatinina,
                'local_internacao' => $request->local_internacao,
                'uso_corticoide' => $request->uso_corticoide ?? false,
                'dispositivo' => $request->dispositivo,
                'created_by' => $request->user()->id,
            ]
        );

        return response()->json([
            'success' => true,
            'message' => $message,
            'user' => $user,
            'paciente' => $paciente,
        ], 201);
    }

    public function show(Paciente $paciente)
    {
        $pacienteComUser = [
            'id' => $paciente->id,
            'user_id' => $paciente->user_id,
            'nome' => $paciente->user->nome ?? 'Sem nome',
            'email' => $paciente->user->email ?? '',
            'sexo' => $paciente->user->sexo ?? '',
            'idade' => $paciente->user->idade ?? '',
            'peso' => $paciente->peso,
            'altura' => $paciente->altura,
            'creatinina' => $paciente->creatinina,
            'local_internacao' => $paciente->local_internacao,
            'uso_corticoide' => $paciente->uso_corticoide,
            'dispositivo' => $paciente->dispositivo,
            'created_by' => $paciente->created_by,
            'created_at' => $paciente->created_at,
            'updated_at' => $paciente->updated_at,
        ];

        return response()->json($pacienteComUser);
    }

    public function update(Request $request, Paciente $paciente)
    {
        if ($request->user()->tipo !== 'medico') {
            return response()->json(['error' => 'Acesso negado'], 403);
        }

        $validator = Validator::make($request->all(), [
            'peso' => 'nullable|numeric',
            'altura' => 'nullable|numeric',
            'creatinina' => 'nullable|numeric',
            'local_internacao' => 'nullable|string',
            'uso_corticoide' => 'boolean',
            'dispositivo' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $paciente->update($request->only([
            'peso', 'altura', 'creatinina', 'local_internacao', 'uso_corticoide', 'dispositivo'
        ]));

        return response()->json([
            'success' => true,
            'paciente' => $paciente
        ]);
    }

    public function destroy(Paciente $paciente)
    {
        $paciente->delete();

        return response()->json(['message' => 'Paciente removido']);
    }
}