#reloadable
import crafttweaker.event.PlayerInteractEntityEvent;
import crafttweaker.entity.IEntityLivingBase;
import crafttweaker.liquid.ILiquidDefinition;
import crafttweaker.entity.IEntityDefinition;
import crafttweaker.item.IItemStack;
import crafttweaker.liquid.ILiquidStack;
import mods.zenutils.LiquidHandler;
import crafttweaker.item.IMutableItemStack;
import crafttweaker.player.IPlayer;
import crafttweaker.data.IData;

static FuelMap as int[ILiquidDefinition] = {};
// 0 -> monopropellant
// 1 -> bipropellant
// 2 -> oxidizer
// 3 -> nuclear
for monopropellant in [
	<liquid:rocketfuel>
	
]
{
	FuelMap[monopropellant.definition] = 1;
}
for bipropellant in [
	<liquid:hydrogen>
	
]
{
	FuelMap[bipropellant.definition] = 2;
}
for oxidizer in [
	<liquid:oxygen>

]
{
	FuelMap[oxidizer.definition] = 3;
}
for nuclear in [
	<liquid:uranium>
	
]
{
	FuelMap[nuclear.definition] = 4;
}










function drainHeldItem(player as IPlayer) as void
{
	
	if player.currentItem.definition.id == "forge:bucketfilled"
	{
		player.currentItem.mutable().shrink(1);
		player.give(<minecraft:bucket>);
	}
	else if player.currentItem.definition.id == "thebetweenlands:bl_bucket"
	{
	if player.currentItem.metadata == 0
	{
		player.currentItem.mutable().shrink(1);
		player.give(<thebetweenlands:bl_bucket>.withTag({Fluid: {}}));
	}
	else if player.currentItem.metadata == 1
	{
		player.currentItem.mutable().shrink(1);
		player.give(<thebetweenlands:bl_bucket:1>.withTag({Fluid: {}}));
	}
	
	else
	{
		return;
	}

	}
	else if player.currentItem.definition.id == "ic2:fluid_cell"
	{
		player.currentItem.mutable().shrink(1);
		player.give(<ic2:fluid_cell>);
	}
	else
	{
		player.currentItem.mutable().fluidHandler.drain(player.currentItem.liquid.definition*1000, true);
	}

}

val fuelAmount = ["fuelMonopropellant", "fuelBipropellant", "fuelOxidizer","fuelNuclearWorkingFluid"];
val fuelName = ["fuelFluid","fuelFluid","oxidizerFluid", "workingFluid"];
val fuelCapacity = ["fuelCapacityMonopropellant","fuelCapacityBipropellant", "fuelCapacityOxidizer", "fuelCapacityNuclearWorkingFluid"];


events.onPlayerInteractEntity(function(event as crafttweaker.event.PlayerInteractEntityEvent){

	if(isNull(event.item) || isNull(event.item.liquid)) ||isNull(event.target.definition) {
			return;
		}

	val liquid = event.item.liquid;

	if (event.target.hasDefinition(<entity:thebetweenlands:tar_beast>) &&
	liquid.amount >= 1000 && liquid.name =="tar" )
	{
		drainHeldItem(event.player);
		if !event.world.isRemote()
		{
			<entity:thebetweenlands:tar_beast>.spawnEntity(event.world, event.target.position);
		}
		return;
	}
	
	if (event.target.hasDefinition(<entity:advancedrocketry:rocket>) &&
	liquid.amount >= 1000 && !isNull(FuelMap[liquid.definition]))
	{
		var datamod as IData = {};
		if FuelMap[liquid.definition] == 0
		{
			return;
		}

		val a as int = FuelMap[liquid.definition] - 1 as int;
		val data as IData[string] = event.target.nbt.rocketStats.asMap();
		

			if data[fuelCapacity[a]] - data[fuelAmount[a]] < 1000 || (data[fuelName[a]] != liquid.name && data[fuelName[a]]!= "null")
			{
				return;
			}
			val newFuel as int = (data[fuelAmount[a]] as int + 1000);
			 datamod =  {
				rocketStats: {
				fuelName[a]: liquid.name as IData,
				fuelAmount[a]: newFuel
			} as IData}as IData;
		
		

		
		event.target.updateNBT(datamod);


		drainHeldItem(event.player);
	}



});


/* 
{
rocketStats:{
	fuelCapacityNuclearWorkingFluid:0,
	fuelCapacityMonopropellant:3000,
	fuelCapacityBipropellant:0,
	fuelCapacityOxidizer:0,
	workingFluid:"null",
	oxidizerFluid:"null",
	fuelFluid:"rocketfuel",
	fuelNuclearWorkingFluid:0,
	fuelOxidizer:0,
	fuelMonopropellant:1000,
	fuelBipropellant:0
	}
}
*/