public with sharing class DiscountUtils {
    public static final Type TYPE { get { return new Type(); } }

    public class Type {
        public String GLOBAL_STRATEGY { get { return 'GLOBAL_STRATEGY';}}
        public String STRATEGY_DISCOUNT { get { return 'StrategyDiscount';}}
        public String TYPE_PERCENTAGE { get { return 'Percentage';}}
        public String TYPE_AMOUNT { get { return 'Amount';}}
        public String TYPE_SPECIAL { get { return 'Special';}}
        public String SPECIAL_DISCOUNT { get { return 'SpecialDiscount';}}
        public String OCCURRENCE_DAILY { get { return 'Daily';}}
        public String OCCURRENCE_WEEKLY { get { return 'Weekly';}}
        public String OCCURRENCE_MONTHLY_DATE { get { return 'Monthly Specific Date';}}
        public String OCCURRENCE_MONTHLY_DAY { get { return 'Monthly Specific Day';}}

        public String SPECIFIC_DAY_FIRST { get { return 'First';}}
        public String SPECIFIC_DAY_LAST { get { return 'Last';}}
        public String SPECIFIC_DAY_EVERY { get { return 'Every';}}

        public String PRODUCT_FAMILY_IT { get { return 'Information Technology';}}


    }
}