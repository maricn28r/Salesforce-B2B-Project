({
    loadSettings: function(component) {
        const action = component.get("c.getGlobalSettings");

        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.settings", response.getReturnValue());
            } else if (state === "ERROR") {
                const errors = response.getError();
                const message = 'Nieznany błąd.';
                if (errors && errors[0] && errors[0].message) {
                    message = errors[0].message;
                }
                 this.showToast($A.get("$Label.c.error"), message , 'error');
            }
        });
        $A.enqueueAction(action);
    },

    saveSettings: function(component) {
        const settings = component.get("v.settings");
        const action = component.get("c.saveGlobalSettings");
        if(settings.Price_Floor_Percentage__c > 100 || settings.Price_Floor_Percentage__c < 0){
            this.showToast($A.get("$Label.c.error"), $A.get("$Label.c.priceFloorPercentage") , 'error');
        } else {
             action.setParams({
                         "aggregationStrategy": settings.Aggregation_Strategy__c,
                         "priceFloorPercentage": settings.Price_Floor_Percentage__c
                     });

                     action.setCallback(this, function(response) {
                         const state = response.getState();
                         if (state === "SUCCESS") {
                              this.showToast($A.get("$Label.c.successTitle"), $A.get("$Label.c.globalSettings") + " " + $A.get("$Label.c.savedSuccessfully"), 'success');
                         } else if (state === "ERROR") {
                             this.showToast($A.get("$Label.c.error"), $A.get("$Label.c.globalSettings") , 'error');
                         }
                     });
                     $A.enqueueAction(action);
        }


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