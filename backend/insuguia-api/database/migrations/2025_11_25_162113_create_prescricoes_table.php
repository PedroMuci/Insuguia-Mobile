<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('prescricoes', function (Blueprint $table) {
            $table->id();
            
            $table->foreignId('paciente_id')
                  ->unique()
                  ->constrained('pacientes')
                  ->onDelete('cascade');
                  
            $table->foreignId('medico_id')
                  ->constrained('users')
                  ->onDelete('cascade');
            
            $table->enum('status', ['ativo', 'inativo'])->default('inativo');
            
            $table->float('tdd_calculado')->nullable();
            $table->enum('perfil_sensibilidade', ['sensivel', 'usual', 'resistente'])->nullable();
            $table->float('dose_basal')->nullable();
            $table->float('dose_prandial')->nullable();
            $table->float('fator_correcao')->nullable();
            $table->string('dispositivo')->nullable();
            $table->string('dieta_tipo')->nullable();
            $table->text('observacoes')->nullable();
            
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('prescricoes');
    }
};