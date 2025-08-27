public with sharing class PlacementDossierDomain {
    public class PlacementDossierDomainException extends Exception {}

    public static String getFieldNameOnPlacementByRequiredFor(DossierConstants.REQUIRED_FOR requiredFor) {
        String fieldName = PlacementDossierConstants.fieldNameOnPlacementByRequiredFor.get(requiredFor);
        if (String.isBlank(fieldName)) {
            throw new PlacementDossierDomainException('Invalid required for: ' + requiredFor);
        }
        return fieldName;
    }

    public static String getFieldNameOnPlacementByRequiredFor(String requiredForString) {
        return PlacementDossierConstants.fieldNameOnPlacementByRequiredFor.get(DossierDomain.getRequiredFor(requiredForString));
    }
}