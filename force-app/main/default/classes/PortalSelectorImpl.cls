public with sharing class PortalSelectorImpl implements PortalSelector {

    public Map<String, Integer> getPortalLicensesCount(Set<String> licenseNames) {
        Map<String, Integer> licenseCounts = new Map<String, Integer>();

        List<UserLicense> licenses = [
            SELECT TotalLicenses, UsedLicenses
            FROM UserLicense
            WHERE MasterLabel IN :licenseNames
        ];

        for (UserLicense license : licenses) {
            licenseCounts.put(license.MasterLabel, license.TotalLicenses - license.UsedLicenses);
        }

        return licenseCounts;
    }
    
    public Set<Id> getActivePortalContactIds(String siteName) {
        List<NetworkMember> networkMembers = [
            SELECT Id, Member.Id, Member.Name, Member.Email, Member.ContactId
            FROM NetworkMember
            WHERE Member.IsActive = true
            AND Network.Name = :siteName
        ];

       return DeveloperUtils.getIdFieldSet(networkMembers, 'Member.ContactId');
    }

    public Set<Id> getActivePortalContactIdOfSelection(String siteName, Set<Id> contactIds) {
        List<NetworkMember> networkMembers = [
            SELECT Id, Member.Id, Member.Name, Member.Email, Member.ContactId
            FROM NetworkMember
            WHERE Member.IsActive = true
            AND Network.Name = :siteName
            AND Member.ContactId IN :contactIds
        ];

        return DeveloperUtils.getIdFieldSet(networkMembers, 'Member.ContactId');
    }

    public Set<Id> getActivePortalUserIds(String siteName) {
        List<NetworkMember> networkMembers = [
            SELECT Id, Member.Id, Member.Name, Member.Email, Member.ContactId
            FROM NetworkMember
            WHERE Member.IsActive = true
            AND Network.Name = :siteName
        ];

       return DeveloperUtils.getIdFieldSet(networkMembers, 'Member.Id');
    }
}