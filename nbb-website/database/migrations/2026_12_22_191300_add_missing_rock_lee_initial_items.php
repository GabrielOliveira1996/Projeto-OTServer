<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $players = DB::table('players')->where('vocation', 49)->get();

        foreach ($players as $player) {
            DB::table('player_storage')->updateOrInsert(
                ['player_id' => $player->id, 'key' => 30001],
                ['value' => '1']
            );

            $equipment = [
                [2459, 101],
                [2483, 102],
                [2470, 103],
                [2445, 104],
                [3982, 105],
            ];

            foreach ($equipment as [$itemType, $sid]) {
                if (!DB::table('player_items')
                    ->where('player_id', $player->id)
                    ->where('itemtype', $itemType)
                    ->exists()) {
                    DB::table('player_items')->insert([
                        'player_id' => $player->id,
                        'pid' => 10,
                        'sid' => $sid,
                        'itemtype' => $itemType,
                        'count' => 1,
                        'attributes' => '',
                    ]);
                }
            }

            $bag = DB::table('player_items')
                ->where('player_id', $player->id)
                ->where('itemtype', 1987)
                ->first();

            $bagPid = $bag ? $bag->sid : 201;

            if (!$bag) {
                DB::table('player_items')->insert([
                    'player_id' => $player->id,
                    'pid' => 3,
                    'sid' => 201,
                    'itemtype' => 1987,
                    'count' => 1,
                    'attributes' => '',
                ]);
            }

            $bagItems = [
                [2666, 202, 3],
                [2410, 203, 10],
                [2399, 204, 10],
                [2151, 205, 5],
            ];

            foreach ($bagItems as [$itemType, $sid, $count]) {
                if (!DB::table('player_items')
                    ->where('player_id', $player->id)
                    ->where('pid', $bagPid)
                    ->where('itemtype', $itemType)
                    ->exists()) {
                    DB::table('player_items')->insert([
                        'player_id' => $player->id,
                        'pid' => $bagPid,
                        'sid' => $sid,
                        'itemtype' => $itemType,
                        'count' => $count,
                        'attributes' => '',
                    ]);
                }
            }
        }
    }

    public function down(): void
    {
    }
};
