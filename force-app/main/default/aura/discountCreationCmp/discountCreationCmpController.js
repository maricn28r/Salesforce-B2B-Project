({
    doInit : function(component, event, helper) {
        helper.getPicklistValuesHelper(component, "Discount__c", "Type__c", "v.discountTypeOptions");
        helper.getPicklistValuesHelper(component, "Discount__c", "Recursive_Occurrence__c", "v.recursiveOccurrence");
        helper.getPicklistValuesHelper(component, "Discount__c", "Special_Type__c", "v.specialType");
        helper.getPicklistValuesHelper(component, "Discount__c", "Specific_Day__c", "v.specificDay");

        helper.getPicklistValuesHelper(
            component,
            "Discount__c",
            "Occurrance_Day__c",
            "v.occurrenceDay",
            function(cmp) {
                helper.initializeDualListbox(
                    cmp,
                    'v.occurrenceDay',
                    'v.Discount.Occurrance_Day__c',
                    'v.availableDays',
                    'v.selectedDays'
                );
            }
        );

        helper.getPicklistValuesHelper(
            component,
            "Discount__c",
            "Specific_Date__c",
            "v.specificDate",
            function(cmp) {
                helper.initializeDualListbox(
                    cmp,
                    'v.specificDate',
                    'v.Discount.Specific_Date__c',
                    'v.availableDates',
                    'v.selectedDates'
                );
            }
    );
},
    moveOption: function(component, event, helper) {
        const button = event.getSource();
        const isAdding = button.get("v.iconName") === 'utility:right';
        const value = button.get("v.name");
        const fieldName = button.get("v.title");

        helper.moveOptionHelper(component, value, fieldName, isAdding);
    },

handleSaveDiscount : function(component, event, helper) {
        const newDiscount = component.get("v.Discount");
        const selectedProductWrappers = component.get("v.selectedProductWrappers");

//        console.log("wsave",selectedProductWrappers);

        if (!newDiscount.Name || newDiscount.Name.trim() === '') {
            helper.showToast($A.get("$Label.c.error"), 'Nazwa Rabatu jest wymagana.', 'error');
            return;
        }

        const action = component.get("c.createDiscount");

        action.setParams({
            "newDiscount": newDiscount,
            "selectedProducts": selectedProductWrappers
        });

        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {

                const result = response.getReturnValue();
                const discountId = result.Id;

                helper.showToast($A.get("$Label.c.successTitle"), $A.get("$Label.c.discount") + " " + result.Name + " " + $A.get("$Label.c.savedSuccessfully"), 'success');

                const navEvt = $A.get("e.force:navigateToSObject");
                if (navEvt) {
                    navEvt.setParams({
                        "recordId": discountId,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                }

            } else if (state === "ERROR") {
                const errors = response.getError();
                if (errors) {
                    helper.showToast($A.get("$Label.c.error"), errors[0].message, 'error');
                } else {
                    helper.showToast($A.get("$Label.c.error"), $A.get("$Label.c.unknownError"), 'error');
                }
            }
        });
        $A.enqueueAction(action);
    }

})