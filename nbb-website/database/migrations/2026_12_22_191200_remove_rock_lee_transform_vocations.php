<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $players = DB::table('players')
            ->whereIn('vocation', [53, 54, 55])
            ->get();

        foreach ($players as $player) {
            if ($player->level >= 250) {
                $vocation = 52;
            } elseif ($player->level >= 180) {
                $vocation = 51;
            } elseif ($player->level >= 90) {
                $vocation = 50;
            } else {
                $vocation = 49;
            }

            DB::table('players')
                ->where('id', $player->id)
                ->update([
                    'vocation' => $vocation,
                    'looktype' => in_array($vocation, [50, 51, 52], true) ? 374 : 373,
                ]);
        }
    }

    public function down(): void
    {
        // The removed Rock Lee transform vocations cannot be restored safely.
    }
};
