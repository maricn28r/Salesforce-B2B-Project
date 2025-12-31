({
    getPicklistValuesHelper: function(component, objectName, fieldName, attributeName, callback) {
        const action = component.get("c.getPicklistValues");
        action.setParams({
            "objectName": objectName,
            "fieldName": fieldName
        });

        action.setCallback(this, $A.getCallback(function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                component.set(attributeName, response.getReturnValue());
                if (callback) {
                    callback(component);
                }
            }
        }));

        $A.enqueueAction(action);
    },

    initializeDualListbox: function(component, allOptionsAttr, selectedValuesAttr, availableAttr, selectedAttr) {
        const allOptions = component.get(allOptionsAttr);
        const selectedValues = component.get(selectedValuesAttr);

        const available = [];
        const selected = [];
        const selectedSet = new Set(selectedValues || []);

        allOptions.forEach(function(option) {
            if (selectedSet.has(option.value)) {
                selected.push(option);
            } else {
                available.push(option);
            }
        });

        component.set(availableAttr, available);
        component.set(selectedAttr, selected);
    },

    moveOptionHelper: function(component, value, fieldName, isAdding) {
        const mapping = {
            'Occurrance_Day__c': {
                available: 'v.availableDays',
                selected: 'v.selectedDays'
            },
            'Specific_Date__c': {
                available: 'v.availableDates',
                selected: 'v.selectedDates'
            }
        };

        const fieldMap = mapping[fieldName];
        if (!fieldMap) return;

        const availableAttr = fieldMap.available;
        const selectedAttr = fieldMap.selected;
        const sobjectAttr = 'v.Discount.' + fieldName;
        const availableList = component.get(availableAttr);
        const selectedList = component.get(selectedAttr);

        const sourceList = isAdding ? availableList : selectedList;
        const targetList = isAdding ? selectedList : availableList;

        const optionIndex = sourceList.findIndex(function(opt) {
            return opt.value === value;
        });

        if (optionIndex === -1) return;
        const optionToMove = sourceList.splice(optionIndex, 1)[0];
        targetList.push(optionToMove);
        targetList.sort(function(a, b) {
            return a.label.localeCompare(b.label);
        });

        component.set(availableAttr, availableList.slice());
        component.set(selectedAttr, selectedList.slice());

        const finalSelectedValues = selectedList.map(function(opt) {
            return opt.value;
        });
        console.log('Finalnie wybrane wartosci: ', finalSelectedValues);
        component.set(sobjectAttr, finalSelectedValues);
    },

    showToast: function(title, message, type) {
            const toastEvent = $A.get("e.force:showToast");
            if (toastEvent) {
                toastEvent.setParams({
                    "title": title,
                    "message": message,
                    "type": type
                });
                toastEvent.fire();
            } else {
                console.warn( + message);
            }
        }
})