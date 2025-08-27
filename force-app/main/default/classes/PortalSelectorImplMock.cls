public with sharing class PortalSelectorImplMock implements PortalSelector, SelectorMock {
    
    private Set<Id> activePortalContactIds;
    private Set<Id> activePortalUserIds;
    private Map<String, Integer> portalLicensesCount;
    
    public PortalSelectorImplMock() {
        this.activePortalContactIds = new Set<Id>();
        this.activePortalUserIds = new Set<Id>();
        this.portalLicensesCount = new Map<String, Integer>();
    }

    public void setActivePortalContactIds(Set<Id> activePortalContactIds) {
        this.activePortalContactIds = activePortalContactIds;
    }

    public void setActivePortalUserIds(Set<Id> activePortalUserIds) {
        this.activePortalUserIds = activePortalUserIds;
    }

    public void setPortalLicensesCount(Map<String, Integer> portalLicensesCount) {
        this.portalLicensesCount = portalLicensesCount;
    }

    public Set<Id> getActivePortalContactIds(String portalSiteName) {
        return this.activePortalContactIds;
    }

    public Set<Id> getActivePortalContactIdOfSelection(String portalSiteName, Set<Id> contactIds) {
        return this.activePortalContactIds;
    }

    public Set<Id> getActivePortalUserIds(String portalSiteName) {
        return this.activePortalUserIds;
    }

    public Map<String, Integer> getPortalLicensesCount(Set<String> licenseNames) {
        return new Map<String, Integer>();
    }

    public void clearState() {
        this.activePortalContactIds = new Set<Id>();
        this.activePortalUserIds = new Set<Id>();
    }
}