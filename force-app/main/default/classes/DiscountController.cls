public with sharing class DiscountController {

    @AuraEnabled
    public static Discount__c createDiscount(Discount__c newDiscount, List<ProductForDiscount> selectedProducts) {
        return DiscountService.createDiscountAndEntries(newDiscount, selectedProducts);

    }

    @AuraEnabled
    public static List<PicklistOption> getPicklistValues(String objectName, String fieldName) {
        return DiscountService.getPicklistValues(objectName, fieldName);
    }

    @AuraEnabled
    public static List<ProductForDiscount> getDiscountedProducts(List<ProductSearchController.ProductSelectionWrapper> selectedProducts, Id opportunityId) {
        return DiscountService.getDiscount(selectedProducts, opportunityId);
    }


    public class PicklistOption {
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String value { get; set; }
    }

    public class ProductForDiscount {
        @AuraEnabled public Id productId { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String family { get; set; }
        @AuraEnabled public Decimal unitPrice { get; set; }
        @AuraEnabled public Decimal unitPriceDiscounted { get; set; }
        @AuraEnabled public Decimal quantity { get; set; }
        @AuraEnabled public Decimal totalPriceDiscounted { get; set; }
        @AuraEnabled public String discountName { get; set; }


        public ProductForDiscount() {}

    }
}
