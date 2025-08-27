public without sharing class UserFunctions {
    public static List<User> createProfessionalUserFromContact(List<Contact> contacts) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Professional login'];
        List<User> users = new List<User>();
        for (Contact c : contacts) {
            User u = new User();
            u.ContactId = c.Id;
            u.Email = c.Email;
            u.FirstName = c.FirstName;
            u.LastName = c.LastName;
            u.Alias = c.FirstName.substring(0, 1) + c.LastName.substring(0, 1);
            u.Username = c.Email;
            u.ProfileId = p.Id;
            u.EmailEncodingKey = 'UTF-8';
            u.LanguageLocaleKey = 'nl_NL';
            u.LocaleSidKey = 'nl_NL';
            u.TimeZoneSidKey = 'Europe/Amsterdam';
            users.add(u);
        }

        return users;
    }

    class GroupsAndPermissionSets {
        Map<String, Set<String>> groupNamesByProfileName;
        Map<String, Set<String>> permissionSetNamesByProfileName;
        Map<String, Set<Id>> usersByProfileName;
        Map<String, Set<Id>> permissionSetIdsByProfileName;
        Map<String, Set<Id>> groupIdsByProfileName;

        public GroupsAndPermissionSets(List<User> users) {
            Set<Id> userIds = DeveloperUtils.getIdFieldSet(users, 'Id');
            List<User> usersWithProfile = [SELECT Id, Profile.Name FROM User WHERE Id IN :userIds];
    
            Map<String, Set<Id>> usersByProfileName = new Map<String, Set<Id>>();
            for (User u : usersWithProfile) {
                if (!usersByProfileName.containsKey(u.Profile.Name)) {
                    usersByProfileName.put(u.Profile.Name, new Set<Id>());
                }
                usersByProfileName.get(u.Profile.Name).add(u.Id);
            }
            this.usersByProfileName = usersByProfileName;
            
            this.setGroupAndPermissionSetNamesByProfileName();
            this.setGroupIdsByProfileName();
            this.setPermissionSetIdsByProfileName();
        }

        private void setGroupIdsByProfileName() {
            this.groupIdsByProfileName = new Map<String, Set<Id>>();

            Set<String> groupNames = new Set<String>();
            for (String profileName: this.groupNamesByProfileName.keySet()) {
                groupNames.addAll(this.groupNamesByProfileName.get(profileName));
            }
            List<Group> groups = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName IN :groupNames AND Type = 'Regular'];
            
            for (Group g : groups) {
                for (String profileName : this.groupNamesByProfileName.keySet()) {
                    if (this.groupNamesByProfileName.get(profileName).contains(g.DeveloperName)) {
                        if (!this.groupIdsByProfileName.containsKey(profileName)) {
                            this.groupIdsByProfileName.put(profileName, new Set<Id>());
                        }
                        this.groupIdsByProfileName.get(profileName).add(g.Id);
                    }
                }
            }    
        }

        private void setPermissionSetIdsByProfileName() {
            this.permissionSetIdsByProfileName = new Map<String, Set<Id>>();

            Set<String> permissionSetNames = new Set<String>();
            for (String profileName: this.permissionSetNamesByProfileName.keySet()) {
                permissionSetNames.addAll(this.permissionSetNamesByProfileName.get(profileName));
            }   
            List<PermissionSet> permissionSets = [SELECT Id, Name FROM PermissionSet WHERE Name IN :permissionSetNames];
            
            for (PermissionSet ps : permissionSets) {
                for (String profileName : this.permissionSetNamesByProfileName.keySet()) {
                    if (this.permissionSetNamesByProfileName.get(profileName).contains(ps.Name)) {
                        if (!this.permissionSetIdsByProfileName.containsKey(profileName)) {
                            this.permissionSetIdsByProfileName.put(profileName, new Set<Id>());
                        }
                        this.permissionSetIdsByProfileName.get(profileName).add(ps.Id);
                    }
                }
            }
        }

        private void setGroupAndPermissionSetNamesByProfileName() {
            Set<String> profileNames = this.usersByProfileName.keySet();
            this.groupNamesByProfileName = new Map<String, Set<String>>();
            this.permissionSetNamesByProfileName = new Map<String, Set<String>>();

            for (Permissions_and_groups_for_profile__mdt p : [
            SELECT Id, Profile_name__c, Permission_sets__c, Groups__c 
            FROM Permissions_and_groups_for_profile__mdt 
            WHERE Profile_Name__c 
            IN :profileNames]) {
                Set<String> groupNames = DeveloperUtils.splitAndTrim(p.Groups__c);
                Set<String> permissionSetNames = DeveloperUtils.splitAndTrim(p.Permission_sets__c);
                if (!groupNamesByProfileName.containsKey(p.Profile_name__c)) {
                    groupNamesByProfileName.put(p.Profile_name__c, new Set<String>());
                    permissionSetNamesByProfileName.put(p.Profile_name__c, new Set<String>());
                }
                groupNamesByProfileName.get(p.Profile_name__c).addAll(groupNames);
                permissionSetNamesByProfileName.get(p.Profile_name__c).addAll(permissionSetNames);
            }
        }

        public List<GroupMember> getGroupMembers() {
            List<GroupMember> groupMembers = new List<GroupMember>();

            for (String profileName : this.groupNamesByProfileName.keySet()) {
                Set<Id> groupIds = this.groupIdsByProfileName.get(profileName);
                Set<Id> userIds = this.usersByProfileName.get(profileName);

                if (groupIds != null && userIds != null) {
                    for (Id groupId : groupIds) {
                        for (Id userId : userIds) {
                            groupMembers.add(new GroupMember(GroupId = groupId, UserOrGroupId = userId));
                        }
                    }
                }
            }
            return groupMembers;
        }

        public List<PermissionSetAssignment> getPermissionSetAssignments() {
            List<PermissionSetAssignment> permissionSetAssignments = new List<PermissionSetAssignment>();
            for (String profileName : this.permissionSetNamesByProfileName.keySet()) {
                Set<Id> permissionSetIds = this.permissionSetIdsByProfileName.get(profileName);
                Set<Id> userIds = this.usersByProfileName.get(profileName);

                if (permissionSetIds != null && userIds != null) {
                    for (Id permissionSetId : permissionSetIds) {
                        for (Id userId : userIds) {
                            permissionSetAssignments.add(new PermissionSetAssignment(PermissionSetId = permissionSetId, AssigneeId = userId));
                        }
                    }
                }
            }
            return permissionSetAssignments;
        }
    }

    public static void createGroupsAndPermissionSets(List<User> users) {
        GroupsAndPermissionSets groupsAndPermissionSets = new GroupsAndPermissionSets(users);

        List<GroupMember> groupMembers = groupsAndPermissionSets.getGroupMembers();
        List<PermissionSetAssignment> permissionSetAssignments = groupsAndPermissionSets.getPermissionSetAssignments();

        List<SObject> sObjectsToInsert = new List<SObject>();
        sObjectsToInsert.addAll(groupMembers);
        sObjectsToInsert.addAll(permissionSetAssignments);
        insert sObjectsToInsert;
    }
}