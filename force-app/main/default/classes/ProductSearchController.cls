public with sharing class ProductSearchController {
  @AuraEnabled(Cacheable=true)
    public static List<ProductWrapper> searchProducts(
        String searchTerm, 
        String category, 
        Integer offset, 
        String opportunityId) {
        return ProductSearchService.searchProducts(searchTerm, category, offset, opportunityId);
    }

    @AuraEnabled(Cacheable=true)
    public static Integer countProducts(
        String searchTerm, 
        String category,
        String opportunityId) {
        return ProductSearchService.countProducts(searchTerm, category, opportunityId);
    }

    @AuraEnabled(Cacheable=true)
    public static List<String> getProductCategories(String opportunityId) {
        return ProductSearchService.getProductCategories(opportunityId);
    }

    @AuraEnabled
    public static Order createOrderFromOpportunity( Id opportunityId, List<DiscountController.ProductForDiscount> selectedProducts) {
        return ProductSearchService.createOrderFromOpportunity(opportunityId, selectedProducts);
    }


    public class ProductWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String family;
        @AuraEnabled public Decimal unitPrice;
        @AuraEnabled public String externalId;

        public ProductWrapper(Id productId, String name, String family, Decimal price, String externalId) {
            this.id = productId;
            this.name = name;
            this.family = family;
            this.unitPrice = price;
            this.externalId = externalId;
        }
    }

    public class ProductSelectionWrapper {
        @AuraEnabled public Id productId { get; set; }
        @AuraEnabled public Decimal quantity { get; set; }
    }

}