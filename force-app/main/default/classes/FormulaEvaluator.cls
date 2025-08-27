public with sharing class FormulaEvaluator {
	// ============================================
	// Fields and Constructors
	// ============================================
	private SObjectSelector objectSelector;
	private static Map<String, Map<String, Schema.DisplayType>> fieldTypesByObject;

	public class FormulaEvaluationException extends Exception{}
	
	@TestVisible
	private class EvaluationToken {
		public Boolean truthValue;
		public String operator;
		
		public EvaluationToken(Boolean truthValue) {
			this.truthValue = truthValue;
		}
		
		public EvaluationToken(String operator) {
			this.operator = operator;
		}
	}

	public FormulaEvaluator(SObjectSelector objectSelector) {
		this.objectSelector = objectSelector;
	}

	@TestVisible 
	private FormulaEvaluator() {}

	// ============================================
	// Public API Methods
	// ============================================
	/**
	 * Evaluates the formula against provided record IDs
	 * @param formula The formula string to evaluate
	 * @param idByTag Map of tag to record ID for evaluation
	 * @return Boolean result of formula evaluation
	 */
	public Boolean evaluateFormula(String formula, Map<String, Id> idByTag) {
		FormulaParser parser = new FormulaParser(formula);
		Map<String, SObject> recordsByTag = getRecordValues(idByTag, parser);
		List<EvaluationToken> tokens = convertToEvaluationTokens(parser, recordsByTag);
		return evaluateTokens(tokens);
	}

	/**
	 * Evaluates formulas against record sets and returns which formulas evaluated to true for each record set
	 * @param formulaByApplicabilityId Map of formula strings by their unique IDs
	 * @param idByTagByUniqueId Map of unique IDs to their tag-to-recordId mappings
	 * @return Map of record set unique ID to Set of formula IDs that evaluated to true
	 */
	public Map<Id, Set<Id>> evaluateFormulasForRecordSets(
		Map<Id, String> formulaByApplicabilityId, 
		Map<Id, Map<String, Id>> idByTagByUniqueId
	) {
		// Get all required fields across all formulas
		Map<String, Set<String>> allFieldsByTag = collectFieldsFromFormulas(formulaByApplicabilityId);
		
		// Group all record IDs by tag
		Map<String, Set<Id>> allIdsByTag = collectRecordIdsByTag(idByTagByUniqueId);
		
		// Query records by tag and ID and store in a lookup map
		Map<String, Map<Id, SObject>> recordsByTagAndId = queryRecordsByTag(allIdsByTag, allFieldsByTag);
		
		// Parse all formulas once and store them
		Map<Id, FormulaParser> parsedFormulas = new Map<Id, FormulaParser>();
		for (Id applicabilityId : formulaByApplicabilityId.keySet()) {
			parsedFormulas.put(applicabilityId, new FormulaParser(formulaByApplicabilityId.get(applicabilityId)));
		}
		
		// Evaluate formulas for each record set and collect results
		Map<Id, Set<Id>> matchingFormulaIdsByUniqueId = new Map<Id, Set<Id>>();
		
		for (Id uniqueId : idByTagByUniqueId.keySet()) {
			Map<String, Id> idByTag = idByTagByUniqueId.get(uniqueId);
			Map<String, SObject> recordsByTag = composeRecordSetForUniqueId(idByTag, recordsByTagAndId);
			
			Set<Id> matchingFormulaIds = new Set<Id>();
			for (Id applicabilityId : parsedFormulas.keySet()) {
				FormulaParser parser = parsedFormulas.get(applicabilityId);
				if (evaluateFormulaAgainstRecordSet(parser, recordsByTag)) {
					matchingFormulaIds.add(applicabilityId);
				}
			}
			
			matchingFormulaIdsByUniqueId.put(uniqueId, matchingFormulaIds);
		}
		
		return matchingFormulaIdsByUniqueId;
	}

	// ============================================
	// Record Set Evaluation Methods
	// ============================================
	/**
	 * Evaluates a formula against a record set
	 * @param parser The parsed formula to evaluate
	 * @param recordsByTag Map of tag to SObject record
	 * @return Boolean result of the formula evaluation
	 */
	@TestVisible
	private Boolean evaluateFormulaAgainstRecordSet(FormulaParser parser, Map<String, SObject> recordsByTag) {
		List<EvaluationToken> tokens = convertToEvaluationTokens(parser, recordsByTag);
		return evaluateTokens(tokens);
	}

	@TestVisible
	private Map<String, Set<String>> collectFieldsFromFormulas(Map<Id, String> formulaByApplicabilityId) {
		Map<String, Set<String>> allFieldsByTag = new Map<String, Set<String>>();
		for (String formula : formulaByApplicabilityId.values()) {
			FormulaParser parser = new FormulaParser(formula);
			Map<String, Set<String>> formulaFields = parser.getFieldNamesByTag();
			for (String tag : formulaFields.keySet()) {
				String tagLower = tag.toLowerCase();
				if (!allFieldsByTag.containsKey(tagLower)) {
					allFieldsByTag.put(tagLower, new Set<String>());
				}
				allFieldsByTag.get(tagLower).addAll(formulaFields.get(tag));
			}
		}
		return allFieldsByTag;
	}
	
	@TestVisible
	private Map<String, Set<Id>> collectRecordIdsByTag(Map<Id, Map<String, Id>> idByTagByUniqueId) {
		Map<String, Set<Id>> allIdsByTag = new Map<String, Set<Id>>();
		for (Map<String, Id> idByTag : idByTagByUniqueId.values()) {
			for (String tag : idByTag.keySet()) {
				String tagLower = tag.toLowerCase();
				Id recordId = idByTag.get(tag);
				if (!String.isBlank(recordId)) {
					if (!allIdsByTag.containsKey(tagLower)) {
						allIdsByTag.put(tagLower, new Set<Id>());
					}
					allIdsByTag.get(tagLower).add(recordId);
				}
			}
		}
		return allIdsByTag;
	}

	@TestVisible
	private Map<String, Map<Id, SObject>> queryRecordsByTag(Map<String, Set<Id>> allIdsByTag, Map<String, Set<String>> allFieldsByTag) {
		Map<String, Map<Id, SObject>> recordsByTagAndId = new Map<String, Map<Id, SObject>>();
		for (String tag : allIdsByTag.keySet()) {
			Set<Id> recordIds = allIdsByTag.get(tag);
			Set<String> fieldNames = allFieldsByTag.get(tag);
			
			if (fieldNames != null && !fieldNames.isEmpty()) {
				String objectName = SchemaUtils.getObjectNameFromRecordId(new List<Id>(recordIds)[0]);
				List<SObject> results = this.objectSelector.selectById(objectName, fieldNames, recordIds);
				Map<Id, SObject> recordsById = new Map<Id, SObject>();
				for (SObject result : results) {
					recordsById.put(result.Id, result);
				}
				recordsByTagAndId.put(tag, recordsById);
			}
		}
		return recordsByTagAndId;
	}

	@TestVisible
	Map<String, SObject> composeRecordSetForUniqueId(
		Map<String, Id> idByTag, 
		Map<String, Map<Id, SObject>> recordsByTagAndId) {			
		Map<String, SObject> recordsByTag = new Map<String, SObject>();
		for (String tag : idByTag.keySet()) {
			String tagLower = tag.toLowerCase();
			Id recordId = idByTag.get(tag);
			if (!String.isBlank(recordId) && recordsByTagAndId.containsKey(tagLower) && 
				recordsByTagAndId.get(tagLower).containsKey(recordId)) {
				recordsByTag.put(tagLower, recordsByTagAndId.get(tagLower).get(recordId));
			}
		}
		return recordsByTag;
	}

	// ============================================
	// Formula Evaluation Methods
	// ============================================
	/**
	 * Retrieves record data for formula evaluation
	 * @param idByTag Map of tag to record ID
	 * @param parser The FormulaParser instance
	 * @return Map of tag to SObject record
	 */
	@TestVisible
	private Map<String, SObject> getRecordValues(Map<String, Id> idByTag, FormulaParser parser) {
		Set<String> tags = parser.getTags();
		Set<String> tagsLowerCase = new Set<String>();
		for (String tag: idByTag.keySet()) {
			tagsLowerCase.add(tag.toLowerCase());
		}
		Set<String> missingTags = DeveloperUtils.getMissingEntries(tagsLowerCase, tags);

		if (!missingTags.isEmpty()) {
			throw new FormulaEvaluationException('Cannot evaluate formula because the following tags are not specified: ' 
			+ String.join(new List<String>(missingTags), ', '));
		}

		Map<String, SObject> values = new Map<String, SObject>();

		for (String tag: idByTag.keySet()) {
			Id recordId = idByTag.get(tag);
			Set<String> fieldNames = parser.getFieldNames(tag.toLowerCase());
			fieldNames.add('Id');

			if (!String.isBlank(recordId) && fieldNames != null && !fieldNames.isEmpty()) {
				QueryBuilder.FilterClause fc = new QueryBuilder.StringFilterClause('Id', recordId);
				String objectName = SchemaUtils.getObjectNameFromRecordId(recordId);
				QueryBuilder qb = new QueryBuilder(fieldNames, objectName, fc);

				List<SObject> res = this.objectSelector.selectById(objectName, fieldNames, new Set<Id>{recordId});
				values.put(tag.toLowerCase(), res[0]);
			}
		}

		return values;
	}

	/**
	 * Converts formula parser tokens to evaluation tokens
	 * @param parser The FormulaParser instance
	 * @param recordsByTag Map of tag to SObject record
	 * @return List of EvaluationToken objects ready for evaluation
	 */
	@TestVisible
	private List<EvaluationToken> convertToEvaluationTokens(FormulaParser parser, Map<String, SObject> recordsByTag) {
		List<EvaluationToken> tokens = new List<EvaluationToken>();
		
		for (FormulaParser.ParsingToken parsingToken : parser.getTokens()) {
			if (parsingToken.type == FormulaDomain.TokenType.LOGIC) {
				Boolean truthValue = evaluateEquation(parsingToken.eq, recordsByTag);
				tokens.add(new EvaluationToken(truthValue));
			} else if (parsingToken.type == FormulaDomain.TokenType.OPERATOR) {
				tokens.add(new EvaluationToken(parsingToken.value));
			}
		}
		
		return tokens;
	}

	/**
	 * Evaluates a list of evaluation tokens using RPN logic
	 * @param tokens List of EvaluationToken objects
	 * @return Boolean result of the evaluation
	 */
	@TestVisible
	private Boolean evaluateTokens(List<EvaluationToken> tokens) {
		List<Boolean> stack = new List<Boolean>();
		
		for (EvaluationToken token : tokens) {
			if (token.operator == null) {
				stack.add(token.truthValue);
			} else {
				if (stack.size() < 2) {
					throw new FormulaEvaluationException('Invalid formula: not enough operands for operator ' + token.operator);
				}
				
				Boolean rightOperand = stack.remove(stack.size() - 1);
				Boolean leftOperand = stack.remove(stack.size() - 1);
				
				if (token.operator == 'AND') {
					stack.add(leftOperand && rightOperand);
				} else if (token.operator == 'OR') {
					stack.add(leftOperand || rightOperand);
				} else {
					throw new FormulaEvaluationException('Unsupported logical operator: ' + token.operator);
				}
			}
		}
		
		if (stack.size() != 1) {
			throw new FormulaEvaluationException('Invalid formula: evaluation did not result in a single value');
		}
		
		return stack[0];
	}

	// ============================================
	// Equation Evaluation Methods
	// ============================================
	/**
	 * Evaluates a single equation against record data
	 * @param equation Formula equation to evaluate
	 * @param recordsByTag Map of tag to SObject record
	 * @return Boolean result of the equation evaluation
	 */
	@TestVisible
	private Boolean evaluateEquation(FormulaDomain.Equation equation, Map<String, SObject> recordsByTag) {
		Object lhsValue = getEquationSideValue(equation.lhs, recordsByTag);
		Object rhsValue = getEquationSideValue(equation.rhs, recordsByTag);
		Id recordId = recordsByTag.get(equation.lhs.equationKey).Id;
		Schema.DisplayType fieldType = getFieldType(recordId, equation.lhs.fieldName);
		
		return evaluateComparison(lhsValue, rhsValue, equation.operator, fieldType);
	}

	/**
	 * Retrieves value from an equation side
	 * @param side EquationSide to evaluate
	 * @param recordsByTag Map of tag to SObject record
	 * @return Object value of the equation side
	 */
	private Object getEquationSideValue(FormulaDomain.EquationSide side, Map<String, SObject> recordsByTag) {
		if (side.sideType == FormulaDomain.EquationType.VALUE) {
			return side.value;
		} else if (side.sideType == FormulaDomain.EquationType.USER) {
			throw new FormulaEvaluationException('Running user field evaluation not yet supported');
		} else if (side.sideType == FormulaDomain.EquationType.RECORD) {
			String key = side.equationKey;
			if (!recordsByTag.containsKey(key)) {
				throw new FormulaEvaluationException('Record with tag ' + key + ' not found in evaluation data');
			}
			
			SObject record = recordsByTag.get(key);
			if (record == null) {
				return null;
			}
			
			try {
				return DeveloperUtils.getFieldFromFieldName(record, side.fieldName);
			} catch (Exception e) {
				throw new FormulaEvaluationException('Field ' + side.fieldName + ' not found on record with tag ' + key);
			}
		}
		
		return null;
	}

	// ============================================
	// Comparison Methods
	// ============================================
	@TestVisible
	private Boolean evaluateComparison(Object lhs, Object rhs, String operator, Schema.DisplayType fieldType) {
		if (lhs == null || rhs == null) {
			return evaluateNullComparison(lhs, rhs, operator);
		}

		switch on fieldType {
			when BOOLEAN {
				return evaluateBooleanComparison((Boolean)lhs, Boolean.valueOf(String.valueOf(rhs)), operator);
			}
			when DATE {
				return evaluateDateComparison(Date.valueOf(lhs), Date.valueOf(rhs), operator);
			}
			when DATETIME {
				return evaluateDateTimeComparison(DateTime.valueOf(lhs), DateTime.valueOf(rhs), operator);
			}
			when CURRENCY, DOUBLE, INTEGER, PERCENT {
				return evaluateNumberComparison((Decimal)lhs, Decimal.valueOf(String.valueOf(rhs)), operator);
			}
			when else {
				return evaluateStringComparison(String.valueOf(lhs), String.valueOf(rhs), operator);
			}
		}
	}

	@TestVisible
	private Boolean evaluateNullComparison(Object lhs, Object rhs, String operator) {
		if (operator == 'EQUAL') {
			return lhs == rhs; // null == null is true
		} else if (operator == 'NE') {
			return lhs != rhs; // null != non-null is true
		} else {
			return false; // null < 5, null > 5, etc. are all false
		}
	}

	@TestVisible
	private Boolean evaluateBooleanComparison(Boolean lhs, Boolean rhs, String operator) {
		if (operator == 'EQUAL') {
			return lhs == rhs;
		} else if (operator == 'NE') {
			return lhs != rhs;
		} else {
			throw new FormulaEvaluationException('Cannot compare boolean values with operator: ' + operator);
		}
	}

	@TestVisible
	private Boolean evaluateDateComparison(Date lhs, Date rhs, String operator) {
		switch on operator {
			when 'EQUAL' {
				return lhs == rhs;
			}
			when 'NE' {
				return lhs != rhs;
			}
			when 'LT' {
				return lhs < rhs;
			}
			when 'GT' {
				return lhs > rhs;
			}
			when 'LE' {
				return lhs <= rhs;
			}
			when 'GE' {
				return lhs >= rhs;
			}
			when else {
				throw new FormulaEvaluationException('Unsupported operator for date comparison: ' + operator);
			}
		}
	}

	@TestVisible
	private Boolean evaluateDateTimeComparison(DateTime lhs, DateTime rhs, String operator) {
		switch on operator {
			when 'EQUAL' {
				return lhs == rhs;
			}
			when 'NE' {
				return lhs != rhs;
			}
			when 'LT' {
				return lhs < rhs;
			}
			when 'GT' {
				return lhs > rhs;
			}
			when 'LE' {
				return lhs <= rhs;
			}
			when 'GE' {
				return lhs >= rhs;
			}
			when else {
				throw new FormulaEvaluationException('Unsupported operator for datetime comparison: ' + operator);
			}
		}
	}

	@TestVisible
	private Boolean evaluateNumberComparison(Decimal lhs, Decimal rhs, String operator) {
		switch on operator {
			when 'EQUAL' {
				return lhs == rhs;
			}
			when 'NE' {
				return lhs != rhs;
			}
			when 'LT' {
				return lhs < rhs;
			}
			when 'GT' {
				return lhs > rhs;
			}
			when 'LE' {
				return lhs <= rhs;
			}
			when 'GE' {
				return lhs >= rhs;
			}
			when else {
				throw new FormulaEvaluationException('Unsupported operator for number comparison: ' + operator);
			}
		}
	}

	@TestVisible
	private Boolean evaluateStringComparison(String lhs, String rhs, String operator) {
		switch on operator {
			when 'CONTAINS' {
				return lhs.contains(rhs);
			}
			when 'EQUAL' {
				return lhs.equals(rhs);
			}
			when 'NE' {
				return !lhs.equals(rhs);
			}
			when 'LT' {
				return lhs < rhs;
			}
			when 'GT' {
				return lhs > rhs;
			}
			when 'LE' {
				return lhs <= rhs;
			}
			when 'GE' {
				return lhs >= rhs;
			}
			when else {
				throw new FormulaEvaluationException('Unsupported operator for string comparison: ' + operator);
			}
		}
	}

	// ============================================
	// Schema Methods
	// ============================================
	private static Map<String, Schema.DisplayType> getFieldTypesForObject(String objectName) {
		if (fieldTypesByObject == null) {
			fieldTypesByObject = new Map<String, Map<String, Schema.DisplayType>>();
		}
		
		if (!fieldTypesByObject.containsKey(objectName)) {
			Map<String, Schema.DisplayType> fieldTypes = new Map<String, Schema.DisplayType>();
			Map<String, Schema.SObjectField> fields = SchemaUtils.getGlobalDescribe().get(objectName).getDescribe().fields.getMap();
			for (String fieldName : fields.keySet()) {
				fieldTypes.put(fieldName.toLowerCase(), fields.get(fieldName).getDescribe().getType());
			}
			fieldTypesByObject.put(objectName, fieldTypes);
		}
		
		return fieldTypesByObject.get(objectName);
	}

	@TestVisible
	private Schema.DisplayType getFieldType(Id recordId, String baseFieldName) {
		String baseObjectName = SchemaUtils.getObjectNameFromRecordId(recordId);
		String objectName = SchemaUtils.getNameOfObjectFieldDirectlyOn(baseObjectName, baseFieldName);
		String fieldName = baseFieldName.split('\\.').get(baseFieldName.split('\\.').size() - 1);
		Schema.DisplayType fieldType = getFieldTypesForObject(objectName).get(fieldName.toLowerCase());
		
		if (fieldType == null) {
			throw new FormulaEvaluationException('Field ' + fieldName + ' not found on object ' + objectName);
		}
		
		return fieldType;
	}
}