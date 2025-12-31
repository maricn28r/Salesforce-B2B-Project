public with sharing class TA_Discount_ConnectionCheck_BD implements TriggerAction.BeforeDelete{
    public static void beforeDelete(List<Discount__c> discounts){
        Set<Id> discountIdsToDelete = new Map<Id, Discount__c>(discounts).keySet();

        if (discountIdsToDelete.isEmpty()) {
            return;
        }

        Set<Id> idsWithExistingEntries = new Set<Id>();
        for (Order_Discount_Entry__c entry : [
                SELECT Discount__c
                FROM Order_Discount_Entry__c
                WHERE Discount__c IN :discountIdsToDelete
        ]) {
            idsWithExistingEntries.add(entry.Discount__c);
        }
        if (!idsWithExistingEntries.isEmpty()) {
            for (Discount__c oldDiscount : discounts) {
                if (idsWithExistingEntries.contains(oldDiscount.Id)) {
                    oldDiscount.addError(System.Label.errorDiscountInUseDeletion);
                }
            }
        }
    }
}
