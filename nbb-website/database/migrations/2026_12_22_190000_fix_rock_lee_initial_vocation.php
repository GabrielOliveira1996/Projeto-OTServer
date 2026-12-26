<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::table('players')
            ->where('name', 'Rock Balboa')
            ->where('level', '<=', 1)
            ->update([
                'vocation' => 49,
                'sex' => 1,
                'looktype' => 373,
                'lookhead' => 0,
                'lookbody' => 0,
                'looklegs' => 0,
                'lookfeet' => 0,
                'lookaddons' => 0,
            ]);
    }

    public function down(): void
    {
        DB::table('players')
            ->where('name', 'Rock Balboa')
            ->where('vocation', 49)
            ->update([
                'vocation' => 43,
                'sex' => 0,
                'looktype' => 1,
            ]);
    }
};
