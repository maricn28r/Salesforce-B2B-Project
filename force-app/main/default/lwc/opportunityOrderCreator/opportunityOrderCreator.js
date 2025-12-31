import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { NavigationMixin } from 'lightning/navigation';
import searchProducts from '@salesforce/apex/ProductSearchController.searchProducts';
import getProductCategories from '@salesforce/apex/ProductSearchController.getProductCategories';
import countProducts from '@salesforce/apex/ProductSearchController.countProducts';
import createOrderFromOpportunity from '@salesforce/apex/ProductSearchController.createOrderFromOpportunity';
import getDiscountedProducts from '@salesforce/apex/DiscountController.getDiscountedProducts';

import LABEL_PRODUCT_NAME from '@salesforce/label/c.productNameLabel';
import LABEL_CATEGORY from '@salesforce/label/c.categoryLabel';
import LABEL_PRICE from '@salesforce/label/c.priceLabel';
import LABEL_QUANTITY from '@salesforce/label/c.quantityLabel';
import LABEL_ALL_CATEGORIES from '@salesforce/label/c.allCategories';
import MSG_NO_PRODUCTS from '@salesforce/label/c.searchInfoNoProducts';
import MSG_CREATE_ORDER_SUCCESS from '@salesforce/label/c.createOrderSuccess';
import MSG_SELECT_PRODUCT_WARN from '@salesforce/label/c.selectProductWarning';
import MSG_QUANTITY_WARN from '@salesforce/label/c.quantityWarning';
import TITLE_ERROR from '@salesforce/label/c.error';
import TITLE_SEARCH_INFO from '@salesforce/label/c.searchInfo';
import TITLE_WARNING from '@salesforce/label/c.warning';
import LABEL_NEXT_STEP from '@salesforce/label/c.nextStepButton';
import LABEL_BACK from '@salesforce/label/c.backButton';
import LABEL_CREATE_ORDER from '@salesforce/label/c.createOrderButton';
import LABEL_REMOVE from '@salesforce/label/c.removeButton';
import LABEL_CARD_TITLE from '@salesforce/label/c.cardTitle';
import LABEL_SEARCH_FIELD from '@salesforce/label/c.searchFieldLabel';
import LABEL_SEARCH_PLACEHOLDER from '@salesforce/label/c.searchPlaceholder';
import LABEL_CATEGORY_FILTER from '@salesforce/label/c.categoryFilterLabel';
import LABEL_SEARCH_BUTTON from '@salesforce/label/c.searchButtonLabel';
import LABEL_SEARCH_RESULTS_HEADER from '@salesforce/label/c.searchResultsHeader';
import LABEL_REVIEW_HEADER from '@salesforce/label/c.reviewHeader';
import LABEL_CANCEL_BUTTON from '@salesforce/label/c.cancelButtonLabel';
import ERR_LOAD_CAT from '@salesforce/label/c.errorLoadingCategories';
import ERR_COUNT_PROD from '@salesforce/label/c.errorCountingProducts';
import ERR_LOAD_PROD from '@salesforce/label/c.errorLoadingProducts';
import ERR_CREATE_ORDER from '@salesforce/label/c.errorCreatingOrder';
import LABEL_TOTAL from '@salesforce/label/c.labelTotal';
import LABEL_PAGE from '@salesforce/label/c.labelPage';
import LABEL_OF from '@salesforce/label/c.labelOf';
import LABEL_ITEMS from '@salesforce/label/c.labelItems';
import MSG_UNKNOWN_ERROR from '@salesforce/label/c.unknownError';
import TITLE_SUCCESS from '@salesforce/label/c.successTitle';
import BASE_PRICE from '@salesforce/label/c.basePrice';
import DISCOUNTED_PRICE from '@salesforce/label/c.discountedPrice';
import TOTAL_DISCOUNTED from '@salesforce/label/c.totalDiscounted';
import DISCOUNT from '@salesforce/label/c.discount';
import NO_DISCOUNT from '@salesforce/label/c.noDiscountsFound';
import PRODUCT_EXTERNAL from '@salesforce/label/c.productExternal';
import PRODUCT_INTERNAL from '@salesforce/label/c.productInternal';
import ORIGIN from '@salesforce/label/c.origin';

const COLUMNS = [
    { label: LABEL_PRODUCT_NAME, fieldName: 'name', type: 'text' },
    { label: LABEL_CATEGORY, fieldName: 'family', type: 'text' },
    { label: LABEL_PRICE, fieldName: 'unitPrice', type: 'currency', cellAttributes: { alignment: 'left' } },
    { label: ORIGIN, fieldName: 'origin', type: 'text'},
    { label: LABEL_QUANTITY, fieldName: 'quantity', type: 'number', editable: true }
];

export default class OpportunityOrderCreator extends NavigationMixin(LightningElement) {
    labels = {
        nextStep: LABEL_NEXT_STEP,
        back: LABEL_BACK,
        createOrder: LABEL_CREATE_ORDER,
        remove: LABEL_REMOVE,
        cancel: LABEL_CANCEL_BUTTON,
        searchButton: LABEL_SEARCH_BUTTON,
        cardTitle: LABEL_CARD_TITLE,
        searchResultsHeader: LABEL_SEARCH_RESULTS_HEADER,
        reviewHeader: LABEL_REVIEW_HEADER,
        searchField: LABEL_SEARCH_FIELD,
        searchPlaceholder: LABEL_SEARCH_PLACEHOLDER,
        categoryFilter: LABEL_CATEGORY_FILTER,
        quantity: LABEL_QUANTITY,
        total: LABEL_TOTAL,
        page: LABEL_PAGE,
        of: LABEL_OF,
        items: LABEL_ITEMS,
        category: LABEL_CATEGORY,
        basePrice: BASE_PRICE,
        discountedPrice: DISCOUNTED_PRICE,
        totalDiscounted: TOTAL_DISCOUNTED,
        discount: DISCOUNT,
        noDiscountsFound:  NO_DISCOUNT,
        totalDiscountAmount: DISCOUNT,
        cartTotal: TOTAL_DISCOUNTED,
    };

    _recordId;
    _isInitialized = false;
    isSearching = true;
    isReviewing = false;
    isLoading = false;
    pageNumber = 1;
    pageSize = 10;
    totalRecords = 0;
    totalPages = 0;
    columns = COLUMNS;
    searchTerm = '';
    selectedCategory = '';
    @track productList = [];
    @track selectedProducts = [];
    selectedProductMap = new Map();
    productCategories;

    @api
    set recordId(value) {
        this._recordId = value;
        if (this._recordId && !this._isInitialized) {
            this._isInitialized = true;
            this.initializeData();
        }
    }
    get recordId() {
        return this._recordId;
    }

    get preSelectedRows() {
        return Array.from(this.selectedProductMap.keys());
    }

    get cartTotalDiscounted() {
        if (!this.selectedProducts || this.selectedProducts.length === 0) {
            return 0;
        }
        return this.selectedProducts.reduce((total, item) => {
            return total + (item.totalPriceDiscounted || 0);
            }, 0);
        }


    get cartTotalDiscountAmount() {
        if (!this.selectedProducts || this.selectedProducts.length === 0) {
            return 0;
        }
        return this.selectedProducts.reduce((totalDiscount, item) => {
            const baseTotal = (item.unitPrice || 0) * (item.quantity || 0);
            const discountedTotal = (item.totalPriceDiscounted || 0);
            return totalDiscount + (baseTotal - discountedTotal);
            }, 0);
        }

    initializeData() {
        this.isLoading = true;
        this.fetchCategories()
            .then(() => {
                this.handleSearch();
            })
            .catch(() => {
                this.isLoading = false;
            });
    }

    fetchCategories() {
        return new Promise((resolve, reject) => {
            getProductCategories({opportunityId: this.recordId})
                .then(data => {
                    this.productCategories = [{ label: LABEL_ALL_CATEGORIES, value: '' }];
                    data.forEach(category => {
                        this.productCategories.push({
                            label: category,
                            value: category
                        });
                    });
                    resolve();
                })
                .catch(error => {
                    this.showToast(TITLE_ERROR,ERR_LOAD_CAT + this.getErrorMessage(error), 'error');
                    reject();
                });
        });
    }

    handleSearch() {
        if (!this.recordId) return;
        this.pageNumber = 1;
        this.isLoading = true;
        countProducts({
            searchTerm: this.searchTerm,
            category: this.selectedCategory,
            opportunityId: this.recordId
        })
            .then(total => {
                this.totalRecords = total;
                this.totalPages = Math.ceil(total / this.pageSize);
                this.loadProducts();
            })
            .catch(error => {
                this.showToast(TITLE_ERROR, ERR_COUNT_PROD + this.getErrorMessage(error), 'error');
                this.isLoading = false;
            });
    }

    loadProducts() {
        if (!this.recordId) return;
        this.isLoading = true;
        let offset = (this.pageNumber - 1) * this.pageSize;
        searchProducts({
            searchTerm: this.searchTerm,
            category: this.selectedCategory,
            offset: offset,
            opportunityId: this.recordId
        })
            .then(result => {
                this.productList = result.map(item => {
                    const existingItem = this.selectedProductMap.get(item.id);
                    let quantity = existingItem ? existingItem.quantity : 1;
                    return {
                        ...item,
                        quantity: quantity,
                        id: item.id,
                        origin: item.externalId == null ? PRODUCT_INTERNAL : PRODUCT_EXTERNAL
                    };
                });
                this.isLoading = false;
                if (result.length === 0 && this.pageNumber === 1) {
                    this.showToast(TITLE_SEARCH_INFO, MSG_NO_PRODUCTS, 'info');
                }
            })
            .catch(error => {
                this.showToast(TITLE_ERROR, ERR_LOAD_PROD + this.getErrorMessage(error), 'error');
                this.isLoading = false;
            });
    }

    handlePrevious() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadProducts();
        }
    }

    handleNext() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.loadProducts();
        }
    }

    saveDraftValues() {
        const datatable = this.template.querySelector('lightning-datatable');
        if (!datatable) return;
        const draftValues = datatable.draftValues;
        if (draftValues && draftValues.length > 0) {
            this.handleCellChange({ detail: { draftValues: draftValues } });
        }
    }

    handleBackToSearch() {
        this.isSearching = true;
        this.isReviewing = false;
        this.loadProducts();
    }

     handleCreateOrder() {
         this.isLoading = true;
         const productsForApex = this.selectedProducts.map(p => ({
             productId: p.productId,
             quantity: p.quantity,
             unitPriceDiscounted: p.unitPriceDiscounted,
             discountName: p.discountName,
         }));
         createOrderFromOpportunity({
                 opportunityId: this.recordId,
                 selectedProducts: productsForApex
             })
             .then(order => {
                 let successMessage = MSG_CREATE_ORDER_SUCCESS.replace('{0}', order.OrderNumber);
                 this.showToast(TITLE_SUCCESS, successMessage, 'success');
                 this[NavigationMixin.Navigate]({
                     type: 'standard__recordPage',
                     attributes: {
                         recordId: order.Id,
                         objectApiName: 'Order',
                         actionName: 'view'
                     }
                 });
             })
             .catch(error => {
                 this.showToast(TITLE_ERROR, ERR_CREATE_ORDER + this.getErrorMessage(error), 'error');
             })
             .finally(() => {
                 this.isLoading = false;
             });
     }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
    }

    handleCategoryChange(event) {
        this.selectedCategory = event.detail.value;
        this.handleSearch();
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }

    getErrorMessage(error) {
        let message = MSG_UNKNOWN_ERROR;
        if (error) {
            if (error.body && error.body.message) {
                message = error.body.message;
            } else if (typeof error.message === 'string') {
                message = error.message;
            }
        }
        return message;
    }

    get isFirstPage() {
        return this.pageNumber === 1;
    }

    get isLastPage() {
        return this.pageNumber >= this.totalPages || this.totalRecords === 0;
    }

    updateSelectedProductsList() {
        this.selectedProducts = Array.from(this.selectedProductMap.values());
    }

    handleRowSelection(event) {
        const datatable = this.template.querySelector('lightning-datatable');
        if (!datatable) return;
        const selectedRows = datatable.getSelectedRows();
        const selectedIdsOnPage = new Set(selectedRows.map(row => row.id));
        const allCurrentMapKeys = new Set(this.selectedProductMap.keys());

        allCurrentMapKeys.forEach(itemId => {
            const isItemOnCurrentPage = this.productList.some(p => p.id === itemId);
             if (isItemOnCurrentPage && !selectedIdsOnPage.has(itemId)) {
                this.selectedProductMap.delete(itemId);
            }
        });

        selectedRows.forEach(item => {
            const existing = this.selectedProductMap.get(item.id);
            if (!existing) {
                this.selectedProductMap.set(item.id, {
                    productId: item.id,
                    name: item.name,
                    family: item.family,
                    unitPrice: item.unitPrice,
                    quantity: item.quantity && item.quantity > 0 ? item.quantity : 1
                });
            }
        });
        this.updateSelectedProductsList();
    }

    handleNextStep() {
        this.saveDraftValues();
        this.updateSelectedProductsList();
        if (this.selectedProducts.length === 0) {
            this.showToast(TITLE_WARNING, MSG_SELECT_PRODUCT_WARN, 'warning');
            return;
        }
        const hasInvalidQuantity = this.selectedProducts.some(p => p.quantity === null || p.quantity <= 0);
        if (hasInvalidQuantity) {
             this.showToast(TITLE_WARNING, MSG_QUANTITY_WARN, 'warning');
             return;
        }
        const productsForApex = this.selectedProducts.map(p => ({
            productId: p.productId,
            quantity: p.quantity
        }));
        this.isLoading = true;
        getDiscountedProducts({
            selectedProducts: productsForApex,
            opportunityId: this.recordId
        })
        .then(discountedWrappers => {
            this.selectedProductMap.clear();
            discountedWrappers.forEach(item => {
                this.selectedProductMap.set(item.productId, item);
            });
            this.updateSelectedProductsList();
            this.isSearching = false;
            this.isReviewing = true;
        })
        .catch(error => {
            this.showToast(TITLE_ERROR, TITLE_ERROR + ' ' + DISCOUNT + ' ' + this.getErrorMessage(error), 'error');
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    handleQuantityChange(event) {
        const { name: productId, value: newQuantity } = event.target;
        const item = this.selectedProductMap.get(productId);
        if (item) {
            item.quantity = Math.max(1, parseInt(newQuantity) || 1);
            this.updateSelectedProductsList();
        }
    }

    handleRemoveItem(event) {
        const productIdToRemove = event.target.name;
        this.selectedProductMap.delete(productIdToRemove);
        this.updateSelectedProductsList();
        if (this.selectedProducts.length === 0) {
            this.handleBackToSearch();
            return;
        }
        this.recalculateDiscounts();
    }

    recalculateDiscounts() {
        this.isLoading = true;

        const productsForApex = this.selectedProducts.map(p => ({
            productId: p.productId,
            quantity: p.quantity
        }));

        getDiscountedProducts({
            selectedProducts: productsForApex,
            opportunityId: this.recordId
        })
        .then(discountedWrappers => {
            this.selectedProductMap.clear();
            discountedWrappers.forEach(item => {
                this.selectedProductMap.set(item.productId, item);
            });
            this.updateSelectedProductsList();
        })
        .catch(error => {
            this.showToast(TITLE_ERROR, 'Error recalculating: ' + this.getErrorMessage(error), 'error');
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    handleCellChange(event) {
        const datatable = this.template.querySelector('lightning-datatable');
        const draftValues = event.detail.draftValues;
        const updatedProductList = JSON.parse(JSON.stringify(this.productList));
        draftValues.forEach(draft => {
            const productId = draft.id;
            const newQuantity = parseFloat(draft.quantity);
            const validQuantity = Math.max(1, newQuantity || 1);
            const index = updatedProductList.findIndex(item => item.id === productId);
            if (index !== -1) {
                updatedProductList[index].quantity = validQuantity;
            }
            const mapItem = this.selectedProductMap.get(productId);
            if (mapItem) {
                mapItem.quantity = validQuantity;
            }
        });
        this.productList = updatedProductList;
        datatable.draftValues = [];
    }
}