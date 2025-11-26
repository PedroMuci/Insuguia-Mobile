<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Prescricao extends Model
{
    use HasFactory;

    protected $table = 'prescricoes';

    protected $fillable = [
        'paciente_id',
        'medico_id',
        'status',
        'tdd_calculado',
        'perfil_sensibilidade',
        'dose_basal',
        'dose_prandial',
        'fator_correcao',
        'dispositivo',
        'dieta_tipo',
        'observacoes',
    ];

    public function paciente()
    {
        return $this->belongsTo(Paciente::class);
    }

    public function medico()
    {
        return $this->belongsTo(User::class, 'medico_id');
    }
}