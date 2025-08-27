public  class TESTDashboard {


    @AuraEnabled
    public static String getSessionId() {
        System.debug('getSessionId');
        System.debug(UserInfo.getOrganizationId() + UserInfo.getSessionId().substring(15));
        return UserInfo.getOrganizationId() + UserInfo.getSessionId().substring(15);
    }
}