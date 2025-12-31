public with sharing class StrategyDiscountCompany implements StrategyDiscount {
    public List<DiscountController.ProductForDiscount> choseDiscount(Discount_Strategy_Setting__mdt strategy, Map<Id, Product2> productDetailsMap, Map<Id, Decimal> basePricesMap, Set<Id> productIds, Map<Id, ProductSearchController.ProductSelectionWrapper> inputWrapperMap, Map<Id, List<Id>> allOrdesIdProductsList, List<Discount__c> discounts) {
        List<DiscountService.DiscountCart> carts = new List<DiscountService.DiscountCart>();
        Decimal extremePrice = 0;
        DiscountService.DiscountCart chosenCart = null;

        for(Discount__c discount : discounts){
            DiscountService.DiscountCart temporaryCart = new DiscountService.DiscountCart();
            temporaryCart.discounts.add(discount);
            DiscountService.calculateCart(temporaryCart, strategy, productDetailsMap, basePricesMap, productIds, inputWrapperMap, allOrdesIdProductsList);
            carts.add(temporaryCart);
        }

        for (DiscountService.DiscountCart tempCart : carts) {
            if ((tempCart.totalCartDiscountedPrice > extremePrice && tempCart.totalCartBasePrice != tempCart.totalCartDiscountedPrice) || chosenCart == null) {
                if(chosenCart != null){
                    extremePrice = tempCart.totalCartDiscountedPrice;
                }
                chosenCart  = tempCart;
            }
        }
        return chosenCart.discountedProducts;
    }
}