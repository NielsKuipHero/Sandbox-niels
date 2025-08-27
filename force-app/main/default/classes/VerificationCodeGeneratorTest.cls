@IsTest
public with sharing class VerificationCodeGeneratorTest {
    @IsTest
    static void testGenerateVerificationCode() {
        // Act
        List<String> inputs = new List<String>{'dummy'}; // Method requires input list though not used
        List<String> result = VerificationCodeGenerator.generateVerificationCode(inputs);
        
        // Assert
        System.assertEquals(1, result.size(), 'Should return exactly one code');
        
        Integer code = Integer.valueOf(result[0]);
        System.assert(code >= 100000 && code <= 999999, 
            'Code should be between 100000 and 999999, but was: ' + code);
    }
}