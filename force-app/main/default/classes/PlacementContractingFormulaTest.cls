@isTest
private class PlacementContractingFormulaTest {
    
    @isTest
    static void testContractStatusFormula() {
        // Test all possible configurations for Contract Status Formula
        
        // Test 1: Inactive placements
        Placement__c endedPlacement = createPlacement('Ended', null, null, null, null);
        Placement__c cancelledPlacement = createPlacement('Cancelled', null, null, null, null);
        
        System.assertEquals('Inactive', endedPlacement.Contracting_state_detail__c, 'Ended placement should be Inactive');
        System.assertEquals('Inactive', cancelledPlacement.Contracting_state_detail__c, 'Cancelled placement should be Inactive');
        
        // Test 2: Active - No Valid Contract (null expiry dates)
        Placement__c activeNoContract = createPlacement('Active', null, null, null, null);
        System.assertEquals('Active - No Valid Contract', activeNoContract.Contracting_state_detail__c, 'Active with null contracts should be No Valid Contract');
        
        // Test 3: Active - No Valid Contract (expired contracts)
        Placement__c activeExpired = createPlacement('Active', Date.today().addDays(-1), Date.today().addDays(-1), null, null);
        System.assertEquals('Active - No Valid Contract', activeExpired.Contracting_state_detail__c, 'Active with expired contracts should be No Valid Contract');
        
        // Test 4: Expiring Soon (7 days) - Extension Needed
        Placement__c expiring7Yes = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), 'Yes', null);
        System.assertEquals('Expiring Soon (7 days) - Extension Needed', expiring7Yes.Contracting_state_detail__c, 'Expiring within 7 days with Yes intent should be Extension Needed');
        
        // Test 5: Expiring Soon (7 days) - Chase Intent to Extend (Unknown)
        Placement__c expiring7Unknown = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), 'Unknown', null);
        System.assertEquals('Expiring Soon (7 days) - Chase Intent to Extend', expiring7Unknown.Contracting_state_detail__c, 'Expiring within 7 days with Unknown intent should be Chase Intent');
        
        // Test 6: Expiring Soon (7 days) - Chase Intent to Extend (blank)
        Placement__c expiring7Blank = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), null, null);
        System.assertEquals('Expiring Soon (7 days) - Chase Intent to Extend', expiring7Blank.Contracting_state_detail__c, 'Expiring within 7 days with blank intent should be Chase Intent');
        
        // Test 7: Starting Soon (7 days) - Contracts Missing
        Placement__c starting7Missing = createPlacement('Not started', null, null, null, Date.today().addDays(5));
        System.assertEquals('Starting Soon (7 days) - Contracts Missing', starting7Missing.Contracting_state_detail__c, 'Starting within 7 days with missing contracts should be Contracts Missing');
        
        // Test 8: Expiring Soon (30 days) - Plan Extension
        Placement__c expiring30Yes = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), 'Yes', null);
        System.assertEquals('Expiring Soon (30 days) - Plan Extension', expiring30Yes.Contracting_state_detail__c, 'Expiring within 30 days with Yes intent should be Plan Extension');
        
        // Test 9: Expiring Soon (30 days) - Chase Intent to Extend (Unknown)
        Placement__c expiring30Unknown = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), 'Unknown', null);
        System.assertEquals('Expiring Soon (30 days) - Chase Intent to Extend', expiring30Unknown.Contracting_state_detail__c, 'Expiring within 30 days with Unknown intent should be Chase Intent');
        
        // Test 10: Expiring Soon (30 days) - Chase Intent to Extend (blank)
        Placement__c expiring30Blank = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), null, null);
        System.assertEquals('Expiring Soon (30 days) - Chase Intent to Extend', expiring30Blank.Contracting_state_detail__c, 'Expiring within 30 days with blank intent should be Chase Intent');
        
        // Test 11: Starting Soon (30 days) - Plan Contracts
        Placement__c starting30Missing = createPlacement('Not started', null, null, null, Date.today().addDays(15));
        System.assertEquals('Starting Soon (30 days) - Plan Contracts', starting30Missing.Contracting_state_detail__c, 'Starting within 30 days with missing contracts should be Plan Contracts');
        
        // Test 12: Properly Contracted
        Placement__c properlyContracted = createPlacement('Active', Date.today().addDays(60), Date.today().addDays(60), null, null);
        System.assertEquals('Properly Contracted', properlyContracted.Contracting_state_detail__c, 'Active with valid contracts should be Properly Contracted');
        
        // Test 13: Future Start - Contracts Ready
        Placement__c futureStartReady = createPlacement('Not started', Date.today().addDays(60), Date.today().addDays(60), null, Date.today().addDays(60));
        System.assertEquals('Future Start - Contracts Ready', futureStartReady.Contracting_state_detail__c, 'Future start with contracts ready should be Future Start - Contracts Ready');
        
        // Test 14: Properly Contracted (No intent)
        Placement__c noIntent = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), 'No', null);
        System.assertEquals('Properly Contracted', noIntent.Contracting_state_detail__c, 'Expiring with No intent should fall through to default');
        
        // Test 15: Edge case - exactly 7 days
        Placement__c exactly7Days = createPlacement('Active', Date.today().addDays(7), Date.today().addDays(7), 'Yes', null);
        System.assertEquals('Expiring Soon (7 days) - Extension Needed', exactly7Days.Contracting_state_detail__c, 'Exactly 7 days should be Extension Needed');
        
        // Test 16: Edge case - exactly 30 days
        Placement__c exactly30Days = createPlacement('Active', Date.today().addDays(30), Date.today().addDays(30), 'Yes', null);
        System.assertEquals('Expiring Soon (30 days) - Plan Extension', exactly30Days.Contracting_state_detail__c, 'Exactly 30 days should be Plan Extension');
        
        // Test 17: Mixed contract states - one expired, one valid
        Placement__c mixedExpired = createPlacement('Active', Date.today().addDays(-1), Date.today().addDays(60), null, null);
        System.assertEquals('Active - No Valid Contract', mixedExpired.Contracting_state_detail__c, 'One expired contract should make entire state invalid');
        
        // Test 18: Mixed contract states - one null, one valid
        Placement__c mixedNull = createPlacement('Active', null, Date.today().addDays(60), null, null);
        System.assertEquals('Active - No Valid Contract', mixedNull.Contracting_state_detail__c, 'One null contract should make entire state invalid');
    }
    
    @isTest
    static void testContractUrgencyLevelFormula() {
        // Test all possible configurations for Contract Urgency Level Formula
        
        // Test 1: Level 5 - Active with no valid contract (null)
        Placement__c activeNoContract = createPlacement('Active', null, null, null, null);
        System.assertEquals(5, activeNoContract.Contract_state_urgency_level__c, 'Active with null contracts should be urgency level 5');
        
        // Test 2: Level 5 - Active with no valid contract (expired)
        Placement__c activeExpired = createPlacement('Active', Date.today().addDays(-1), Date.today().addDays(-1), null, null);
        System.assertEquals(5, activeExpired.Contract_state_urgency_level__c, 'Active with expired contracts should be urgency level 5');
        
        // Test 3: Level 5 - Expiring within 7 days with Yes intent
        Placement__c expiring7Yes = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), 'Yes', null);
        System.assertEquals(5, expiring7Yes.Contract_state_urgency_level__c, 'Expiring within 7 days with Yes intent should be urgency level 5');
        
        // Test 4: Level 5 - Starting within 7 days with missing contracts
        Placement__c starting7Missing = createPlacement('Not started', null, null, null, Date.today().addDays(5));
        System.assertEquals(5, starting7Missing.Contract_state_urgency_level__c, 'Starting within 7 days with missing contracts should be urgency level 5');
        
        // Test 5: Level 4 - Expiring within 30 days (but >7 days) with Yes intent
        Placement__c expiring30Yes = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), 'Yes', null);
        System.assertEquals(4, expiring30Yes.Contract_state_urgency_level__c, 'Expiring within 30 days with Yes intent should be urgency level 4');
        
        // Test 6: Level 4 - Starting within 30 days (but >7 days) with missing contracts
        Placement__c starting30Missing = createPlacement('Not started', null, null, null, Date.today().addDays(15));
        System.assertEquals(4, starting30Missing.Contract_state_urgency_level__c, 'Starting within 30 days with missing contracts should be urgency level 4');
        
        // Test 7: Level 1 - Properly contracted (no action needed)
        Placement__c properlyContracted = createPlacement('Active', Date.today().addDays(60), Date.today().addDays(60), null, null);
        System.assertEquals(1, properlyContracted.Contract_state_urgency_level__c, 'Properly contracted should be urgency level 1');
        
        // Test 8: Level 1 - Future start with contracts ready
        Placement__c futureStartReady = createPlacement('Not started', Date.today().addDays(60), Date.today().addDays(60), null, Date.today().addDays(60));
        System.assertEquals(1, futureStartReady.Contract_state_urgency_level__c, 'Future start with contracts ready should be urgency level 1');
        
        // Test 9: Level 1 - No intent to extend
        Placement__c noIntent = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), 'No', null);
        System.assertEquals(1, noIntent.Contract_state_urgency_level__c, 'No intent to extend should be urgency level 1');
        
        // Test 10: Level 1 - Inactive placement
        Placement__c inactive = createPlacement('Ended', null, null, null, null);
        System.assertEquals(1, inactive.Contract_state_urgency_level__c, 'Inactive placement should be urgency level 1');
        
        // Test 11: Edge case - exactly 7 days
        Placement__c exactly7Days = createPlacement('Active', Date.today().addDays(7), Date.today().addDays(7), 'Yes', null);
        System.assertEquals(5, exactly7Days.Contract_state_urgency_level__c, 'Exactly 7 days should be urgency level 5');
        
        // Test 12: Edge case - exactly 30 days
        Placement__c exactly30Days = createPlacement('Active', Date.today().addDays(30), Date.today().addDays(30), 'Yes', null);
        System.assertEquals(4, exactly30Days.Contract_state_urgency_level__c, 'Exactly 30 days should be urgency level 4');
        
        // Test 13: Mixed contract states - one expired, one valid
        Placement__c mixedExpired = createPlacement('Active', Date.today().addDays(-1), Date.today().addDays(60), null, null);
        System.assertEquals(5, mixedExpired.Contract_state_urgency_level__c, 'One expired contract should be urgency level 5');
        
        // Test 14: Mixed contract states - one null, one valid
        Placement__c mixedNull = createPlacement('Active', null, Date.today().addDays(60), null, null);
        System.assertEquals(5, mixedNull.Contract_state_urgency_level__c, 'One null contract should be urgency level 5');
        
        // Test 15: Unknown intent - should be level 4 (need to chase intent)
        Placement__c unknownIntent = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), 'Unknown', null);
        System.assertEquals(4, unknownIntent.Contract_state_urgency_level__c, 'Unknown intent should be urgency level 4 - need to chase intent');
        
        // Test 16: Blank intent - should be level 4 (need to chase intent)
        Placement__c blankIntent = createPlacement('Active', Date.today().addDays(15), Date.today().addDays(25), null, null);
        System.assertEquals(4, blankIntent.Contract_state_urgency_level__c, 'Blank intent with expiring contracts should be urgency level 4 - need to chase intent');
    }
    
    @isTest
    static void testEdgeCasesAndBoundaries() {
        // Test boundary conditions and edge cases
        
        // Test 1: Today's date for expiry
        Placement__c todayExpiry = createPlacement('Active', Date.today(), Date.today(), 'Yes', null);
        System.assertEquals('Expiring Soon (7 days) - Extension Needed', todayExpiry.Contracting_state_detail__c, 'Today expiry with Yes intent should be Extension Needed');
        System.assertEquals(5, todayExpiry.Contract_state_urgency_level__c, 'Today expiry should be urgency level 5');
        
        // Test 2: Tomorrow's date for expiry
        Placement__c tomorrowExpiry = createPlacement('Active', Date.today().addDays(1), Date.today().addDays(1), 'Yes', null);
        System.assertEquals(5, tomorrowExpiry.Contract_state_urgency_level__c, 'Tomorrow expiry should be urgency level 5');
        System.assertEquals('Expiring Soon (7 days) - Extension Needed', tomorrowExpiry.Contracting_state_detail__c, 'Tomorrow expiry should be Extension Needed');
        
        // Test 3: 8 days from now (just outside 7-day window)
        Placement__c eightDays = createPlacement('Active', Date.today().addDays(8), Date.today().addDays(8), 'Yes', null);
        System.assertEquals(4, eightDays.Contract_state_urgency_level__c, '8 days should be urgency level 4');
        System.assertEquals('Expiring Soon (30 days) - Plan Extension', eightDays.Contracting_state_detail__c, '8 days should be Plan Extension');
        
        // Test 4: 31 days from now (just outside 30-day window)
        Placement__c thirtyOneDays = createPlacement('Active', Date.today().addDays(31), Date.today().addDays(31), 'Yes', null);
        System.assertEquals(1, thirtyOneDays.Contract_state_urgency_level__c, '31 days should be urgency level 1');
        System.assertEquals('Properly Contracted', thirtyOneDays.Contracting_state_detail__c, '31 days should be Properly Contracted');
        
        // Test 5: Start date exactly 7 days from now
        Placement__c start7Days = createPlacement('Not started', null, null, null, Date.today().addDays(7));
        System.assertEquals(5, start7Days.Contract_state_urgency_level__c, 'Start in 7 days should be urgency level 5');
        System.assertEquals('Starting Soon (7 days) - Contracts Missing', start7Days.Contracting_state_detail__c, 'Start in 7 days should be Contracts Missing');
        
        // Test 6: Start date exactly 30 days from now
        Placement__c start30Days = createPlacement('Not started', null, null, null, Date.today().addDays(30));
        System.assertEquals(4, start30Days.Contract_state_urgency_level__c, 'Start in 30 days should be urgency level 4');
        System.assertEquals('Starting Soon (30 days) - Plan Contracts', start30Days.Contracting_state_detail__c, 'Start in 30 days should be Plan Contracts');
        
        // Test 7: Start date 31 days from now
        Placement__c start31Days = createPlacement('Not started', null, null, null, Date.today().addDays(31));
        System.assertEquals('Contract Review Required', start31Days.Contracting_state_detail__c, 'Start in 31 days with missing contracts should fall through to default');
        System.assertEquals(1, start31Days.Contract_state_urgency_level__c, 'Start in 31 days should be urgency level 1');
    }
    
    @isTest
    static void testIntentToExtendScenarios() {
        // Test all intent to extend scenarios
        
        // Test 1: Yes intent with expiring contracts
        Placement__c yesIntent = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), 'Yes', null);
        System.assertEquals('Expiring Soon (7 days) - Extension Needed', yesIntent.Contracting_state_detail__c, 'Yes intent should trigger Extension Needed');
        System.assertEquals(5, yesIntent.Contract_state_urgency_level__c, 'Yes intent should be urgency level 5');
        
        // Test 2: No intent with expiring contracts
        Placement__c noIntent = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), 'No', null);
        System.assertEquals('Properly Contracted', noIntent.Contracting_state_detail__c, 'No intent should fall through to default');
        System.assertEquals(1, noIntent.Contract_state_urgency_level__c, 'No intent should be urgency level 1');
        
        // Test 3: Unknown intent with expiring contracts
        Placement__c unknownIntent = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), 'Unknown', null);
        System.assertEquals('Expiring Soon (7 days) - Chase Intent to Extend', unknownIntent.Contracting_state_detail__c, 'Unknown intent should trigger Chase Intent');
        System.assertEquals(5, unknownIntent.Contract_state_urgency_level__c, 'Unknown intent should be urgency level 5');
        
        // Test 4: Blank intent with expiring contracts
        Placement__c blankIntent = createPlacement('Active', Date.today().addDays(5), Date.today().addDays(10), null, null);
        System.assertEquals('Expiring Soon (7 days) - Chase Intent to Extend', blankIntent.Contracting_state_detail__c, 'Blank intent should trigger Chase Intent');
        System.assertEquals(5, blankIntent.Contract_state_urgency_level__c, 'Blank intent should be urgency level 5');
    }
    
    @isTest
    static void testStatusScenarios() {
        // Test all placement status scenarios
        
        // Test 1: Active status
        Placement__c active = createPlacement('Active', Date.today().addDays(60), Date.today().addDays(60), null, null);
        System.assertEquals('Properly Contracted', active.Contracting_state_detail__c, 'Active with valid contracts should be Properly Contracted');
        System.assertEquals(1, active.Contract_state_urgency_level__c, 'Active with valid contracts should be urgency level 1');
        
        // Test 2: Not started status
        Placement__c notStarted = createPlacement('Not started', Date.today().addDays(60), Date.today().addDays(60), null, Date.today().addDays(60));
        System.assertEquals('Future Start - Contracts Ready', notStarted.Contracting_state_detail__c, 'Not started with contracts ready should be Future Start - Contracts Ready');
        System.assertEquals(1, notStarted.Contract_state_urgency_level__c, 'Not started with contracts ready should be urgency level 1');
        
        // Test 3: Ended status
        Placement__c ended = createPlacement('Ended', Date.today().addDays(60), Date.today().addDays(60), null, null);
        System.assertEquals('Inactive', ended.Contracting_state_detail__c, 'Ended should be Inactive');
        System.assertEquals(1, ended.Contract_state_urgency_level__c, 'Ended should be urgency level 1');
        
        // Test 4: Cancelled status
        Placement__c cancelled = createPlacement('Cancelled', Date.today().addDays(60), Date.today().addDays(60), null, null);
        System.assertEquals('Inactive', cancelled.Contracting_state_detail__c, 'Cancelled should be Inactive');
        System.assertEquals(1, cancelled.Contract_state_urgency_level__c, 'Cancelled should be urgency level 1');
    }
    
    // Helper method to create test placements
    private static Placement__c createPlacement(String status, Date purchaseExpiry, Date salesExpiry, String intentToExtend, Date startDate) {
        Placement__c placement = new Placement__c(
            Status__c = status,
            Purchase_agreement_expires_on__c = purchaseExpiry,
            Sales_agreement_expires_on__c = salesExpiry,
            Intent_to_extend__c = intentToExtend,
            Start_date__c = startDate
        );
        
        // Calculate formulas without DML
        System.Formula.recalculateFormulas(new List<Placement__c>{ placement });
        
        return placement;
    }
}