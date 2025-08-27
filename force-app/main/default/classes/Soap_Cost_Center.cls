global with sharing class Soap_Cost_Center {
    
    webservice static string sGet(String id) {
        String accountId = '0010X00004N7wyOQAR';
        if(test.isRunningTest()) accountId = id;
        String accountName = [SELECT name FROM account WHERE id = :accountId limit 1].Name;    
        return accountName;
    }
    
    webservice static boolean sUpsert(List<VM_Cost_center>  costcenters) {
        string accountId = '0010X00004N7wyOQAR';
        if(test.isRunningTest()) accountId = [SELECT id FROM Account WHERE Name = 'Test Account' LIMIT 1].id;
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community login Hero' LIMIT 1].Id;
        //Loop through objects
        for(VM_cost_center cs : costcenters) {
            HERO_Cost_Center__c csToAdd = new HERO_Cost_Center__c();
            list<HERO_Cost_Center__c> costcenter = [SELECT id, HERO_Blocked__c FROM HERO_Cost_Center__c WHERE HERO_Description__c = :cs.description.trim() AND HERO_Account__c = :accountId limit 1];
            if(!costcenter.isEmpty()) { // if cost center exist upsert
                csToAdd.Id = costcenter[0].Id;
                csToAdd.Name = cs.Name.trim();
                if(cs.description != Null){
                    csToAdd.HERO_Description__c = cs.description.trim();
                }
                csToAdd.HERO_Blocked__c = costcenter[0].HERO_Blocked__c;
                if(cs.blocked != Null){
                    csToAdd.HERO_Blocked__c = cs.blocked;
                }
                upsert csToAdd;
                
                // set all current approvers to disabled.
                list<HERO_Cost_Center_Approver__c> toDisable = [
                    select
                    id
                    from
                    HERO_Cost_Center_Approver__c
                    where
                    HERO_Cost_Center__r.HERO_Account__c = :accountId and
                    HERO_Cost_Center__c = :costcenter[0].Id and
                    HERO_Blocked__c = false
                ];
                // loop over all currently not disabled aprovers and disable them one by one
                for(HERO_Cost_Center_Approver__c csa: toDisable) {
                    //HERO_Cost_Center__c csaToDisable = new HERO_Cost_Center__c();
                    //csaToDisable.Id = csa.Id;
                    csa.HERO_Blocked__c = true;
                    upsert csa;
                }
            } else {
                // Create and insert new Cost center
                csToAdd.Name = cs.Name.trim();
                if(cs.description != null){
                    csToAdd.HERO_Description__c = cs.description.trim();
                }
                csToAdd.HERO_Account__c = accountId;
                csToAdd.HERO_Blocked__c = false;
                if(cs.blocked != Null){
                    csToAdd.HERO_Blocked__c = cs.blocked;
                }
                insert csToAdd;
            }
            // Loop over all approvers, and update to current situation or create
            addCsa(profileId, cs.costCenterApprovers, csToAdd.Id, csToAdd.HERO_Blocked__c, accountId);
        }
        addPermissionSet();
        return  true;
    }
    
    // Private function to generate the Cost Center approvers.
    private static boolean addCsa(Id profileId, List<VM_Cost_center_Approver>  wscsaList, string csId, boolean blocked, Id AccountId) {
        //string accountId = '0010X00004N7wyOQAR';
        for(VM_Cost_center_Approver csa : wscsaList) {
            list<HERO_Cost_Center_Approver__c> existingscsa = [SELECT id, HERO_Level__c FROM HERO_Cost_Center_Approver__c WHERE HERO_Cost_Center__r.HERO_Account__c = :accountId AND HERO_Email__c = :csa.email.trim() AND HERO_Cost_Center__c = :csId LIMIT 1];
            
            HERO_Cost_Center_Approver__c csaToAdd = new HERO_Cost_Center_Approver__c();
            if(!existingscsa.isEmpty()){ // relation already exists, lets use that relation's ID
                csaToAdd.id = existingscsa[0].Id;
            } else { // create new ID
                csaToAdd.HERO_Cost_Center__c = csId;
            }
            csaToAdd.HERO_Level__c = Decimal.ValueOf(csa.level);
            
            if(blocked || (csa.blocked != Null && csa.blocked)){
                // blocked if either the aprover is blocked, or the cost center is blocked.
                csaToAdd.HERO_Date_blocked__c = Date.Today();
                csaToAdd.HERO_Blocked__c = true;
            } else {
                csaToAdd.HERO_Blocked__c = false;
            }
            csaToAdd.name = csa.name.trim();
            csaToAdd.HERO_First_name__c = csa.name.trim();
            csaToAdd.HERO_Email__c  = csa.email.trim();
            csaToAdd.HERO_Employee_code__c = Decimal.ValueOf(csa.code);
            
            Contact contact = insertUser(profileId, csa.name.trim(), csa.email.trim(), csa.code);
            csaToAdd.HERO_Contact__c = contact.Id;
            try {
                upsert csaToAdd;
            } catch (DmlException e) {
                throw  e;
            }
        }
        
        return true;
    }
    
    private static Contact insertUser(
        String profileId,
        String name,
        String email,
        String code) {
            
            Contact contact = null;
            list<Contact> contacts = [SELECT Id FROM Contact WHERE email = :email LIMIT 1];
            if(contacts.isEmpty()){
                System.debug('Creating NWZ contact: ' + name + ', ' + email);
                // create Salesforce Contact
                contact = new Contact(lastname=name,
                                      email=email);
                contact.AccountId='0010X00004N7wyOQAR';
                insert contact;
            } else {
                contact = contacts[0];
            }
            string username = 'NWZ'+email;
            string nickname = 'NWZ'+code;
            string alias = 'N'+code;
            
            list<User> users = [SELECT Id FROM User
                                WHERE
                                Email = :email or
                                Username = :username or
                                CommunityNickname = :nickname or
                                Alias = :alias
                                LIMIT 1];
            if(users.isEmpty()){
                //Create Salesforce user
                User u = new user();
                u.LastName = name;
                u.Email = email;
                u.Alias = alias;
                u.Username = username;
                u.CommunityNickname = nickname;
                u.LocaleSidKey = 'nl_NL';
                u.TimeZoneSidKey = 'Europe/Amsterdam';
                u.ProfileID = profileId;
                u.EmployeeNumber = nickname;
                u.isActive = true;
                u.LanguageLocaleKey = 'nl_NL';
                u.EmailEncodingKey = 'UTF-8';
                u.HERO_NWZ_automatic_user__c  = false;
                u.ContactId = contact.Id;
                
                u.PortalRole = '';
                try {
                    insert u;
                } catch (DmlException e) {
                    System.debug('Error creating NWZ user:' + name + ', ' + email+' result: '+e);
                    throw e;
                }
                System.debug('Created NWZ user: ' + name + ', Id=' + u.Id);
            }
            return contact;
        }
    
    @future
    Private static void addPermissionSet(){
        Id myPermissionSetId = [SELECT Id FROM PermissionSet WHERE Name = 'Portal_user_NWZ'].Id;
        List<User> userList = new List<User>();
        List<PermissionSetAssignment> psaList = new List<PermissionSetAssignment>();
        Set<Id> ExcludeUsers = new Set<Id>(); 
        
        //exclude existing entries for reloading data
        for(PermissionSetAssignment psa :[SELECT id, AssigneeId FROM PermissionSetAssignment WHERE PermissionSetId = :myPermissionSetId]){
            ExcludeUsers.add(psa.AssigneeId);
        }
        
        for(User u : [SELECT id FROM User WHERE profile.Name = 'Customer Community login Hero' AND isActive = TRUE AND HERO_NWZ_automatic_user__c = FALSE]){
            u.HERO_NWZ_automatic_user__c = TRUE;
            userList.add(u);
            if(!ExcludeUsers.contains(u.Id)){
                PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = myPermissionSetId, AssigneeId = u.Id);
                psaList.add(psa);
            }            
        }
        if(psaList.size() > 0) insert psaList;
        if(userList.size() > 0) update userList;
        
    }
    
    global with sharing class VM_Cost_Center {
        webservice string Name 			{get;set;}
        webservice string description 	{get;set;}
        webservice boolean blocked 		{get;set;}
        webservice List<VM_Cost_Center_Approver> costCenterApprovers {get;set;}
        
    }
    global with sharing class VM_Cost_Center_Approver {
        webservice string name 			{get;set;}
        webservice string code 			{get;set;}
        webservice string email 		{get;set;}
        public string costcenterId 		{get;set;}
        webservice double level 		{get;set;}
        webservice boolean blocked 		{get;set;}
    }
}