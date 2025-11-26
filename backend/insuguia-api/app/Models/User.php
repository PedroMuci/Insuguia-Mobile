<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'nome',
        'email',
        'password',
        'tipo',
        'status',
        'sexo',
        'idade',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    public function paciente()
    {
        return $this->hasOne(Paciente::class, 'user_id');
    }

    public function prescricoesCriadas()
    {
        return $this->hasMany(Prescricao::class, 'medico_id');
    }
}