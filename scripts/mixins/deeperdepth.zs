#loader mixin
import native.com.deeperdepths.common.blocks.BlockCopper;
import native.com.deeperdepths.common.blocks.ICopperBlock;
import native.com.deeperdepths.common.Constants;
import native.com.deeperdepths.common.DeeperDepths;
import native.com.deeperdepths.common.DeeperDepthsSoundEvents;
import native.com.deeperdepths.common.advancements.DeeperDepthsAdvancements;
import native.com.deeperdepths.common.blocks.enums.EnumWeatherStage;
import native.com.deeperdepths.config.BlockConfig;
import native.net.minecraft.block.Block;
import native.net.minecraft.block.properties.PropertyEnum;
import native.net.minecraft.block.state.IBlockState;
import native.net.minecraft.entity.EntityLivingBase;
import native.net.minecraft.entity.player.EntityPlayer;
import native.net.minecraft.entity.player.EntityPlayerMP;
import native.net.minecraft.item.ItemStack;
import native.net.minecraft.util.EnumFacing;
import native.net.minecraft.util.EnumHand;
import native.net.minecraft.util.SoundCategory;
import native.net.minecraft.util.math.BlockPos;
import native.net.minecraft.world.World;
import native.java.util.Random;
#mixin {targets:"com.deeperdepths.common.blocks.BlockCopper"}
zenClass smallerCheckRange{
    function tryWeather(world as World, pos as BlockPos,state as IBlockState  , rand as Random) as void {
        val stage as EnumWeatherStage = this0.getStage(state);
        var same as int = 0;
        var moreWeathered = 0;
        if (this0.isWaxed(state) || this0.getStage(state) == EnumWeatherStage.OXIDIZED) return;
        if (rand.nextFloat() > BlockConfig.copperAgeChance) return;
        val pos1 as BlockPos.MutableBlockPos  = BlockPos.MutableBlockPos(pos);
        for i in -1 to 2 {
            for j in-1 to 2{
                for k in -1 to 2 {
                    if (i + j + k > 4 || (i == 0 && j == 0 && k == 0)) continue;
                    pos1.setPos(pos.add(i, j, k));
                    val state1 as IBlockState = world.getBlockState(pos1);
                    if (!(state1.getBlock() instanceof ICopperBlock)) continue;
                   val other as EnumWeatherStage = ( state1.getBlock() as ICopperBlock).getStage(state1);
                    if (other.ordinal() < stage.ordinal()) return;
                    if (other.ordinal() > stage.ordinal()) moreWeathered+=1;
                    else same+=1;
                }
            }
        }
        val chance as float = (moreWeathered as float + 1.0f) / (moreWeathered as float + same as float + 1.0f);
        if (rand.nextFloat() >= chance * chance * stage.getAgeModifier()) return;
        this0.weather(world, state, pos);
    }
}