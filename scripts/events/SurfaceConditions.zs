#reloadable
import crafttweaker.events.IEventManager;
import crafttweaker.block.IBlock;
import crafttweaker.item.IItemStack;
import crafttweaker.event.BlockPlaceEvent;
import crafttweaker.event.IEventCancelable;
import crafttweaker.event.PlayerInteractBlockEvent;
import crafttweaker.event.BlockNeighborNotifyEvent;
import crafttweaker.world.IBlockPos;
import crafttweaker.block.IBlockDefinition;
import crafttweaker.block.IBlockState;
import crafttweaker.world.IWorld;
import crafttweaker.world.IWorldInfo;

import native.net.minecraftforge.common.DimensionManager;


//Add tooltips before SC does its
	<thaumcraft:sapling_silverwood>.addTooltip(format.aqua("Needs to be planted in a Chunk with a Cinnabar Vein"));
//End

//Dim-Restriction Definition
	zenClass RestrictionEntry {
		val isWhitelist as bool; 
		val dims as int[];

		zenConstructor(isWhitelistIn as bool, dimsIn as int[]) {
			isWhitelist = isWhitelistIn;
			dims = dimsIn;
		}
	}
	static dimNames as string[int] = {
		0: "Overworld",
		-1:"Nether",
		1:"End",
		3:"Lunar Plane",
		-3: "Space",
		20:"Betweenlands",
		14676:"Emptiness",
		11:"Dream Realm",
		12:"Detroit",
		13:"Mirror Dimension"

	};

	static dimMap as RestrictionEntry[IBlockState] = {} as RestrictionEntry[IBlockState];


	function addRestriction (isWhitelist as bool, ignoreMeta as bool, dims as int[], item as IItemStack) {
		val entry as RestrictionEntry = RestrictionEntry(isWhitelist, dims);

		if !ignoreMeta {
			val blockstate as IBlockState = item.asBlock().definition.getStateFromMeta(item.asBlock().meta) as IBlockState;
			dimMap[blockstate] = entry;
		}
		else {
			for i in 0 to 16 {
				val varState = item.asBlock().definition.getStateFromMeta(i);
				dimMap[varState] = entry;
			}
		}
		
		addLabel(item, dims, isWhitelist);
	}


	function addLabel (item as IItemStack, dims as int[], whitelist as bool) {
		if !whitelist {
			item.addTooltip(format.darkRed(format.bold("Surface Conditions: NOT Placeable in")));
			for dim in dims{
				item.addAdvancedTooltip(function(item) {
					val dimName as string = dimNames[dim];
					return "§4-"+dimName;
				});
			}
		} else {
			item.addTooltip(format.darkAqua(format.bold("Surface Conditions: Placeable in")));
			for dim in dims{
				item.addAdvancedTooltip(function(item) {
					val dimName as string = dimNames[dim];
					return "§3-"+dimName;
				});
			}
		}
	}



	function isDenied(block as IBlock, world as IWorld) as bool {
		val blockstate = block.definition.getStateFromMeta(block.meta);

		val entry as RestrictionEntry = dimMap[blockstate]; 
		if isNull(entry){
			return false;
		}

		return entry.isWhitelist != (entry.dims has world.getDimension());
	}

	events.onPlayerInteractBlock(function(event as crafttweaker.event.PlayerInteractBlockEvent) {
		if(isNull(event.item)){
			return;
		}
		if(isNull(event.item.asBlock())){
			return;
		}

		if(isDenied(event.item.asBlock(), event.world)){
			event.cancel();
			event.player.sendRichTextStatusMessage(format.red("Surface Conditions not met, cannot place!"));
			event.player.setCooldown(event.item, 200);
			
			return;
		}
	});

	//anti-chese through fake players
	events.onBlockNeighborNotify(function(event as crafttweaker.event.BlockNeighborNotifyEvent) {
		if (isDenied(event.block, event.world)){
			print("Cheese- meet Grater");
			event.world.setBlockState(<blockstate:minecraft:air>, event.position);
			event.world.performExplosion(null, event.position.getX(),event.position.getY() , event.position.getZ(), 4.0, true, true);
			return;
		}
	});
//End

//Adding Restricted Blocks
	//flux-producing machines exclusive to realms with taint nests
	val thaumstuff = [
		<thaumcraft:smelter_basic>,
		<thaumcraft:smelter_thaumium>,
		<thaumcraft:smelter_void>,
		<thaumcraft:mirror>,
		<thaumcraft:mirror_essentia>,
		<thaumcraft:infusion_matrix>,
		<thaumcraft:stabilizer>
	] as IItemStack[];
	for item in thaumstuff {
		addRestriction(true, true, [0], item);
	}

	//tfc vein- related stuff
	addRestriction( true, true, [0], <thaumcraft:sapling_silverwood>);
	addRestriction( true, true, [0], <modularmachinery:burnerdrill_t1_controller>);

	//nether-exclusives (dawnstone-related machinery)
	val netherStuff = [
		<embers:ember_injector>,
		<embers:reactor>,
		<embers:alchemy_tablet>,
		<embers:alchemy_pedestal>,
		<embers:inferno_forge>,
		<tconstruct:smeltery_controller>
	] as IItemStack[];
	for item in netherStuff {
		addRestriction(true, true, [-1], item);
	}

	val netherStuffWithMeta = [
		<mekanism:basicblock:15>,
		<mekanism:basicblock2>,
		<mekanism:basicblock:14>,
			<embers:combustor:0>,
		<embers:catalyzer:0>
		
	] as IItemStack[];
	for item in netherStuffWithMeta {
		addRestriction(true, false, [-1], item);
	}

	<embers:ingot_dawnstone>.addTooltip(format.yellow("It cries out for the Heat of the Nether"));



	//water generators that are prohibited in the nether and other waterless worlds
	val waterstuff = [
		<thaumcraft:everfull_urn>//,
		//<magneticraft:water_generator>
	] as IItemStack[];

	for item in waterstuff {
		addRestriction(false, true, [-1], item);
	}

	//stuff exclusive to the Lunar Plane ("Flatland")
	for item in [
		<mekanism:machineblock2:10>,
		<mekanismgenerators:generator:6>

	] as IItemStack[]
	{
		addRestriction(true, false, [3], item);
	}

	for item in [
		<minecraft:piston>,
		<minecraft:sticky_piston>


	] as IItemStack[]
	{
		addRestriction(false, false, [3], item);
	}
//End









