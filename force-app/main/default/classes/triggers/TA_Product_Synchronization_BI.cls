public with sharing class TA_Product_Synchronization_BI implements TriggerAction.BeforeInsert {
    public void beforeInsert(List<SObject> triggerNew) {
        List<Product2> newProducts = (List<Product2>) triggerNew;
        for (Product2 product : newProducts) {
            if (String.isBlank(product.ExternalId) && product.Family == DiscountUtils.TYPE.PRODUCT_FAMILY_IT) {
                product.ExternalId = UUID.randomUUID().toString();
            }

        }
    }
}
