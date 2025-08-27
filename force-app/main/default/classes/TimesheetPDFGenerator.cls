global class TimesheetPDFGenerator {


    // Private inner wrapper to keep track of each Timesheet Id and its ContentVersion record.
    private class TimesheetContentWrapper {
        public Id timesheetId;
        public ContentVersion cv;
        
        public TimesheetContentWrapper(Id tsId, ContentVersion cvRecord) {
            this.timesheetId = tsId;
            this.cv = cvRecord;
        }
    }
    
    // Invocable method that processes a list of Timesheet record Ids,
    // creates ContentVersion and ContentDocumentLink records, and returns the ContentVersion Ids.
    @InvocableMethod(label='Generate Timesheet PDF File')
    public static List<Response> generatePDF(List<Request> requests) {
        List<TimesheetContentWrapper> wrappers = new List<TimesheetContentWrapper>();
        List<ContentVersion> cvsToInsert = new List<ContentVersion>();
        
        // Build list of ContentVersion records and store wrappers for later use.
        for (Request req : requests) {
            Blob pdfBlob = generatePDFBlob(req.timesheetId);
            ContentVersion cv = new ContentVersion(
                Title = 'timesheet_' + req.timesheetId,
                PathOnClient = 'timesheet_' + req.timesheetId + '.pdf',
                VersionData = pdfBlob
            );
            cvsToInsert.add(cv);
            wrappers.add(new TimesheetContentWrapper(req.timesheetId, cv));
        }
        
        // Bulk insert the ContentVersion records.
        insert cvsToInsert;
        
        // Collect the inserted ContentVersion Ids.
        Set<Id> cvIds = new Set<Id>();
        for (TimesheetContentWrapper wrapper : wrappers) {
            cvIds.add(wrapper.cv.Id);
        }
        
        // Query all inserted ContentVersion records in one SOQL call to get their ContentDocumentIds.
        List<ContentVersion> insertedCVs = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :cvIds];
        Map<Id, ContentVersion> cvMap = new Map<Id, ContentVersion>();
        for (ContentVersion cv : insertedCVs) {
            cvMap.put(cv.Id, cv);
        }
        
        // Create a ContentDocumentLink for each ContentVersion to link the file to the Timesheet.
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        for (TimesheetContentWrapper wrapper : wrappers) {
            ContentVersion insertedCV = cvMap.get(wrapper.cv.Id);
            if (insertedCV != null) {
                ContentDocumentLink cdl = new ContentDocumentLink(
                    ContentDocumentId = insertedCV.ContentDocumentId,
                    LinkedEntityId = wrapper.timesheetId,
                    ShareType = 'V',       // Viewer permission.
                    Visibility = 'InternalUsers'
                );
                cdlList.add(cdl);
            }
        }
        insert cdlList;
        
        // Prepare output list of ContentVersion Ids.
        List<Response> contentVersionIds = new List<Response>();
        for (ContentVersion cv : insertedCVs) {
            response response = new response();
            response.contentVersionId = cv.Id;
            contentVersionIds.add(response);
        }
        return contentVersionIds;
    }
    
    // Helper method to generate a PDF Blob from a Visualforce page.
    private static Blob generatePDFBlob(Id timesheetId) {
        // PageReference ref = Page.TimesheetExport;
        String vfUrl = 'https://' + DomainCreator.getVisualforceHostname(null) + '/apex/TimesheetExport';

        PageReference ref = new PageReference(vfUrl);
        ref.getParameters().put('recordid', String.valueOf(timesheetId));
        System.debug('REF:::::' + ref);
        Blob pdfBlob = !Test.isRunningTest() ? ref.getContent() : Blob.valueOf('Test PDF content');
        return pdfBlob;
    }

    public class Request {
        @InvocableVariable(required=true label='Timesheet Record Id')
        public string timesheetId;
      }

      public class Response {
        @InvocableVariable(label='ContentVersion Id')
        public string contentVersionId;
      }
}