({
    loadData : function(component) {
        const helper = this;
        component.set("v.isLoading", true);
        const currentPage = component.get("v.currentPage");
        const pageSize = component.get("v.pageSize");
        const totalRecords = component.get("v.totalRecords");
        const offset = (currentPage - 1) * pageSize;

        if (totalRecords === 0) {
            const countAction = component.get("c.getTotalDiscountCount");
            countAction.setCallback(this, function(response) {
                if (response.getState() === "SUCCESS") {
                    const count = response.getReturnValue();
                    component.set("v.totalRecords", count);
                    const totalPages = Math.ceil(count / pageSize);
                    component.set("v.totalPages", totalPages > 0 ? totalPages : 1);
                    helper.fetchPagedDiscounts(component, pageSize, offset);
                } else {
                    helper.handleError(component, response);
                    component.set("v.isLoading", false);
                }
            });
            $A.enqueueAction(countAction);
        } else {
            helper.fetchPagedDiscounts(component, pageSize, offset);
        }
    },

    fetchPagedDiscounts : function(component, pageSize, offset) {
        const helper = this;
        const action = component.get("c.getPagedDiscountsWrapper"); 
        
        action.setParams({
            "pageSize": pageSize,
            "offset": offset
        });
        
        action.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                const wrappers = response.getReturnValue();
                helper.flattenData(component, wrappers); 
                component.set("v.isLoading", false);
            } else {
                helper.handleError(component, response);
                component.set("v.isLoading", false);
            }
        });
        $A.enqueueAction(action);
    },

    flattenData: function(component, wrapperList) {
        const flatData = [];
        wrapperList.forEach(function(wrap) {
            flatData.push({
                id: wrap.id,
                Name: wrap.name,
                NameLink: '/' + wrap.id,
                Active: wrap.isActive,
                ActiveStatus: wrap.isActive ? $A.get("$Label.c.active") : $A.get("$Label.c.inactive"),
                StartDate: wrap.startDate,
                EndDate: wrap.endDate
            });
        });

        component.set('v.data', flatData);
    },

    setColumns: function(component) {
        component.set('v.columns', [
            {
                label: $A.get("$Label.c.name"),
                fieldName: 'NameLink',
                type: 'url',
                typeAttributes: {label: { fieldName: $A.get("$Label.c.name") }, target: '_self'}
            },
            {
                label: $A.get("$Label.c.status"),
                fieldName: 'ActiveStatus',
                type: 'text',
            },
            {
                label: $A.get("$Label.c.startDate"),
                fieldName: 'StartDate',
                type: 'date-local',
            },
            {
                label: $A.get("$Label.c.endDate"),
                fieldName: 'EndDate',
                type: 'date-local',
            },
            {
                label: $A.get("$Label.c.action"),
                type: 'action',
                initialWidth: 200,
                typeAttributes: {
                    rowActions: [
                        { label: $A.get("$Label.c.toggleActivity"), name: 'toggle_active' },
                        { label: $A.get("$Label.c.edit"), name: 'edit_record' }
                    ]
                }
            }
        ]);
    },

    updateDiscount : function(component, discountId, currentStatus) {
        const self = this;
        const action = component.get("c.toggleDiscountActive");

        action.setParams({
            "discountId": discountId,
            "currentStatus": currentStatus
        });

        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                self.loadData(component);
                this.showToast($A.get("$Label.c.successTitle"), $A.get("$Label.c.statusChanged"), 'success');
            } else {
                this.handleError(response);
            }
        });

        $A.enqueueAction(action);
    },

    handleError : function(response) {
        const errors = response.getError();
        const errorMessage = "Nieznany błąd.";
        if (errors && errors[0] && errors[0].message) {
            errorMessage = errors[0].message;
        }
        this.showToast($A.get("$Label.c.error"), $A.get("$Label.c.error") + errorMessage, 'error');
        console.error($A.get("$Label.c.error"), errors);
    },

    showToast : function(title, message, type) {
        const toastEvent = $A.get("e.force:showToast");
        if (toastEvent) {
            toastEvent.setParams({
                "title": title,
                "message": message,
                "type": type,
                "mode": "dismissible"
            });
            toastEvent.fire();
        } else {
            alert(title + ": " + message);
        }
    }
})