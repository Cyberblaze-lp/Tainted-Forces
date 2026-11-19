#reloadable
import crafttweaker.event.BlockHarvestDropsEvent;

events.onBlockHarvestDrops(function(event as BlockHarvestDropsEvent){
if (event.silkTouch || isNull(event.block) || event.block.definition.id !="minecraft:deadbush"){
    return;
}
event.addItem(<botania:livingwood>);
event.addItem(<minecraft:stick>*5);


});