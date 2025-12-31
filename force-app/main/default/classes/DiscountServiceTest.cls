@isTest
private class DiscountServiceTest {
    private static final Decimal BASE_PRICE = 100.00;
    private static Id sampleProductId;
    private static Id standardPricebookId;

    @TestSetup
    static void makeData() {
        Product2 prod = new Product2(Name = 'Test Product', IsActive = true, ProductCode = 'P01');
        insert prod;
        sampleProductId = prod.Id;
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry standardPBE = new PricebookEntry(Pricebook2Id = standardPricebookId, Product2Id = sampleProductId, UnitPrice = 100.00, IsActive = true);
        insert standardPBE;
        Order ord = new Order(AccountId = acc.Id, Status = 'Draft', EffectiveDate = Date.today(), Pricebook2Id = standardPricebookId);
        insert ord;
        Discount__c disc1 = new Discount__c(Name='Active', Active__c=true);
        Discount__c disc2 = new Discount__c(Name='Inactive', Active__c=false);
        insert new List<Discount__c>{disc1, disc2};
    }

    @IsTest
    static void testIsDiscountActiveDates() {
        Discount__c activeDiscount = new Discount__c(Name='Active', Active__c=true);
        Discount__c inactiveDiscount = new Discount__c(Name='Inactive', Active__c=false);
        Discount__c futureDiscount = new Discount__c(Name='Future', Active__c=true, Start_Date__c=Date.today().addDays(1));
        Test.startTest();
        Boolean isActive = DiscountService.isDiscountActive(activeDiscount);
        Boolean isInactive = DiscountService.isDiscountActive(inactiveDiscount);
        Boolean isFuture = DiscountService.isDiscountActive(futureDiscount);
        Test.stopTest();
        System.assertEquals(true, isActive);
        System.assertEquals(false, isInactive);
        System.assertEquals(false, isFuture);
    }

    @IsTest
    static void testIsDiscountActiveDailyRecursion() {
        Datetime now = System.now();
        Time startTime = now.addMinutes(-5).timeGmt();
        Time endTime = now.addMinutes(5).timeGmt();
        Discount__c dailyDiscount = new Discount__c(
                Name='Daily', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Daily',
                Occurrence_Time_Start__c=startTime, Occurrence_Time_End__c=endTime
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(dailyDiscount);
        Test.stopTest();
        System.assertEquals(true, isValid);
    }

    @IsTest
    static void testIsDiscountActiveWeeklyRecursion() {
        Datetime now = System.now();
        String todayName = now.format('EEEE');
        Discount__c weeklyDiscount = new Discount__c(
                Name='Weekly', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Weekly',
                Occurrance_Day__c=todayName + ';Invalid Day'
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(weeklyDiscount);
        Test.stopTest();
        System.assertEquals(true, isValid);
    }

    @IsTest
    static void testIsDiscountActiveMonthlySpecificDate() {
        Date today = Date.today();
        Integer dayOfMonth = today.day();
        Discount__c monthlyDiscount = new Discount__c(
                Name='MonthlyDate', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Monthly Specific Date',
                Specific_Date__c='1;2;'+ String.valueOf(dayOfMonth)
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(monthlyDiscount);
        Test.stopTest();
        System.assertEquals(true, isValid);
    }

    @IsTest
    static void testIsDiscountActiveWeeklyRecursionNoDays() {
        Discount__c weeklyDiscount = new Discount__c(
                Name='WeeklyNoDays', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Weekly',
                Occurrance_Day__c=''
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(weeklyDiscount);
        Test.stopTest();
        System.assertEquals(false, isValid, 'Rabat powinien być nieaktywny, gdy brakuje wybranych dni.');
    }


    @IsTest
    static void testGetPicklistValuesSuccess() {
        Test.startTest();
        List<DiscountController.PicklistOption> options = DiscountService.getPicklistValues('Discount__c', 'Type__c');
        Test.stopTest();
        System.assertNotEquals(0, options.size(), 'Powinny zostać zwrócone wartości picklisty.');
        System.assertEquals('Percentage', options[0].value, 'Pierwsza wartość powinna być poprawnie odczytana.');
    }

    @IsTest
    static void testGetPicklistValuesInvalidObject() {
        Test.startTest();
        List<DiscountController.PicklistOption> options = DiscountService.getPicklistValues('NonExistentObject__c', 'Type__c');
        Test.stopTest();
        System.assertEquals(0, options.size(), 'Dla nieistniejącego obiektu powinna być zwrócona pusta lista.');
    }

    @IsTest
    static void testIsDiscountActiveDailyRecursionTimeOutside() {
        Datetime now = System.now();
        Time startTime = now.addMinutes(-10).timeGmt();
        Time endTime = now.addMinutes(-5).timeGmt();
        Discount__c dailyDiscount = new Discount__c(
                Name='DailyOut', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Daily',
                Occurrence_Time_Start__c=startTime, Occurrence_Time_End__c=endTime
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(dailyDiscount);
        Test.stopTest();
        System.assertEquals(false, isValid, 'Rabat powinien być nieaktywny, gdy czas minął.');
    }

    @IsTest
    static void testIsDiscountActiveMonthlySpecificDayLast() {
        Date today = Date.today();
        Integer daysInMonth = Date.daysInMonth(today.year(), today.month());
        Date lastWeekDay = Date.newInstance(today.year(), today.month(), daysInMonth);
        String dayName = Datetime.newInstance(lastWeekDay, Time.newInstance(12, 0, 0, 0)).format('EEEE');
        Discount__c monthlyDayDiscount = new Discount__c(
                Name='MonthlyLast', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Monthly Specific Day',
                Specific_Day__c='Last',
                Occurrance_Day__c=dayName
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(monthlyDayDiscount);
        Test.stopTest();
        if (today.day() >= (daysInMonth - 6)) {
            System.assertEquals(true, isValid, 'Rabat powinien być aktywny, jeśli dzień jest w ostatnim tygodniu i nazwa dnia pasuje.');
        } else {
            System.assertEquals(false, isValid, 'Rabat powinien być nieaktywny, jeśli dzień jest zbyt wcześnie w miesiącu.');
        }
    }

    @IsTest
    static void testIsDiscountActiveDailyRecursionNoTime() {
        Discount__c dailyDiscountNoTime = new Discount__c(
                Name='NoTime', Active__c=true, Recursive__c=true, Recursive_Occurrence__c='Daily',
                Occurrence_Time_Start__c=null, Occurrence_Time_End__c=null
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(dailyDiscountNoTime);
        Test.stopTest();
        System.assertEquals(false, isValid, 'Rabat dzienny musi być nieaktywny, jeśli brakuje czasu rozpoczęcia/zakończenia.');
    }

    @IsTest
    static void testIsDiscountActiveExpired() {
        Discount__c expiredDiscount = new Discount__c(
                Name='Expired', Active__c=true, Start_Date__c=Date.today().addDays(-10), End_Date__c=Date.today().addDays(-1)
        );
        Test.startTest();
        Boolean isValid = DiscountService.isDiscountActive(expiredDiscount);
        Test.stopTest();
        System.assertEquals(false, isValid, 'Rabat powinien być nieaktywny, jeśli jego data ważności minęła.');
    }

    @isTest
    static void testApplyPriceFloorAboveFloor() {
        Decimal finalPrice = 50.00;
        Decimal originalPrice = 100.00;
        Decimal floorPercent = 40.0;
        Test.startTest();
        Decimal result = DiscountService.applyPriceFloor(finalPrice, originalPrice, floorPercent);
        Test.stopTest();
        System.assertEquals(50.00, result, 'Cena jest powyżej progu, powinna pozostać niezmieniona.');
    }

    @isTest
    static void testApplyPriceFloorBelowFloor() {
        Decimal finalPrice = 30.00;
        Decimal originalPrice = 100.00;
        Decimal floorPercent = 40.0;
        Test.startTest();
        Decimal result = DiscountService.applyPriceFloor(finalPrice, originalPrice, floorPercent);
        Test.stopTest();
        System.assertEquals(40.00, result, 'Cena jest poniżej progu, powinna zostać podniesiona do progu.');
    }

    @isTest
    static void testGetStrategyThrowsException() {
        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            DiscountService.getStrategy('NON_EXISTENT_STRATEGY');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        System.assert(exceptionThrown, 'Powinien rzucić AuraHandledException dla nieistniejącej strategii.');
    }
}