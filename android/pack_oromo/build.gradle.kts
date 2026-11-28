plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_oromo")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
