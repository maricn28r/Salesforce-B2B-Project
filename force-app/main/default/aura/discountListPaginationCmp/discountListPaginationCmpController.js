({
    doInit : function(component, event, helper) {
        helper.setColumns(component);
        helper.loadData(component); 
    },
    
    handlePrevious : function(component, event, helper) {
        const currentPage = component.get("v.currentPage");
        if (currentPage > 1) {
            component.set("v.currentPage", currentPage - 1);
            helper.loadData(component);
        }
    },
    
    handleNext : function(component, event, helper) {
        const currentPage = component.get("v.currentPage");
        const totalPages = component.get("v.totalPages");
        if (currentPage < totalPages) {
            component.set("v.currentPage", currentPage + 1);
            helper.loadData(component);
        }
    },

    handleRowAction: function(component, event, helper) {
        const action = event.getParam('action');
        const row = event.getParam('row');
        
        if (action.name === 'edit_record') {
            const navEvt = $A.get("e.force:navigateToSObject");
            if (navEvt) {
                navEvt.setParams({"recordId": row.id, "slideDevName": "detail"});
                navEvt.fire();
            }
        } else if (action.name === 'toggle_active') {
            helper.updateDiscount(component, row.id, row.Active);
        }
    }
})