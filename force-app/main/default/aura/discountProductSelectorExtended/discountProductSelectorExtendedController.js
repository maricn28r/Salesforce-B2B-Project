({
    doInit : function(component, event, helper) {
        helper.setColumns(component);
        helper.loadCategories(component);
    },
    handleFilterChange : function(component, event, helper) {
    },
    handleSearchButtonClick : function(component, event, helper) {
        component.set("v.currentPage", 1);
        helper.loadProducts(component);
    },
    handlePageChange : function(component, event, helper) {
        helper.loadProducts(component);
    },
    handlePrevious : function(component, event, helper) {
        let currentPage = component.get("v.currentPage");
        if (currentPage > 1) {
            component.set("v.currentPage", currentPage - 1);
        }
    },
    handleNext : function(component, event, helper) {
        let currentPage = component.get("v.currentPage");
        let totalPages = component.get("v.totalPages");
        if (currentPage < totalPages) {
            component.set("v.currentPage", currentPage + 1);
        }
    },
    handleAddProduct: function(component, event, helper) {
        const row = event.getParam('row');
        const action = event.getParam('action');
        if (action.name === 'add_product') {
            helper.moveProduct(component, row.id, true);
        }
    },
    handleRemoveProduct: function(component, event, helper) {
        const row = event.getParam('row');
        const action = event.getParam('action');
        if (action.name === 'remove_product') {
            helper.moveProduct(component, row.id, false);
        }
    }
})