public class OppBannerController {
    
    @AuraEnabled(cacheable=true)
    public static PicklistWrapper getPicklistValues(String oppId){
        Opportunity opp = [SELECT Id, StageName, Stap__c FROM Opportunity WHERE Id = :oppId];
        Schema.sObjectField stageField = Opportunity.StageName.getDescribe().getSObjectField();
        Schema.sObjectField stapField = Opportunity.Stap__c.getDescribe().getSObjectField();
        Map<String, List<String>> picklistOptions = PicklistHelper.getDependentOptionsImpl(stapField, stagefield);

        PicklistWrapper wrapper = new PicklistWrapper();
        wrapper.options = new List<PicklistOption>();
        wrapper.lastStep = false;
        Boolean currentFound = false;
        Integer numberInList = 1;
        for(String option : picklistOptions.get(opp.StageName)){
            PicklistOption opt = new PicklistOption();
            opt.iscomplete = false;
            opt.isactive = false;
            opt.isincomplete = false;
            opt.iscurrent = false;
            opt.name = option;
            opt.id = option.remove(' ');
            if(opt.name == opp.Stap__c){
                if(opp.StageName == 'Dream fulfillment' && numberInList == picklistOptions.get(opp.StageName).size()){
                    wrapper.lastStep = true;
                }
                currentFound = true;
                opt.isactive = true;
                opt.iscurrent = true;
            }else{
                if(currentFound){
                    opt.isincomplete = true;
                }else{
                    opt.iscomplete = true;
                }
            }
            wrapper.options.add(opt);
            numberInList ++;
        }
        return wrapper;
    }

    @AuraEnabled
    public static String updateStep(String oppId, String selectedStepName){
        Opportunity opp = [SELECT Id, StageName, Stap__c FROM Opportunity WHERE Id = :oppId];
        Schema.sObjectField stageField = Opportunity.StageName.getDescribe().getSObjectField();
        Schema.sObjectField stapField = Opportunity.Stap__c.getDescribe().getSObjectField();
        Map<String, List<String>> picklistOptions = PicklistHelper.getDependentOptionsImpl(stapField, stagefield);

        
        List<String> stepOptions = picklistOptions.get(opp.StageName);
        Integer numberInList = 1;
        Boolean stageNameChanged = false;
        for(String option : stepOptions){
            if(selectedStepName == option && selectedStepName == opp.Stap__c && numberInList == stepOptions.size() && opp.StageName != 'Dream fulfillment'){
                if(opp.StageName == 'Research'){
                    opp.StageName = 'Education';
                    opp.Stap__c = picklistOptions.get('Education')[0];
                }else if(opp.StageName == 'Education'){
                    opp.StageName = 'Dream fulfillment';
                    opp.Stap__c = picklistOptions.get('Dream fulfillment')[0];
                }
                stageNameChanged = true;
            }else if(selectedStepName == option && selectedStepName == opp.Stap__c && numberInList == stepOptions.size() && opp.StageName == 'Dream fulfillment'){
                return 'SelectClosedStage';
            }
            numberInList ++;
        }
        if(!stageNameChanged){
            opp.Stap__c = selectedStepName;
        }
        
        Database.SaveResult result = Database.update(opp, false);
        if(!result.isSuccess()) {
            throw new AuraHandledException(result.getErrors()[0].getMessage());
        }
                
        if(stageNameChanged){
            return 'RefreshAll';
        }else{
            return 'RefreshComponent';
        }
    }

    public class PicklistWrapper{
        @AuraEnabled public List<PicklistOption> options;
        @AuraEnabled public Boolean lastStep;
    }

    public class PicklistOption{
        @AuraEnabled public String name;
        @AuraEnabled public String id;
        @AuraEnabled public Boolean iscurrent;
        @AuraEnabled public Boolean isactive;
        @AuraEnabled public Boolean iscomplete;     
        @AuraEnabled public Boolean isincomplete;
        @AuraEnabled public String classes;

    }
}