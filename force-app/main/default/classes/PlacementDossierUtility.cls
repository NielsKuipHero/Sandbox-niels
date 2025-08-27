public with sharing class PlacementDossierUtility {
    public static Map<String, Set<Id>> getEntityIdsByFieldNameOnPlacement(Map<Id, Set<String>> requiredForByEntityId) {
        Map<String, Set<Id>> entityIdsByFieldNameOnPlacement = new Map<String, Set<Id>>();

        for (Id entityId : requiredForByEntityId.keySet()) {
            Set<String> requiredForRelations = requiredForByEntityId.get(entityId);

            for (String requiredFor : requiredForRelations) {
                String fieldNameOnPlacement = PlacementDossierDomain.getFieldNameOnPlacementByRequiredFor(DossierDomain.getRequiredFor(requiredFor));

                if (!entityIdsByFieldNameOnPlacement.containsKey(fieldNameOnPlacement)) {
                    entityIdsByFieldNameOnPlacement.put(fieldNameOnPlacement, new Set<Id>());
                }

                entityIdsByFieldNameOnPlacement.get(fieldNameOnPlacement).add(entityId);
            }
        }

        return entityIdsByFieldNameOnPlacement;
    }

}