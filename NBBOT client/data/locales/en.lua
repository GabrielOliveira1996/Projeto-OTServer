locale = {
  name = "en",
  charset = "cp1252",
  languageName = "English",

  formatNumbers = true,
  decimalSeperator = '.',
  thousandsSeperator = ',',

  -- translations are not needed in general because English is the fallback
  translation = {
 "Marks the ground and begins a Katon countdown from 1 to 10. Casting again during the countdown detonates the mark immediately and expands rapidly through 3x3, 5x5, 7x7 or 9x9 diamond-shaped areas according to the elapsed second. Damage scales with Tenten's level and Distance.",
    ["spell.description.901"] = "The shadow advances tile by tile every 600ms, reduced by 5ms per Ninjutsu level. When captured, the target is slowed and marked for 8 seconds. Marked targets take 50% additional damage from Kage Koroi and Kage Nui.",
    ["spell.description.902"] = "Releases a shadow cone 3 SQMs deep with widths of 1, 3 and 5 SQMs. Deals Death damage based on Shikamaru's level and Ninjutsu. Targets marked by Kage Mane take 50% additional damage.",
    ["spell.description.903"] = "Deals Death damage in a 5x5 diamond around Shikamaru. Targets marked by Kage Mane take 50% additional damage.",
    ["spell.description.904"] = "Places a shadow trap beneath Shikamaru for 60 seconds. Targets entering within 3 SQMs are pursued tile by tile. When captured, the target is marked for 8 seconds and takes 50% additional damage from Kage Koroi and Kage Nui.",
    ["spell.description.905"] = "Requires a target marked by Kage Mane or Kagefumi. Deals 50% additional damage to the marked target and expands tile by tile in a 5x5 diamond. Surrounding targets take normal damage. The mark is consumed after use.",
    ["spell.description.906"] = "Requires a target marked by Kage Mane or Kagefumi. Deals target damage with a 50% mark bonus and spreads the shadow in a cross-shaped area around the target. The mark remains active.",
    ["spell.description.907"] = "Starts from the nearest marked target within 6 SQMs and expands in jumps of up to 3 SQMs. Spreads tile by tile, chains up to 7 targets and reduces hit targets' speed by 30% for 3 seconds. Accumulates new marks without renewing existing marks.",
    ["spell.description.908"] = "Pulls up to 5 marked targets within 7 SQMs toward Shikamaru and consumes their marks. Casting again within 10 seconds releases a tile-by-tile expanding shadow area. Each mark adds one wave and increases damage by 30%, capped at 5 marks.",
    ["spell.description.1001"] = "Chouji dashes forward in a straight line and stops at walls or blocked tiles. Distance scales with level: 3 SQMs from levels 20-59, 4 from levels 60-119, and 5 from level 120 onward. Creatures in front take physical damage based on Taijutsu and level.",
    ["spell.description.1003"] = "Chouji dashes forward, damaging creatures in front and on both sides of his path. Distance scales with level: 3 SQMs from levels 50-59, 4 from levels 60-119, and 5 from level 120 onward. This enhanced technique deals increased physical damage based on Taijutsu and level."
  }
}

modules.client_locales.installLocale(locale)
