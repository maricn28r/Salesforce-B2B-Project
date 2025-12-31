public with sharing class SpecialDiscount2_for_1 implements SpecialDiscount {
    public Decimal calculate(DiscountController.ProductForDiscount wrapper) {
        if(wrapper.quantity == 2){
            return 0.5 * wrapper.unitPrice;
        }
        return 0;
    }
}