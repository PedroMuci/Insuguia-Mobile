<?php

namespace App\Http\Controllers;

use App\Models\Prescricao;
use App\Models\Paciente;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class PrescricaoController extends Controller
{
    public function index()
    {
        $prescricoes = Prescricao::with(['paciente.user', 'medico'])
            ->where('status', 'ativo')
            ->get()
            ->map(function ($prescricao) {
                return [
                    'id' => $prescricao->id,
                    'paciente_id' => $prescricao->paciente_id,
                    'paciente_nome' => $prescricao->paciente->user->nome ?? 'Sem nome',
                    'medico_nome' => $prescricao->medico->nome ?? 'Médico não encontrado',
                    'status' => $prescricao->status,
                    'tdd_calculado' => $prescricao->tdd_calculado,
                    'perfil_sensibilidade' => $prescricao->perfil_sensibilidade,
                    'dose_basal' => $prescricao->dose_basal,
                    'dose_prandial' => $prescricao->dose_prandial,
                    'fator_correcao' => $prescricao->fator_correcao,
                    'dispositivo' => $prescricao->dispositivo,
                    'dieta_tipo' => $prescricao->dieta_tipo,
                    'observacoes' => $prescricao->observacoes,
                    'created_at' => $prescricao->created_at,
                    'updated_at' => $prescricao->updated_at,
                ];
            });

        return response()->json($prescricoes);
    }

    public function show(Paciente $paciente)
    {
        $prescricao = $paciente->prescricao;

        if (!$prescricao) {
            return response()->json([
                'message' => 'Paciente não possui prescrição cadastrada',
                'status' => 'inativo'
            ], 404);
        }

        $prescricaoCompleta = [
            'id' => $prescricao->id,
            'paciente_id' => $prescricao->paciente_id,
            'paciente_nome' => $paciente->user->nome ?? 'Sem nome',
            'medico_nome' => $prescricao->medico->nome ?? 'Médico não encontrado',
            'status' => $prescricao->status,
            'tdd_calculado' => $prescricao->tdd_calculado,
            'perfil_sensibilidade' => $prescricao->perfil_sensibilidade,
            'dose_basal' => $prescricao->dose_basal,
            'dose_prandial' => $prescricao->dose_prandial,
            'fator_correcao' => $prescricao->fator_correcao,
            'dispositivo' => $prescricao->dispositivo,
            'dieta_tipo' => $prescricao->dieta_tipo,
            'observacoes' => $prescricao->observacoes,
            'created_at' => $prescricao->created_at,
            'updated_at' => $prescricao->updated_at,
        ];

        return response()->json($prescricaoCompleta);
    }

    public function calcular(Request $request, Paciente $paciente)
    {
        if ($request->user()->tipo !== 'medico') {
            return response()->json(['error' => 'Acesso negado. Apenas médicos podem calcular prescrições.'], 403);
        }

        $validator = Validator::make($request->all(), [
            'perfil_sensibilidade' => 'required|in:sensivel,usual,resistente',
            'dieta_tipo' => 'required|in:oral_boa,oral_ma,enteral,npo',
            'dispositivo' => 'required|in:1_unidade,2_unidades',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $prescricao = $paciente->prescricao ?? Prescricao::create([
            'paciente_id' => $paciente->id,
            'medico_id' => $request->user()->id,
            'status' => 'inativo'
        ]);

        $peso = $paciente->peso;
        $altura = $paciente->altura;
        $imc = $peso / (($altura / 100) * ($altura / 100));
        $usaCorticoide = $paciente->uso_corticoide;

        $fatoresSensibilidade = [
            'sensivel' => 0.25,
            'usual' => 0.45,
            'resistente' => 0.70
        ];

        $fatoresCorrecao = [
            'sensivel' => 80,
            'usual' => 40,
            'resistente' => 20
        ];

        $tdd = $peso * $fatoresSensibilidade[$request->perfil_sensibilidade];

        $distribuicoes = [
            'oral_boa' => ['basal' => 0.5, 'prandial' => 0.5],
            'oral_ma' => ['basal' => 0.6, 'prandial' => 0.4],
            'enteral' => ['basal' => 0.75, 'prandial' => 0],
            'npo' => ['basal' => 0.75, 'prandial' => 0],
        ];

        $distribuicao = $distribuicoes[$request->dieta_tipo];
        $doseBasal = $tdd * $distribuicao['basal'];
        $dosePrandial = $tdd * $distribuicao['prandial'];

        // 3. Arredondamento por dispositivo
        $arredondarDose = function($dose, $dispositivo) {
            if ($dispositivo === '2_unidades') {
                return round($dose / 2) * 2; 
            }
            return round($dose); 
        };

        $doseBasalArredondada = $arredondarDose($doseBasal, $request->dispositivo);
        $dosePrandialArredondada = $arredondarDose($dosePrandial, $request->dispositivo);

        $prescricao->update([
            'medico_id' => $request->user()->id,
            'status' => 'ativo',
            'tdd_calculado' => $tdd,
            'perfil_sensibilidade' => $request->perfil_sensibilidade,
            'dose_basal' => $doseBasalArredondada,
            'dose_prandial' => $dosePrandialArredondada,
            'fator_correcao' => $fatoresCorrecao[$request->perfil_sensibilidade],
            'dispositivo' => $request->dispositivo,
            'dieta_tipo' => $request->dieta_tipo,
            'observacoes' => "IMC: " . round($imc, 1) . " | Corticoides: " . ($usaCorticoide ? 'Sim' : 'Não'),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Prescrição calculada e ativada com sucesso!',
            'prescricao' => $prescricao->load(['paciente.user', 'medico'])
        ], 200);
    }

    public function destroy(Prescricao $prescricao)
    {
        if (request()->user()->tipo !== 'medico') {
            return response()->json(['error' => 'Acesso negado'], 403);
        }

        $prescricao->update([
            'tdd_calculado' => null,
            'perfil_sensibilidade' => null,
            'dose_basal' => null,
            'dose_prandial' => null,
            'fator_correcao' => null,
            'dispositivo' => null,
            'dieta_tipo' => null,
            'observacoes' => null,
            'status' => 'inativo'
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Prescrição resetada para estado inicial.'
        ]);
    }

    public function minhasPrescricoes(Request $request)
    {
        if ($request->user()->tipo === 'paciente') {
            $paciente = $request->user()->paciente;
            
            if (!$paciente) {
                return response()->json([], 200);
            }

            $prescricao = $paciente->prescricao;

            if (!$prescricao || $prescricao->status !== 'ativo') {
                return response()->json([], 200);
            }

            return response()->json([$this->formatarPrescricao($prescricao)]);
        }

        return response()->json([]);
    }

    private function formatarPrescricao($prescricao)
    {
        return [
            'id' => $prescricao->id,
            'paciente_id' => $prescricao->paciente_id,
            'paciente_nome' => $prescricao->paciente->user->nome ?? 'Sem nome',
            'medico_nome' => $prescricao->medico->nome ?? 'Médico não encontrado',
            'status' => $prescricao->status,
            'tdd_calculado' => $prescricao->tdd_calculado,
            'perfil_sensibilidade' => $prescricao->perfil_sensibilidade,
            'dose_basal' => $prescricao->dose_basal,
            'dose_prandial' => $prescricao->dose_prandial,
            'fator_correcao' => $prescricao->fator_correcao,
            'dispositivo' => $prescricao->dispositivo,
            'dieta_tipo' => $prescricao->dieta_tipo,
            'observacoes' => $prescricao->observacoes,
            'created_at' => $prescricao->created_at,
            'updated_at' => $prescricao->updated_at,
        ];
    }
}