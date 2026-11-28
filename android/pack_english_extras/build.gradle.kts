plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_english_extras")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
