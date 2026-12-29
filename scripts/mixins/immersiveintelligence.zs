#loader mixin
import native.net.minecraft.tileentity.TileEntity;
import native.net.minecraft.util.EnumFacing;
import native.mysticalmechanics.api.IMechCapability;
import native.mysticalmechanics.tileentity.TileEntityAxle;
import native.mysticalmechanics.api.MysticalMechanicsAPI.MECH_CAPABILITY;
import mixin.CallbackInfo;
import native.pl.pabilo8.immersiveintelligence.api.rotary.IRotationalEnergyBlock;
import native.pl.pabilo8.immersiveintelligence.common.block.rotary_device.tileentity.TileEntityMechanicalConnectable;

#mixin {targets:"mysticalmechanics.tileentity.TileEntityAxle"}
zenClass OutputMechPower {
    #mixin Inject {method:func_73660_a, at:{value:"TAIL"}}
    function doBlockUpdate(ci as CallbackInfo) as void
    {
        if ((this0.world.getTotalWorldTime() & 3) != 0)
        return;
        
        val backwardPos = this0.getPos().offset(this0.getBackward());
        val forwardPos = this0.getPos().offset(this0.getForward());
        
        val backwardNeighbor1 as TileEntity = this0.world.getTileEntity(backwardPos);
        val forwardNeighbor1 as TileEntity = this0.world.getTileEntity(forwardPos);

        if !isNull(backwardNeighbor1) && backwardNeighbor1 instanceof TileEntityMechanicalConnectable
        {
            val backwardNeighbor as TileEntityMechanicalConnectable = backwardNeighbor1 as TileEntityMechanicalConnectable;
            if backwardNeighbor.facing == this0.getForward()
            {
                this0.capability.setPower(((backwardNeighbor.network.getNetworkTorque() * backwardNeighbor.network.getNetworkSpeed()*0.0175) as int) as double, this0.getBackward());
            }
        }
        if !isNull(forwardNeighbor1) && forwardNeighbor1 instanceof TileEntityMechanicalConnectable 
        {
            val forwardNeighbor as TileEntityMechanicalConnectable = forwardNeighbor1 as TileEntityMechanicalConnectable;
            if forwardNeighbor.facing == this0.getBackward()
            {
                this0.capability.setPower(((forwardNeighbor.network.getNetworkTorque() * forwardNeighbor.network.getNetworkSpeed() *0.0175) as int) as double,this0.getForward());
            }
        }
    }
}