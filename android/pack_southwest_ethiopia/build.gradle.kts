plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_southwest_ethiopia")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
