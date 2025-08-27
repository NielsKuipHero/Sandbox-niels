@isTest
private class DocumentationGenerationServiceTest {


@IsTest
    private static void testGenerateDocumentation() {
        // Arrange
        DocumentationSelector docSelector = new DocumentationSelectorMock();

        Placement__c p = new Placement__c();
        p.Time_registration_via__c = 'Hero portal';
        p.Id = fflib_IDGenerator.generate(Placement__c.SObjectType);

        PlacementSelector placementSelector = new PlacementSelectorImplMock(new List<Placement__c>{p});

        Documentation_Template__c t0 = new Documentation_Template__c();
        t0.Id = fflib_IDGenerator.generate(Documentation_Template__c.SObjectType);
        t0.Time_registration_via__c = 'Hero portal';

        Documentation_Template__c t1 = new Documentation_Template__c();
        t1.Id = fflib_IDGenerator.generate(Documentation_Template__c.SObjectType);

        Documentation_Template__c t2 = new Documentation_Template__c();
        t2.Id = fflib_IDGenerator.generate(Documentation_Template__c.SObjectType);

        Id cId = fflib_IDGenerator.generate(Account.SObjectType);

        DocumentationTemplateSelector docTemplateSelector = (DocumentationTemplateSelector)new DocumentationTemplateSelectorMock(
            new Map<Id, List<Documentation_Template__c>>{cId => new List<Documentation_Template__c>{t1, t2}},
            new Map<String, List<Documentation_Template__c>>{'Hero portal' => new List<Documentation_Template__c>{t0}}
        );

        List<DocumentationGenerationService.DocumentationRequest> requests = new List<DocumentationGenerationService.DocumentationRequest>();
        DocumentationGenerationService.DocumentationRequest req1 = new DocumentationGenerationService.DocumentationRequest();
        req1.placementId = p.Id;
        req1.customerId = cId;
        requests.add(req1);
        
        Test.startTest();
        new DocumentationGenerationService(placementSelector, docTemplateSelector, docSelector).generateDocumentation(requests);
        Test.stopTest();

        System.assertEquals(3, ((DocumentationSelectorMock)docSelector).insertedRecords, 'Expected 3 documentations to be created');
    }

    @IsTest
    private static void testDeleteDocumentation() {
        Documentation__c d1 = new Documentation__c(
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Id = fflib_IDGenerator.generate(Documentation__c.SObjectType)
        );

        Documentation__c d2 = new Documentation__c(
            Placement__c = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Id = fflib_IDGenerator.generate(Documentation__c.SObjectType)
        );

        DocumentationSelector docSelector = new DocumentationSelectorMock(new List<Documentation__c>{d1, d2});

        Test.startTest();
        new DocumentationGenerationService(null, null, docSelector).deleteDocumentation(new Set<Id>{d1.Placement__c, d2.Placement__c});
        Test.stopTest();

        System.assertEquals(2, ((DocumentationSelectorMock)docSelector).deletedRecords, 'Expected 2 documentations to be deleted');
    }
}