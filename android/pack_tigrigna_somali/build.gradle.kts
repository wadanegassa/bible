plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("pack_tigrigna_somali")
    dynamicDelivery {
        deliveryType.set("on-demand")
    }
}
