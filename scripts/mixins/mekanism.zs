#loader mixin
import mixin.CallbackInfo;
import mixin.CallbackInfoReturnable;
import native.mekanism.api.gas.Gas;
import native.mekanism.common.tile.component.config.ConfigInfo;
import native.mekanism.common.tile.component.config.DataType;
import native.mekanism.common.tile.component.config.slot.ISlotInfo;
import native.mekanism.api.inventory.IInventorySlot;

#mixin {targets:"mekanism.common.MekanismFluids"}
zenClass FluidDictApply{

    #mixin Static
    #mixin ModifyConstant{method:"register",constant:{stringValue:"liquidoxygen"}}
    function dictOxygen(value as string) as string
    {
        return "oxygen";
    }
    #mixin Static
    #mixin ModifyConstant{method:"register",constant:{stringValue:"liquidhydrogen"}}
    function dictHydrogen(value as string) as string
    {
        return "hydrogen";
    }
    #mixin Static
    #mixin ModifyConstant{method:"register",constant:{stringValue:"liquidchlorine"}}
    function dictChlorine(value as string) as string
    {
        return "chlorine";
    }
    #mixin Static
    #mixin ModifyConstant{method:"register",constant:{stringValue:"liquidhydrofluricacid"}}
    function dictHF(value as string) as string
    {
        return "hydrofluoric_acid";
    }

    #mixin Static
    #mixin Final
    #mixin ModifyConstant{method:"<clinit>",constant:{stringValue:"sulfuricacid"}}
    function dictSulfuricAcid(value as string) as string
    {
        return "sulfuric_acid";
    }
}


#mixin {targets:"mekanism.common.tile.component.TileComponentConfig"}
zenClass removeInputOutputOption {

    #mixin Overwrite
    function addSharedItemSlotInfo(config as ConfigInfo, data as DataType ,slots as [IInventorySlot]) as void
    {
        //NOP
    }
}
#mixin {targets:"mekanism.common.tile.component.config.ConfigInfo"}
zenClass removeInputOutputOption2 {
    #mixin Inject {method:"addSlotInfo",at:{value: "HEAD"},cancellable: true}
    function removeIORegistration(data as DataType, slot as ISlotInfo, ci as CallbackInfo) as void
    {
        if data == DataType.INPUT_OUTPUT
        {
            ci.cancel();
        }
    }


}
