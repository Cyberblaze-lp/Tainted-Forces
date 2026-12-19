#reloadable
import crafttweaker.event.BlockHarvestDropsEvent;
import crafttweaker.event.BlockNeighborNotifyEvent;
import crafttweaker.world.IBlockPos;
import crafttweaker.block.IBlockDefinition;
import crafttweaker.block.IBlockState;
import crafttweaker.world.IWorld;
import crafttweaker.world.IWorldInfo;

events.onBlockHarvestDrops(function(event as BlockHarvestDropsEvent){
if (event.silkTouch || isNull(event.block) || event.block.definition.id !="minecraft:deadbush"){
    return;
}
event.addItem(<botania:livingwood>);
event.addItem(<minecraft:stick>*5);


});

//make lava in the nether renewable (and really really scary)
events.onBlockNeighborNotify(function(event as crafttweaker.event.BlockNeighborNotifyEvent) {
    if (event.world.getDimension()==-1 && event.position.y <=31 && event.block.definition.id == "minecraft:flowing_lava" && event.block.meta !=0)
    {
        event.world.setBlockState(<block:minecraft:flowing_lava>,event.position);
    }
});