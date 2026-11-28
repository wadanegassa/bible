plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_other_ethiopian")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
