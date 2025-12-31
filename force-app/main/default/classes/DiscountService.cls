public with sharing class DiscountService {
    public class DiscountCart {
        public Decimal totalCartBasePrice { get; set; }
        public Decimal totalCartDiscountedPrice { get; set; }
        public List<Discount__c> discounts { get; set; }
        public List<DiscountController.ProductForDiscount> discountedProducts { get; set; }
        public DiscountCart() {
            this.totalCartDiscountedPrice = 0;
            this.totalCartBasePrice = 0;
            this.discountedProducts = new List<DiscountController.ProductForDiscount>();
            this.discounts = new List<Discount__c>();
        }
    }

    public static List<DiscountController.ProductForDiscount> getDiscount(List<ProductSearchController.ProductSelectionWrapper> selectedProductsWrapper, Id opportunityId) {
        List<Discount__c> activeDiscounts = getValidDiscounts();
        Discount_Strategy_Setting__mdt strategy = getStrategy(DiscountUtils.TYPE.GLOBAL_STRATEGY);
        String aggStrategy = strategy.Aggregation_Strategy__c;

        Set<Id> productIds = new Set<Id>();
        Map<Id, ProductSearchController.ProductSelectionWrapper> inputWrapperMap = new Map<Id, ProductSearchController.ProductSelectionWrapper>();
        for (ProductSearchController.ProductSelectionWrapper inputWrapper : selectedProductsWrapper) {
            if (inputWrapper.productId != null) {
                productIds.add(inputWrapper.productId);
                inputWrapperMap.put(inputWrapper.productId, inputWrapper);
            }
        }
        Map<Id, Product2> productDetailsMap = new Map<Id, Product2>([SELECT Id, Name, Family FROM Product2 WHERE Id IN :productIds]);
        Map<Id, Decimal> basePricesMap = getBasePricesMap(opportunityId, productIds);
        Map<Id, List<Id>> allOrdesIdProductsList = getAllProductEntriesMap();

        String className = DiscountUtils.TYPE.STRATEGY_DISCOUNT + aggStrategy;
        try {
            Type strategyDiscount = Type.forName(className);
            if (strategyDiscount == null) {
                throw new System.TypeException(System.Label.auraInvalidStrategyDiscount);
            }
            StrategyDiscount concreteStrategyDiscount = (StrategyDiscount) strategyDiscount.newInstance();
            return concreteStrategyDiscount.choseDiscount(strategy, productDetailsMap, basePricesMap, productIds, inputWrapperMap, allOrdesIdProductsList,activeDiscounts);
        } catch (Exception e) {
            throw new AuraHandledException(System.Label.auraInvalidStrategyDiscount);
        }
    }

    public static void calculateCart(
            DiscountCart cart,
            Discount_Strategy_Setting__mdt strategy,
            Map<Id, Product2> productDetailsMap,
            Map<Id, Decimal> basePricesMap,
            Set<Id> productIds,
            Map<Id, ProductSearchController.ProductSelectionWrapper> inputWrapperMap,
            Map<Id, List<Id>> allOrdesIdProductsList
    ) {

        Decimal totalBase = 0;
        Decimal totalDiscounted = 0;
        List<DiscountController.ProductForDiscount> discountedProducts = new List<DiscountController.ProductForDiscount>();
            for (Id productId : productIds) {
                if (!productDetailsMap.containsKey(productId)) continue;

                List<String> discountNames = new List<String>();
                Product2 prod = productDetailsMap.get(productId);
                Decimal qty = inputWrapperMap.get(productId).quantity;
                Decimal basePrice = basePricesMap.get(productId) == null ? 0.00 : basePricesMap.get(productId);
                DiscountController.ProductForDiscount wrapper = new DiscountController.ProductForDiscount();
                wrapper.productId = productId;
                wrapper.name = prod.Name;
                wrapper.family = prod.Family;
                wrapper.unitPrice = basePrice;
                wrapper.quantity = qty;
                wrapper.unitPriceDiscounted = basePrice;
                for (Discount__c tempDiscount : cart.discounts){
                    Id discountId = tempDiscount.Id;
                    List<Id> aggregator =  allOrdesIdProductsList.get(discountId);

                    if(aggregator.contains(productId)){
                        wrapper.unitPriceDiscounted -= calculateProductDiscountedPrice(tempDiscount, basePrice, wrapper);
                        wrapper.unitPriceDiscounted = applyPriceFloor(wrapper.unitPriceDiscounted, basePrice, strategy.Price_Floor_Percentage__c);
                        discountNames.add(tempDiscount.Name);
                    }

                    wrapper.totalPriceDiscounted = wrapper.unitPriceDiscounted * qty;
                    totalDiscounted += wrapper.totalPriceDiscounted;
                    totalBase += wrapper.unitPrice * qty;
                    discountedProducts.add(wrapper);
                }
                wrapper.discountName = String.join(discountNames, ', ');

            }

            cart.discountedProducts = discountedProducts;
            cart.totalCartDiscountedPrice = totalDiscounted;
            cart.totalCartBasePrice = totalBase;

    }

    public static Decimal calculateProductDiscountedPrice(Discount__c discount, Decimal basePrice, DiscountController.ProductForDiscount wrapper){
        if(discount.Type__c == DiscountUtils.TYPE.TYPE_PERCENTAGE){
            return basePrice *  (discount.Percentage_Value__c / 100);
        } else if (discount.Type__c == DiscountUtils.TYPE.TYPE_AMOUNT){
            return discount.Ammount_Value__c;
        }else if (discount.Type__c == DiscountUtils.TYPE.TYPE_SPECIAL) {
            String className = DiscountUtils.TYPE.SPECIAL_DISCOUNT + discount.Special_Type__c.replaceAll(' ', '_');
            try {
                Type specialDiscount = Type.forName(className);
                if (specialDiscount == null) {
                    throw new System.TypeException(System.Label.auraInvalidSpecialDiscount);
                }
                SpecialDiscount concreteSpecialDiscount = (SpecialDiscount) specialDiscount.newInstance();
                return concreteSpecialDiscount.calculate(wrapper);
            } catch (Exception e) {
                String errorMessage = System.Label.auraInvalidSpecialDiscount + discount.Special_Type__c;
                throw new AuraHandledException(errorMessage);
            }
        } else {
            return basePrice - basePrice;
        }
    }



    public static Map<Id, List<Id>> getAllProductEntriesMap() {
        Map<Id, List<Id>> productDiscountEntriesMap = new Map<Id, List<Id>>();
        for (Discount_Entry__c entry : [
                SELECT Product__c, Discount__c
                FROM Discount_Entry__c
        ]) {
            if (!productDiscountEntriesMap.containsKey(entry.Discount__c)) {
                productDiscountEntriesMap.put(entry.Discount__c, new List<Id>());
            }
            productDiscountEntriesMap.get(entry.Discount__c).add(entry.Product__c);
        }
        return productDiscountEntriesMap;
    }

    public static Map<Id, Decimal> getBasePricesMap(Id opportunityId, Set<Id> productIds) {
        if (productIds == null || productIds.isEmpty()) {
            return new Map<Id, Decimal>();
        }
        Id pricebookId = getPricebookId(opportunityId);
        if (pricebookId == null) {
            return new Map<Id, Decimal>();
        }
        Map<Id, Decimal> pricesMap = new Map<Id, Decimal>();
        for (PricebookEntry pbe : [
                SELECT Product2Id, UnitPrice
                FROM PricebookEntry
                WHERE Pricebook2Id = :pricebookId
                AND Product2Id IN :productIds
                AND IsActive = TRUE
        ]) {
            pricesMap.put(pbe.Product2Id, pbe.UnitPrice);
        }
        return pricesMap;
    }


    private static Id getPricebookId(Id opportunityId) {
        Id pricebookId;
        if (opportunityId != null) {
            Opportunity opp = [SELECT Pricebook2Id FROM Opportunity WHERE Id = :opportunityId LIMIT 1];
            if (opp != null && opp.Pricebook2Id != null) {
                pricebookId = opp.Pricebook2Id;
            }
        }
        if (pricebookId == null) {
            List<Pricebook2> standardPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = TRUE LIMIT 1];
            if (!standardPB.isEmpty()) {
                pricebookId = standardPB[0].Id;
            }
        }
        return pricebookId;
    }

public static List<Discount__c> getValidDiscounts(){
        List<Discount__c> allDiscounts = new List<Discount__c>();
        List<Discount__c> validDiscounts = new List<Discount__c>();
        String query = 'SELECT Name, Id, Type__c, Active__c, Percentage_Value__c, Ammount_Value__c, ' +
                'Start_Date__c, End_Date__c, Recursive__c, Recursive_Occurrence__c, ' +
                'Occurrence_Time_Start__c, Occurrence_Time_End__c, ' +
                'Occurrance_Day__c, Specific_Date__c, Specific_Day__c, Special_Type__c ' +
                'FROM Discount__c';
        try {
            allDiscounts = Database.query(query);
        } catch (Exception e) {
            System.debug(e.getMessage());
            return new List<Discount__c>();
        }
        for(Discount__c discount : allDiscounts){
            if(isDiscountActive(discount)){
                validDiscounts.add(discount);
            }
        }
        return validDiscounts;
    }

    public static Discount_Strategy_Setting__mdt getStrategy(String settingName){
        Map<String, Discount_Strategy_Setting__mdt> allSettingsMap = Discount_Strategy_Setting__mdt.getAll();
        Discount_Strategy_Setting__mdt strategy = allSettingsMap.get(settingName);
        if (strategy == null) {
            throw new AuraHandledException(settingName);
        }
        return strategy;
    }

    public static Decimal applyPriceFloor(Decimal finalPrice, Decimal originalPrice, Decimal priceFloorPercent) {
        if (priceFloorPercent == null || priceFloorPercent <= 0) return finalPrice;
        Decimal priceFloorAmount = originalPrice * (priceFloorPercent / 100);
        if (finalPrice < priceFloorAmount) {
            return priceFloorAmount;
        }

        return finalPrice;
    }

    public static Boolean isDiscountActive(Discount__c discount) {
        Datetime now = System.now();
        Date today = now.date();
        Boolean isValid = true;
        if (discount.Active__c != true) {
            isValid = false;
        }

        if (isValid) {
            Boolean hasStarted = (discount.Start_Date__c == null || discount.Start_Date__c <= today);
            Boolean hasNotExpired = (discount.End_Date__c == null || discount.End_Date__c >= today);
            if (!(hasStarted && hasNotExpired)) {
                isValid = false;
            }
        }

        if (isValid) {
            if (discount.Recursive__c == true && discount.Recursive_Occurrence__c != null) {
                String occurrenceType = discount.Recursive_Occurrence__c;
                if (occurrenceType == DiscountUtils.TYPE.OCCURRENCE_DAILY) {
                    isValid = validateDailyRecursion(discount, now);
                } else if (occurrenceType == DiscountUtils.TYPE.OCCURRENCE_WEEKLY) {
                    isValid = validateWeeklyRecursion(discount, now);
                } else if (occurrenceType == DiscountUtils.TYPE.OCCURRENCE_MONTHLY_DATE) {
                    isValid = validateMonthlySpecificDate(discount, today);
                } else if (occurrenceType == DiscountUtils.TYPE.OCCURRENCE_MONTHLY_DAY) {
                    isValid = validateMonthlySpecificDay(discount, today);
                }
            }
        }
        return isValid;
    }

    private static Boolean validateDailyRecursion(Discount__c discount, Datetime now) {
        if (discount.Occurrence_Time_Start__c == null || discount.Occurrence_Time_End__c == null) {
            return false;
        }
        Time currentTimeLocal = now.timeGmt();
        Time startTime = discount.Occurrence_Time_Start__c;
        Time endTime = discount.Occurrence_Time_End__c;
        if (startTime <= endTime) {
            return currentTimeLocal >= startTime && currentTimeLocal <= endTime;
        }
        return currentTimeLocal >= startTime || currentTimeLocal <= endTime;
    }

    private static Boolean validateWeeklyRecursion(Discount__c discount, Datetime now) {
        if (String.isBlank(discount.Occurrance_Day__c)) {
            return false;
        }
        String currentDayName = now.format('EEEE');
        List<String> selectedDays = discount.Occurrance_Day__c.split(';');

        for (String day : selectedDays) {
            if (day.trim().equalsIgnoreCase(currentDayName)) {
                return true;
            }
        }
        return false;
    }

    private static Boolean validateMonthlySpecificDate(Discount__c discount, Date today) {
        if (String.isBlank(discount.Specific_Date__c)) {
            return false;
        }
        Integer currentDayOfMonth = today.day();
        List<String> selectedDates = discount.Specific_Date__c.split(';');
        for (String dateStr : selectedDates) {
            try {
                if (Integer.valueOf(dateStr.trim()) == currentDayOfMonth) {
                    return true;
                }
            } catch (Exception e) {
                continue;
            }
        }
        return false;
    }

    private static Boolean validateMonthlySpecificDay(Discount__c discount, Date today) {
        if (String.isBlank(discount.Specific_Day__c) || String.isBlank(discount.Occurrance_Day__c)) {
            return false;
        }
        Integer currentDay = today.day();
        Integer daysInMonth = Date.daysInMonth(today.year(), today.month());

        Time noonTime = Time.newInstance(12, 0, 0, 0);
        Datetime safeDateTime = Datetime.newInstance(today, noonTime);
        String currentDayName = safeDateTime.format('EEEE');
        String specificDay = discount.Specific_Day__c;
        String requiredDayName = discount.Occurrance_Day__c;
        if (!currentDayName.equalsIgnoreCase(requiredDayName)) {
            return false;
        }
        if (specificDay.equalsIgnoreCase(DiscountUtils.TYPE.SPECIFIC_DAY_FIRST)) {
            return currentDay >= 1 && currentDay <= 7;
        } else if (specificDay.equalsIgnoreCase(DiscountUtils.TYPE.SPECIFIC_DAY_LAST)) {
            return currentDay >= (daysInMonth - 6);
        } else if (specificDay.equalsIgnoreCase(DiscountUtils.TYPE.SPECIFIC_DAY_EVERY)) {
            return true;
        }
        return false;
    }

    public static Discount__c createDiscountAndEntries(Discount__c newDiscount, List<DiscountController.ProductForDiscount> selectedProducts) {
        insert newDiscount;
        List<Discount_Entry__c> entriesToInsert = new List<Discount_Entry__c>();
        if (selectedProducts != null && !selectedProducts.isEmpty()) {
            for (DiscountController.ProductForDiscount wrapper : selectedProducts) {
                entriesToInsert.add(new Discount_Entry__c(
                        Discount__c = newDiscount.Id,
                        Product__c = wrapper.productId
                ));
            }
            insert entriesToInsert;
        }
        return newDiscount;
    }

    public static List<DiscountController.PicklistOption> getPicklistValues(String objectName, String fieldName) {
        List<DiscountController.PicklistOption> picklistValues = new List<DiscountController.PicklistOption>();

        try {
            Schema.SObjectType objectToken = Schema.getGlobalDescribe().get(objectName);
            if (objectToken == null) return picklistValues;

            Schema.DescribeFieldResult fieldDescribe = objectToken.getDescribe().fields.getMap().get(fieldName).getDescribe();
            for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
                if (entry.isActive()) {
                    DiscountController.PicklistOption option = new DiscountController.PicklistOption();
                    option.label = entry.getLabel();
                    option.value = entry.getValue();
                    picklistValues.add(option);
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }

        return picklistValues;
    }

}