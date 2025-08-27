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
private class FormulaParserTest {
    @isTest
    static void testUIFormulaParsing() {
        FormulaParser.Logic logic = new FormulaParser.Logic('(1 OR (2 AND 3)) AND 4');
        logic.criteria = new List<FormulaParser.Criterium>();
        logic.criteria.add(new FormulaParser.Criterium('{!Record.Name}', 'John Doe', 'EQUAL'));
        logic.criteria.add(new FormulaParser.Criterium('{!Latest.Version__c}', '1', 'EQUAL'));
        logic.criteria.add(new FormulaParser.Criterium('{!User.Dingen}', '2', 'LT'));
        logic.criteria.add(new FormulaParser.Criterium('{!Record.Id}', '123456789', 'NE'));

        FormulaParser fp = new FormulaParser(logic);
        List<FormulaParser.ParsingToken> tokens = fp.getTokens();
        DeveloperUtils.printList(tokens);

        System.assertEquals(7, tokens.size());
        System.assertEquals('Name', tokens[0].eq.lhs.fieldName);
    }

    @isTest
    static void testTokenize1() {
        String formulaToParse = '({!Record.Name} == "John Doe" OR ({!Latest.Version__c} == 1 AND {!User.Dingen} < 2)) AND {!Record.Id} == "123456789"';

        FormulaParser fp = new FormulaParser(formulaToParse);
        List<String> tokens = fp.tokenize(DeveloperUtils.removeWhiteSpaceUnless(formulaToParse, '"'));
        DeveloperUtils.printList(tokens);

        System.assertEquals(11, tokens.size());
        System.assertEquals('(', tokens[0]);
        System.assertEquals('{!Record.Name}=="John Doe"', tokens[1]);
        System.assertEquals('OR', tokens[2]);
        System.assertEquals('(', tokens[3]);
        System.assertEquals('{!Latest.Version__c}==1', tokens[4]);
        System.assertEquals('AND', tokens[5]);
        System.assertEquals('{!User.Dingen}<2', tokens[6]);
        System.assertEquals(')', tokens[7]);
        System.assertEquals(')', tokens[8]);
        System.assertEquals('AND', tokens[9]);
        System.assertEquals('{!Record.Id}=="123456789"', tokens[10]);
    }

    @isTest
    static void testTokenize2() {
        String formulaToParse = '({!Record.Name} == "John Doe" OR ({!Latest.Version__c} == 1 AND {!User.Dingen} < 2)) AND {!Record.Id} == "123456789"';

        FormulaParser fp = new FormulaParser(formulaToParse);
        List<String> tokens = fp.tokenize(DeveloperUtils.removeWhiteSpaceUnless(formulaToParse, '"'));
        DeveloperUtils.printList(tokens);

        System.assertEquals(11, tokens.size());
        System.assertEquals('(', tokens[0]);
        System.assertEquals('{!Record.Name}=="John Doe"', tokens[1]);
        System.assertEquals('OR', tokens[2]);
        System.assertEquals('(', tokens[3]);
        System.assertEquals('{!Latest.Version__c}==1', tokens[4]);
        System.assertEquals('AND', tokens[5]);
        System.assertEquals('{!User.Dingen}<2', tokens[6]);
        System.assertEquals(')', tokens[7]);
        System.assertEquals(')', tokens[8]);
        System.assertEquals('AND', tokens[9]);
        System.assertEquals('{!Record.Id}=="123456789"', tokens[10]);
    }

    @isTest
    static void testTokenize3() {
        String formulaToParse = '{!Candidate.cxsrec__First_name__c}=="John" AND ({!Latest.Status__c}=="Open" OR {!Latest.Version__c}==1)';

        FormulaParser fp = new FormulaParser(formulaToParse);
        List<String> tokens = fp.tokenize(DeveloperUtils.removeWhiteSpaceUnless(formulaToParse, '"'));

        System.assertEquals(7, tokens.size());
        System.assertEquals('{!Candidate.cxsrec__First_name__c}=="John"', tokens[0]);
        System.assertEquals('AND', tokens[1]);
        System.assertEquals('(', tokens[2]);
        System.assertEquals('{!Latest.Status__c}=="Open"', tokens[3]);
        System.assertEquals('OR', tokens[4]);
        System.assertEquals('{!Latest.Version__c}==1', tokens[5]);
        System.assertEquals(')', tokens[6]);
    }

    @isTest
    static void testTokenize4() {
        String formulaToParse = '{!Dossier.Business_liability_insurance_required__c}=="Yes (adequate)"';

        FormulaParser fp = new FormulaParser(formulaToParse);
        List<String> tokens = fp.tokenize(DeveloperUtils.removeWhiteSpaceUnless(formulaToParse, '"'));
        DeveloperUtils.printList(tokens);

        System.assertEquals(1, tokens.size());
        System.assertEquals('{!Dossier.Business_liability_insurance_required__c}=="Yes (adequate)"', tokens[0]);
    }

    @isTest
    static void testRPN1() {
        String formulaToParse = '({!Record.Name}=="John Doe" OR ({!Latest.Version__c}==1 AND {!User.Dingen}<2)) AND {!Record.Id}=="123456789"';

        FormulaParser fp = new FormulaParser(formulaToParse);
        List<FormulaParser.ParsingToken> tokens = fp.getTokens();
        
        System.assertEquals(7, tokens.size());
        System.assertEquals('{!Record.Name}=="John Doe"', tokens[0].value);
        System.assertEquals('{!Latest.Version__c}==1', tokens[1].value);
        System.assertEquals('{!User.Dingen}<2', tokens[2].value);
        System.assertEquals('AND', tokens[3].value);
        System.assertEquals('OR', tokens[4].value);
        System.assertEquals('{!Record.Id}=="123456789"', tokens[5].value);
        System.assertEquals('AND', tokens[6].value);
    }

    @isTest
    static void testRPN2() {
        String formulaToParse = '{!Candidate.cxsrec__First_name__c}=="John" AND ({!Latest.Status__c}=="Open" OR {!Latest.Version__c}==1)';

        FormulaParser fp = new FormulaParser(formulaToParse);
        List<FormulaParser.ParsingToken> tokens = fp.getTokens();
        
        System.assertEquals(5, tokens.size());
        System.assertEquals('{!Candidate.cxsrec__First_name__c}=="John"', tokens[0].value);
        System.assertEquals('{!Latest.Status__c}=="Open"', tokens[1].value);
        System.assertEquals('{!Latest.Version__c}==1', tokens[2].value);
        System.assertEquals('OR', tokens[3].value);
        System.assertEquals('AND', tokens[4].value);
    }

    @isTest
    static void testMismatchedParenthesis() {
        String formulaToParse = '({!Record.Name}=="John Doe" OR ({!Latest.Version__c}==1 AND {!User.Dingen}<2) AND {!Record.Id}=="123456789"';

        try {
            FormulaParser fp = new FormulaParser(formulaToParse);
            List<FormulaParser.ParsingToken> tokens = fp.getTokens();
            DeveloperUtils.printList(tokens);
            System.assert.fail();
        }
        catch (Exception e) {
            System.assert(e.getTypeName() == 'FormulaParser.FormulaParsingException');
        }
    }
}