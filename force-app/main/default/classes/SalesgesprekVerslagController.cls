public class SalesgesprekVerslagController {
    private final static Integer MAX_RESULTS = 5;

    @AuraEnabled(cacheable=true scope='global')
    public static List<LookupSearchResult> search(String searchTerm, List<String> selectedIds) {
        searchTerm += '*';
        List<List<SObject>> searchResults = [
            FIND :searchTerm
            IN ALL FIELDS
            RETURNING
                Contact(Id, Name, Account.Name WHERE id NOT IN :selectedIds)
            LIMIT :MAX_RESULTS
        ];
        
        List<LookupSearchResult> results = new List<LookupSearchResult>();

        String contactIcon = 'standard:contact';
        Contact[] contacts = (List<Contact>) searchResults[0];
        for (Contact contact : contacts) {
            String subtitle = contact.Account.Name == null ? 'Contact' : 'Contact • ' + contact.Account.Name;
            results.add(new LookupSearchResult(Contact.Id, 'Contact', contactIcon, contact.Name, subtitle));
        }

        results.sort();

        return results;
    }

    @AuraEnabled
    public static string handleSaveGesprek(String witys, String bereiken, String probleemDefinitie, String decisionMakingUnit, String notitie, String wityNote,
    String firstContactId, String secondContactId, String thirdContactId,
    String firstContactName, String secondContactName, String thirdContactName, String recordId){

        String gesprekMet = firstContactName != null ? firstContactName : '' ;
        gesprekMet += secondContactName != null ? ' - ' + secondContactName : '' ;
        gesprekMet += thirdContactName != null ? ' - ' + thirdContactName: '' ;

        List<Wity> wityList = (List<Wity>) JSON.deserialize(witys, List<Wity>.class);
        String niceWityHTML = '';
        List<Gespreksverslag__c> wityVerslagen = new List<Gespreksverslag__c>();
        Id recordTypeWity = Schema.SObjectType.Gespreksverslag__c.getRecordTypeInfosByName().get('WITY').getRecordTypeId();
        for(Wity w : wityList){
            Gespreksverslag__c wity  = new Gespreksverslag__c();
            wity.RecordTypeId = recordTypeWity;
            wity.WITY_Criteria_1__c = w.first;
            wity.WITY_Criteria_2__c = w.second;
            wity.WITY_Criteria_3__c = w.third;
            wity.WITY_Criteria_4__c = w.fourth;
            wity.WITY_Criteria_5__c = w.fifth;
            wity.WITY_Name__c = w.name;
            wity.Opportunity__c = recordId;
            wity.Name = 'WITY - ' + w.name;
            wity.Notitie__c = wityNote;
            wityVerslagen.add(wity);

            niceWityHTML += '<b>' + w.name + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b>';
            niceWityHTML += '<ol><li>' + w.first + '</li><li>' + w.second + '</li><li>' + w.third + '</li><li>' + w.fourth + '</li><li>' + w.fifth + '</li></ol>';
            niceWityHTML += '<br>';
        }

        niceWityHTML += wityNote + '<br>';

        insert wityVerslagen;

        Id recordTypeSalesgesprek = Schema.SObjectType.Gespreksverslag__c.getRecordTypeInfosByName().get('Salesgesprek MSP').getRecordTypeId();
        Gespreksverslag__c gespreksVerslag  = new Gespreksverslag__c();
        gespreksVerslag.name = 'Salesgesprek - ' + gesprekMet;
        gespreksVerslag.Gesprek_Met__c = gesprekMet;
        gespreksVerslag.RecordTypeId = recordTypeSalesgesprek;
        gespreksVerslag.Probleem_definitie__c = probleemDefinitie;
        gespreksVerslag.Wat_zou_je_willen_bereiken__c = bereiken;
        gespreksVerslag.What_s_Important_To_You_samenvatting__c = niceWityHTML;
        gespreksVerslag.Decision_Making_Unit__c = decisionMakingUnit;
        gespreksVerslag.Notitie__c = notitie;
        gespreksVerslag.Opportunity__c = recordId;
        gespreksVerslag.Contact_1__c = firstContactId;
        gespreksVerslag.Contact_2__c = secondContactId;
        gespreksVerslag.Contact_3__c = thirdContactId;

        insert gespreksVerslag;

        for(Gespreksverslag__c w : wityVerslagen){
            w.WITY_Gerelateerd_aan_gesprek__c = gespreksVerslag.id;
        }

        update wityVerslagen;

        Opportunity opp = [SELECT id, Decision_Making_Unit__c, Critical_Business_Issues__c, What_s_It_To_You__c, Notities__c FROM Opportunity WHERE id = :recordId];
        if(opp.Decision_Making_Unit__c != null){
            opp.Decision_Making_Unit__c = '<b> ' + gesprekMet + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b><br>' + decisionMakingUnit + '<br>' + opp.Decision_Making_Unit__c;
        }else{
            opp.Decision_Making_Unit__c = '<b> ' + gesprekMet + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b><br>' + decisionMakingUnit + '<br>';
        }
        if(opp.Critical_Business_Issues__c != null){
            opp.Critical_Business_Issues__c = '<b> ' + gesprekMet + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b><br>' + probleemDefinitie + '<br>' + opp.Critical_Business_Issues__c;
        }else{
            opp.Critical_Business_Issues__c = '<b> ' + gesprekMet + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b><br>' + probleemDefinitie + '<br>';
        }
        if(opp.What_s_It_To_You__c != null){
            opp.What_s_It_To_You__c = niceWityHTML + '<br>' + opp.What_s_It_To_You__c;
        }else{
            opp.What_s_It_To_You__c = niceWityHTML + '<br>';
        }
        if(opp.Notities__c != null){
            opp.Notities__c = '<b> ' + gesprekMet + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b><br>' + notitie + '<br>' + opp.Notities__c;
        }else{
            opp.Notities__c = '<b> ' + gesprekMet + ' - ' + DateTime.now().format('dd-MM-YYYY')  + '</b><br>' + notitie + '<br>';
        }
    
        update opp;

        return 'OK';
    }

    public class Wity{
        public String name;
        public String first;
        public String second;
        public String third; 
        public String fourth; 
        public String fifth;
    }
}