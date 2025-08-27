public interface PortalSelector {
    Set<Id> getActivePortalContactIds(String siteName);
    Set<Id> getActivePortalContactIdOfSelection(String siteName, Set<Id> contactIds);
    Set<Id> getActivePortalUserIds(String siteName);
    Map<String, Integer> getPortalLicensesCount(Set<String> licenseNames);
}