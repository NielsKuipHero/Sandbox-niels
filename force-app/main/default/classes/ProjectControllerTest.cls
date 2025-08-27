@isTest
public class ProjectControllerTest {
    @isTest   
    static void GetList_Success() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Declare Emailaddresses voor running a test.
        List<string> emailaddresses = new List<string>();
        emailaddresses.add('martien@heromail.eu');
        
        //Start test
        List<ProjectClass> pic = ProjectController.GetList(emailaddresses);
        System.assertNotEquals(null, pic);
    }
    @isTest   
    static void GetListInvoke_Success() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Declare Emailaddresses voor running a test.
        List<string> emailaddresses = new List<string>();
        emailaddresses.add('martien@heromail.eu');
        
        //Start test
        List<ProjectClass> pic = ProjectController.GetListInvoke(emailaddresses);
        System.assertNotEquals(null, pic);
    }
        @isTest   
    static void GetListInvokeReturnEmptyString() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProjectResource');
        mock.setStatusCode(400);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Declare Emailaddresses voor running a test.
        List<string> emailaddresses = new List<string>();
        emailaddresses.add('Martien@heromail.eu');
        
        //Start test
        List<ProjectClass> pic = ProjectController.GetListInvoke(emailaddresses);
        System.assertEquals(null, pic);
    }
    
    @isTest   
    //Update the 
    static void SetBusinessDate_Success() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('UpdateProjectsResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Creat Object to run the test of the projectclass
        List<Projectclass> projects = new List<ProjectClass>();
        ProjectClass project = new Projectclass();
        project.projectid = '000855';
        project.dateBusinessNew = Date.today();
        projects.add(project);
        Test.startTest();
        //Start test
        List<ProjectResponseClass> prcToCheck = ProjectController.SetBusinessDate(projects);
        Test.stopTest();
        List<ProjectResponseClass> prclist = new List<ProjectResponseClass>();
        ProjectResponseClass prc = new ProjectResponseClass();
        prc.statusCode = 200;
        prc.response = 'Project null wordt bijgewerkt. Nieuwe BusinessDatum ' + Date.today() +' is doorgegeven.';
        prclist.add(prc);
        system.debug('Test result:');
        system.debug(prcToCheck);
        System.assertNotEquals(null, prcToCheck);
        System.assertEquals(prclist[0].statusCode, prcToCheck[0].statusCode);
    }
    @isTest
    //Post an update on a project that cannot be updates. This should result into an error on the screen.
    static void SetBusinessDate_Failed() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('UpdateProjectsResource');
        mock.setStatusCode(400);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Creat Object to run the test of the projectclass
        List<Projectclass> projects = new List<ProjectClass>();
        ProjectClass project = new Projectclass();
        project.projectid = '000855';
        project.dateBusinessNew = Date.today();
        projects.add(project);
        Test.startTest();
        //Start test
        List<ProjectResponseClass> prcToCheck = ProjectController.SetBusinessDate(projects);
        Test.stopTest();
        List<ProjectResponseClass> prclist = new List<ProjectResponseClass>();
        ProjectResponseClass prc = new ProjectResponseClass();
        prc.statusCode = 400;
        prc.response = 'Project null kan niet worden bijgewerkt.';
        prclist.add(prc);
        system.debug('Test result:');
        system.debug(prcToCheck);
        System.assertNotEquals(null, prcToCheck);
        System.assertEquals(prclist[0].statusCode, prcToCheck[0].statusCode);
    }
    static void SetBusinessDate_asOtherUser_Failed() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('UpdateProjectsResource');
        mock.setStatusCode(400);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Creat Object to run the test of the projectclass
        List<Projectclass> projects = new List<ProjectClass>();
        ProjectClass project = new Projectclass();
        project.projectid = '000855';
        project.dateBusinessNew = Date.today();
        projects.add(project);
        Test.startTest();
        //Start test
        List<ProjectResponseClass> prcToCheck = ProjectController.SetBusinessDate(projects);
        Test.stopTest();
        List<ProjectResponseClass> prclist = new List<ProjectResponseClass>();
        ProjectResponseClass prc = new ProjectResponseClass();
        prc.statusCode = 400;
        prc.response = 'Project null kan niet worden bijgewerkt.';
        prclist.add(prc);
        System.assertNotEquals(null, prcToCheck);
        System.assertEquals(prclist[0].statusCode, prcToCheck[0].statusCode);
    }
    @isTest   
    //Update the 
    static void SetEndDate_Success() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('UpdateProjectsResource');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Creat Object to run the test of the projectclass
        List<Projectclass> projects = new List<ProjectClass>();
        ProjectClass project = new Projectclass();
        project.projectid = '000855';
        project.dateBusinessNew = Date.today();
        projects.add(project);
        Test.startTest();
        //Start test
        List<ProjectResponseClass> prcToCheck = ProjectController.SetEndDate(projects);
        Test.stopTest();
        List<ProjectResponseClass> prclist = new List<ProjectResponseClass>();
        ProjectResponseClass prc = new ProjectResponseClass();
        prc.statusCode = 200;
        prc.response = 'Project null wordt bijgewerkt. Nieuwe BusinessDatum ' + Date.today() +' is doorgegeven.';
        prclist.add(prc);
        system.debug('Test result:');
        system.debug(prcToCheck);
        System.assertNotEquals(null, prcToCheck);
        System.assertEquals(prclist[0].statusCode, prcToCheck[0].statusCode);
    }
    @isTest   

    static void SetEndDate_Failed() {
        //declare mock data
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('UpdateProjectsResource');
        mock.setStatusCode(400);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Associate the callout with a mock response
        Test.setMock(HttpCalloutMock.class, mock);
        
        //Creat Object to run the test of the projectclass
        List<Projectclass> projects = new List<ProjectClass>();
        ProjectClass project = new Projectclass();
        project.projectid = '000855';
        project.dateBusinessNew = Date.today();
        projects.add(project);
        Test.startTest();
        //Start test
        List<ProjectResponseClass> prcToCheck = ProjectController.SetEndDate(projects);
        Test.stopTest();
        List<ProjectResponseClass> prclist = new List<ProjectResponseClass>();
        ProjectResponseClass prc = new ProjectResponseClass();
        prc.statusCode = 400;
        prc.response = 'Project null kan niet worden bijgewerkt.';
        prclist.add(prc);
        system.debug('Test result:');
        system.debug(prcToCheck);
        System.assertNotEquals(null, prcToCheck);
        System.assertEquals(prclist[0].statusCode, prcToCheck[0].statusCode);
    }

}