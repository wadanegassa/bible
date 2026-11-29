plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_study")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
