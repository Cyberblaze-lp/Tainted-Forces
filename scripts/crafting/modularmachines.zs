#reloadable
import crafttweaker.block.IBlock;
import crafttweaker.block.IBlockState;
import crafttweaker.container.IContainer;
import crafttweaker.data.IData;
import crafttweaker.entity.IEntityLivingBase;
import crafttweaker.item.IIngredient;
import crafttweaker.item.IItemStack;
import crafttweaker.item.WeightedItemStack;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.potions.IPotion;
import crafttweaker.util.IAxisAlignedBB;
import crafttweaker.util.Math;
import crafttweaker.world.IBlockPos;
import crafttweaker.world.IFacing;
import mods.jei.JEI;
import mods.modularmachinery.IMachineController;                                                                  
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.Sync;
import mods.randomtweaker.jei.IJeiPanel;
import mods.randomtweaker.jei.IJeiRecipe;
import mods.randomtweaker.jei.IJeiUtils;
import mods.terrafirmacraft.ItemRegistry;
import mods.zenutils.IByteBuf;
import mods.zenutils.NetworkHandler;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileInventory;
import native.hellfirepvp.modularmachinery.common.tiles.TileItemInputBus;
import native.net.dries007.tfc.api.capability.food.CapabilityFood;
import native.net.dries007.tfc.api.capability.food.IFood;
import native.net.dries007.tfc.objects.blocks.stone.BlockOreTFC;
import native.net.dries007.tfc.objects.items.metal.ItemOreTFC;
import native.net.dries007.tfc.world.classic.worldgen.WorldGenOreVeins;
import native.net.dries007.tfc.util.calendar.CalendarTFC;
import native.net.minecraft.tileentity.TileEntity;
import thaumcraft.aspect.CTAspectStack;



mods.modularmachinery.RecipeBuilder.newBuilder("basicflux", "calcifier_t0", 300)
.addItemInput(<ore:powderMana>*8)
.addItemOutput(<tfc:powder/flux>)
.addFluxOutput(2,0)
.build();

mods.modularmachinery.RecipeBuilder.newBuilder("basicQuicksilver", "calcifier_t0", 300)
.addItemInput(<ore:dustRedstone>*4)
.addItemOutput(<thaumcraft:nugget:5>)
.addFluxOutput(0.25f,0)
.build();

//Cooling Tower

    //ic2 boiler to tower ratio should be ~ 16:1
    function addCloudsServer (controller as TileEntity) as void
    {
        /*
        if mods.ctutils.utils.Math.getRandom().nextInt(0, 2) != 0
        {
            return;
        }
        */
        var facing = IFacing.north;
        
        val block = controller.getWorld().getBlockState(controller.getPos());

        if block.wrapper.meta == 0
        {
            facing = IFacing.south;
        }
        else if block.wrapper.meta == 1
        {
            facing = IFacing.west;
        }
        else if block.wrapper.meta == 2
        {
            facing = IFacing.north;
        }
        else if block.wrapper.meta == 3
        {
            facing = IFacing.east;
        }

        
        val offset as IBlockPos = controller.getPos().wrapper   
        .getOffset(facing, -15)
        .getOffset(IFacing.up(), 22);
        
        //See modularmachines_client.zs for the client-side handling
        Sync.addSyncTask(
            function(){
                NetworkHandler.sendToAllAround(
                    "spawn_condensation_cloud",
                    offset.getX(),
                    offset.getY(),
                    offset.getZ(),
                    256.0d,
                    controller.getWorld().wrapper.getDimension(),
                    function(buffer as IByteBuf){
                        buffer.writeBlockPos(offset);
                    }
                );
            }
        );
                                
                                
    }
        


    mods.modularmachinery.RecipeBuilder.newBuilder("coolingtowerrecipe_waterfromSteamW", "cooling_tower_t2", 5)
    .addFluidInput(<liquid:water>*2000)
    .addFluidInput(<liquid:steam>*500)
    .addItemOutput(<thebetweenlands:items_misc:27>)
    .setChance(0.65)
    .addFluidOutput(<liquid:ic2distilled_water>*200)
    .addStartHandler(function (event as RecipeStartEvent){
        addCloudsServer(event.controller);
    })
    .build();
//Done!


//Buner Drill
    //Helper functions
    <modularmachinery:blockcasing:4>.displayName = "Firebox Casing";

    function checkVeins (iblockstate as IBlockState, controller as IMachineController, pos as IBlockPos) as IItemStack
    {
        val block as BlockOreTFC= iblockstate.getBlock().native as BlockOreTFC;
        val chunkX as int = Math.floor(pos.x as float /16.0) as int;
        val chunkZ as int = Math.floor(pos.z as float /16.0) as int;
        val veins = WorldGenOreVeins.getNearbyVeins(chunkX, chunkZ, controller.world.getWorldInfo().seed as long, 2);

        for vein in veins
        {
            if block.ore == vein.getType().getOre()
            {
                var item as IItemStack = ItemOreTFC.get(block.ore, 1) as IItemStack;
                return item; 
            }
        }
        return native.IItemStack.EMPTY;
    }

    function lookForOre(controller as IMachineController) as IItemStack
    {
        val offset = controller.pos
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.down(), 3);

        val iblockstate = controller.world.getBlockState(offset);
        val blockstate = iblockstate.native;
        
        if (isNull(blockstate) || isNull(blockstate.getBlock()))
        {
            return native.IItemStack.EMPTY;
        }

        
        var item as IItemStack  = native.IItemStack.EMPTY;
        if iblockstate.getBlock().definition.id has "tfc:ore/"
        {
            item = checkVeins(iblockstate, controller, offset) as IItemStack;
        }

        return item;
    }

    function setPower(power as float, controller as IMachineController) as void
    {
        val drillPos = controller.pos
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.down(), 1);
        val drill as IBlock = controller.world.getBlock (drillPos.x, drillPos.y, drillPos.z);

        val data = drill.data;
        val map1 as IData = {
            mech_power : power
        };
        val powerIn = data.memberGet("mech_power");

        val datamod as IData = ((data -"mech_power") + map1);

        controller.world.setBlockState(controller.world.getBlockState(drillPos), datamod, drillPos);
    }

    function isPowerEnough(powerMin as float, controller as IMachineController) as bool
    {
        val actuPos = controller.pos
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.down(), -1);
        val actu as IBlock = controller.world.getBlock (actuPos.x, actuPos.y, actuPos.z);
        if actu.definition.id has "modularmachinery"
        {
            return false;
        }

        val data = actu.data;
        val powerIn = data.memberGet("mech_power1");
        return powerIn >= powerMin;

    }


    function setFireboxState(meta as int, controller as IMachineController) as void
    {
        val pos1 =  controller.pos
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.up(), 1)
            .getOffset(IFacing.north, 1);
        val state as IBlockState = <modularmachinery:blockcasing>.asBlock().definition.getStateFromMeta(meta);
        if controller.world.getBlockState(pos1) == state
        {
            return;
        }
        
        val pos2 =  controller.pos 
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.up(), 1)
            .getOffset(IFacing.south, 1);
        val pos3 =  controller.pos 
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.up(), 1)
            .getOffset(IFacing.east, 1);
        val pos4 =  controller.pos 
            .getOffset(controller.facing, -1)
            .getOffset(IFacing.up(), 1)
            .getOffset(IFacing.west, 1);


        
        Sync.addSyncTask(function(){
            for pos in [pos1, pos2, pos3, pos4]
            {
                var data = controller.world.getBlock(pos).data;
                var blockstate = controller.world.getBlockState(pos).block.definition.getStateFromMeta(meta);
                controller.world.setBlockState(blockstate, data, pos);
            }
        });
    }


    //Perditio Drill
    mods.modularmachinery.RecipeBuilder.newBuilder("perditioDrilling", "burnerdrill_t1", 100, 20, false)
    .addItemOutput(<betterquesting:placeholder>)
    .addItemModifier(function(controller as IMachineController, item as IItemStack) as IItemStack {
    
        if isNull (controller.customData)||isNull (controller.customData.item)
        {
            return null;
        }
        val itemOut as IItemStack = itemUtils.getItem(controller.customData.item as string);
        return itemOut;

    })
    .addItemInput(<thaumcraft:alumentum>)
    .setChance(1.5/32)
    .addAspectInput("perditio", 1)
    .addStartHandler(function (event as RecipeStartEvent){
        setFireboxState(4, event.controller);
        val item = lookForOre(event.controller);
        if !isNull(item)
        {
            val map1 as IData = {
                "item" : item.definition.id
            };
            event.controller.customData = map1;
            setPower(30.0, event.controller);
        }
        else 
        {
            val map1 as IData = {
                "item" : ""
            };
            event.controller.customData = map1;
        }
    })
    .addFinishHandler(function (event as RecipeFinishEvent){
        setPower(0.0, event.controller);
        event.controller.world.catenation()
        .sleep(2)
        .then(function(world, context){
            if event.controller.isWorking
            {
                return;
            }
            
            setFireboxState(2, event.controller);

        })
        .start();
    })
    .build();



    //Basic drilling
    mods.modularmachinery.RecipeBuilder.newBuilder("basicDrilling", "burnerdrill_t1", 300)

    .addItemOutput(<betterquesting:placeholder>)
    .addItemModifier(function(controller as IMachineController, item as IItemStack) as IItemStack {
        if isNull (controller.customData)||isNull (controller.customData.item)
        {
            return null;
        }
        val itemOut as IItemStack = itemUtils.getItem(controller.customData.item);
        return itemOut;
    })
    .addItemInput(<thaumcraft:alumentum>)
    .setChance(1.5/32)
    .addStartHandler(function (event as RecipeStartEvent){
        setFireboxState(4, event.controller);
        val item = lookForOre(event.controller);
        if !isNull(item)
        {
            val map1 as IData = {
                "item" : item.definition.id
            };
            event.controller.customData = map1;
            setPower(10.0, event.controller);
        }
        else 
        {
            val map1 as IData = {
                "item" : ""
            };
            event.controller.customData = map1;
        }
    })
    .addFinishHandler(function (event as RecipeFinishEvent){
        setPower(0.0, event.controller);
        event.controller.world.catenation()
        .sleep(2)
        .then(function(world, context){
            if event.controller.isWorking
            {
                return;
            }
            
            setFireboxState(2, event.controller);

        })
        .start();
    })
    .build();


    //Mechanical
    mods.modularmachinery.RecipeBuilder.newBuilder("basicDrillingMech", "burnerdrill_t1", 3)
    .addPostCheckHandler(function(event as RecipeCheckEvent)
    {
        if !isPowerEnough(20.0f, event.controller)
        {
            event.setFailed("no power or attempting to use solid fuel recipe");
        }

    })
    .addPreTickHandler(function(event as RecipeTickEvent)
    {
        if !isPowerEnough(20.0f, event.controller)
        {
            event.setFailed(false, "No power or attempting to use solid fuel recipe");
        }

    })
    .addItemOutput(<betterquesting:placeholder>)
    .addItemModifier(function(controller as IMachineController, item as IItemStack) as IItemStack {
    
        if isNull (controller.customData)||isNull (controller.customData.item)
        {
            return null;
        }
        val itemOut as IItemStack = itemUtils.getItem(controller.customData.item as string);
        return itemOut;
    })
    .setChance(1.0f/50)
    .addStartHandler(function (event as RecipeStartEvent){
        val item = lookForOre(event.controller);
        if !isNull(item)
        {
            val map1 as IData = {
                "item" : item.definition.id
            };
            event.controller.customData = map1;
            setPower(20.0, event.controller);
        }
        else 
        {
            val map1 as IData = {
                "item" : ""
            };
            event.controller.customData = map1;
        }
    })
    .addFinishHandler(function (event as RecipeFinishEvent){
        setPower(0.0, event.controller);
        
            
        setFireboxState(2, event.controller);

        })
    .build();
//Done!

//Heat Exchanger
    //helper functions
    //unused rn
    function getOxidation(controller as IMachineController) as int
    {
        val pos as IBlockPos = controller.pos.getOffset(controller.facing, -2);
        var counter as int = 16;
        for i in -3 to 4
        {
           counter = counter - controller.world.getBlockState(pos.getOffset(controller.facing.rotateY(), i)).meta;
        }
        return counter;
        
    }

    //recipes
    mods.modularmachinery.RecipeBuilder.newBuilder("heatexchangerrecipe_water", "heat_exchanger_t2", 40)
    .addFluidInput(<liquid:water>*800)
    .addFluidInput(<liquid:ic2hot_coolant>*500)
    .addFluidOutput(<liquid:steam>*4000)
    .addFluidOutput(<liquid:ic2coolant>*500)
    .build();

    mods.modularmachinery.RecipeBuilder.newBuilder("heatexchangerrecipe_distilledwater", "heat_exchanger_t2", 20)
    .addFluidInput(<liquid:ic2distilled_water>*160)
    .addFluidInput(<liquid:ic2hot_coolant>*500)
    .addFluidOutput(<liquid:steam>*8000)
    .addFluidOutput(<liquid:ic2coolant>*500)
    .build();
//Done!

//Entropy Chamber
    //helper functions
    

    static recipeSpoilMap as IItemStack[string]={}; 
    val s as IJeiPanel = JEI.createJei("spoilage", "Item Spoilage");

    s.setBackground(mods.randomtweaker.jei.IJeiUtils.createBackground(105, 32));
    s.setModid("tfc");
    s.setIcon(<minecraft:clock>);

    s.addSlot(IJeiUtils.createItemSlot( 0, 8, true));
    s.addSlot(IJeiUtils.createItemSlot( 80, 6, false));
    s.addElement(IJeiUtils.createArrowElement(40, 7, 0));
    s.addRecipeCatalyst(<minecraft:clock>);
    s.register();

    function decayMod(ticksToDecay as int) as float
    {
        return 22.0f*24000.0f/ticksToDecay as float;
    }

    function addSpoilResultSimple(output as IItemStack,  input as IItemStack) as void
    {
        recipeSpoilMap[input.definition.id +toString(input.metadata)] = output;
        val v1 as IJeiRecipe = JEI.createJeiRecipe("spoilage");
        v1.addInput(input)
        .addOutput(output)
        .build();
    }
    function addSpoilResult(output as IItemStack, input as IItemStack, time as int)
    {
        addSpoilResultSimple(output, input);
        ItemRegistry.registerFood(input, 0, 0.0, 0.0, decayMod(time), 0.0, 0.0, 0.0, 0.0, 0.0);
    }


    
    function checkSpoiled(controller as IMachineController, rawInputs as IIngredient[], replaceSpoiled as bool) as bool
    {
        val exemptions as IItemStack[]=
        [
            <contenttweaker:taint_nutrients>
        ];
        var counter as double = 0.0;
        var acc as double = 0.0;
        val inputs = IIngredient.getEmpty().orArray(rawInputs);
        val positions as IBlockPos[] = [
        controller.pos.getOffset(controller.facing, -2),
        controller.pos.getOffset(controller.facing, -1).getOffset(controller.facing.rotateY(), -1),
        controller.pos.getOffset(controller.facing, -1).getOffset(controller.facing.rotateY(), 1)
        ];
        for pos in positions 
        {
            var nativeTE as TileEntity = controller.world.native.getTileEntity(pos.native);

            if(!(nativeTE instanceof TileItemInputBus))
            {
                continue;
            }
            val bus as TileItemInputBus = nativeTE as TileItemInputBus;
            val inventory = bus.getInventory();
            val slotCount as int = inventory.getSlots();
            for i in 0 to slotCount {
                val stackInInv as IItemStack = inventory.getStackInSlot(i).wrapper;
                
                if(inputs.matches(stackInInv))
                {
                    if stackInInv.isRotten()
                    {
                        val amount = stackInInv.amount;
                        val spoiledItem as IItemStack = recipeSpoilMap[stackInInv.definition.id+toString(stackInInv.damage)];
                        inventory.setStackInSlot(i, (spoiledItem*amount).native);
                        
                        val map2 as IData = {
                        "freshness" : 0.0d
                        };
                        controller.customData = map2;
                        return true;
                    }
                    else if !isNull(stackInInv.native.getCapability(CapabilityFood.CAPABILITY, null)) && !(exemptions has stackInInv)
                    {
                        val cap as IFood = stackInInv.native.getCapability(CapabilityFood.CAPABILITY, null);
                        val R as double = cap.getRottenDate() as double;
                        val T as double = CalendarTFC.PLAYER_TIME.getTicks() as double;
                        val C as double = cap.getCreationDate() as double;
                        val freshness as double = (R-T)/(R-C);
                        counter +=1.0;
                        acc += freshness;
                    }
                }
            }
        }
        if counter < 0.5
        {
            counter = 1.0;
        }
        val map1 as IData = 
        {
            "freshness" : acc/counter
        };
        controller.customData = map1;
        return false;
    }
    
    function spawnTendrils(controller as IMachineController, effect as IPotion, time as int)
    {
        val effect1 = effect.makePotionEffect(time*5, 0, false, true);
        val resist = <potion:minecraft:resistance>.makePotionEffect(max(2000,time*6), 40 ,true, false) as crafttweaker.potions.IPotionEffect;

        val pos = controller.pos.getOffset(controller.facing, -1);
        var counter as int = 0;
        val Entities = controller.world.getEntitiesWithinAABB(IAxisAlignedBB.create(pos.x - 0.5, pos.y , pos.z - 0.5 , pos.x+1.5, pos.y+2.5, pos.z+1.5));
        for entity in Entities
        {
            if(entity.hasDefinition(<entity:thaumcraft:taintacletiny>))
            {
               val living as IEntityLivingBase= entity;
               
               
               living.addPotionEffect(resist);
               resist.performEffect(living);
               living.addPotionEffect(effect1);
               effect1.performEffect(living);
                counter +=1;
            }
        }
        for i in counter to 5
        {
            val tendril = <entity:thaumcraft:taintacletiny>.createEntity(controller.world);
            val x =pos.x as float +0.2f +(mods.ctutils.utils.Math.getRandom().nextInt(0, 127) as float )*0.6/128.0f;
            val z =pos.z as float as double +0.2f+ (mods.ctutils.utils.Math.getRandom().nextInt(0, 127) as float)*0.6/128.0f;
            val y= pos.y as float+1.0625f;

            tendril.position3f =crafttweaker.util.Position3f.create(x,y,z);
            controller.world.spawnEntity(tendril);
            
            val living2 as IEntityLivingBase = tendril;
            living2.addPotionEffect(resist);
            resist.performEffect(living2);
            living2.addPotionEffect(effect1);
            effect1.performEffect(living2);
        }
    
    }

    //recipes
    function addEChamberRecipe(name as string, time as int, outputItems as WeightedItemStack[], inputItems as WeightedItemStack[], outputFluids as ILiquidStack[], inputFluids as ILiquidStack[],inputAspects as CTAspectStack[], effect as IPotion, resetFreshness as bool)
    {
       var inputItemStacks as IItemStack[] = [];
       val recipe = mods.modularmachinery.RecipeBuilder.newBuilder(name, "entropy_chamber_t5", time);
        for item in outputItems
        {
            recipe.addItemOutput(item.stack).setChance(item.chance)
            .addItemModifier(function(controller as IMachineController, item as IItemStack) as IItemStack 
            {
                val itemNat = item.native;
                val itemMod = CapabilityFood.updateFoodDecayOnCreate(itemNat);
                if resetFreshness
                {
                    return itemMod.wrapper;
                }

                var freshness as double = 0.0;
                if isNull (controller.customData)||isNull (controller.customData.freshness)
                {
                    freshness = 0.5;
                }
                else
                {
                    freshness =(controller.customData.freshness as double);
                }
                val cap as IFood = itemNat.getCapability(CapabilityFood.CAPABILITY, null);
                val R as long = cap.getRottenDate();
                val T as long = CalendarTFC.PLAYER_TIME.getTicks();
                val newDate as long = T-((0.87-freshness) * (R-T) as long);
                cap.setCreationDate(newDate);
                return itemMod.wrapper;


                return item;
            });
        }
        for item in inputItems
        {
            recipe.addItemInput(item.stack).setChance(item.chance);
            inputItemStacks = inputItemStacks.add(item.stack);
        }
        for aspect in inputAspects
        {
            recipe.addAspectInput(aspect.internal.name.toLowerCase(), aspect.amount);
        }
        for fluid in outputFluids
        {
            recipe.addFluidOutput(fluid);
        }
        for fluid in inputFluids
        {
            recipe.addFluidInput(fluid);
        }
        recipe.addPostCheckHandler(function(event as mods.modularmachinery.RecipeCheckEvent){
            
        if checkSpoiled(event.controller, inputItemStacks, true)
        {
            event.setFailed("One or more Item inputs are decayed!");
        }
        else
        {
                spawnTendrils(event.controller,effect, time);
        }
        });
        recipe.build();
    }

    addEChamberRecipe("betterOliveOil",20,[],[<contenttweaker:taint_nutrients>%20,<tfc:food/olive>],[<liquid:olive_oil_water>*375],[],[], <potion:minecraft:luck>, true);
    addEChamberRecipe("nutrients1",100,[<contenttweaker:taint_nutrients>],[<witchery:null_catalyst>*8],[],[],[<aspect:vitium>*10], <potion:thaumcraft:fluxtaint>, true);
    addEChamberRecipe("nutrients2",40,[<contenttweaker:taint_nutrients>*9],[<contenttweaker:taint_nutrients>%40,<minecraft:chorus_fruit_popped>*4, <thaumcraft:curio:5>],[],[],[], <potion:thaumcraft:fluxtaint>, false);
    addEChamberRecipe("nutrients3",50,[<contenttweaker:taint_nutrients>*60],[<contenttweaker:taint_nutrients>%50,<integrateddynamics:crystalized_chorus_chunk>*5, <thaumcraft:curio:5>*2],[],[],[], <potion:thaumcraft:fluxtaint>, false);
    addEChamberRecipe("chorusjuicing",20,[<minecraft:chorus_fruit_popped>*3, <minecraft:chorus_flower>%10],[<contenttweaker:taint_nutrients>%20,<minecraft:chorus_fruit>],[],[],[], <potion:minecraft:jump_boost>, false);
    addEChamberRecipe("choruscrystals",80,[<integrateddynamics:crystalized_chorus_chunk>],[<contenttweaker:taint_nutrients>%80,<minecraft:chorus_fruit_popped>*6,<thaumicaugmentation:material:5>*8],[],[],[], <potion:minecraft:levitation>, false);
    addEChamberRecipe("voidseedcloning", 100, [<thaumcraft:void_seed>*3],[<contenttweaker:taint_nutrients>,<thaumcraft:void_seed>, <minecraft:chorus_fruit_popped>*10],[],[],[],<potion:minecraft:blindness>, true);
    addEChamberRecipe("voidmetal", 100, [<thaumcraft:ingot:1>],[<contenttweaker:taint_nutrients>,<thaumcraft:void_seed>, <contenttweaker:taint_tendril>],[],[],[<aspect:metallum>*8],<potion:minecraft:blindness>, true);
    addEChamberRecipe("morb", 200, [<thermalexpansion:morb>],[<contenttweaker:taint_nutrients>*2,<thaumcraft:void_seed>, <witchery:null_catalyst>*12],[],[],[<aspect:vinculum>*5],<potion:minecraft:haste>, true);
    addEChamberRecipe("null_leather", 200, [<witchery:nullified_leather>],[<contenttweaker:taint_nutrients>*2,<thaumcraft:void_seed>*2, <thaumicaugmentation:material:5>*6, <minecraft:leather>*2],[],[],[],<potion:minecraft:speed>, true);
    
    //Spoilage Input -> output recipes

    val sd1 = mods.modularmachinery.RecipeBuilder.newBuilder("spoilage_dump_1", "entropy_chamber_t5", 1, 200000);
    sd1.addItemInput(<witchery:null_catalyst>);
    sd1.addItemOutput(<witchery:null_catalyst>);
    sd1.build();

    val sd2 = mods.modularmachinery.RecipeBuilder.newBuilder("spoilage_dump_1", "entropy_chamber_t5", 1, 200001);
    sd2.addItemInput(<betternether:gray_mold>);
    sd2.addItemOutput(<betternether:gray_mold>);
    sd2.build();

    val sd3 = mods.modularmachinery.RecipeBuilder.newBuilder("spoilage_dump_1", "entropy_chamber_t5", 1, 200002);
    sd3.addItemInput(<contenttweaker:taint_tendril>);
    sd3.addItemOutput(<contenttweaker:taint_tendril>);
    sd3.build();


    addSpoilResultSimple(<betternether:gray_mold>,<tfc:food/olive>);
    addSpoilResult(<witchery:null_catalyst>,<contenttweaker:taint_nutrients>, 10000);
    addSpoilResult(<witchery:null_catalyst>, <thaumcraft:void_seed>, 18000);
    addSpoilResult(<witchery:null_catalyst>, <minecraft:chorus_fruit>, 48000);
    addSpoilResult(<witchery:null_catalyst>, <minecraft:chorus_fruit_popped>, 4500);
    addSpoilResult(<witchery:null_catalyst>, <thaumicaugmentation:material:5>, 5500);
    addSpoilResult(<witchery:null_catalyst>, <integrateddynamics:crystalized_chorus_chunk>, 48000);
    addSpoilResult(<witchery:null_catalyst>, <minecraft:dragon_breath>, 8500);
    addSpoilResult(null, <contenttweaker:taint_tendril>, 3500);
    addSpoilResult(null, <contenttweaker:taint_goo>, 3500);
    addSpoilResult(<witchery:null_catalyst>, <contenttweaker:taint_goo>, 3500);
    addSpoilResult(<contenttweaker:taint_tendril>, <thaumcraft:curio:5>, 12000);
    addSpoilResult(<witchery:null_catalyst>,<betternether:bone_mushroom>, 2500);


    
//Done!





