/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class DeveloperUtilsTest {

    // @isTest THIS DOES NOT WORK!!
    // static void testGetTypeX() {
    //     // Test null
    //     System.assertEquals('', DeveloperUtils.getTypeX(null));
        
    //     // Test primitive types
    //     System.assertEquals('Boolean', DeveloperUtils.getTypeX(true));
    //     System.assertEquals('String', DeveloperUtils.getTypeX('test'));
    //     System.assertEquals('Integer', DeveloperUtils.getTypeX(42));
    //     System.assertEquals('Decimal', DeveloperUtils.getTypeX(42.5));
    //     System.assertEquals('Double', DeveloperUtils.getTypeX(42.5d));
    //     System.assertEquals('Date', DeveloperUtils.getTypeX(Date.today()));
    //     System.assertEquals('Datetime', DeveloperUtils.getTypeX(Datetime.now()));
        
    //     // Test SObject
    //     Account acc = new Account(Name='Test');
    //     System.assertEquals('Account', DeveloperUtils.getTypeX(acc));
        
    //     // Test collections
    //     List<String> strList = new List<String>();
    //     System.assertEquals('List', DeveloperUtils.getTypeX(strList));
        
    //     Map<Id,String> idMap = new Map<Id,String>();
    //     System.assertEquals('Map<Id,String>', DeveloperUtils.getTypeX(idMap));
    // }
    
    @isTest
    static void testGetFieldType() {
        // Create test record
        Account acc = new Account(Name='Test Account');
        insert acc;
        
        // Test different field types
        Type nameType = DeveloperUtils.getFieldType(acc.Id, 'Name');
        System.assertEquals(String.class, nameType);
        
        Type createdDateType = DeveloperUtils.getFieldType(acc.Id, 'CreatedDate'); 
        System.assertEquals(Datetime.class, createdDateType);
        
        Type isDeletedType = DeveloperUtils.getFieldType(acc.Id, 'IsDeleted');
        System.assertEquals(Boolean.class, isDeletedType);
    }
    
    @isTest
    static void testGetFieldFromFieldName() {
        // Create test record
        Account acc = new Account(
            Name = 'Test Account',
            NumberOfEmployees = 100
        );
        insert acc;
        
        // Reload record to get all fields
        acc = [SELECT Id, Name, NumberOfEmployees FROM Account WHERE Id = :acc.Id];
        
        // Test getting different field values
        Object nameValue = DeveloperUtils.getFieldFromFieldName(acc, 'Name');
        System.assertEquals('Test Account', nameValue);
        
        Object employeesValue = DeveloperUtils.getFieldFromFieldName(acc, 'NumberOfEmployees');
        System.assertEquals(100, employeesValue);
        
        // Test invalid field name
        try {
            DeveloperUtils.getFieldFromFieldName(acc, 'InvalidField');
            System.assert(false, 'Should have thrown exception');
        } catch(Exception e) {
            System.assert(true);
        }
    }

    @isTest
    static void testSplitStringIntoCharacters() {
        // Test empty string
        System.assertEquals(new List<String>(), DeveloperUtils.splitStringIntoCharacters(''));
        
        // Test single character
        System.assertEquals(new List<String>{'a'}, DeveloperUtils.splitStringIntoCharacters('a'));
        
        // Test multiple characters
        System.assertEquals(new List<String>{'h','e','l','l','o'}, DeveloperUtils.splitStringIntoCharacters('hello'));
        
        // Test with spaces and special characters
        System.assertEquals(new List<String>{'h','i',' ','!','$'}, DeveloperUtils.splitStringIntoCharacters('hi !$'));
    }

    @isTest
    static void testRemoveWhiteSpaceUnless() {
        // Test with no quotes
        System.assertEquals('HelloWorld', DeveloperUtils.removeWhiteSpaceUnless('Hello World', '"'));
        
        // Test with quotes - should preserve spaces inside quotes
        System.assertEquals('name=="John Doe"', DeveloperUtils.removeWhiteSpaceUnless('name == "John Doe"', '"'));
        
        // Test with multiple quoted sections
        System.assertEquals('first=="John"ANDlast=="Doe"', 
            DeveloperUtils.removeWhiteSpaceUnless('first == "John" AND last == "Doe"', '"'));
        
        // Test with different enclosing character
        System.assertEquals('name==\'John Doe\'', 
            DeveloperUtils.removeWhiteSpaceUnless('name == \'John Doe\'', '\''));
    }

    @isTest
    static void testGetTypeFromDisplayType() {
        // Test common display types
        System.assertEquals(Boolean.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.BOOLEAN));
        System.assertEquals(Decimal.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.CURRENCY));
        System.assertEquals(Date.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.DATE));
        System.assertEquals(Datetime.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.DATETIME));
        System.assertEquals(Decimal.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.DOUBLE));
        System.assertEquals(Id.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.ID));
        System.assertEquals(Integer.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.INTEGER));
        System.assertEquals(List<String>.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.MULTIPICKLIST));
        System.assertEquals(Decimal.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.PERCENT));
        System.assertEquals(Time.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.TIME));
        
        // Test fallback to String for other types
        System.assertEquals(String.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.STRING));
        System.assertEquals(String.class, DeveloperUtils.getTypeFromDisplayType(Schema.DisplayType.TEXTAREA));
    }

    @isTest 
    static void testGetObjectName() {
        Account acc = new Account(Name='Test Account');
        insert acc;
        
        Contact con = new Contact(
            AccountId = acc.Id,
            LastName = 'Test'
        );
        insert con;
        
        // Test direct field
        String objName = DeveloperUtils.getObjectName('Account', 'Name');
        System.assertEquals('Account', objName);
        
        // Test relationship field
        objName = DeveloperUtils.getObjectName('Contact', 'Account.Name');
        System.assertEquals('Account', objName);
        
        // Test nested relationship
        Case c = new Case(ContactId = con.Id);
        insert c;
        objName = DeveloperUtils.getObjectName('Case', 'Contact.Account.Name');
        System.assertEquals('Account', objName);
    }

    @isTest
    static void testGetRandomString() {
        String res = DeveloperUtils.getRandomString(8);

        System.assertEquals(8, res.length());
    }
}