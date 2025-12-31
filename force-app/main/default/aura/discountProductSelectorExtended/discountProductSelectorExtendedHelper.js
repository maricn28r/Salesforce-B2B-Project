({
    loadCategories: function(component) {
        const helper = this;
        const action = component.get("c.getProductCategories");
        component.set("v.isLoading", true);
        action.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                component.set("v.categories", response.getReturnValue());
                helper.loadProducts(component);
            } else {
                console.error($A.get("$Label.c.error"), response.getError());
                helper.showToast($A.get("$Label.c.error"), $A.get("$Label.c.error"), 'error');
                component.set("v.isLoading", false);
            }
        });
        $A.enqueueAction(action);
    },

    loadProducts: function(component) {
        const helper = this;
        const currentPage = component.get("v.currentPage");
        const pageSize = component.get("v.pageSize");
        const searchTerm = component.get("v.searchTerm");
        const selectedCategory = component.get("v.selectedCategory");
        const offset = (currentPage - 1) * pageSize;
        helper.fetchPagedProducts(component, searchTerm, selectedCategory, offset);
    },

    fetchPagedProducts: function(component, searchTerm, category, offset) {
        const helper = this;
        const action = component.get("c.searchProducts");

        action.setParams({
            "searchTerm": searchTerm,
            "category": category,
            "offset": offset
        });

        action.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                let wrappers = response.getReturnValue();

                wrappers = wrappers.map(function(product) {
                    product.origin = product.externalId ? $A.get("$Label.c.productExternal") : $A.get("$Label.c.productInternal");
                    return product;
                });

                const selectedProducts = component.get("v.selectedProducts");
                const selectedIds = new Set(selectedProducts.map(p => p.id));

                const filteredWrappers = wrappers.filter(product => {
                    return !selectedIds.has(product.id);
                });

                component.set("v.availableProducts", filteredWrappers);

                const pageSize = component.get("v.pageSize");
                const totalRecords = filteredWrappers.length;
                if (totalRecords < pageSize) {
                    component.set("v.totalPages", component.get("v.currentPage"));
                } else if (totalRecords === pageSize && component.get("v.currentPage") === component.get("v.totalPages")) {
                     component.set("v.totalPages", component.get("v.totalPages") + 1);
                }
                component.set("v.isLoading", false);
            } else {
                console.error($A.get("$Label.c.error"), response.getError());
                helper.showToast($A.get("$Label.c.error"), $A.get("$Label.c.error"), 'error');
                component.set("v.isLoading", false);
            }
        });
        $A.enqueueAction(action);
    },

    searchDebounced: function(component) {
        const helper = this;
        if (helper.searchDebounced) {
            clearTimeout(helper.searchDebounced);
        }
        helper.searchDebounced = setTimeout($A.getCallback(function() {
            component.set("v.currentPage", 1);
            helper.loadProducts(component);
        }), 400);
    },

    setColumns: function(component) {
        component.set('v.availableColumns', [
            { label: $A.get("$Label.c.name"), fieldName: 'name', type: 'text' },
            { label: $A.get("$Label.c.origin"), fieldName: 'origin', type: 'text' },
            { label: $A.get("$Label.c.categoryLabel"), fieldName: 'family', type: 'text' },
            {
                type: 'action',
                initialWidth: 50,
                typeAttributes: {
                    rowActions: [{ label: $A.get("$Label.c.addMsg"), name: 'add_product', iconName: 'utility:add' }]
                }
            }
        ]);

        component.set('v.selectedProductColumns', [
            { label: $A.get("$Label.c.name"), fieldName: 'name', type: 'text' },
            { label: $A.get("$Label.c.origin"), fieldName: 'origin', type: 'text' },
            { label: $A.get("$Label.c.categoryLabel"), fieldName: 'family', type: 'text' },
            {
                type: 'action',
                initialWidth: 50,
                typeAttributes: {
                    rowActions: [{ label: $A.get("$Label.c.delete"), name: 'remove_product', iconName: 'utility:delete' }]
                }
            }
        ]);
    },

    moveProduct: function(component, productId, isAdding) {
        const helper = this;
        const availableList = component.get("v.availableProducts");
        let selectedList = component.get("v.selectedProducts");
        const sourceList = isAdding ? availableList : selectedList;
        const targetList = isAdding ? selectedList : availableList;
        const optionIndex = sourceList.findIndex(function(prodWrapper) {
            return prodWrapper.id === productId;
        });

        if (optionIndex === -1) {
            helper.showToast($A.get("$Label.c.error"), $A.get("$Label.c.error"), 'warning');
            return;
        }

        const optionToMove = sourceList.splice(optionIndex, 1)[0];

        if (isAdding) {
            selectedList.push(optionToMove);
            helper.showToast($A.get("$Label.c.successTitle"), $A.get("$Label.c.product") + " " + optionToMove.name + " " + $A.get("$Label.c.addedToList"), 'success');
        } else {
            helper.showToast($A.get("$Label.c.successTitle"), $A.get("$Label.c.product") + " " + optionToMove.name + " " + $A.get("$Label.c.removedFromList"), 'info');
        }
        helper.loadProducts(component);

        selectedList.sort((a, b) => a.name.localeCompare(b.name));
        component.set("v.selectedProducts", selectedList.slice());
        helper.updateSelectionWrapper(component, selectedList);
    },

    updateSelectionWrapper: function(component, selectedList) {
        const selectionWrappers = selectedList.map(prod => ({
            productId: prod.id,
        }));
        component.set("v.selectedProductWrappers", selectionWrappers);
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