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
private class FormulaEvaluatorTest {
    @isTest
    public static void testEvaluateLogic1() {
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Open'),
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Record' => candidateId,
            'Latest' => dossierItemId
        };

        String formula = '{!Record.cxsrec__First_name__c} == "John" AND {!Latest.Status__c} == "Open"';

        Boolean res = ev.evaluateFormula(formula, values);
        System.assertEquals(true, res);
    }

    @isTest
    static void testEvaluateLogicPath() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = 'Active',
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Vendor__r = new Account(
                Id = fflib_IDGenerator.generate(Account.SObjectType),
                Vendor_type__c = 'Independent contractor'
            )
        );

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            placement
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Placement' => placement.Id
        };

        String formula = '{!Placement.Vendor__r.Vendor_type__c} == "Independent contractor" AND {!Placement.Status__c} == "Active"';

        Boolean res = ev.evaluateFormula(formula, values);
        System.assertEquals(true, res);
    }

    @isTest
    public static void testEvaluateLogic2() {
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Submitted'),
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        String formula = '{!Record.cxsrec__First_name__c} == "John" AND {!Latest.Status__c} == "Open"';


        Map<String, Id> values = new Map<String, Id>{
            'Record' => candidateId,
            'Latest' => dossierItemId
        };

        Boolean res = ev.evaluateFormula(formula, values);

        System.assertEquals(false, res);
    }

    @isTest
    public static void testEvaluateLogicInvalidTag() {
        String formula = '{!Record.cxsrec__First_name__c} == "John" AND {!Latest.Status__c} == "Open"';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Open')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Hello' => candidateId,
            'Latest' => dossierItemId
        };

        Test.startTest();
        try {
            Boolean res = ev.evaluateFormula(formula, values);
            System.assert.fail('Expected FormulaEvaluationException to be thrown');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Cannot evaluate formula because the following tags are not specified: '), 'Wrong exception message');
        }
        Test.stopTest();
    }

    @isTest
    public static void testEvaluateLogicNullId() {
        String formula = '{!Record.cxsrec__First_name__c} == "John" AND {!Latest.Status__c} == "Open"';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Open')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Record' => candidateId,
            'Latest' => null
        };

        try {
            Boolean res = ev.evaluateFormula(formula, values);
            System.assert.fail('Expected FormulaEvaluationException to be thrown');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Record with tag latest not found in evaluation data'), 'Wrong exception message');
        }
    }

    @isTest
    public static void testEvaluateLogicMissingTag() {
        String formula = '{!Record.cxsrec__First_name__c} == "John" AND {!Latest.Status__c} == "Open"';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Latest' => dossierItemId
        };

        try {
            Boolean res = ev.evaluateFormula(formula, values);
            System.assert.fail('Expected FormulaEvaluationException to be thrown');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Cannot evaluate formula because the following tags are not specified: '), 'Wrong exception message');
        }
    }

    @isTest
    public static void testGetRecordValues() {
        String eqString = '{!Candidate.cxsrec__First_name__c} =="Joe" AND {!Latest.Status__c} =="Open"';

        FormulaParser parser = new FormulaParser(eqString);
        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'Joe'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Open')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, SObject> res = ev.getRecordValues(new Map<String, Id>{
            'Candidate' => candidateId,
            'Latest' => dossierItemId
        }, parser);


        System.assertEquals('Joe', res.get('candidate').get('cxsrec__First_name__c'), 'Wrong candidate first name');
        System.assertEquals('Open', res.get('latest').get('Status__c'), 'Unexpected status on dossier item');
    }

    @isTest
    public static void testEvaluateEquation1() {
        String eqString = '{!Candidate.cxsrec__First_name__c}=="John" AND {!Latest.Status__c}=="Open" AND {!Latest.Version__c}==1';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Open', Version__c = 1)
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Candidate' => candidateId,
            'Latest' => dossierItemId
        };
        
        Boolean res = ev.evaluateFormula(eqString, values);

        System.assertEquals(true, res);
    }

    @isTest
    public static void testEvaluateEquation2() {
        String eqString = '{!Candidate.cxsrec__First_name__c}=="Bob" OR {!Latest.Status__c}=="Open"';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Open')
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Candidate' => candidateId,
            'Latest' => dossierItemId
        };
        
        Boolean res = ev.evaluateFormula(eqString, values);

        System.assertEquals(true, res);
    }

    @isTest
    public static void testEvaluateEquation3() {
        String eqString = '{!Candidate.cxsrec__First_name__c}=="John" AND ({!Latest.Status__c}=="Open" OR {!Latest.Version__c}==1)';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Rejected', Version__c = 1)
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Candidate' => candidateId,
            'Latest' => dossierItemId
        };
        
        Boolean res = ev.evaluateFormula(eqString, values);

        System.assertEquals(true, res);
    }

    @isTest
    public static void testEvaluateEquation4() {
        String eqString = '{!Candidate.cxsrec__First_name__c}=="John" AND ({!Latest.Status__c}=="Open" OR {!Latest.Version__c}==2)';

        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new cxsrec__cxsCandidate__c(Id = candidateId, cxsrec__First_name__c = 'John'),
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Rejected', Version__c = 1)
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);

        Map<String, Id> values = new Map<String, Id>{
            'Candidate' => candidateId,
            'Latest' => dossierItemId
        };
        
        Boolean res = ev.evaluateFormula(eqString, values);

        System.assertEquals(false, res);
    }

    @isTest
    public static void testEvaluateEquation5() {
        String eqString = 
            '({!Dossier.Business_liability_insurance_required__c}!="No" OR {!Dossier.Prof_liability_insurance_required__c}!="No")' +
            'AND' +  
            '(' +
                '({!Dossier.Business_liability_insurance_required__c}=="Yes (adequate)" AND {!Dossier.Prof_liability_insurance_required__c}=="Yes (adequate)")' +
                'OR' +
                '(' +
                    '{!Dossier.Business_liability_min_incident_coverage__c} > {!Latest.Business_liability_coverage_per_incident__c} OR ' +
                    '{!Dossier.Business_liability_min_yearly_coverage__c} > {!Latest.Business_liability_coverage_per_year__c} OR ' +
                    '{!Dossier.Prof_liability_min_incident_coverage__c} > {!Latest.Professional_liability_per_incident__c} OR ' +
                    '{!Dossier.Prof_liability_min_yearly_coverage__c} > {!Latest.Professional_liability_coverage_per_year__c}' +
                ')' +
            ')';

        Id dossierId = fflib_IDGenerator.generate(Dossier__c.SObjectType);
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);

        Dossier__c dossier = new Dossier__c(
            Id = dossierId, 
            Business_liability_min_incident_coverage__c = 10, 
            Business_liability_min_yearly_coverage__c = 10, 
            Prof_liability_min_incident_coverage__c = 10, 
            Prof_liability_min_yearly_coverage__c = 10,
            Prof_liability_insurance_required__c = 'No',
            Business_liability_insurance_required__c = 'No'
        );

        Dossier_item__c latestDossierItem = new Dossier_item__c(
            Id = dossierItemId,
            Business_liability_coverage_per_incident__c = 10,
            Business_liability_coverage_per_year__c = 10,
            Professional_liability_per_incident__c = 10,
            Professional_liability_coverage_per_year__c = 10
        );
        
        Map<String, Id> values = new Map<String, Id>{
            'Dossier' => dossierId,
            'Latest' => dossierItemId
        };

        
        // Test 1: Both "No" - should be false
        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            dossier,
            latestDossierItem
        });

        FormulaEvaluator ev = new FormulaEvaluator(selector);
        System.assertEquals(false, ev.evaluateFormula(eqString, values), 'Should be false when both are No');

        // Test 2: Both "Yes (adequate)" - should be true
        dossier.Business_liability_insurance_required__c = 'Yes (adequate)';
        dossier.Prof_liability_insurance_required__c = 'Yes (adequate)';

        System.assertEquals(true, ev.evaluateFormula(eqString, values), 'Should be true when both are Yes (adequate)');

        // Test 3: One "No", one "Yes (minimum coverage)" with unmet requirements - should be true
        dossier.Business_liability_insurance_required__c = 'No';
        dossier.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
        dossier.Prof_liability_min_incident_coverage__c = 20; // Higher than item's coverage (10)
        System.assertEquals(true, ev.evaluateFormula(eqString, values), 'Should be true when one is No but other has unmet requirements');

        // Test 4: Neither "No" nor "Yes (adequate)", all requirements met - should be false
        dossier.Business_liability_insurance_required__c = 'Yes (minimum coverage)';
        dossier.Prof_liability_insurance_required__c = 'Yes (minimum coverage)';
        dossier.Business_liability_min_incident_coverage__c = 5;  // Lower than item's coverage (10)
        dossier.Prof_liability_min_incident_coverage__c = 5;      // Lower than item's coverage (10)
        System.assertEquals(false, ev.evaluateFormula(eqString, values), 'Should be false when neither No/Yes (adequate) and all requirements met');

        // Test 5: Neither "No" nor "Yes (adequate)", one requirement not met - should be true
        dossier.Business_liability_min_incident_coverage__c = 15; // Higher than item's coverage (10)
        System.assertEquals(true, ev.evaluateFormula(eqString, values), 'Should be true when one requirement not met');
    }

    @isTest
    static void testEvaluateToken() {
        // Setup test data
        Id dossierItemId = fflib_IDGenerator.generate(Dossier_item__c.SObjectType);
        Id candidateId = fflib_IDGenerator.generate(cxsrec__cxsCandidate__c.SObjectType);

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            new Dossier_item__c(Id = dossierItemId, Status__c = 'Approved', Version__c = 2)
        });

        FormulaEvaluator evaluator = new FormulaEvaluator(selector);

        // Test equals operator
        Map<String, Id> idMap = new Map<String, Id>{
            'Latest' => dossierItemId
        };
        
        Boolean result = evaluator.evaluateFormula('{!Latest.Status__c}=="Approved"', idMap);
        System.assertEquals(true, result, 'Equal operator should return true for matching strings');

        result = evaluator.evaluateFormula('{!Latest.Status__c}== "Open"', idMap);
        System.assertEquals(false, result, 'Equal operator should return false for different strings');

        // Test not equals operator
        result = evaluator.evaluateFormula('{!Latest.Status__c} != "Open"', idMap);
        System.assertEquals(true, result, 'Not equals operator should return true for different strings');

        result = evaluator.evaluateFormula('{!Latest.Status__c} != "Approved"', idMap);
        System.assertEquals(false, result, 'Not equals operator should return false for matching strings');

        // Test numeric comparison
        result = evaluator.evaluateFormula('{!Latest.Version__c} > 1', idMap);
        System.assertEquals(true, result, 'Greater than operator should return true when left side is larger');

        result = evaluator.evaluateFormula('{!Latest.Version__c} > 2', idMap);
        System.assertEquals(false, result, 'Greater than operator should return false when left side is equal');

        result = evaluator.evaluateFormula('{!Latest.Version__c} < 3', idMap);
        System.assertEquals(true, result, 'Less than operator should return true when left side is smaller');

        result = evaluator.evaluateFormula('{!Latest.Version__c} < 2', idMap);
        System.assertEquals(false, result, 'Less than operator should return false when left side is equal');

        // Test greater than or equal operator
        result = evaluator.evaluateFormula('{!Latest.Version__c} >= 2', idMap);
        System.assertEquals(true, result, 'Greater than or equal operator should return true when left side equals right side');

        result = evaluator.evaluateFormula('{!Latest.Version__c} >= 1', idMap);
        System.assertEquals(true, result, 'Greater than or equal operator should return true when left side is larger');

        result = evaluator.evaluateFormula('{!Latest.Version__c} >= 3', idMap);
        System.assertEquals(false, result, 'Greater than or equal operator should return false when left side is smaller');

        // Test less than or equal operator
        result = evaluator.evaluateFormula('{!Latest.Version__c} <= 2', idMap);
        System.assertEquals(true, result, 'Less than or equal operator should return true when left side equals right side');

        result = evaluator.evaluateFormula('{!Latest.Version__c} <= 3', idMap);
        System.assertEquals(true, result, 'Less than or equal operator should return true when left side is smaller');

        result = evaluator.evaluateFormula('{!Latest.Version__c} <= 1', idMap);
        System.assertEquals(false, result, 'Less than or equal operator should return false when left side is larger');
    }
    
    @IsTest
    static void testCompareNumbers() {
        FormulaEvaluator evaluator = new FormulaEvaluator();
        
        // Test equal operator
        System.assertEquals(true, evaluator.evaluateNumberComparison(5, 5, 'EQUAL'), 'Equal numbers should return true with EQUAL operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(5, 10, 'EQUAL'), 'Different numbers should return false with EQUAL operator');
        
        // Test not equal operator
        System.assertEquals(true, evaluator.evaluateNumberComparison(5, 10, 'NE'), 'Different numbers should return true with NE operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(5, 5, 'NE'), 'Equal numbers should return false with NE operator');
        
        // Test less than operator
        System.assertEquals(true, evaluator.evaluateNumberComparison(5, 10, 'LT'), 'Lesser number should return true with LT operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(10, 5, 'LT'), 'Greater number should return false with LT operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(5, 5, 'LT'), 'Equal numbers should return false with LT operator');
        
        // Test greater than operator
        System.assertEquals(true, evaluator.evaluateNumberComparison(10, 5, 'GT'), 'Greater number should return true with GT operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(5, 10, 'GT'), 'Lesser number should return false with GT operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(5, 5, 'GT'), 'Equal numbers should return false with GT operator');
        
        // Test less than or equal operator
        System.assertEquals(true, evaluator.evaluateNumberComparison(5, 10, 'LE'), 'Lesser number should return true with LE operator');
        System.assertEquals(true, evaluator.evaluateNumberComparison(5, 5, 'LE'), 'Equal numbers should return true with LE operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(10, 5, 'LE'), 'Greater number should return false with LE operator');
        
        // Test greater than or equal operator
        System.assertEquals(true, evaluator.evaluateNumberComparison(10, 5, 'GE'), 'Greater number should return true with GE operator');
        System.assertEquals(true, evaluator.evaluateNumberComparison(5, 5, 'GE'), 'Equal numbers should return true with GE operator');
        System.assertEquals(false, evaluator.evaluateNumberComparison(5, 10, 'GE'), 'Lesser number should return false with GE operator');
        
        // Test invalid operator
        Boolean exceptionThrown = false;
        try {
            evaluator.evaluateNumberComparison(5, 5, 'INVALID');
        } catch (FormulaEvaluator.FormulaEvaluationException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Unsupported operator'), 'Exception message should mention unsupported operator');
        }
        System.assert(exceptionThrown, 'Invalid operator should throw an exception');
    }
    
    @IsTest
    static void testCompareStrings() {
        FormulaEvaluator evaluator = new FormulaEvaluator();
        
        // Test equal operator
        System.assertEquals(true, evaluator.evaluateStringComparison('apple', 'apple', 'EQUAL'), 'Equal strings should return true with EQUAL operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('apple', 'orange', 'EQUAL'), 'Different strings should return false with EQUAL operator');
        
        // Test not equal operator
        System.assertEquals(true, evaluator.evaluateStringComparison('apple', 'orange', 'NE'), 'Different strings should return true with NE operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('apple', 'apple', 'NE'), 'Equal strings should return false with NE operator');
        
        // Test less than operator (alphabetical comparison)
        System.assertEquals(true, evaluator.evaluateStringComparison('apple', 'banana', 'LT'), 'Alphabetically lesser string should return true with LT operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('orange', 'apple', 'LT'), 'Alphabetically greater string should return false with LT operator');
        
        // Test greater than operator (alphabetical comparison)
        System.assertEquals(true, evaluator.evaluateStringComparison('orange', 'apple', 'GT'), 'Alphabetically greater string should return true with GT operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('apple', 'banana', 'GT'), 'Alphabetically lesser string should return false with GT operator');
        
        // Test less than or equal operator
        System.assertEquals(true, evaluator.evaluateStringComparison('apple', 'banana', 'LE'), 'Alphabetically lesser string should return true with LE operator');
        System.assertEquals(true, evaluator.evaluateStringComparison('apple', 'apple', 'LE'), 'Equal strings should return true with LE operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('orange', 'apple', 'LE'), 'Alphabetically greater string should return false with LE operator');
        
        // Test greater than or equal operator
        System.assertEquals(true, evaluator.evaluateStringComparison('orange', 'apple', 'GE'), 'Alphabetically greater string should return true with GE operator');
        System.assertEquals(true, evaluator.evaluateStringComparison('apple', 'apple', 'GE'), 'Equal strings should return true with GE operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('apple', 'banana', 'GE'), 'Alphabetically lesser string should return false with GE operator');
        
        // Test CONTAINS operator
        System.assertEquals(true, evaluator.evaluateStringComparison('apple pie', 'apple', 'CONTAINS'), 'String containing substring should return true with CONTAINS operator');
        System.assertEquals(false, evaluator.evaluateStringComparison('apple pie', 'orange', 'CONTAINS'), 'String not containing substring should return false with CONTAINS operator');
        
        // Test invalid operator
        Boolean exceptionThrown = false;
        try {
            evaluator.evaluateStringComparison('apple', 'orange', 'INVALID');
        } catch (FormulaEvaluator.FormulaEvaluationException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Unsupported operator'), 'Exception message should mention unsupported operator');
        }
        System.assert(exceptionThrown, 'Invalid operator should throw an exception');
    }

    

    @isTest
    static void testConvertToEvaluationTokens() {
        String formula = '({!Account.Name}=="Test" AND {!Latest.Version__c}>10) OR {!Contact.Email}=="test@example.com"';
        FormulaParser parser = new FormulaParser(formula);
        FormulaEvaluator evaluator = new FormulaEvaluator();
        
        Map<String, SObject> recordsByTag = new Map<String, SObject>{
            'latest' => new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Version__c = 11),
            'account' => new Account(Id = fflib_IDGenerator.generate(Account.SObjectType), Name = 'Test'),
            'contact' => new Contact(Id = fflib_IDGenerator.generate(Contact.SObjectType), Email = 'test@example.com')
        };
        List<FormulaEvaluator.EvaluationToken> tokens = evaluator.convertToEvaluationTokens(parser, recordsByTag);

        System.debug('tokens: ' + tokens);
        System.assertEquals(5, tokens.size(), 'Should have 4 tokens');
        System.assertEquals(true, tokens[0].truthValue, 'First token should be true');
        System.assertEquals(true, tokens[1].truthValue, 'Second token should be true');
        System.assertEquals('AND', tokens[2].operator, 'Second token should be an AND operator');
        System.assertEquals(true, tokens[3].truthValue, 'Third token should be true');
        System.assertEquals('OR', tokens[4].operator, 'Fourth token should be an OR operator');
    }
    
    @isTest
    static void testGetFieldType() {
        // Create test records with known field types
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account',
            AnnualRevenue = 1000000,
            Description = 'Test Description',
            NumberOfEmployees = 100,
            Website = 'https://example.com',
            Is_a_broker__c = true
        );
        
        // Create an instance of FormulaEvaluator
        FormulaEvaluator evaluator = new FormulaEvaluator();
        
        // Test different field types
        Schema.DisplayType nameType = evaluator.getFieldType(testAccount.Id, 'Name');
        System.assertEquals(Schema.DisplayType.STRING, nameType, 'Name field should be of STRING type');
        
        Schema.DisplayType annualRevenueType = evaluator.getFieldType(testAccount.Id, 'AnnualRevenue');
        System.assertEquals(Schema.DisplayType.CURRENCY, annualRevenueType, 'AnnualRevenue field should be of CURRENCY type');
        
        Schema.DisplayType descriptionType = evaluator.getFieldType(testAccount.Id, 'Description');
        System.assertEquals(Schema.DisplayType.TEXTAREA, descriptionType, 'Description field should be of TEXTAREA type');
        
        Schema.DisplayType employeesType = evaluator.getFieldType(testAccount.Id, 'NumberOfEmployees');
        System.assertEquals(Schema.DisplayType.INTEGER, employeesType, 'NumberOfEmployees field should be of INTEGER type');
        
        Schema.DisplayType websiteType = evaluator.getFieldType(testAccount.Id, 'Website');
        System.assertEquals(Schema.DisplayType.URL, websiteType, 'Website field should be of URL type');
        
        // Test case insensitivity
        Schema.DisplayType nameTypeLowerCase = evaluator.getFieldType(testAccount.Id, 'name');
        System.assertEquals(Schema.DisplayType.STRING, nameTypeLowerCase, 'Field name lookup should be case-insensitive');
        
        Schema.DisplayType isBrokerType = evaluator.getFieldType(testAccount.Id, 'Is_a_broker__c');
        System.assertEquals(Schema.DisplayType.BOOLEAN, isBrokerType, 'Is_a_broker__c field should be of BOOLEAN type');

        // Test exception for non-existent field
        Boolean exceptionThrown = false;
        try {
            evaluator.getFieldType(testAccount.Id, 'NonExistentField');
        } catch (FormulaEvaluator.FormulaEvaluationException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('not found on object'), 'Exception message should mention field not found');
        }
        System.assert(exceptionThrown, 'Non-existent field should throw an exception');
    }

    @isTest
    static void testComparisonWithNullValue() {
        Account testAccount = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Test Account',
            AnnualRevenue = null,
            Description = null
        );

        Map<String, Id> values = new Map<String, Id>{
            'Account' => testAccount.Id
        };

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            testAccount
        });

        FormulaEvaluator evaluator = new FormulaEvaluator(selector);
        
        Boolean result1 = evaluator.evaluateFormula('{!Account.AnnualRevenue} == null', values);
        System.debug('result1: ' + result1);
        System.assertEquals(true, result1, 'AnnualRevenue == null should evaluate to true');
        
        Boolean result2 = evaluator.evaluateFormula('{!Account.Name} == null', values);
        System.assertEquals(false, result2, 'Name == null should evaluate to false');
        
        Boolean result3 = evaluator.evaluateFormula('{!Account.AnnualRevenue} != null', values);
        System.assertEquals(false, result3, 'AnnualRevenue != null should evaluate to false');
        
        Boolean result4 = evaluator.evaluateFormula('{!Account.Name} != null', values);
        System.assertEquals(true, result4, 'Name != null should evaluate to true');
        
        Boolean result5 = evaluator.evaluateFormula('{!Account.Description} == null', values);
        System.assertEquals(true, result5, 'Description == null should evaluate to true');
        
        Boolean result6 = evaluator.evaluateFormula('{!Account.Is_a_broker__c} == null', values);
        System.assertEquals(true, result6, 'Name != null AND AnnualRevenue == null should evaluate to true');
        
        Boolean result7 = evaluator.evaluateFormula('{!Account.Is_a_broker__c} == null OR {!Account.AnnualRevenue} == null', values);
        System.assertEquals(true, result7, 'Name == null OR AnnualRevenue == null should evaluate to true');
    }

    
    @isTest
    static void testEvaluateComparison() {
        FormulaEvaluator evaluator = new FormulaEvaluator();
        
        // Test boolean comparison
        System.assertEquals(true, evaluator.evaluateComparison(true, true, 'EQUAL', Schema.DisplayType.BOOLEAN), 'Equal booleans should return true');
        System.assertEquals(false, evaluator.evaluateComparison(true, false, 'EQUAL', Schema.DisplayType.BOOLEAN), 'Different booleans should return false');
        System.assertEquals(true, evaluator.evaluateComparison(true, false, 'NE', Schema.DisplayType.BOOLEAN), 'Different booleans with NE should return true');
        
        // Test date comparison
        Date today = Date.today();
        Date tomorrow = today.addDays(1);
        Date yesterday = today.addDays(-1);
        
        System.assertEquals(true, evaluator.evaluateComparison(today, today, 'EQUAL', Schema.DisplayType.DATE), 'Equal dates should return true');
        System.assertEquals(false, evaluator.evaluateComparison(today, tomorrow, 'EQUAL', Schema.DisplayType.DATE), 'Different dates should return false');
        System.assertEquals(true, evaluator.evaluateComparison(today, yesterday, 'GT', Schema.DisplayType.DATE), 'Later date should be greater than earlier date');
        System.assertEquals(true, evaluator.evaluateComparison(yesterday, today, 'LT', Schema.DisplayType.DATE), 'Earlier date should be less than later date');
        System.assertEquals(true, evaluator.evaluateComparison(today, today, 'LE', Schema.DisplayType.DATE), 'Equal dates with LE should return true');
        System.assertEquals(true, evaluator.evaluateComparison(today, today, 'GE', Schema.DisplayType.DATE), 'Equal dates with GE should return true');
        
        // Test datetime comparison
        DateTime now = DateTime.now();
        DateTime later = now.addHours(1);
        DateTime earlier = now.addHours(-1);
        
        System.assertEquals(true, evaluator.evaluateComparison(now, now, 'EQUAL', Schema.DisplayType.DATETIME), 'Equal datetimes should return true');
        System.assertEquals(false, evaluator.evaluateComparison(now, later, 'EQUAL', Schema.DisplayType.DATETIME), 'Different datetimes should return false');
        System.assertEquals(true, evaluator.evaluateComparison(now, earlier, 'GT', Schema.DisplayType.DATETIME), 'Later datetime should be greater than earlier datetime');
        System.assertEquals(true, evaluator.evaluateComparison(earlier, now, 'LT', Schema.DisplayType.DATETIME), 'Earlier datetime should be less than later datetime');
        System.assertEquals(true, evaluator.evaluateComparison(now, now, 'LE', Schema.DisplayType.DATETIME), 'Equal datetimes with LE should return true');
        System.assertEquals(true, evaluator.evaluateComparison(now, now, 'GE', Schema.DisplayType.DATETIME), 'Equal datetimes with GE should return true');
    }

    @isTest
    static void testEvaluateFormulasForRecordSets() {
        Id appId1 = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType);
        Id appId2 = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType);
        Id appId3 = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType);

        Map<Id, String> formulaByApplicabilityId = new Map<Id, String>{
            appId1 => '{!Placement.Status__c} == "Active"',
            appId2 => '{!Customer.Name} == "CWD"',
            appId3 => '{!Vendor.Vendor_type__c} == "Vendor"'
        };

        
        Account cwd = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'CWD'
        );

        Account other = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Other'
        );

        Account vendor = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Vendor',
            Vendor_type__c = 'Vendor'
        );

        Account independent = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Independent',
            Vendor_type__c = 'Independent contractor'
        );

        Placement__c p1 = new Placement__c( // 1, 2, not 3
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = 'Active',
            Customer__c = cwd.Id,
            Vendor__c = independent.Id
        );

        Placement__c p2 = new Placement__c( // Not 1, 2, 3
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = 'Cancelled',
            Customer__c = cwd.Id,
            Vendor__c = vendor.Id
        );


        Placement__c p3 = new Placement__c( // No matches
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Status__c = 'Cancelled',
            Customer__c = other.Id,
            Vendor__c = independent.Id
        );

        SObjectSelectorImplMock selector = new SObjectSelectorImplMock(new List<SObject>{
            p1, p2, cwd, other, vendor, independent, p3
        });

        Map<Id, Map<String, Id>> idByTagByUniqueId = new Map<Id, Map<String, Id>>{
            p1.Id => new Map<String, Id>{
                'Placement' => p1.Id,
                'Customer' => p1.Customer__c,
                'Vendor' => p1.Vendor__c
            },
            p2.Id => new Map<String, Id>{
                'Placement' => p2.Id,
                'Customer' => p2.Customer__c,
                'Vendor' => p2.Vendor__c
            },
            p3.Id => new Map<String, Id>{
                'Placement' => p3.Id,
                'Customer' => p3.Customer__c,
                'Vendor' => p3.Vendor__c
            }
        };

        FormulaEvaluator evaluator = new FormulaEvaluator(selector);
        Map<Id, Set<Id>> result = evaluator.evaluateFormulasForRecordSets(formulaByApplicabilityId, idByTagByUniqueId);

        System.assertEquals(2, result.get(p1.Id).size(), 'p1 should have 2 matching formulas');
        Set<Id> p1Matches = result.get(p1.Id);
        System.assert(p1Matches.contains(appId1), 'p1 should match appId1');
        System.assert(p1Matches.contains(appId2), 'p1 should match appId2');

        System.assertEquals(2, result.get(p2.Id).size(), 'p2 should have 2 matching formulas');
        Set<Id> p2Matches = result.get(p2.Id);
        System.assert(p2Matches.contains(appId2), 'p2 should match appId2');
        System.assert(p2Matches.contains(appId3), 'p2 should match appId3');

        System.assertEquals(0, result.get(p3.Id).size(), 'p3 should have 0 matching formulas');
    }
}