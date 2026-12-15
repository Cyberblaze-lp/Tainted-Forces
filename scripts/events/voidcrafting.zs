#reloadable
import crafttweaker.entity.IEntityItem;
import crafttweaker.item.IItemStack;
import mods.zenutils.event.EntityRemoveEvent;

import mods.jei.JEI;
import mods.randomtweaker.jei.IJeiPanel;
import mods.randomtweaker.jei.IJeiUtils;
import mods.randomtweaker.jei.IJeiRecipe;

static recipeMap as IItemStack[string]={} as IItemStack[IItemStack]; 
val v as IJeiPanel = JEI.createJei("voidcraft", "Throw in Emptiness Void");

v.setBackground(mods.randomtweaker.jei.IJeiUtils.createBackground(105, 32));
v.setModid("thaumicaugmentation");
v.setIcon(<bloodmagic:component:4>);

v.addSlot(IJeiUtils.createItemSlot( 0, 8, true));
v.addSlot(IJeiUtils.createItemSlot( 80, 6, false));
v.addElement(IJeiUtils.createArrowElement(40, 7, 0));
v.addRecipeCatalyst(<thaumicaugmentation:stone>);
v.register();

function addVoidCraft(output as IItemStack ,  input as IItemStack) as void
{
    recipeMap[input.definition.id +toString(input.metadata)] = output;
    val v1 as IJeiRecipe = JEI.createJeiRecipe("voidcraft");
    v1.addInput(input)
    .addOutput(output)
    .build();
}
events.onEntityRemove(function(event as EntityRemoveEvent){
    
    if event.entity.y >-30 ||event.world.isRemote()
    {
        return;
    }
    if (event.entity.definition.id != <entity:minecraft:item>.id||event.world.getDimension() != 14676)
    {
        return;
    }

    val item as IEntityItem = event.entity;
    val input as IItemStack = item.item as IItemStack;
    val output =recipeMap[input.definition.id +toString(input.metadata)];
    if(isNull(output))
    {
        return;
    }
    
    server.commandManager.executeCommandSilent(event.entity, "summon thaumcraft:specialitem ~ -36 ~ {Item:{id:\""+ output.definition.id +"\",Count:"+toString(output.amount * input.amount) +",Damage:"+ toString(output.metadata)+ "}}");



});

addVoidCraft(<minecraft:ender_pearl>, <thaumcraft:void_seed>);
addVoidCraft(<thaumicaugmentation:material:5>,<witchery:null_catalyst>);
addVoidCraft(<botania:manaresource:5>*2,<botania:manaresource:5>);
