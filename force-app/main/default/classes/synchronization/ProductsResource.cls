@RestResource(UrlMapping='/ProductSync/*')
global with sharing class ProductsResource {

    @HttpPost
    global static void receiveProducts() {
        try {
            if (RestContext.request.requestBody == null) {
                throw new ProductRestSyncService.ProductSynchronizationException(System.Label.emptyBody);
            }
            ProductRestSyncService.handleInsert(RestContext.request.requestBody.toString());
            setResponse(201, System.Label.created, System.Label.syncProductsInsered);
        } catch (ProductRestSyncService.ProductSynchronizationException e) {
            setResponse(400, System.Label.error, e.getMessage());
        } catch (Exception e) {
            setResponse(500, System.Label.error, e.getMessage());
        } finally {
            ProductRestSyncService.saveSyncLog(new ProductRestSyncService.SyncLog(RestContext.request, RestContext.response));
        }
    }

    @HttpDelete
    global static void deleteProducts() {
        try {
            if (RestContext.request.requestBody == null) {
                throw new ProductRestSyncService.ProductSynchronizationException(System.Label.emptyBody);
            }
            ProductRestSyncService.handleDelete(RestContext.request.requestBody.toString());
            setResponse(200, System.Label.successTitle,  System.Label.syncProductsDeletedSuccessfully);
        } catch (ProductRestSyncService.ProductSynchronizationException e) {
            setResponse(400, System.Label.error, e.getMessage());
        } catch (Exception e) {
            setResponse(500, System.Label.error, e.getMessage());
        } finally {
            ProductRestSyncService.saveSyncLog(new ProductRestSyncService.SyncLog(RestContext.request, RestContext.response));
        }
    }

    @HttpPatch
    global static void updateProducts() {
        try {
            if (RestContext.request.requestBody == null) {
                throw new ProductRestSyncService.ProductSynchronizationException(System.Label.emptyBody);
            }
            ProductRestSyncService.handleUpdate(RestContext.request.requestBody.toString());
            setResponse(200, System.Label.successTitle, System.Label.updated + System.Label.product);
        } catch (ProductRestSyncService.ProductSynchronizationException e) {
            setResponse(400, System.Label.error, e.getMessage());
        } catch (Exception e) {
            setResponse(500, System.Label.error, e.getMessage());
        } finally {
            ProductRestSyncService.saveSyncLog(new ProductRestSyncService.SyncLog(RestContext.request, RestContext.response));
        }
    }

    private static void setResponse(Integer statusCode, String status, String message) {
        RestResponse res = RestContext.response;
        res.statusCode = statusCode;
        res.addHeader('Content-Type', 'application/json');
        Map<String, String> responseMap = new Map<String, String>{
                'status' => status,
                'message' => message
        };
        res.responseBody = Blob.valueOf(JSON.serialize(responseMap));
    }
}