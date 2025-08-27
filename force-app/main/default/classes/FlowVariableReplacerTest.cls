@IsTest
public with sharing class FlowVariableReplacerTest {
    @IsTest
    static void testBasicReplacement() {
        // Prepare test data
        FlowVariableReplacer.ReplaceRequest request = new FlowVariableReplacer.ReplaceRequest();
        request.templateBody = 'Hello {{{name}}}, your order #{{{orderNumber}}} is ready.';
        request.replacementsString = 'name=John;orderNumber=12345';
        
        // Execute the replacement
        Test.startTest();
        List<String> results = FlowVariableReplacer.replaceTemplateVariables(new List<FlowVariableReplacer.ReplaceRequest>{request});
        Test.stopTest();
        
        // Verify results
        System.assertEquals('Hello John, your order #12345 is ready.', results[0], 'Variables should be correctly replaced');
    }
}