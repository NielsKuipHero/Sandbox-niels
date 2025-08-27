@istest
public class UtilityTest {

    @istest
    public static void utilityFormatDateToStringDDMMMYYYY() {
        Date now = Date.today();

        Test.startTest();
        String dateString = Utility.formatDateToStringDDMMMYYYY(now);
        Test.stopTest();

        System.assert(String.isNotBlank(dateString));
    }
    
    @istest
    public static void testGetMonthNameByNumber(){
        Integer monthNumber = 12;

        Test.startTest();
        String monthName = Utility.getMonthNameByNumber(monthNumber);
        Test.stopTest();

        System.assert(monthName == 'december');
    }

    @istest
    public static void utilityrichTextToArial14() {

        Test.startTest();
        String returnStringArial = Utility.richTextToArial14('<p>');
        Test.stopTest();

        System.assert(returnStringArial.startsWith('<p><span'));
    }

    @istest
    public static void utilityFormatDateTimeToStringDDMMYYY() {
        DateTime now = DateTime.now();

        Test.startTest();
        String dateTimeString = Utility.formatDateTimeToStringDDMMYYYY(now);
        Test.stopTest();

        System.assert(String.isNotBlank(dateTimeString));
    }

    @istest
    public static void utilityFormatDateToStringYYYYMMDD() {
        Date now = Date.today();

        Test.startTest();
        String dateString = Utility.formatDateToStringYYYYMMDD(now);
        Test.stopTest();

        System.assert(String.isNotBlank(dateString));
    }

    @istest
    public static void utilityCreateMapWithStringFieldAsKey() {
        List<Account> accounts = new List<Account>();
        accounts.add(TestDataFactory.getSimpleAccount());
        String fieldName = 'Name';
        Test.startTest();
        Map<String, SObject> mapVariable = Utility.createMapWithStringFieldAsKey(fieldName, accounts);
        Test.stopTest();

        System.assert(!mapVariable.isEmpty());
    }
}