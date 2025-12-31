public with sharing class TA_Product_Synchronization_AI implements TriggerAction.AfterInsert {
    public void afterInsert(List<SObject> triggerNew) {
        if(ProductSyncFlag.isExternal) return;
        ProductBufferHandler.handleTrigger(triggerNew, RestUtils.TYPE.POST_METHOD);
    }
}