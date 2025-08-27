public with sharing class DossierItemStatusComparator implements Comparator<Dossier_item__c> {
    private Map<String, Integer> statusOrder;

    public DossierItemStatusComparator(Map<String, Integer> statusOrder) {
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
            returnValue = getRelativePosition(d1, d2, statusOrder);
        }

        return returnValue;
    }

    private Integer getRelativePosition(Dossier_item__c d1, Dossier_item__c d2, Map<String, Integer> statusOrder) {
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