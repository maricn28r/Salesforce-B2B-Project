public with sharing class ProductSearchService {
    private static final Integer PAGE_SIZE = 10;

    public static Order createOrderFromOpportunity(Id opportunityId, List<DiscountController.ProductForDiscount> discountedProducts) {
        Opportunity opp = [
                SELECT AccountId, Pricebook2Id
                FROM Opportunity
                WHERE Id = :opportunityId
                LIMIT 1
        ];
        if (opp.AccountId == null) {
            throw new AuraHandledException(System.Label.errorLinkingOpportunityToAccount);
        }
        Order newOrder = new Order(
                OpportunityId = opportunityId,
                AccountId = opp.AccountId,
                EffectiveDate = Date.today(),
                Status = 'Draft',
                Pricebook2Id = opp.Pricebook2Id
        );
        insert newOrder;
        Set<Id> productIds = new Set<Id>();
        Set<String> discountNames = new Set<String>();
        for (DiscountController.ProductForDiscount wrapper : discountedProducts) {
            if (wrapper.productId != null) {
                productIds.add(wrapper.productId);
            }
            if (String.isNotBlank(wrapper.discountName) && wrapper.discountName != '') {
                discountNames.addAll(wrapper.discountName.split(', '));
            }
        }
        if (productIds.isEmpty()) {
            return [SELECT Id, OrderNumber FROM Order WHERE Id = :newOrder.Id LIMIT 1];
        }
        Id targetPricebookId = newOrder.Pricebook2Id;
        Map<Id, PricebookEntry> pbeMap = new Map<Id, PricebookEntry>();
        for(PricebookEntry pbe : [
                SELECT Id, Product2Id, UnitPrice
                FROM PricebookEntry
                WHERE Product2Id IN :productIds
                AND Pricebook2Id = :targetPricebookId
                AND IsActive = TRUE])
        {
            pbeMap.put(pbe.Product2Id, pbe);
        }

        List<OrderItem> orderItems = new List<OrderItem>();
        for (DiscountController.ProductForDiscount productWrapper : discountedProducts) {
            Id productId = productWrapper.productId;
            if (pbeMap.containsKey(productId)) {
                PricebookEntry pbe = pbeMap.get(productId);
                Decimal quantity = productWrapper.quantity;
                Decimal discountedPrice = productWrapper.unitPriceDiscounted;
                if (quantity == null || quantity <= 0) {
                    continue;
                }
                orderItems.add(new OrderItem(
                        OrderId = newOrder.Id,
                        PricebookEntryId = pbe.Id,
                        Quantity = quantity,
                        UnitPrice = discountedPrice
                ));
            }
        }
        if (!orderItems.isEmpty()) {
            insert orderItems;
        }
        List<Order_Discount_Entry__c> discountEntriesToInsert = new List<Order_Discount_Entry__c>();
        if (!discountNames.isEmpty()) {
            Map<String, Discount__c> discountNameToIdMap = new Map<String, Discount__c>();
            for(Discount__c d : [SELECT Id, Name FROM Discount__c WHERE Name IN :discountNames]) {
                discountNameToIdMap.put(d.Name, d);
            }
            for (String discountName : discountNames) {
                Discount__c discount = discountNameToIdMap.get(discountName);
                if (discount != null) {
                    discountEntriesToInsert.add(new Order_Discount_Entry__c(
                            Discount__c = discount.Id,
                            Order__c = newOrder.Id
                    ));
                }
            }
        }
        if (!discountEntriesToInsert.isEmpty()) {
            try {
                insert discountEntriesToInsert;
            } catch (DmlException e) {
                throw new AuraHandledException(System.Label.errorLoadingProducts + ' ' + e.getMessage());
            }
        }
        return [SELECT Id, OrderNumber FROM Order WHERE Id = :newOrder.Id LIMIT 1];
    }

    public static Integer countProducts(String searchTerm, String category, Id opportunityId) {
        List<String> conditions = new List<String>();
        String searchKey = null;
        Set<Id> productIds = null;

        if (opportunityId != null) {
            List<Opportunity> opps = [
                    SELECT Pricebook2Id
                    FROM Opportunity
                    WHERE Id = :opportunityId
                    LIMIT 1
            ];

            if (opps.isEmpty() || opps[0].Pricebook2Id == null) {
                return 0;
            }

            Id pricebookId = opps[0].Pricebook2Id;
            productIds = new Set<Id>();

            for (PricebookEntry pbe : [
                    SELECT Product2Id
                    FROM PricebookEntry
                    WHERE Pricebook2Id = :pricebookId
                    AND IsActive = TRUE
            ]) {
                productIds.add(pbe.Product2Id);
            }
            if (productIds.isEmpty()) {
                return 0;
            }

            conditions.add('Id IN :productIds');

        } else {
            conditions.add('IsActive = true');
        }
        if (String.isNotBlank(searchTerm)) {
            searchKey = '%' + searchTerm + '%';
            conditions.add('(Name LIKE :searchKey OR ProductCode LIKE :searchKey)');
        }

        if (String.isNotBlank(category)) {
            conditions.add('Family = :category');
        }
        String query = 'SELECT count() FROM Product2 ';
        if (!conditions.isEmpty()) {
            query += ' WHERE ' + String.join(conditions, ' AND ');
        }
        try {
            return Database.countQuery(query);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static List<String> getProductCategories(Id opportunityId) {
        List<String> conditions = new List<String>();
        Set<Id> productIds = null;
        if (opportunityId != null) {
            List<Opportunity> opps = [
                    SELECT Pricebook2Id
                    FROM Opportunity
                    WHERE Id = :opportunityId
                    LIMIT 1
            ];
            if (opps.isEmpty() || opps[0].Pricebook2Id == null) {
                return new List<String>();
            }
            Id pricebookId = opps[0].Pricebook2Id;
            productIds = new Set<Id>();
            for (PricebookEntry pbe : [
                    SELECT Product2Id
                    FROM PricebookEntry
                    WHERE Pricebook2Id = :pricebookId
                    AND IsActive = TRUE
            ]) {
                productIds.add(pbe.Product2Id);
            }
            if (productIds.isEmpty()) {
                return new List<String>();
            }
            conditions.add('Id IN :productIds');

        } else {
            conditions.add('IsActive = true');
        }
        conditions.add('Family != NULL');
        String query = 'SELECT Family FROM Product2 ';

        if (!conditions.isEmpty()) {
            query += ' WHERE ' + String.join(conditions, ' AND ');
        }

        query += ' GROUP BY Family ORDER BY Family';
        List<String> categories = new List<String>();

        try {
            List<AggregateResult> results = Database.query(query);
            for (AggregateResult ar : results) {
                String category = (String)ar.get('Family');
                if (category != null) {
                    categories.add(category);
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(System.Label.errorLoadingCategories + ' ' + e.getMessage());
        }

        return categories;
    }

    public static List<ProductSearchController.ProductWrapper> searchProducts(
            String searchTerm,
            String category,
            Integer offset,
            Id opportunityId
    ) {
        List<String> conditions = new List<String>();
        String searchKey = null;
        Set<Id> productIds = null;
        Map<Id, PricebookEntry> pbeMap = null;
        Id pricebookToUse = null;
        Integer PAGE_SIZE = 10;
        if (opportunityId != null) {
            List<Opportunity> opps = [SELECT Pricebook2Id FROM Opportunity WHERE Id = :opportunityId LIMIT 1];
            if (!opps.isEmpty() && opps[0].Pricebook2Id != null) {
                pricebookToUse = opps[0].Pricebook2Id;
            }
        }
        if (pricebookToUse == null) {
            pricebookToUse = getStandardPricebookId();
        }
        if (pricebookToUse != null) {
            pbeMap = new Map<Id, PricebookEntry>();
            for (PricebookEntry pbe : [
                    SELECT Id, Product2Id, UnitPrice
                    FROM PricebookEntry
                    WHERE Pricebook2Id = :pricebookToUse
                    AND IsActive = TRUE
            ]) {
                pbeMap.put(pbe.Product2Id, pbe);
            }
            productIds = pbeMap.keySet();
            if (!productIds.isEmpty()) {
                conditions.add('Id IN :productIds');
            } else {
                return new List<ProductSearchController.ProductWrapper>();
            }
        }
        if (pbeMap == null) {
            conditions.add('IsActive = true');
        }
        if (String.isNotBlank(searchTerm)) {
            searchKey = '%' + searchTerm + '%';
            conditions.add('(Name LIKE :searchKey OR ProductCode LIKE :searchKey)');
        }
        if (String.isNotBlank(category)) {
            conditions.add('Family = :category');
        }
        String query = 'SELECT Id, Name, Family, ExternalId FROM Product2 ';
        if (!conditions.isEmpty()) {
            query += ' WHERE ' + String.join(conditions, ' AND ');
        }
        query += ' ORDER BY Name LIMIT :PAGE_SIZE OFFSET :offset';
        List<Product2> products = Database.query(query);
        List<ProductSearchController.ProductWrapper> results = new List<ProductSearchController.ProductWrapper>();
        for(Product2 p : products) {
            Decimal unitPrice = null;
            if (pbeMap != null && pbeMap.containsKey(p.Id)) {
                unitPrice = pbeMap.get(p.Id).UnitPrice;
            }
            results.add(new ProductSearchController.ProductWrapper(p.Id, p.Name, p.Family, unitPrice, p.ExternalId));
        }
        return results;
    }

    private static Id getStandardPricebookId() {
        if (Test.isRunningTest()) {
            return Test.getStandardPricebookId();
        } else {
            List<Pricebook2> standardPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = TRUE LIMIT 1];
            return standardPB.isEmpty() ? null : standardPB[0].Id;
        }
    }
}