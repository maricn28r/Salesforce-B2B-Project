public with sharing class SpecialDiscountStructural_Build implements SpecialDiscount {
    public Decimal calculate(DiscountController.ProductForDiscount wrapper) {
        if(wrapper.family == 'Structural Build'){
            return wrapper.unitPrice * 0.9;
        }
        return wrapper.unitPrice;
    }
}