// governs the balance of the different magic mods and integrates them with the rest of the mods
import mods.thaumcraft.Infusion;
import mods.thaumcraft.Crucible;
import mods.thaumcraft.ArcaneWorkbench;
import mods.botaniatweaks.Agglomeration;








//Nivram Recipes

recipes.addShaped(<thebetweenlands:item_cage>, [[<thebetweenlands:weedwood_plank_slab>, <ore:ingotSyrmorite>, <thebetweenlands:weedwood_plank_slab>], [<ore:rodBlizz>, null, <ore:rodBlizz>], [null, <thebetweenlands:weedwood_plank_slab>, null]]);


mods.thaumcraft.Crucible.registerRecipe("betterthaumium", "METALLURGY@2",<thaumcraft:ingot>,<ore:ingotBismuth>,[<aspect:praecantatio>*5,<aspect:terra>*5]);
mods.thaumcraft.Infusion.registerRecipe("FLEXPACK", "THAUMOSTATIC_HARNESS", <thaumicaugmentation:thaumostatic_harness>,10, [<aspect:potentia>*50,<aspect:machina>*25, <aspect:volatus>*25, <aspect:motus>*25],<minecraft:leather_chestplate>,[<thaumcraft:salis_mundus>,<thaumcraft:salis_mundus>,<ore:plateBrass>, <ore:plateBrass>, <thaumcraft:metal_alchemical>,<thaumcraft:plank_greatwood>,<thaumcraft:plank_greatwood>,<thaumcraft:mind>]);
mods.thaumcraft.Infusion.registerRecipe("RADIOBEACON", "THAUMOSTATIC_HARNESS",<cyberware:beacon_large>,10, [<aspect:aer>*50 , <aspect:volatus>*20, <aspect:permutatio>*20, <aspect:potentia>*20],<thaumcraft:metal_alchemical>,[<thaumcraft:tube>,<thaumcraft:tube>,<thaumcraft:salis_mundus>,<thaumcraft:tube>,<thaumcraft:tube>,<thaumcraft:salis_mundus>]);
mods.thaumcraft.Infusion.registerRecipe("SUPERFUEL", "IGNATIUSFUEL",<contenttweaker:ignatius_fuel>,5, [<aspect:ignis>*10 , <aspect:alkimia>*5, <aspect:permutatio>*5, <aspect:desiderium>*5],<ore:clusterIgnatius>,[<ore:dustPhosphorus>,<advancedrocketry:thermite>,<advancedrocketry:thermite>,<embers:ember_cluster>,<ore:dustPyrotheum>]);

mods.thaumcraft.Infusion.registerRecipe("FOCI", "BASEAUROMANCY", <thaumcraft:focus_2>,3, [<aspect:ordo>*50,<aspect:praecantatio>*25,<aspect:machina>*10],<thaumcraft:focus_1>,[<ore:quicksilver>,<ore:quicksilver>,<ore:enderpearl>,<cyberware:component:5>,<ore:gemDiamond>]);


mods.thaumcraft.Infusion.registerRecipe("waystones2", "BASEELDRITCH", <thebetweenlands:waystone>,7, [<aspect:motus>*20, <aspect:alienis>*20, <aspect:terra>*50, <aspect:permutatio>*20],<thebetweenlands:items_misc:44>,[<thebetweenlands:betweenstone_pillar>,<thebetweenlands:betweenstone_pillar>,<thebetweenlands:betweenstone_pillar>,<thebetweenlands:betweenstone_brick_wall>,<thebetweenlands:betweenstone_brick_wall>,<ore:ingotVoid>, <ore:ingotVoid>,<thebetweenlands:empty_amate_map>]);


//Si'vlu Recipes
mods.botania.ManaInfusion.addInfusion(<botania:manaresource>, <ore:ingetAnyBronze>, 4000);
mods.botania.ManaInfusion.addInfusion(<botania:manaresource:17>*3, <ore:ingotCopper>, 3000);

mods.bloodmagic.BloodAltar.addRecipe(<bloodmagic:slate>, <minecraft:netherrack>, 0, 1000,40,40);
mods.bloodmagic.BloodAltar.addRecipe(<bloodmagic:slate:1>, <thebetweenlands:betweenstone>, 1, 2000,80,70);
mods.bloodmagic.BloodAltar.addRecipe(<bloodmagic:slate:2>, <thebetweenlands:pitstone>, 2, 5000,200,160);
mods.bloodmagic.BloodAltar.addRecipe(<bloodmagic:slate:3>, <thaumcraft:stone_eldritch_tile>, 3, 15000,600,400);
mods.bloodmagic.BloodAltar.addRecipe(<bloodmagic:slate:4>, <thaumicaugmentation:stone:10>, 4, 30000,1200,1000);
