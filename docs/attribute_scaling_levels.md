# Every move by all of its attribute: the numbers, levels 1 to 64

Written by `tests/probes/scalingreport_test_driver.gd` from the game's own functions; `docs/attribute_scaling.md` is the report that reads them. "Before" is 70% of the attribute, and 100% for the four heroes' moves that take no gate (Batch A). "Now" is 100% for every move. "Adjusted" is with the enemy modifiers of section 2. **They are in the game since 25 December**, so where this says "now" of an enemy, "adjusted" is what you play.

## 1. How much more a move does now

What was 70% and is 100%, by level and weapon base. A move on somebody's main attribute; one on an attribute they are not built round (always 10) is in the last column.

|Level|Main attribute|Weapon 6|Weapon 12|Weapon 30|Weapon 100|On an attribute of 10, weapon 6|
|---|---|---|---|---|---|---|
|1|10|+23%|+16%|+8%|+3%|+23%|
|8|18|+29%|+22%|+13%|+5%|+23%|
|14|25|+32%|+25%|+16%|+6%|+23%|
|18|30|+33%|+27%|+18%|+7%|+23%|
|21|34|+34%|+28%|+19%|+8%|+23%|
|28|42|+36%|+30%|+21%|+10%|+23%|
|34|49|+36%|+32%|+23%|+11%|+23%|
|41|58|+37%|+33%|+25%|+12%|+23%|
|47|65|+38%|+34%|+26%|+13%|+23%|
|54|73|+38%|+35%|+27%|+14%|+23%|
|61|81|+39%|+35%|+28%|+16%|+23%|
|64|85|+39%|+36%|+28%|+16%|+23%|

## 2. The enemy modifiers that would give back what was there

Exact is what the number would have to be at each level and weapon base they are really met with (their attribute, their weapon). One number has to do for all of those, so the suggestion is the middle of them, rounded to 0.05 where that is within 2% and to 0.01 otherwise (0.005 under 0.15), as you did with Erysichthon's three. "Off by, where met" is how far their damage would then be from what it was in the fights there are now, and the last column over every level from 1 to 64 with weapon base 6. A move marked with a name is that hero's too: its number may only change for the enemy.

|Enemy|Move|Now|Exact, where met|Suggested|Off by, where met|Off by, levels 1–64|Also the party's|
|---|---|---|---|---|---|---|---|
|**Erysichthon**<br>18 with 12|Claw|×0.80|×0.6286|**×0.63**|+0.2%|-3.1% to +9.4%||
||Chomp|×1.20|×0.9429|**×0.95**|+0.8%|-2.6% to +10.0%||
||Feast|×2.40|×1.8857|**×1.90**|+0.8%|-2.6% to +10.0%||
|**Alchemist**<br>14 with 8|Rapier|×1.50|×1.2500|**×1.25**|0%|+2.6% to +2.6%|Cyrus|
|**Barbarian**<br>8, 10, 14, 16, 64 with 6; 64 with 12|Greatsword Attack|×1.50|×1.080 to ×1.163|**×1.10**|-5.4% to +1.9%|-5.4% to +1.9%|Enfina|
||Follow Up Attack|×1.50|×1.080 to ×1.137|**×1.10**|-3.3% to +1.9%|-9.7% to +1.9%|Enfina|
||Sweep Strike|×1.40|×1.008 to ×1.085|**×1.05**|-3.2% to +4.2%|-7.7% to +4.2%|Enfina|
||Hurl|×1.00|×0.720 to ×0.775|**×0.75**|-3.2% to +4.2%|-7.7% to +4.2%|Enfina|
|**Behemoth**<br>10 with 9; 10 with 12|Greatsword Attack|×1.50|×1.185 to ×1.214|**×1.20**|-1.1% to +1.3%|+3.2% to +11.1%|Enfina|
||Ground Pound|×2.00|×1.580 to ×1.618|**×1.60**|-1.1% to +1.3%|-1.5% to +11.1%||
||Rockfall|×1.60|×1.264 to ×1.295|**×1.30**|+0.4% to +2.8%|0% to +12.9%||
|**Bomber**<br>8, 10, 14, 16 with 6|Self Destruct|×3.00|×2.259 to ×2.325|**×2.30**|-1.1% to +1.8%|-5.6% to +6.5%||
|**Bound Beast**<br>22, 64 with 6|Savage Bite|×1.35|×0.972 to ×1.004|**×1.00**|-0.4% to +2.9%|-8.8% to +2.9%||
|**Colossus**<br>20 with 12|Ground Pound|×2.00|×1.5600|**×1.55**|-0.6%|-4.6% to +7.7%||
||Rockfall|×1.60|×1.2480|**×1.25**|+0.2%|-3.8% to +8.5%||
|**Gnawer**<br>18 with 8|Ravenous Bite|×0.40|×0.3053|**×0.30**|-1.7%|-7.7% to +4.2%||
|**Stone Golem**<br>10 with 9; 10 with 12|Greatsword Attack|×1.50|×1.185 to ×1.214|**×1.20**|-1.1% to +1.3%|+3.2% to +11.1%|Enfina|
||Rockfall|×1.60|×1.264 to ×1.295|**×1.30**|+0.4% to +2.8%|0% to +12.9%||
|**Hired Bow**<br>8, 17 with 6; 8 with 8; 14, 22 with 10|Nail Projectile|×1.35|×1.014 to ×1.070|**×1.05**|-1.8% to +3.5%|-4.3% to +8.1%||
||Venomous Shot|×0.80|×0.601 to ×0.634|**×0.62**|-2.2% to +3.1%|-4.6% to +7.7%||
||Venomous Shot, Poisoned each turn|×0.40|×0.301 to ×0.317|**×0.31**|-2.2% to +3.1%|-4.6% to +7.7%||
|**Imp**<br>10 with 12|Fire Burst|×0.70|×0.5664|**×0.57**|+0.6%|+0.2% to +13.1%|Prometheus, Enfina|
||Sass Club|×1.50|×1.2955|**×1.30**|+0.4%|+6.7% to +6.7%|Alithia|
|**Ogre**<br>10 with 12|Greatsword Attack|×1.50|×1.2136|**×1.20**|-1.1%|+3.2% to +11.1%|Enfina|
||Ground Pound|×2.00|×1.6182|**×1.60**|-1.1%|-1.5% to +11.1%||
|**Pit Champion**<br>8, 17 with 6; 64 with 12|Greatsword Attack|×1.50|×1.106 to ×1.163|**×1.15**|-1.1% to +4.0%|-1.1% to +6.5%|Enfina|
||Follow Up Attack|×1.50|×1.106 to ×1.127|**×1.10**|-2.4% to -0.5%|-9.7% to +1.9%|Enfina|
||Hurl|×1.00|×0.737 to ×0.775|**×0.75**|-3.2% to +1.7%|-7.7% to +4.2%|Enfina|
|**Priest**<br>1, 8, 10, 14, 16 with 6; 64 with 12|Rapier|×1.50|×1.148 to ×1.219|**×1.20**|-1.5% to +4.5%|-1.5% to +8.6%|Cyrus|
||Water Spike|×0.70|×0.516 to ×0.569|**×0.55**|-3.3% to +6.6%|-3.3% to +9.2%|Alithia|
||River Flow|×1.40|×1.032 to ×1.085|**×1.05**|-3.2% to +1.7%|-7.7% to +4.2%|Alithia|
||River Flow, Frozen each turn|×0.20|×0.147 to ×0.155|**×0.15**|-3.2% to +1.7%|-7.7% to +4.2%|Alithia|
|**Ranger**<br>1, 8, 10, 14, 16 with 6; 8 with 8; 64 with 12|Nail Projectile|×1.35|×0.995 to ×1.097|**×1.05**|-4.3% to +5.5%|-4.3% to +8.1%||
||Venomous Shot|×0.80|×0.590 to ×0.650|**×0.62**|-4.6% to +5.1%|-4.6% to +7.7%||
||Venomous Shot, Poisoned each turn|×0.40|×0.295 to ×0.325|**×0.31**|-4.6% to +5.1%|-4.6% to +7.7%||
||Flammable Limb|×1.00|×0.737 to ×0.758|**×0.75**|-1.1% to +1.7%|-7.7% to +4.2%||
||Flammable Limb, Burn each turn|×0.50|×0.369 to ×0.379|**×0.37**|-2.4% to +0.4%|-8.9% to +2.8%||
|**Rat**<br>10 with 12|Sass Club|×1.50|×1.2955|**×1.30**|+0.4%|+6.7% to +6.7%|Alithia|
|**Sellsword**<br>8, 17 with 6; 8 with 8; 14 with 10|Greatsword Attack|×1.50|×1.127 to ×1.188|**×1.15**|-3.2% to +2.0%|-1.1% to +6.5%|Enfina|
||Hurl|×1.00|×0.751 to ×0.792|**×0.77**|-2.8% to +2.5%|-5.2% to +7.0%|Enfina|
|**Sorcerer**<br>1, 8, 14, 16 with 6; 10 with 9; 64 with 12|Burner|×1.70|×1.253 to ×1.343|**×1.30**|-3.2% to +3.7%|-5.9% to +6.2%|Prometheus|
||Burner, Burn each turn|×0.25|×0.184 to ×0.197|**×0.19**|-3.8% to +3.1%|-6.5% to +5.6%|Prometheus|
||Burner, its ground|×0.50|×0.369 to ×0.395|**×0.38**|-3.8% to +3.1%|-6.5% to +5.6%|Prometheus|
||Wildfire|×2.60|×1.916 to ×1.971|**×1.95**|-1.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Crystalise|×1.00|×0.737 to ×0.790|**×0.75**|-5.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Crystalise, Crystallised each turn|×0.10|×0.074 to ×0.079|**×0.075**|-5.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Gust Blast|×1.20|×0.885 to ×0.948|**×0.90**|-5.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Gust Blast, Windswept each turn|×0.10|×0.074 to ×0.079|**×0.075**|-5.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Wind Swoon|×1.00|×0.737 to ×0.790|**×0.75**|-5.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Wind Swoon, Windswept each turn|×0.10|×0.074 to ×0.079|**×0.075**|-5.1% to +1.7%|-7.7% to +4.2%|Prometheus|
||Fire Burst|×0.70|×0.516 to ×0.569|**×0.55**|-3.3% to +6.6%|-3.3% to +9.2%|Prometheus, Enfina|
||Fire Blast|×1.20|×0.885 to ×0.975|**×0.93**|-4.6% to +5.1%|-4.6% to +7.7%|Prometheus|
||Rock Throw|×1.20|×0.885 to ×0.975|**×0.93**|-4.6% to +5.1%|-4.6% to +7.7%|Prometheus|
||Wind Shot|×1.20|×0.885 to ×0.975|**×0.93**|-4.6% to +5.1%|-4.6% to +7.7%|Prometheus|
|**Summoner**<br>22 with 8; 64 with 12|Water Spike|×0.70|×0.516 to ×0.529|**×0.52**|-1.7% to +0.8%|-8.6% to +3.2%|Alithia|

### One number for each move, whoever of them has it

The other way to do it: an enemy's version of the move itself, the same for all of them. Exact over every place any of them is met.

|Move|Whose|Now|Exact, where met|One number|Off by, where met|
|---|---|---|---|---|---|
|Burner|Sorcerer|×1.70|×1.253 to ×1.343|**×1.30**|-3.2% to +3.7%|
|Burner, Burn each turn|Sorcerer|×0.25|×0.184 to ×0.197|**×0.19**|-3.8% to +3.1%|
|Burner, its ground|Sorcerer|×0.50|×0.369 to ×0.395|**×0.38**|-3.8% to +3.1%|
|Crystalise|Sorcerer|×1.00|×0.737 to ×0.790|**×0.75**|-5.1% to +1.7%|
|Crystalise, Crystallised each turn|Sorcerer|×0.10|×0.074 to ×0.079|**×0.075**|-5.1% to +1.7%|
|Fire Blast|Sorcerer|×1.20|×0.885 to ×0.975|**×0.93**|-4.6% to +5.1%|
|Fire Burst|Imp, Sorcerer|×0.70|×0.516 to ×0.569|**×0.55**|-3.3% to +6.6%|
|Follow Up Attack|Barbarian, Pit Champion|×1.50|×1.080 to ×1.137|**×1.10**|-3.3% to +1.9%|
|Greatsword Attack|Barbarian, Behemoth, Stone Golem, Ogre, Pit Champion, Sellsword|×1.50|×1.080 to ×1.214|**×1.15**|-5.2% to +6.5%|
|Ground Pound|Behemoth, Colossus, Ogre|×2.00|×1.560 to ×1.618|**×1.60**|-1.1% to +2.6%|
|Gust Blast|Sorcerer|×1.20|×0.885 to ×0.948|**×0.90**|-5.1% to +1.7%|
|Gust Blast, Windswept each turn|Sorcerer|×0.10|×0.074 to ×0.079|**×0.075**|-5.1% to +1.7%|
|Hurl|Barbarian, Pit Champion, Sellsword|×1.00|×0.720 to ×0.792|**×0.75**|-5.3% to +4.2%|
|Nail Projectile|Hired Bow, Ranger|×1.35|×0.995 to ×1.097|**×1.05**|-4.3% to +5.5%|
|Rapier|Alchemist, Priest|×1.50|×1.148 to ×1.250|**×1.20**|-4.0% to +4.5%|
|River Flow|Priest|×1.40|×1.032 to ×1.085|**×1.05**|-3.2% to +1.7%|
|River Flow, Frozen each turn|Priest|×0.20|×0.147 to ×0.155|**×0.15**|-3.2% to +1.7%|
|Rock Throw|Sorcerer|×1.20|×0.885 to ×0.975|**×0.93**|-4.6% to +5.1%|
|Rockfall|Behemoth, Colossus, Stone Golem|×1.60|×1.248 to ×1.295|**×1.25**|-3.4% to +0.2%|
|Sass Club|Imp, Rat|×1.50|×1.295 to ×1.295|**×1.30**|+0.4% to +0.4%|
|Sweep Strike|Barbarian|×1.40|×1.008 to ×1.085|**×1.05**|-3.2% to +4.2%|
|Venomous Shot|Hired Bow, Ranger|×0.80|×0.590 to ×0.650|**×0.62**|-4.6% to +5.1%|
|Venomous Shot, Poisoned each turn|Hired Bow, Ranger|×0.40|×0.295 to ×0.325|**×0.31**|-4.6% to +5.1%|
|Water Spike|Priest, Summoner|×0.70|×0.516 to ×0.569|**×0.55**|-3.3% to +6.6%|
|Wildfire|Sorcerer|×2.60|×1.916 to ×1.971|**×1.95**|-1.1% to +1.7%|
|Wind Shot|Sorcerer|×1.20|×0.885 to ×0.975|**×0.93**|-4.6% to +5.1%|
|Wind Swoon|Sorcerer|×1.00|×0.737 to ×0.790|**×0.75**|-5.1% to +1.7%|
|Wind Swoon, Windswept each turn|Sorcerer|×0.10|×0.074 to ×0.079|**×0.075**|-5.1% to +1.7%|

Throwing a rider off (the big ones, `SHAKE_OFF_POWER`, ×0.50 of their Physical before) is the same sum: ×0.40, as it is now, keeps it as it was at level 10 to 20.

## 3. How many blows down one of the party, levels 1 to 64

Clean hits from full health, each hero at their own Defense and the enemy's weapon base 6: before → now → adjusted, one number where all three are the same. Greatsword Attack is the hardest ordinary blow (six enemies have it; ×1, ×1.5 from level 8). Wildfire is the Sorcerer's, from level 14.

|Level|Greatsword: Prometheus|Cyrus|Alithia|Enfina|Wildfire: Prometheus|Cyrus|Alithia|Enfina|
|---|---|---|---|---|---|---|---|---|
|1|3|8→7→8|8→7→8|15→12→15|||||
|2|3|7→6→7|7→6→7|15→11→15|||||
|3|3|7→6→7|7→6→7|14→11→14|||||
|4|3→2→3|7→6→7|7→6→7|13→10→13|||||
|5|3→2→3|6→5→6|6→5→6|13→10→13|||||
|6|3→2→3|6→5→6|6→5→6|12→9→12|||||
|7|3→2→3|6→5→6|6→5→6|12→9→12|||||
|8|2|5→4→5|5→4→5|9→7→9|||||
|9|2|4→4→5|4→4→5|8→6→9|||||
|10|2|4→3→5|4→3→5|8→6→8|||||
|11|2|4→3→4|4→3→4|8→6→8|||||
|12|2|4→3→4|4→3→4|7→6→8|||||
|13|2|4→3→4|4→3→4|8→6→8|||||
|14|2|4→3→4|4→3→4|7→6→8|1|3→2→3|3→2→3|4→3→4|
|15|2|4→3→4|4→3→4|7→5→7|1|2|2|4→3→4|
|16|2|4→3→4|4→3→4|7→6→8|1|2|2|4|
|17|2|4→3→4|4→3→4|8→6→9|1|3→2→3|3→2→3|5→4→5|
|18|2|4→3→4|4→3→4|8→6→8|1|3→2→3|3→2→3|5→4→5|
|19|2|4→3→4|4→3→4|8→6→8|1|3→2→3|3→2→3|5→4→5|
|20|2|4→3→4|4→3→4|8→6→8|1|2|2|5→4→5|
|21|2|4→3→4|4→3→4|8→6→8|1|2|2|5→4→5|
|22|2|4→3→4|4→3→4|7→6→8|1|2|2|4→3→4|
|23|2|4→3→4|4→3→4|7→6→7|1|2|2|4→3→4|
|24|2→1→2|4→3→4|4→3→4|7→5→7|1|2|2|4→3→4|
|25|2→1→2|4→3→4|4→3→4|7→5→7|1|2|2|4→3→4|
|26|2→1→2|4→3→4|4→3→4|7→5→7|1|2|2|4→3→4|
|27|2→1→2|3→3→4|3→3→4|7→5→7|1|2|2|4→3→4|
|28|2→1→2|3|3|7→5→7|1|2|2|4→3→4|
|29|2→1→2|3|3|7→5→7|1|2|2|4→3→4|
|30|2→1→2|3|3|6→5→6|1|2|2|4→3→4|
|31|2→1→2|3|3|6→5→6|1|2|2|4→3→4|
|32|2→1→2|3|3|6→5→6|1|2|2|4→3→4|
|33|2→1→2|3→2→3|3→2→3|6→5→6|1|2|2|4→3→4|
|34|2→1→2|3→2→3|3→2→3|6→5→6|1|2|2|4→3→4|
|35|2→1→2|3→2→3|3→2→3|6→5→6|1|2|2|4→3→4|
|36|2→1→2|3→2→3|3→2→3|6→4→6|1|2|2|4→3→4|
|37|2→1→2|3→2→3|3→2→3|6→4→6|1|2|2|4→3→4|
|38|2→1→2|3→2→3|3→2→3|6→4→6|1|2|2|4→3→3|
|39|2→1→2|3→2→3|3→2→3|6→4→6|1|2|2|4→3→3|
|40|2→1→2|3→2→3|3→2→3|6→4→6|1|2|2|3|
|41|2→1→2|3→2→3|3→2→3|6→4→6|1|2|2|3|
|42|2→1→2|3→2→3|3→2→3|5→4→5|1|2|2|3|
|43|2→1→2|3→2→3|3→2→3|5→4→5|1|2|2|3|
|44|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3|
|45|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3|
|46|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3|
|47|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|48|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|49|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|50|2→1→2|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|51|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|52|2→1→1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|53|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|54|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|55|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|56|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|57|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|58|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|59|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|60|1|3→2→2|3→2→2|5→4→5|1|2→1→2|2→1→2|3→2→3|
|61|1|3→2→3|3→2→3|5→4→5|1|2→1→2|2→1→2|3→2→3|
|62|1|2|2|5→3→5|1|2→1→2|2→1→2|3→2→3|
|63|1|2|2|5→3→5|1|2→1→2|2→1→2|3→2→3|
|64|1|2|2|5→3→5|1|2→1→2|2→1→2|3→2→3|

## 4. A single blow from full health

The levels at which one clean hit downs somebody who is at full health, the enemy at the same level with weapon base 6. Only what changes, or could.

|Enemy|Move|Who|Before|Now|Adjusted|
|---|---|---|---|---|---|
|Barbarian|Greatsword Attack|Prometheus|51, 53–64|24–64|51–64|
|Barbarian|Follow Up Attack|Prometheus|51, 53–64|24–64|51–64|
|Barbarian|Sweep Strike|Prometheus|never|28–64|58–64|
|Behemoth|Greatsword Attack|Prometheus|51, 53–64|24–64|40–64|
|Behemoth|Ground Pound|Prometheus|24–64|4–64|15–16, 20–64|
|Behemoth|Rockfall|Prometheus|44, 46–64|15–16, 20–64|33–64|
|Bomber|Self Destruct|Prometheus|1–64|1–64|1–64|
|Bomber|Self Destruct|Cyrus|63–64|33–64|56–64|
|Bomber|Self Destruct|Alithia|63–64|33–64|56–64|
|Bound Beast|Savage Bite|Prometheus|never|30–64|never|
|Colossus|Ground Pound|Prometheus|24–64|4–64|15–16, 20–64|
|Colossus|Rockfall|Prometheus|44, 46–64|15–16, 20–64|37–64|
|Erysichthon|Chomp|Prometheus|never|41–64|never|
|Erysichthon|Feast|Prometheus|4–7, 9–64|1–64|4–7, 9–64|
|Erysichthon|Feast|Alithia|never|51–64|never|
|Stone Golem|Greatsword Attack|Prometheus|51, 53–64|24–64|40–64|
|Stone Golem|Rockfall|Prometheus|44, 46–64|15–16, 20–64|33–64|
|Hired Bow|Nail Projectile|Prometheus|never|30–64|58–64|
|Ogre|Greatsword Attack|Prometheus|51, 53–64|24–64|40–64|
|Ogre|Ground Pound|Prometheus|24–64|4–64|15–16, 20–64|
|Pit Champion|Greatsword Attack|Prometheus|51, 53–64|24–64|46–64|
|Pit Champion|Follow Up Attack|Prometheus|51, 53–64|24–64|51–64|
|Priest|River Flow|Prometheus|never|28–64|58–64|
|Ranger|Nail Projectile|Prometheus|never|30–64|58–64|
|Sellsword|Greatsword Attack|Prometheus|51, 53–64|24–64|46–64|
|Sorcerer|Burner|Prometheus|37–64|12–64|33–64|
|Sorcerer|Wildfire|Prometheus|14–64|14–64|14–64|
|Sorcerer|Wildfire|Cyrus|never|44–64|never|
|Sorcerer|Wildfire|Alithia|never|44–64|never|
|Sorcerer|Gust Blast|Prometheus|never|41–64|never|
|Sorcerer|Fire Blast|Prometheus|never|41–64|never|
|Sorcerer|Rock Throw|Prometheus|never|41–64|never|
|Sorcerer|Wind Shot|Prometheus|never|41–64|never|

### In the fights there are

The same, with the levels, weapons and Defense of the fights as they are written. The share of their health one clean hit takes, for whoever loses most by it.

|Fight|Enemy|Move|Who|Before|Now|Adjusted|
|---|---|---|---|---|---|---|
|The Alchemist|Sellsword|Greatsword Attack|Prometheus|81%|103%|78%|
|Erysichthon|Erysichthon|Feast|Prometheus|132%|166%|132%|
|Sewer Intro Fight|Priest|Rapier|Cyrus|20%|24%|20%|
|Lab Fight|Bomber|Self Destruct|Prometheus|118%|155%|118%|
|City Fight|Bomber|Self Destruct|Prometheus|136%|181%|139%|
|The Bound Golem|Behemoth|Ground Pound|Prometheus|97%|124%|100%|
|Hired Blades|Pit Champion|Greatsword Attack|Prometheus|61%|76%|58%|
|Sixty-Four|Sorcerer|Wildfire|Prometheus|200%|272%|203%|
|Big and Small|Ogre|Ground Pound|Prometheus|109%|135%|109%|
|The Colossus|Colossus|Ground Pound|Prometheus|116%|147%|116%|
|The Summoner|Hired Bow|Nail Projectile|Prometheus|74%|97%|77%|
|Two Floors|Sellsword|Greatsword Attack|Prometheus|67%|82%|64%|
|Dungeon: The Sewer|Bomber|Self Destruct|Prometheus|136%|181%|139%|
|Dungeon: The Lab|Bomber|Self Destruct|Prometheus|136%|181%|139%|
|Dungeon: The City|Bomber|Self Destruct|Prometheus|136%|181%|139%|
|Lab A: City Fight enemies (16)|Bomber|Self Destruct|Prometheus|126%|168%|129%|
|Lab B: Hired Blades (17)|Pit Champion|Greatsword Attack|Prometheus|66%|87%|66%|
|Lab C: Erysichthon (18)|Erysichthon|Feast|Prometheus|132%|166%|132%|

### Erysichthon, as he is met (level 18, weapon base 12)

|Move|Who|Before|Now|Adjusted|Blows to down, before → now → adjusted|
|---|---|---|---|---|---|
|Claw|Prometheus (38 health)|17|21|17|3 → 2 → 3|
|Claw|Cyrus (86 health)|16|20|16|6 → 5 → 6|
|Claw|Alithia (86 health)|16|20|16|6 → 5 → 6|
|Claw|Enfina (146 health)|13|16|13|12 → 10 → 12|
|Chomp|Prometheus (38 health)|25|32|25|2 → 2 → 2|
|Chomp|Cyrus (86 health)|23|30|23|4 → 3 → 4|
|Chomp|Alithia (86 health)|23|30|23|4 → 3 → 4|
|Chomp|Enfina (146 health)|19|24|19|8 → 7 → 8|
|Feast|Prometheus (38 health)|50|63|50|1 → 1 → 1|
|Feast|Cyrus (86 health)|23|30|23|4 → 3 → 4|
|Feast|Alithia (86 health)|47|59|47|2 → 2 → 2|
|Feast|Enfina (146 health)|38|48|38|4 → 4 → 4|

## 5. Prometheus: his cantrips, his World spells, Wildfire and its Gate Nade

What the action panel says, before anybody's Defense, with weapon base 6. The cantrips are Fire Burst, Zephyr Dart and Caucasus Shard (×0.7, no gate, so at 100% since Batch A). The World spells are Fire Blast, Wind Shot and Rock Throw (×1.2). The Nade is Item Power 40 whoever throws it.

|Level|Intellect|Cantrip|World spell, before → now|World ÷ cantrip, before → now|Wildfire, before → now|Wildfire Gate Nade|
|---|---|---|---|---|---|---|
|1|10|11|16 → 19|1.45 → 1.73||104|
|2|11|12|16 → 20|1.33 → 1.67||104|
|3|12|13|17 → 22|1.31 → 1.69||104|
|4|14|14|19 → 24|1.36 → 1.71||104|
|5|15|15|20 → 25|1.33 → 1.67||104|
|6|16|15|21 → 26|1.40 → 1.73||104|
|7|17|16|21 → 28|1.31 → 1.75||104|
|8|18|17|22 → 29|1.29 → 1.71||104|
|9|20|18|24 → 31|1.33 → 1.72||104|
|10|21|19|25 → 32|1.32 → 1.68||104|
|11|22|20|26 → 34|1.30 → 1.70||104|
|12|23|20|27 → 35|1.35 → 1.75||104|
|13|24|21|27 → 36|1.29 → 1.71||104|
|14|25|22|28 → 37|1.27 → 1.68|61 → 81|104|
|15|27|23|30 → 40|1.30 → 1.74|65 → 86|104|
|16|28|24|31 → 41|1.29 → 1.71|67 → 88|104|
|17|29|25|32 → 42|1.28 → 1.68|68 → 91|104|
|18|30|25|32 → 43|1.28 → 1.72|70 → 94|104|
|19|31|26|33 → 44|1.27 → 1.69|72 → 96|104|
|20|33|27|35 → 47|1.30 → 1.74|76 → 101|104|
|21|34|28|36 → 48|1.29 → 1.71|77 → 104|104|
|22|35|29|37 → 49|1.28 → 1.69|79 → 107|104|
|23|36|29|37 → 50|1.28 → 1.72|81 → 109|104|
|24|37|30|38 → 52|1.27 → 1.73|83 → 112|104|
|25|39|31|40 → 54|1.29 → 1.74|87 → 117|104|
|26|40|32|41 → 55|1.28 → 1.72|88 → 120|104|
|27|41|33|42 → 56|1.27 → 1.70|90 → 122|104|
|28|42|34|42 → 58|1.24 → 1.71|92 → 125|104|
|29|43|34|43 → 59|1.26 → 1.74|94 → 127|104|
|30|45|36|45 → 61|1.25 → 1.69|98 → 133|104|
|31|46|36|46 → 62|1.28 → 1.72|99 → 135|104|
|32|47|37|47 → 64|1.27 → 1.73|101 → 138|104|
|33|48|38|48 → 65|1.26 → 1.71|103 → 140|104|
|34|49|39|48 → 66|1.23 → 1.69|105 → 143|104|
|35|50|39|49 → 67|1.26 → 1.72|107 → 146|104|
|36|52|41|51 → 70|1.24 → 1.71|110 → 151|104|
|37|53|41|52 → 71|1.27 → 1.73|112 → 153|104|
|38|54|42|53 → 72|1.26 → 1.71|114 → 156|104|
|39|55|43|53 → 73|1.23 → 1.70|116 → 159|104|
|40|56|43|54 → 74|1.26 → 1.72|118 → 161|104|
|41|58|45|56 → 77|1.24 → 1.71|121 → 166|104|
|42|59|46|57 → 78|1.24 → 1.70|123 → 169|104|
|43|60|46|58 → 79|1.26 → 1.72|125 → 172|104|
|44|61|47|58 → 80|1.23 → 1.70|127 → 174|104|
|45|62|48|59 → 82|1.23 → 1.71|128 → 177|104|
|46|64|49|61 → 84|1.24 → 1.71|132 → 182|104|
|47|65|50|62 → 85|1.24 → 1.70|134 → 185|104|
|48|66|50|63 → 86|1.26 → 1.72|136 → 187|104|
|49|67|51|63 → 88|1.24 → 1.73|138 → 190|104|
|50|68|52|64 → 89|1.23 → 1.71|139 → 192|104|
|51|70|53|66 → 91|1.25 → 1.72|143 → 198|104|
|52|71|54|67 → 92|1.24 → 1.70|145 → 200|104|
|53|72|55|68 → 94|1.24 → 1.71|147 → 203|104|
|54|73|55|69 → 95|1.25 → 1.73|148 → 205|104|
|55|74|56|69 → 96|1.23 → 1.71|150 → 208|104|
|56|75|57|70 → 97|1.23 → 1.70|152 → 211|104|
|57|77|58|72 → 100|1.24 → 1.72|156 → 216|104|
|58|78|59|73 → 101|1.24 → 1.71|158 → 218|104|
|59|79|59|74 → 102|1.25 → 1.73|159 → 221|104|
|60|80|60|74 → 103|1.23 → 1.72|161 → 224|104|
|61|81|61|75 → 104|1.23 → 1.70|163 → 226|104|
|62|83|62|77 → 107|1.24 → 1.73|167 → 231|104|
|63|84|63|78 → 108|1.24 → 1.71|168 → 234|104|
|64|85|64|79 → 109|1.23 → 1.70|170 → 237|104|

The level from which Prometheus's own Wildfire hits harder than the Nade:

|Weapon base|Before|Now|
|---|---|---|
|6|34|22|
|12|27|17|
|your ten samples|26|19|

### With the weapons of your ten samples

|Level|Weapon|Cantrip|World spell, before → now|World ÷ cantrip, before → now|Wildfire, before → now|Wildfire Gate Nade|
|---|---|---|---|---|---|---|
|9|7|19|25 → 32|1.32 → 1.68||104|
|18|10|28|37 → 48|1.32 → 1.71|81 → 104|104|
|26|15|39|52 → 66|1.33 → 1.69|112 → 143|104|
|33|20|48|64 → 82|1.33 → 1.71|139 → 177|104|
|39|30|59|82 → 102|1.39 → 1.73|178 → 221|104|
|45|40|71|100 → 122|1.41 → 1.72|217 → 265|104|
|50|55|86|123 → 148|1.43 → 1.72|267 → 320|104|
|55|70|101|146 → 173|1.45 → 1.71|317 → 374|104|
|60|90|119|175 → 204|1.47 → 1.71|380 → 442|104|
|64|100|130|191 → 222|1.47 → 1.71|415 → 481|104|

### Against enemies of his level, in clean hits from full health

Weapon base 6. Frail is a Sorcerer, average a Ranger, tough a Barbarian. Before → now.

|Level|Cantrip: frail|average|tough|World spell: frail|average|tough|Wildfire: frail|average|tough|
|---|---|---|---|---|---|---|---|---|---|
|1|6|7|9|4|5 → 4|6||||
|8|5|7|7|4 → 3|5 → 4|5 → 4||||
|14|5|7|7|4 → 3|5 → 4|6 → 4|2|3 → 2|3 → 2|
|18|5|6|7|4 → 3|5 → 4|5 → 4|2|3 → 2|3 → 2|
|21|5|6|6|4 → 3|5 → 4|5 → 4|2|3 → 2|3 → 2|
|28|5|7|6|4 → 3|5 → 4|5 → 4|2|3 → 2|3 → 2|
|34|5|7|7|4 → 3|6 → 4|5 → 4|2|3 → 2|3 → 2|
|41|5|7|7|4 → 3|6 → 4|5 → 4|2|3 → 2|3 → 2|
|47|5|7|7|4 → 3|6 → 4|5 → 4|2|3 → 2|3 → 2|
|54|5|8|7|4 → 3|6 → 5|6 → 4|2|3 → 2|3 → 2|
|61|5|8|7|4 → 3|6 → 5|6 → 4|2|3 → 2|3 → 2|
|64|5|8|7|4 → 3|7 → 5|6 → 4|2|3 → 2|3 → 2|

## 6. The party's other spells that hurt

Before Defense, weapon base 6, at the level the caster first has it and at 64: before → now. Weapon attacks and the moves that take no gate are not here: they were at 100% already.

|Gate|Spell|Caster|×|From level|There|At 64|
|---|---|---|---|---|---|---|
|World|Fire Blast|Prometheus|1.20|1|16 → 19|79 → 109|
|World|Flame Fan|Prometheus|1.00|24|32 → 43|66 → 91|
|World|Rock Throw|Prometheus|1.20|1|16 → 19|79 → 109|
|World|Wind Shot|Prometheus|1.20|1|16 → 19|79 → 109|
|World|Withering Touch|Prometheus|0.60|1|8 → 10|39 → 55|
|Hermes|Burner|Prometheus|1.70|8|32 → 41|111 → 155|
|Hermes|Crystalise|Prometheus|1.00|8|19 → 24|66 → 91|
|Hermes|Gust Blast|Prometheus|1.20|8|22 → 29|79 → 109|
|Hermes|Holy Lance|Alithia|1.20|8|22 → 29|79 → 109|
|Hermes|Holy Splash|Alithia|1.10|8|20 → 26|72 → 100|
|Hermes|River Flow|Alithia|1.40|8|26 → 34|92 → 127|
|Hermes|Wind Swoon|Prometheus|1.00|8|19 → 24|66 → 91|
|Hermes|Wind Vacuum|Prometheus|0.20|8|4 → 5|13 → 18|
|Pandora|Flame Edge|Prometheus|1.80|24|57 → 77|118 → 164|
|Pandora|Frost Edge|Prometheus|1.80|24|57 → 77|118 → 164|
|Pandora|Frozen River|Alithia|1.80|14|42 → 56|118 → 164|
|Pandora|Holy Spear|Alithia|1.60|24|51 → 69|105 → 146|
|Pandora|Ravenous Dark|Prometheus|1.20|14|28 → 37|79 → 109|
|Pandora|Storm Cloud|Prometheus|1.50|24|48 → 65|98 → 137|
|Pandora|Wildfire|Prometheus|2.60|14|61 → 81|170 → 237|
|Charon|Accusation|Alithia|1.50|24|48 → 65|98 → 137|
|Charon|Piercing Light|Alithia|2.20|21|66 → 88|144 → 200|
|Charon|Stone Edge|Prometheus|2.20|24|70 → 95|144 → 200|
|Charon|Storm Edge|Prometheus|2.20|24|70 → 95|144 → 200|
|Tartarus|Censure|Alithia|2.40|28|85 → 115|157 → 218|
|Tartarus|Judgment|Alithia|3.40|28|120 → 163|223 → 309|
|Tartarus|Tartarus Flame|Prometheus|3.10|28|110 → 149|203 → 282|
|Nemesis|Judgement Hammer|Alithia|3.00|34|121 → 165|197 → 273|
|Sophia|Glacial Tide|Alithia|2.20|41|103 → 141|144 → 200|
|Sophia|Ire of Sophia|Prometheus|4.20|41|196 → 269|275 → 382|
|Gnosis|Divine Verdict|Alithia|4.20|54|240 → 332|275 → 382|
|Gnosis|Gnostic Tempest|Prometheus|5.40|54|308 → 427|354 → 491|
|Yaldabaoth|Revelation|Alithia|5.00|61|314 → 435|328 → 455|
|Yaldabaoth|Stolen Sun|Prometheus|6.00|61|376 → 522|393 → 546|

## 7. What burns, lies on the ground, mends and is called up

The party's, before Defense, weapon base 6, at 18 and at 64: before → now. Heals on the flat rule (Light Heal, Heal, Communion, Restoration, Restorative Aura, False Life, Cauterise, Mend the Bound) say their own share and have not moved.

|What|Whose|At 18|At 64|
|---|---|---|---|
|Burner, Burn each turn|Prometheus|7 → 9|16 → 23|
|Burner, its ground|Prometheus|14 → 18|33 → 46|
|Caltrops, its ground|Cyrus|8 → 11|20 → 27|
|Crystalise, Crystallised each turn|Prometheus|3 → 4|7 → 9|
|Flame Edge, Burn each turn|Prometheus||66 → 91|
|Frozen River, Frozen each turn|Alithia|8 → 11|20 → 27|
|Glacial Tide, Frozen each turn|Alithia||16 → 23|
|Grace, its heal|Alithia||46 → 64|
|Gust Blast, Windswept each turn|Prometheus|3 → 4|7 → 9|
|Phantom Killer, Phantom Wound each turn|Alithia||39 → 55|
|Purification, its heal|Alithia||46 → 64|
|Ravenous Dark, its ground|Prometheus|22 → 29|52 → 73|
|River Flow, Frozen each turn|Alithia|5 → 7|13 → 18|
|Storm Cloud, its ground|Prometheus||46 → 64|
|Weird, Dread each turn|Alithia||66 → 91|
|Wind Swoon, Windswept each turn|Prometheus|3 → 4|7 → 9|
|Kindled Hound's Kindled Bite|called up|30 → 40|72 → 100|
|Illusory Dragon's Fire Breath|called up||105 → 146|
