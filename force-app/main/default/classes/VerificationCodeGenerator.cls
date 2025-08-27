public with sharing class VerificationCodeGenerator {
	@InvocableMethod(label='Generate verification code' description='Generates a random 6-digit verification code' category='Administration')
	public static List<String> generateVerificationCode(List<String> inputs) {
		List<String> codes = new List<String>();
		codes.add(String.valueOf(Math.abs(Math.round((Math.random() * (900000) + 100000)))));
		return codes;
	}
}