@isTest
public class ProjectInfoControllerTest {
    @isTest   
    static void GetCallout() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectsFromsHiringManagerResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Declare Emailaddresses voor running a test.
        List<string> emailaddresses = new List<string>();
        emailaddresses.add('d.ijer@nwz.nl');
        
        //Start test
        List<ProjectClass> pic = ProjectInfoController.ApexCallout(emailaddresses);
        System.assertNotEquals(null, pic);
    }
    @isTest   
    static void GetCalloutInvoke() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectsFromsHiringManagerResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Declare Emailaddresses voor running a test.
        List<string> emailaddresses = new List<string>();
        emailaddresses.add('d.ijer@nwz.nl');
        
        //Start test
        List<ProjectClass> pic = ProjectInfoController.ApexCalloutInvoke(emailaddresses);
        System.assertNotEquals(null, pic);
    }
        @isTest   
    static void GetCalloutInvokeResultEmpty() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectsFromsHiringManagerResource');
        mock.setStatusCode(400);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Declare Emailaddresses voor running a test.
        List<string> emailaddresses = new List<string>();
        emailaddresses.add('d.ijer@nwz.nl');
        
        //Start test
        List<ProjectClass> pic = ProjectInfoController.ApexCalloutInvoke(emailaddresses);
        System.assertEquals(null, pic);
    }

}