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
private class FormulaTest {

    @isTest
    static void testRecordEquationSide() {
        String eqSide = '{!Record.Account__r.Name}';

        Formula.EquationSide eq = new Formula.EquationSide(eqSide);

        System.assertEquals('Account__r.Name'.toLowerCase(), eq.fieldName);
        System.assertEquals(Formula.EquationType.RECORD, eq.sideType);
        System.assertEquals('record', eq.equationKey);        
    }

    @isTest
    static void testLatestEquationSide() {
        String eqSide = '{!Latest.Placement__c}';

        Formula.EquationSide eq = new Formula.EquationSide(eqSide);

        System.assertEquals('Placement__c'.toLowerCase(), eq.fieldName);
        System.assertEquals(Formula.EquationType.RECORD, eq.sideType);
        System.assertEquals('latest', eq.equationKey);        
    }

    @isTest
    static void testUserEquationSide() {
        String eqSide = '{!User.ProfileName}';

        Formula.EquationSide eq = new Formula.EquationSide(eqSide);

        System.assertEquals('ProfileName'.toLowerCase(), eq.fieldName);
        System.assertEquals(Formula.EquationType.USER, eq.sideType);
    }

    @IsTest
    static void testParseEquationEquals() {
        String eqString = '{!Record.Name}=="John Smith"';

        Formula.Equation eq = new Formula.Equation(eqString);
        System.assertEquals('EQUAL', eq.operator);
        Formula.EquationSide lhs = eq.lhs;
        Formula.EquationSide rhs = eq.rhs;

        System.assertEquals('Name'.toLowerCase(), lhs.fieldName);
        System.assertEquals(Formula.EquationType.RECORD, lhs.sideType);
        System.assertEquals('record', lhs.equationKey);

        System.assertEquals(Formula.EquationType.VALUE, rhs.sideType);
        System.assertEquals('John Smith', rhs.value);
    }
}