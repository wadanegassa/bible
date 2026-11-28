plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_originals_latin")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
