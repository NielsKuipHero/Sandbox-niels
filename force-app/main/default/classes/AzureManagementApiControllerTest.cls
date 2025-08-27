@IsTest
public class AzureManagementApiControllerTest {
    @isTest static  void testGetCallout() {
        // Create the mock response based on a static resource
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectsFromsHiringManagerResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        // Call method to test
        AzureManagementApiClass amac = new AzureManagementApiClass();
        amac.Method ='GET';
        HttpResponse result = AzureManagementApiController.Callout(amac);
        // Verify mock response is not null
        System.assertNotEquals(null,result,
            'The callout returned a null response.');
        // Verify status code
        System.assertEquals(200,result.getStatusCode(),
          'The status code is not 200.');
        // Verify content type   
        System.assertEquals('application/json;charset=UTF-8',
          result.getHeader('Content-Type'),
          'The content type value is not expected.');  
        System.debug('####### Mockresponse: ' + result.getBody());
        string expectedbody = '{"customerId":"1001230","customerName":"Stichting Noordwest Ziekenhuisgroep","projects":[{"projectId":"001361","description":"Milo Kreuk","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6596,"functionDescription":"Projectleider","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":98.5,"purchasePrice":97.5,"workCodeId":"HeroD MK18","hoursPerWeek":24,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"10785","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001380","description":"Remco Piening","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6658,"functionDescription":"Functioneel applicatiebeheer","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":108.5,"purchasePrice":107.5,"workCodeId":"HeroD RP","hoursPerWeek":2,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11416","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001382","description":"Ivo Dijkgraaf","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6669,"functionDescription":"Infrastructuur specialist","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-04-30T00:00:00Z","dateBusiness":"2020-04-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":80.0,"purchasePrice":79.0,"workCodeId":"HeroD ID1","hoursPerWeek":40,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11417","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001407","description":"Michiel Vermeulen","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6796,"functionDescription":"Netwerk","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":82.0,"purchasePrice":81.0,"workCodeId":"HeroD MV16","hoursPerWeek":36,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11444","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001440","description":"Dave van der Kroft","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6952,"functionDescription":"Junior Consultant Lev & Contr management","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-10-21T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":61.0,"purchasePrice":60.0,"workCodeId":"HeroD DK6","hoursPerWeek":16,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11466","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001484","description":"Malissa van Rijn","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6954,"functionDescription":"Contract- en leveranciersmanager","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-12-12T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":0.0,"purchasePrice":90.0,"workCodeId":"HeroD MR12","hoursPerWeek":16,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11466","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"}]}';
        //System.assert(result.getBody()!=Null);
        System.assertEquals(expectedbody, result.getBody());
        //system.assertEquals(result.HttpResponse(), result.HttpResponse());    
    } 
    @isTest static  void testPutCallout() {
      // Create the mock response based on a static resource
      StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
      mock.setStaticResource('GetProjectsFromsHiringManagerResource');
      mock.setStatusCode(200);
      mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
      // Associate the callout with a mock response
      Test.setMock(HttpCalloutMock.class, mock);
      // Call method to test
      AzureManagementApiClass amac = new AzureManagementApiClass();
      amac.Method ='Put';
      amac.RequestBody = '';
      HttpResponse result = AzureManagementApiController.Callout(amac);
      // Verify mock response is not null
      System.assertNotEquals(null,result,
          'The callout returned a null response.');
      // Verify status code
      System.assertEquals(200,result.getStatusCode(),
        'The status code is not 200.');
      // Verify content type   
      System.assertEquals('application/json;charset=UTF-8',
        result.getHeader('Content-Type'),
        'The content type value is not expected.');  
      
      string expectedbody = '{"customerId":"1001230","customerName":"Stichting Noordwest Ziekenhuisgroep","projects":[{"projectId":"001361","description":"Milo Kreuk","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6596,"functionDescription":"Projectleider","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":98.5,"purchasePrice":97.5,"workCodeId":"HeroD MK18","hoursPerWeek":24,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"10785","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001380","description":"Remco Piening","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6658,"functionDescription":"Functioneel applicatiebeheer","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":108.5,"purchasePrice":107.5,"workCodeId":"HeroD RP","hoursPerWeek":2,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11416","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001382","description":"Ivo Dijkgraaf","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6669,"functionDescription":"Infrastructuur specialist","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-04-30T00:00:00Z","dateBusiness":"2020-04-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":80.0,"purchasePrice":79.0,"workCodeId":"HeroD ID1","hoursPerWeek":40,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11417","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001407","description":"Michiel Vermeulen","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6796,"functionDescription":"Netwerk","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-08-01T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":82.0,"purchasePrice":81.0,"workCodeId":"HeroD MV16","hoursPerWeek":36,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11444","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001440","description":"Dave van der Kroft","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6952,"functionDescription":"Junior Consultant Lev & Contr management","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-10-21T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":61.0,"purchasePrice":60.0,"workCodeId":"HeroD DK6","hoursPerWeek":16,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11466","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"},{"projectId":"001484","description":"Malissa van Rijn","projectGroup":"HeroBrok","clientId":"1001230","candidateId":6954,"functionDescription":"Contract- en leveranciersmanager","hiringManagerContactId":6718,"hiringManager":"Ellen Tijm","remarkInvoice":null,"dateStart":"2019-12-12T00:00:00Z","datePlanning":"2020-06-30T00:00:00Z","dateBusiness":"2020-06-30T00:00:00Z","dateEnd":null,"isFinished":false,"salesPrice":0.0,"purchasePrice":90.0,"workCodeId":"HeroD MR12","hoursPerWeek":16,"administration":10,"administrationName":"Hero Healthcare Services B.V.","purchaseRelationId":"11466","salesRelationId":"09253","isSpecialProject":false,"clientNumber":"09253","sfPlacementId":null,"cancellationPeriodText":"1 maand"}]}';
      //System.assert(result.getBody()!=Null);
      System.assertEquals(expectedbody, result.getBody());
      //system.assertEquals(result.HttpResponse(), result.HttpResponse());    
  } 
}