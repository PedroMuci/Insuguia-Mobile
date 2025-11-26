<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Paciente extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'peso',
        'altura',
        'creatinina',
        'local_internacao',
        'uso_corticoide',
        'dispositivo',
        'created_by',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function medicoCriador()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function prescricao()
    {
        return $this->hasOne(Prescricao::class);
    }
}