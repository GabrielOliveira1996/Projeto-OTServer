<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $player = DB::table('players')
            ->where('name', 'Rock Balboa')
            ->where('vocation', 49)
            ->first();

        if (!$player) {
            return;
        }

        $items = [
            ['pid' => 10, 'sid' => 106, 'itemtype' => 2459, 'count' => 1],
            ['pid' => 10, 'sid' => 107, 'itemtype' => 2483, 'count' => 1],
            ['pid' => 10, 'sid' => 108, 'itemtype' => 2470, 'count' => 1],
            ['pid' => 10, 'sid' => 109, 'itemtype' => 2445, 'count' => 1],
            ['pid' => 10, 'sid' => 110, 'itemtype' => 3982, 'count' => 1],
        ];

        foreach ($items as $item) {
            $exists = DB::table('player_items')
                ->where('player_id', $player->id)
                ->where('itemtype', $item['itemtype'])
                ->exists();

            if (!$exists) {
                DB::table('player_items')->insert([
                    'player_id' => $player->id,
                    'pid' => $item['pid'],
                    'sid' => $item['sid'],
                    'itemtype' => $item['itemtype'],
                    'count' => $item['count'],
                    'attributes' => '',
                ]);
            }
        }
    }

    public function down(): void
    {
        $player = DB::table('players')->where('name', 'Rock Balboa')->first();

        if (!$player) {
            return;
        }

        DB::table('player_items')
            ->where('player_id', $player->id)
            ->whereIn('itemtype', [2459, 2483, 2470, 2445, 3982])
            ->delete();
    }
};
