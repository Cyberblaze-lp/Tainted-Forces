#reloadable
import crafttweaker.event.BlockHarvestDropsEvent;
import crafttweaker.event.BlockNeighborNotifyEvent;
import crafttweaker.world.IBlockPos;
import crafttweaker.block.IBlockDefinition;
import crafttweaker.block.IBlockState;
import crafttweaker.world.IWorld;
import crafttweaker.world.IWorldInfo;
import crafttweaker.event.BlockBreakEvent;
import crafttweaker.liquid.ILiquidStack;
import mods.ctutils.world.IGameRules;
import mods.ctutils.utils.Math;
import crafttweaker.world.IFacing;

// buff dead bush drops
    events.onBlockHarvestDrops(function(event as BlockHarvestDropsEvent){
    if (event.silkTouch || isNull(event.block) || event.block.definition.id !="minecraft:deadbush"){
        return;
    }
    event.addItem(<botania:livingwood>);
    event.addItem(<minecraft:stick>*5);


    });
//End
//make lava in the nether renewable (and really really scary)
    events.onBlockNeighborNotify(function(event as BlockNeighborNotifyEvent) {
        if (event.world.getDimension()==-1 && event.position.y <=31 && event.block.definition.id == "minecraft:flowing_lava" && event.block.meta !=0)
        {
            event.world.setBlockState(<block:minecraft:flowing_lava>,event.position);
        }
    });
//End

//nether eyestalks become molten cobalt upon harvest

    mods.inworldcrafting.FireCrafting.addRecipe(<betternether:eye_seed>, <betternether:eye_seed>, 6000);

    events.onBlockHarvestDrops(function(event as BlockHarvestDropsEvent){
        if (event.block.definition.id == "betternether:block_eyeball")
        {
            print("eyeball destroyed");
            event.world.catenation()
                    .sleep(1)
                    .then(function(world, context){
                        event.world.setBlockState(<fluid:cobalt>.definition.block.definition.getStateFromMeta(0),event.position);
                    })
                    .start();
            
        }
    });
//End

//Ardite Fluid Lottery
    global liquids as ILiquidStack[] =
    [
        <liquid:alchemical_redstone>,
        <liquid:lava>,
        <liquid:glowstone>,
        <liquid:glass>,
        <liquid:bismuth>,
        <liquid:cryotheum>,
        <liquid:liquid_death>,
        <liquid:lead>,
        <liquid:steam>,
        <liquid:crude_oil>
    ] as ILiquidStack[];

    global facings as IFacing[] =
    [
            IFacing.up,
            IFacing.down,
            IFacing.north,
            IFacing.south,
            IFacing.east,
            IFacing.west
        ];


    function iterateFluid(world as IWorld){
        val rules =world.getGameRules();
        var i as int = Math.getRandom().nextInt(0,2);
        var j as int = -1;
        while j<0 || j == rules.getInt("index0") || j== rules.getInt("index1")
        {
            j= Math.getRandom().nextInt(0, liquids.length);
        }
        rules.setOrCreateGameRule("index"+toString(i), j);
    }

    events.onBlockNeighborNotify(function(event as BlockNeighborNotifyEvent) {
        if !event.world.getDimension()==-1
        {
            return;
        }
        val rules =event.world.getGameRules();
        var is as int = -1;
        var js as int = -1;
        for i, liquid in liquids
        {
            if(liquid.definition.block.definition.id == event.block.definition.id)
            {
                is = i;
                break;
            }
            
        }
        if is <0
        {
            return;
        }
        

        var flag as bool = false;
        for facing in facings
        {
            if(flag)
            {
                break;
            }
            for j, liquid in liquids
            {
                if(liquid.definition.block.definition.id == event.world.getBlock(event.position.getOffset(facing, 1)).definition.id && is != j)
                {
                    flag = true;
                    js = j;
                    break;
                }
            }
        }
        if js <0
        {
            return;
        }

        rules.setOrCreateGameRule("index0", rules.getInt("index0"));
        rules.setOrCreateGameRule("index1", max(rules.getInt("index1"), 1-rules.getInt("index0")));

        rules.setOrCreateGameRule("index0", min(rules.getInt("index0"),9));
        rules.setOrCreateGameRule("index1", min(rules.getInt("index1"),9));
        

        var hasCatalyst as bool = false;
        for facing in facings
        {
            if event.world.getBlock(event.position.getOffset(facing, 1)).definition.id== <block:botania:alchemycatalyst>.block.definition.id
            {
                hasCatalyst= true;
                event.world.setBlockState(<block:minecraft:air>,event.position.getOffset(facing, 1));
                break;
            }
        }
        
        

        if hasCatalyst && ((is == rules.getInt("index0") || is == rules.getInt("index1")) && (js == rules.getInt("index0") || js == rules.getInt("index1")))
        {
            iterateFluid(event.world);
            event.world.setBlockState(<block:tconstruct:ore:1>,event.position);
        }
        else
        { 
            event.world.setBlockState(<block:minecraft:netherrack>,event.position);
        }
    });
//End

//Update iron Axles when moved
    events.onBlockNeighborNotify(function(event as BlockNeighborNotifyEvent){
        if !(event.block.definition.id has "mysticalmechanics:axle_iron") && !(event.block.definition.id has "rustichromia:axle_wood")
        {
            return;
        }

        val te as native.mysticalmechanics.tileentity.TileEntityAxle = event.world.native.getTileEntity(event.position.native) as native.mysticalmechanics.tileentity.TileEntityAxle;
        
        te.updatePower();

    });