public with sharing class DossierItemPhaseStatusComparator implements Comparator<Dossier_item__c> {
    private Map<String, Integer> statusOrder;
    private Map<String, Integer> phaseOrder;

    public DossierItemPhaseStatusComparator(Map<String, Integer> phaseOrder, Map<String, Integer> statusOrder) {
        this.phaseOrder = phaseOrder;
        this.statusOrder = statusOrder;
    }
    
    public Integer compare(Dossier_item__c d1, Dossier_item__c d2) {
        Integer returnValue = 0;

        if (d1 == null && d2 == null) {
            returnValue = 0;
        } else if(d1 == null) {
            returnValue = -1; 
        } else if (d2 == null) {
            returnValue = 1;
        } else {    
            returnValue = getRelativePosition(d1, d2, phaseOrder, statusOrder);
        }

        return returnValue;
    }

    /* First, order by phase. If the phases are the same, order by status. If the statuses are the same, order by name. */
    private Integer getRelativePosition(Dossier_item__c d1, Dossier_item__c d2, Map<String, Integer> phaseOrder, Map<String, Integer> statusOrder) {
        Integer phase1Priority = phaseOrder.get(d1.Dossier_item_definition__r.Prerequisite_for__c);
        Integer phase2Priority = phaseOrder.get(d2.Dossier_item_definition__r.Prerequisite_for__c);
        
        if (phase1Priority < phase2Priority) {
            return -1;
        } else if (phase1Priority > phase2Priority) {
            return 1;
        } else {
            return getStatusOrder(d1, d2);
        }
    }

    private Integer getStatusOrder(Dossier_item__c d1, Dossier_item__c d2) {
        Integer status1Priority = statusOrder.get(d1.Status__c);
        Integer status2Priority = statusOrder.get(d2.Status__c);

        if (status1Priority < status2Priority) {
            return -1;
        } else if (status1Priority > status2Priority) {
            return 1;
        } else {
            return d1.Name.toLowerCase().compareTo(d2.Name.toLowerCase());
        }
    }
}