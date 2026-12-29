#loader mixin
import native.thaumcraft.api.blocks.BlocksTC;
import native.blusunrize.immersiveengineering.common.IEContent;
import native.blusunrize.immersiveengineering.common.blocks.BlockIEBase;
import native.net.minecraft.item.ItemStack;
import native.net.minecraft.util.math.BlockPos;
import native.net.minecraft.block.state.IBlockState;
import native.net.minecraft.block.Block;
import native.net.minecraft.world.World;
import native.net.dries007.tfc.objects.blocks.BlocksTFC;
import native.blusunrize.immersiveengineering.common.util.Utils;
import native.net.minecraft.util.EnumFacing;
import native.net.minecraft.util.EnumFacing.Axis;
import native.blusunrize.immersiveengineering.api.tool.ConveyorHandler;
import native.blusunrize.immersiveengineering.ImmersiveEngineering;
import native.net.minecraft.tileentity.TileEntity;
import native.pl.pabilo8.immersiveintelligence.common.block.rotary_device.tileentity.TileEntityMechanicalConnectable;
import native.blusunrize.immersiveengineering.common.blocks.metal.TileEntityMultiblockMetal;
import native.blusunrize.immersiveengineering.common.blocks.metal.TileEntityAutoWorkbench;
import mixin.CallbackInfo;
import mixin.CallbackInfoReturnable;
import native.java.lang.Math;
//Coke oven now uses TFC fire bricks 

    #mixin {targets: "blusunrize.immersiveengineering.common.blocks.multiblocks.MultiblockCokeOven" }
    zenClass MixinFirebrick {
        #mixin Static
        #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;"}}
        function replaceManualBricks(item as Block, i as int, j as int) as ItemStack
        {
            return ItemStack(BlocksTFC.FIRE_BRICKS, 1, 0);
        }
        #mixin Overwrite 
        function isBlockTrigger(state as IBlockState) as bool
        {
            return state.getBlock()==BlocksTFC.FIRE_BRICKS;
        }
        #mixin Redirect {method: "createStructure", at:{value:"INVOKE", target:"Lblusunrize/immersiveengineering/common/util/Utils;isBlockAt(Lnet/minecraft/world/World;Lnet/minecraft/util/math/BlockPos;Lnet/minecraft/block/Block;I)Z"}} 
        function modifyBlockCheck(world as World, pos as BlockPos, b as Block , meta as int) as bool 
        {
            return Utils.isBlockAt(world, pos, BlocksTFC.FIRE_BRICKS , 0);
        }
    }

    #mixin {targets: "blusunrize.immersiveengineering.common.blocks.stone.TileEntityCokeOven"}
    zenClass MixinFirebrickBack {
        #mixin Overwrite 
        function getOriginalBlock() as ItemStack
        {
            return ItemStack(BlocksTFC.FIRE_BRICKS);
        }
    }
//End

//Auto Workbench is now Burner age
    //Adjusting Multiblock components
        #mixin {targets: "blusunrize.immersiveengineering.common.blocks.multiblocks.MultiblockAutoWorkbench" }
        zenClass MixinAutoWorkbenchStruct {
            #mixin Overwrite
            function isBlockTrigger(state as IBlockState) as bool
            {
                return Utils.compareToOreName(ItemStack(state.getBlock(), 1, state.getBlock().getMetaFromState(state)), "slabWood");
            }

            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:0}}
            function replaceManualBlocks0(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(BlocksTC.stoneArcane);
            }
            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:1}}
            function replaceManualBlocks1(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(IEContent.blockSheetmetal, 1, 9);
            }
            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:2}}
            function replaceManualBlocks2(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(BlocksTC.stoneArcane);
            }
            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:3}}
            function replaceManualBlocks3(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(BlocksTC.stoneArcane);
            }
            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:4}}
            function replaceManualBlocks4(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(IEContent.blockSheetmetal, 1, 9);
            }
            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:5}}
            function replaceManualBlocks5(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(BlocksTC.patternCrafter);
            }
            #mixin Static
            #mixin Redirect{method:"<clinit>", at: {value: "NEW", target: "(Lnet/minecraft/block/Block;II)Lnet/minecraft/item/ItemStack;", ordinal:6}}
            function replaceManualBlocks6(item as Block, i as int, j as int) as ItemStack
            {
                return ItemStack(BlocksTC.slabGreatwood);
            }
            #mixin Overwrite
            function structureCheck(world as World , startPos as BlockPos ,dir as EnumFacing , mirrored as bool) as bool
            {
                for l in 0 to 3
                {
                    for h in -1 to 1
                    {
                        for w in -1 to 1
                        {
                            var ww = w;
                            if mirrored
                            {
                                ww = -w;
                            }
                            var pos2 as BlockPos  = startPos.offset(dir, l).offset(dir.rotateY(), ww).add(0, h, 0);

                            if(h==-1)
                            {
                                if(l==0&&w==0)
                                {
                                    if(!Utils.isBlockAt(world, pos2, BlocksTC.stoneArcane, 0))
                                        return false;
                                }
                                else if(w==-1&&l < 2)
                                {
                                    if(!Utils.isBlockAt(world, pos2, IEContent.blockSheetmetal, 9))
                                        return false;
                                }
                                else if(w==1&&l==2)
                                {
                                    if(!Utils.isBlockAt(world, pos2, BlocksTC.stoneArcane, 0))
                                        return false;
                                }
                                else
                                {
                                    if(!Utils.isBlockAt(world, pos2, BlocksTC.stoneArcane, 0))
                                        return false;
                                }
                            }
                            else if(h==0)
                            {
                                if(w==-1&&l < 2)
                                {
                                    if(!Utils.isBlockAt(world, pos2, IEContent.blockSheetmetal, 9))
                                        return false;
                                }
                                else if(w==1&&l==2)
                                {
                                    if(!Utils.isBlockAt(world, pos2, BlocksTC.patternCrafter, -1))
                                        return false;
                                }
                                else if(l==0)
                                {
                                    if(!Utils.isOreBlockAt(world, pos2, "slabWood"))
                                        return false;
                                }
                                else
                                {
                                    if(!ConveyorHandler.isConveyor(world, pos2, ImmersiveEngineering.MODID+":conveyor", null))
                                        return false;
                                }
                            }
                        }
                    }
                }
                return true;
            }

        }
    //End
    //make II mech power able to power it
    #mixin {targets:"blusunrize.immersiveengineering.common.blocks.metal.TileEntityAutoWorkbench"}
    zenClass MechPowerFallback {
        function shouldRenderAsActive() as bool
        {
            if this0.isRSDisabled() || this0.processQueue.isEmpty()
            {
                return false;
            }
            if this0.getEnergyStored(null) >0
            {
                return true;
            }
            return true;

            var forwardPos as BlockPos = null;
            var forwardNeighbor1 as TileEntity = null;
            var requiredFacing as EnumFacing = EnumFacing.DOWN;
            if this0.mirrored 
            {
                forwardPos = this0.getPos().offset(this0.facing).offset(this0.facing).offset(this0.facing.rotateY()).offset(this0.facing.rotateY()).offset(EnumFacing.DOWN);
                forwardNeighbor1  = this0.world.getTileEntity(forwardPos);
                requiredFacing  = this0.facing.rotateY().getOpposite();
            }
            else
            {
                forwardPos = this0.getPos().offset( this0.facing).offset(this0.facing).offset(this0.facing.rotateY().getOpposite()).offset(this0.facing.rotateY().getOpposite()).offset(EnumFacing.DOWN);
                forwardNeighbor1 = this0.world.getTileEntity(forwardPos);
                requiredFacing = this0.facing.rotateY();

            }
            
            
 
            if !isNull(forwardNeighbor1) && forwardNeighbor1 instanceof TileEntityMechanicalConnectable 
            {
                val forwardNeighbor as TileEntityMechanicalConnectable = forwardNeighbor1 as TileEntityMechanicalConnectable;
                if forwardNeighbor.facing == requiredFacing && (forwardNeighbor.network.getNetworkTorque() * forwardNeighbor.network.getNetworkSpeed() *0.0175 > 5.0)
                {
                    return true;
                }
            }

            return false;
        }
    }

    #mixin {targets:"blusunrize.immersiveengineering.common.blocks.metal.TileEntityMultiblockMetal$MultiblockProcess"}
    zenClass MechPowerFallback1 {
        #mixin Inject
        #{
        #    method: "doProcessTick",
        #    at: {      
        #        value: "HEAD"
        #    }
        #}
        function useMechPower(this1 as TileEntityMultiblockMetal, ci as CallbackInfo) as void
        {
            if (!this1 instanceof TileEntityAutoWorkbench)||this1.getEnergyStored(null) >= this0.energyPerTick
            {
                return;
            }
            this0.processTick -= 1;
            

            var forwardPos as BlockPos = null;
            var forwardNeighbor1 as TileEntity = null;
            var requiredFacing as EnumFacing = EnumFacing.DOWN;
            if !this1.mirrored 
            {
                forwardPos = this1.getPos().offset(this1.facing).offset(this1.facing.rotateY()).offset(this1.facing.rotateY()).offset(EnumFacing.DOWN);
                forwardNeighbor1  = this1.world.getTileEntity(forwardPos);
                requiredFacing  = this1.facing.rotateY().getOpposite();
            }
            else
            {
                forwardPos = this1.getPos().offset(this1.facing).offset(this1.facing.rotateY().getOpposite()).offset(this1.facing.rotateY().getOpposite()).offset(EnumFacing.DOWN);
                forwardNeighbor1 = this1.world.getTileEntity(forwardPos);
                requiredFacing = this1.facing.rotateY();
            }
            
            if !isNull(forwardNeighbor1) && forwardNeighbor1 instanceof TileEntityMechanicalConnectable 
            {
                val forwardNeighbor as TileEntityMechanicalConnectable = forwardNeighbor1 as TileEntityMechanicalConnectable;
                if forwardNeighbor.facing == requiredFacing && (forwardNeighbor.network.getNetworkTorque() * forwardNeighbor.network.getNetworkSpeed()*0.0175 >= 5.0)
                {
                    this0.processTick += Math.sqrt(forwardNeighbor.network.getNetworkTorque() * forwardNeighbor.network.getNetworkSpeed() *0.0175 / 5.0) as int;
                }
            }
            return; 
        }
        #mixin ModifyReturnValue {method:"canProcess", at:{value:"RETURN"}}
        #mixin Local{argsOnly: true}
        function processIfWB(original as bool, multiblock as TileEntityMultiblockMetal) as bool
        {
            if original
            {
                return true;
            }
            if multiblock instanceof TileEntityAutoWorkbench
            {
                return true;
            }
            return false;
        }  
    }
    //End

//End