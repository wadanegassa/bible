plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_amharic")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
