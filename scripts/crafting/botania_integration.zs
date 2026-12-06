import crafttweaker.data.IData;
import crafttweaker.recipes.IRecipeFunction;






mods.botania.ManaInfusion.addInfusion(<tfc:straw>, <botania:petal:*>, 100);
mods.botania.ManaInfusion.addInfusion(<botania:grassseeds>, <tfc:straw>, 1000);
mods.botania.ManaInfusion.addInfusion(<botania:manaresource:22>, <minecraft:paper>, 60000);

mods.botania.ManaInfusion.addInfusion(<botania:managlass>, <ore:ice>, 1000);



mods.botania.ManaInfusion.addInfusion(<tfc:wooden_bucket>.withTag({Fluid: {FluidName: "water", Amount: 1000}}), <tfc:wooden_bucket>.withTag({Fluid: {}}), 500);


mods.botania.Apothecary.addRecipe("jadedAmaranthus", [ <ore:petalMagenta>, <ore:petalMagenta>, <ore:petalMagenta>, <ore:petalWhite>, <ore:dustRedstone>]);
mods.botania.Apothecary.addRecipe("rannuncarpus", [<ore:petalYellow>, <ore:petalYellow>, <ore:petalYellow>, <ore:petalMagenta>, <ore:dustRedstone>]);
mods.botania.Apothecary.addRecipe("daffomill", [<ore:petalYellow>, <ore:petalYellow>, <ore:petalYellow>, <ore:petalWhite>, <ore:dustRedstone>]);
mods.botania.Apothecary.addRecipe("agricarnation", [<ore:petalLime>, <ore:petalLime>, <ore:petalLime>, <ore:petalLime>,<ore:dustRedstone>]);
mods.botania.Apothecary.addRecipe("hydroangeas", [<ore:petalCyan>, <ore:petalCyan>, <ore:petalCyan>, <ore:petalWhite>]);
mods.botania.Apothecary.addRecipe("endoflame", [<ore:petalRed>, <ore:petalRed>, <ore:petalOrange>, <ore:petalOrange>]);
mods.botania.Apothecary.addRecipe("bubbell", [<ore:petalCyan>, <ore:petalCyan>, <ore:petalCyan>, <ore:petalCyan>,<ore:dustRedstone>]);

mods.botania.Apothecary.addRecipe(<extrautils2:redorchid>, [<ore:dustRedstone>,<ore:dustRedstone>,<ore:dustRedstone>,<botania:dye:14>, <botania:dye:14>, <botania:dye:14>]);
mods.botania.Apothecary.addRecipe(<witchery:artichoke_seeds>, [<ore:powderMana>,<ore:powderMana>,<ore:powderMana>,<ore:petalCyan>, <ore:petalCyan>, <ore:petalCyan>]);
mods.botania.Apothecary.addRecipe(<witchery:snowbell_seeds>, [<ore:powderMana>,<ore:powderMana>,<ore:powderMana>,<ore:petalWhite>, <ore:petalWhite>, <ore:petalWhite>]);
mods.botania.Apothecary.addRecipe(<witchery:mandrake_seeds>, [<ore:powderMana>,<ore:powderMana>,<ore:powderMana>,<botania:dye:12>, <botania:dye:12>, <botania:dye:12>]);
mods.botania.Apothecary.addRecipe(<witchery:belladonna_seeds>, [<ore:powderMana>,<ore:powderMana>,<ore:powderMana>,<botania:dye:10>, <botania:dye:10>, <botania:dye:10>]);
mods.botania.Apothecary.addRecipe(<witchery:wormwood_seeds>, [<ore:powderMana>,<ore:powderMana>,<ore:powderMana>,<botania:dye:13>, <botania:dye:13>, <botania:dye:13>]);
mods.botania.Apothecary.addRecipe(<witchery:wolfsbane_seeds>, [<ore:powderMana>,<ore:powderMana>,<ore:powderMana>,<botania:dye:1>, <botania:dye:1>, <botania:dye:1>]);






mods.botania.Apothecary.addRecipe(<botania:lexicon>.withTag({}), [<thaumcraft:brain>,<ore:paper>,<ore:paper>, <ore:paper>, <ore:dyeGreen>, <ore:dyeGreen>]);
mods.botania.PureDaisy.addRecipe(<tfc:thatch>,<botania:livingwood>);
mods.botania.PureDaisy.addRecipe(<quark:gravisand>,<minecraft:sand>);

mods.botania.PureDaisy.addRecipe(<minecraft:redstone_block>,<minecraft:redstone_ore>);
mods.botania.PureDaisy.addRecipe(<minecraft:bedrock>,<botania:tinyplanetblock>);



recipes.addShaped(
    <botania:twigwand>.withLore(["Will have its color determined by the inputted petals", "Also works with the akashic tome"]), 
    [
        [null, <botania:petal:*>.marked("2")],
        [<botania:petal:*>.marked("1"), <botania:twigwand>.marked("wand")]
    ], 
    function(output, input, cInfo){
        return input.wand.updateTag({
            color1: input["1"].damage, 
            color2: input["2"].damage
        });
    } as IRecipeFunction
);

recipes.addShaped(<botania:twigwand>.withLore(["Will have its color determined by the inputted petals"]), 
    [
        [null, <botania:petal:*>.marked("1"), <ore:livingwoodTwig>],
        [null, <ore:livingwoodTwig>, <botania:petal:*>.marked("2")],
        [<ore:livingwoodTwig>, null, null]
    ], 
    function(output, input, cInfo){
        return <botania:twigwand>.withTag({
            color1: input["1"].damage, 
            color2: input["2"].damage
        });
    } as IRecipeFunction
);


for i in 0 to 16 {
    recipes.addShapeless(<botania:miniisland>.definition.makeStack(i), [<botania:shinyflower>.definition.makeStack(i), <botania:grassseeds>]);
}