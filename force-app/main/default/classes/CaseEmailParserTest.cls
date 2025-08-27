@IsTest
public class CaseEmailParserTest {
    
    @IsTest
    static void testExtractPPattern_Success() {
        // Test data with P- patterns
        List<String> testInputs = new List<String>{
            'This is a test with P-1234 in it',
            'P-5678 is at the beginning',
            'At the end P-9999',
            'Multiple P-1111 and P-2222 patterns',
            'No pattern here',
            '', // Empty string
            null // Null string
        };
        
        // Execute the invocable method
        List<String> results = CaseEmailParser.extractPPattern(testInputs);
        
        // Verify results
        System.assertEquals(7, results.size(), 'Should return same number of results as inputs');
        System.assertEquals('P-1234', results[0], 'Should extract P-1234 from first string');
        System.assertEquals('P-5678', results[1], 'Should extract P-5678 from second string');
        System.assertEquals('P-9999', results[2], 'Should extract P-9999 from third string');
        System.assertEquals('P-1111', results[3], 'Should extract first P- pattern when multiple exist');
        System.assertEquals(null, results[4], 'Should return null when no pattern found');
        System.assertEquals(null, results[5], 'Should return null for empty string');
        System.assertEquals(null, results[6], 'Should return null for null string');
    }
    
    @IsTest
    static void testExtractPPattern_EdgeCases() {
        // Test edge cases
        List<String> testInputs = new List<String>{
            'P-0000', // Exact 4 digits
            'P-9999', // Maximum 4 digits
            'P-123', // Less than 4 digits (should not match)
            'P-12345', // More than 4 digits (should now match)
            'P-123456789', // Many digits (should now match)
            'p-1234', // Lowercase p (should not match)
            'P-1234abc', // Pattern followed by letters
            'abcP-1234', // Pattern preceded by letters
            'P-1234 P-5678', // Multiple patterns
            'P- 1234', // Space after P- (should not match)
            'P-1234.5' // Decimal (should not match)
        };
        
        // Execute the invocable method
        List<String> results = CaseEmailParser.extractPPattern(testInputs);
        
        // Verify results
        System.assertEquals(11, results.size(), 'Should return same number of results as inputs');
        System.assertEquals('P-0000', results[0], 'Should match exact P-0000 pattern');
        System.assertEquals('P-9999', results[1], 'Should match P-9999 pattern');
        System.assertEquals(null, results[2], 'Should not match P-123 (less than 4 digits)');
        System.assertEquals('P-12345', results[3], 'Should now match P-12345 (more than 4 digits)');
        System.assertEquals('P-123456789', results[4], 'Should now match P-123456789 (many digits)');
        System.assertEquals(null, results[5], 'Should not match lowercase p-1234');
        System.assertEquals('P-1234', results[6], 'Should match P-1234 followed by letters');
        System.assertEquals('P-1234', results[7], 'Should match P-1234 preceded by letters');
        System.assertEquals('P-1234', results[8], 'Should match first P- pattern when multiple exist');
        System.assertEquals(null, results[9], 'Should not match P- 1234 (space after P-)');
        System.assertEquals('P-1234', results[10], 'Should not match P-1234.5 (decimal)');
    }
}