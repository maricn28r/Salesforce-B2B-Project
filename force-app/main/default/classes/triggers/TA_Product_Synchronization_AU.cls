public with sharing class TA_Product_Synchronization_AU implements TriggerAction.AfterUpdate {
    public void afterUpdate(List<SObject> triggerNew, List<SObject> triggerOld) {
        if(ProductSyncFlag.isExternal) return;
        ProductBufferHandler.handleTrigger(triggerNew, RestUtils.TYPE.PATCH_METHOD);
    }

}