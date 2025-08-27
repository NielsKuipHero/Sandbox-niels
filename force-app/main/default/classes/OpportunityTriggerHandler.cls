public class OpportunityTriggerHandler {
    private System.TriggerOperation triggerOperation;
    private List<Opportunity> newList;
    private List<Opportunity> oldList;
    private Map<Id, Opportunity> newMap;
    private Map<Id, Opportunity> oldMap;

    public OpportunityTriggerHandler(System.TriggerOperation triggerOperation, List<Opportunity> newList, List<Opportunity> oldList, Map<Id, Opportunity> newMap, Map<Id, Opportunity> oldMap) {
        this.triggerOperation = triggerOperation;
        this.newList = newList;
        this.newMap = newMap;
        this.oldMap = oldMap;
        this.oldList = oldList;
    }
    
    public void execute() {
        
        switch on this.triggerOperation {
            when BEFORE_INSERT {
            }
            when AFTER_INSERT {
            }
            when BEFORE_UPDATE{
                if(AntiRecursionCheck.firstRun){
                    createCalculatedPrice(newList);
                    createPlatformEventRefresh(newMap, oldMap);
                }
            }
            when AFTER_UPDATE{
                setCheckboxOnContact(newList);
                AntiRecursionCheck.firstRun = false;

            }
            when AFTER_DELETE{
                
            }
        }
    }

    public static void setCheckboxOnContact(List<Opportunity> opps){
        Set<Id> accountIds = new Set<Id>();

        for(Opportunity opp : opps){
            accountIds.add(opp.AccountId);
        }

        Map<Id, Account> accountsById = new Map<Id, Account>([SELECT Id, Heeft_actieve_tender__c FROM Account WHERE id IN :accountIds]);

        List<Opportunity> allOppsRelatedToAccounts = [SELECT id, StageName, AccountId, Verwachte_startdatum_contract__c FROM Opportunity WHERE AccountId IN :accountsById.keySet()];

        Map<Id, Boolean> accHeeftActieveTender = new Map<Id, Boolean>();
        for(Opportunity opp : allOppsRelatedToAccounts){
            if(accHeeftActieveTender.containsKey(opp.AccountId)){
                if(!accHeeftActieveTender.get(opp.AccountId)){
                    if(opp.StageName == 'Kwalificeren' || opp.StageName == 'Voorbereiding' || opp.StageName == 'Creatie' || opp.StageName == 'Ingediend' || (opp.StageName == 'Gesloten/gewonnen' && opp.Verwachte_startdatum_contract__c <= Date.today())){
                        accHeeftActieveTender.put(opp.AccountId, true);
                    }
                }
            }else{
                if(opp.StageName == 'Kwalificeren' || opp.StageName == 'Voorbereiding' || opp.StageName == 'Creatie' || opp.StageName == 'Ingediend' || (opp.StageName == 'Gesloten/gewonnen' && opp.Verwachte_startdatum_contract__c <= Date.today())){
                    accHeeftActieveTender.put(opp.AccountId, true);
                }else{
                    accHeeftActieveTender.put(opp.AccountId, false);
                }
            }
        }
       
        Map<Id, Contact> contactsById = new Map<Id, Contact>([SELECT Id, Heeft_actieve_tender__c, AccountId FROM Contact WHERE AccountId IN :accHeeftActieveTender.keySet()]);

        List<Account> accountsToUpdate = new List<Account>();
        for(Account acc : accountsById.values()){
            if(acc.Heeft_actieve_tender__c != accHeeftActieveTender.get(acc.Id)){
                acc.Heeft_actieve_tender__c = accHeeftActieveTender.get(acc.Id);
                accountsToUpdate.add(acc);
            }
        }

        List<Contact> contactsToUpdate = new List<Contact>();
        for(Contact contact : contactsById.values()){
            if(contact.Heeft_actieve_tender__c != accHeeftActieveTender.get(contact.AccountId)){
                contact.Heeft_actieve_tender__c = accHeeftActieveTender.get(contact.AccountId);
                contactsToUpdate.add(contact);
            }
        }

        update accountsToUpdate;
        update contactsToUpdate;
    }

    public static void createPlatformEventRefresh(Map<Id, Opportunity> newMap, Map<Id, Opportunity> oldMap){
        List<Opportunity_Update_Stap__e> oppEventsToFire = new List<Opportunity_Update_Stap__e>();
        for(Id oppId : newMap.keySet()){
            if(newMap.get(oppId).Stap__c != oldMap.get(oppId).Stap__c){
                Opportunity_Update_Stap__e updateEvent = new Opportunity_Update_Stap__e();
                updateEvent.Opportunity_Id__c = oppId;
                oppEventsToFire.add(updateEvent);
            }
        }
        System.debug(oppEventsToFire);
        Eventbus.publish(oppEventsToFire);
    }

    public static void createCalculatedPrice(List<Opportunity> newList){
        List<Opportunity_Module_Price__c> oppMPList = Opportunity_Module_Price__c.getall().values();
        for(Opportunity opp : newList){
            String textDescription = '<ul>';
            Boolean emptyText = true;
            Decimal totalCalculatedPrice = 0.00;
            for(Opportunity_Module_Price__c omp : oppMPList){
                if(opp.get(omp.FieldName__c) == omp.Value__c){
                    totalCalculatedPrice += omp.Price__c;
                    textDescription += '<li>' + omp.Module_naam__c + '</li>';
                    emptyText = false;
                }else if(opp.get(omp.FieldName__c) == Boolean.valueOf(omp.Value__c)){
                    totalCalculatedPrice += omp.Price__c;
                    textDescription += '<li>' + omp.Module_naam__c + '</li>';
                    emptyText = false;
                }
            }
            if(!emptyText){
                textDescription += '</ul>';
            }else{
                textDescription = '';
            }
            opp.Samenvatting_modules__c = textDescription;
            opp.Berekende_prijs__c = totalCalculatedPrice.setScale(2);
          
            if(opp.Verwacht_aantal_inzetten_per_jaar__c != null && opp.Verwachte_omzet_per_jaar__c != null) {
                Decimal verwachtAantalUur = 214 * 8;
                
                // Create boolean flags for valid denominators
                Boolean validAantalInzetten = (opp.Verwacht_aantal_inzetten_per_jaar__c != null && opp.Verwacht_aantal_inzetten_per_jaar__c > 0);
                Boolean validAantalUur = (verwachtAantalUur > 0);
                
                // Calculate with checks for division by zero
                Decimal verwachteOmzetPerInzetPerJaar = validAantalInzetten
                    ? opp.Verwachte_omzet_per_jaar__c / opp.Verwacht_aantal_inzetten_per_jaar__c
                    : 0;
                
                Decimal verwachteOmzetPerInzetPerUur = validAantalUur
                    ? verwachteOmzetPerInzetPerJaar / verwachtAantalUur
                    : 0;
                
                // Check if denominator is valid for percentage calculation
                Boolean validOmzetPerUur = (verwachteOmzetPerInzetPerUur > 0);
                Decimal berekendePrijsInPercentage = validOmzetPerUur
                    ? ((verwachteOmzetPerInzetPerUur + totalCalculatedPrice) / verwachteOmzetPerInzetPerUur) * 100 - 100
                    : 0;
                
                opp.Berekende_prijs_in_percentage__c = berekendePrijsInPercentage.setScale(2);
            
                if(opp.Prijsvoorstel_In_Percentage__c != null && opp.Prijs_Type__c == 'Percentage'){
                    Decimal verwachteMargePerJaar = opp.Verwachte_omzet_per_jaar__c * (opp.Prijsvoorstel_In_Percentage__c / 100 + 1) - opp.Verwachte_omzet_per_jaar__c;
                    
                    // Check for valid denominators in margin calculations
                    Boolean validMargeCalc = (validAantalUur);
                    Decimal verwachteMargePerInzetPerUur = validMargeCalc
                    ? verwachteMargePerJaar / verwachtAantalUur / 100
                    : 0;
                    
                    opp.Prijsvoorstel__c = verwachteMargePerInzetPerUur.setScale(2);
                }else if(opp.Prijsvoorstel__c != null && opp.Prijs_Type__c == 'Nominale Waarde'){
                    // Reuse the validOmzetPerUur check for this calculation
                    Decimal prijsvoorstelPercentage = validOmzetPerUur
                        ? ((verwachteOmzetPerInzetPerUur + opp.Prijsvoorstel__c) / verwachteOmzetPerInzetPerUur) * 100 - 100
                        : 0;
                    
                    opp.Prijsvoorstel_In_Percentage__c = prijsvoorstelPercentage.setScale(2);
                }
            }
        }
    }
}