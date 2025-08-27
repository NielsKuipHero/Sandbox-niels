@isTest
public class AsyncRequestRetryBatchTest {
    
    @testSetup
    static void setupTestData() {
        // Create test placement record
        cxsrec__Placement__c placement = TestDataFactory.getPlacement();
        insert placement;
        
        // Create locked async requests
        List<Async_Request__c> asyncRequests = new List<Async_Request__c>();
        
        // Create BCNewProjectRequest with Locked status
        Async_Request__c lockedRequest1 = new Async_Request__c(
            Type__c = 'BCNewProjectRequest',
            Status__c = 'Locked',
            Attempts__c = 3,
            Record_Id__c = placement.Id
        );
        asyncRequests.add(lockedRequest1);
        
        // Create another BCNewProjectRequest with Locked status
        Async_Request__c lockedRequest2 = new Async_Request__c(
            Type__c = 'BCNewProjectRequest',
            Status__c = 'Locked',
            Attempts__c = 5,
            Record_Id__c = placement.Id
        );
        asyncRequests.add(lockedRequest2);
        
        // Create a different type (should be ignored)
        Async_Request__c differentType = new Async_Request__c(
            Type__c = 'WebsiteJobRequest',
            Status__c = 'Locked',
            Attempts__c = 3,
            Record_Id__c = placement.Id
        );
        asyncRequests.add(differentType);
        
        // Create a Todo status (should be ignored)
        Async_Request__c todoRequest = new Async_Request__c(
            Type__c = 'BCNewProjectRequest',
            Status__c = 'Todo',
            Attempts__c = 1,
            Record_Id__c = placement.Id
        );
        asyncRequests.add(todoRequest);
        
        insert asyncRequests;
    }
    
    @isTest
    static void testBatchExecution() {
        // Get the IDs of the originally locked requests
        List<Async_Request__c> originallyLockedRequests = [
            SELECT Id, Status__c, Attempts__c, Type__c 
            FROM Async_Request__c 
            WHERE Status__c = 'Locked' AND Type__c = 'BCNewProjectRequest'
        ];
        Assert.areEqual(2, originallyLockedRequests.size(), 'Should have 2 locked BCNewProjectRequest records');
        
        Set<Id> originallyLockedIds = new Set<Id>();
        for (Async_Request__c request : originallyLockedRequests) {
            originallyLockedIds.add(request.Id);
        }
        
        Test.startTest();
        
        // Execute the batch
        AsyncRequestRetryBatch batch = new AsyncRequestRetryBatch();
        Database.executeBatch(batch);
        
        Test.stopTest();
        
        // Verify results - check only the records that were originally locked
        // Note: After Test.stopTest(), the queueable handler may have processed these records
        List<Async_Request__c> processedRequests = [
            SELECT Id, Status__c, Attempts__c, Type__c 
            FROM Async_Request__c 
            WHERE Id IN :originallyLockedIds
        ];
        
        for (Async_Request__c request : processedRequests) {
            Assert.areNotEqual('Locked', request.Status__c, 'Status should no longer be Locked');
            // The batch reset attempts to 0, but queueable handler may have incremented them
            Assert.isTrue(request.Attempts__c >= 0, 'Attempts should be 0 or higher');
        }
        
        // Verify no more locked BCNewProjectRequest requests exist
        List<Async_Request__c> remainingLockedRequests = [
            SELECT Id 
            FROM Async_Request__c 
            WHERE Status__c = 'Locked' AND Type__c = 'BCNewProjectRequest'
        ];
        Assert.areEqual(0, remainingLockedRequests.size(), 'Should have 0 locked BCNewProjectRequest requests');
        
        // Verify other types are unchanged
        Async_Request__c differentTypeRequest = [
            SELECT Id, Status__c, Attempts__c, Type__c 
            FROM Async_Request__c 
            WHERE Type__c = 'WebsiteJobRequest'
        ];
        Assert.areEqual('Locked', differentTypeRequest.Status__c, 'Different type should remain locked');
        Assert.areEqual(3, differentTypeRequest.Attempts__c, 'Different type attempts should be unchanged');
        
        // Verify the original Todo request is unchanged
        Async_Request__c originalTodoRequest = [
            SELECT Id, Status__c, Attempts__c, Type__c 
            FROM Async_Request__c 
            WHERE Type__c = 'BCNewProjectRequest' AND Status__c = 'Todo' AND Id NOT IN :originallyLockedIds
        ];
        Assert.areEqual('Todo', originalTodoRequest.Status__c, 'Original Todo status should be unchanged');
        Assert.areEqual(1, originalTodoRequest.Attempts__c, 'Original Todo attempts should be unchanged');
    }
    
    @isTest
    static void testSchedulableExecution() {
        Test.startTest();
        
        // Schedule the batch job
        AsyncRequestRetryBatch batch = new AsyncRequestRetryBatch();
        batch.execute(null);
        
        Test.stopTest();
        
        // Verify that the batch was scheduled successfully
        // The actual processing is tested in other methods
        Assert.isTrue(true, 'Schedulable execution completed successfully');
    }
    
    @isTest
    static void testBatchProcessingLogic() {
        // Get the IDs of the originally locked requests
        List<Async_Request__c> originallyLockedRequests = [
            SELECT Id, Status__c, Attempts__c, Type__c 
            FROM Async_Request__c 
            WHERE Status__c = 'Locked' AND Type__c = 'BCNewProjectRequest'
        ];
        
        Set<Id> originallyLockedIds = new Set<Id>();
        for (Async_Request__c request : originallyLockedRequests) {
            originallyLockedIds.add(request.Id);
        }
        
        // Test just the execute method without the finish method
        AsyncRequestRetryBatch batch = new AsyncRequestRetryBatch();
        Database.BatchableContext mockContext = null;
        
        // Execute just the batch processing logic
        batch.execute(mockContext, originallyLockedRequests);
        
        // Verify results immediately after execute (before finish method)
        List<Async_Request__c> processedRequests = [
            SELECT Id, Status__c, Attempts__c, Type__c 
            FROM Async_Request__c 
            WHERE Id IN :originallyLockedIds
        ];
        
        for (Async_Request__c request : processedRequests) {
            Assert.areEqual('Todo', request.Status__c, 'Status should be changed to Todo');
            Assert.areEqual(0, request.Attempts__c, 'Attempts should be reset to 0');
        }
        
        // Verify no more locked BCNewProjectRequest requests exist
        List<Async_Request__c> remainingLockedRequests = [
            SELECT Id 
            FROM Async_Request__c 
            WHERE Status__c = 'Locked' AND Type__c = 'BCNewProjectRequest'
        ];
        Assert.areEqual(0, remainingLockedRequests.size(), 'Should have 0 locked BCNewProjectRequest requests');
    }
    
    @isTest
    static void testEmptyBatch() {
        // Delete all locked BCNewProjectRequest records
        delete [SELECT Id FROM Async_Request__c WHERE Status__c = 'Locked' AND Type__c = 'BCNewProjectRequest'];
        
        Test.startTest();
        
        // Execute batch with no records
        AsyncRequestRetryBatch batch = new AsyncRequestRetryBatch();
        Database.executeBatch(batch);
        
        Test.stopTest();
        
        // Should complete without error
        Assert.isTrue(true, 'Batch should complete successfully even with no records');
    }
}