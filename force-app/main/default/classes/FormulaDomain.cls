global with sharing class FormulaDomain {
	global class FormulaException extends Exception{}
	
	// Core enums for formula domain
	global enum TokenType {
		OPERATOR,
		LOGIC
	}

	global enum EquationType {
		RECORD,
		USER,
		VALUE
	}

	global enum LogicType {
		FUNCTION,
		LOGIC
	}

	global enum Operator {
		EQUAL,
		NE,
		LT,
		GT,
		LE,
		GE,
		CONTAINS,
		LOGIC_AND,
		LOGIC_OR
	}
	
	global class EquationSide {
		@AuraEnabled public EquationType sideType;
		@AuraEnabled public String equationKey;
		@AuraEnabled public String fieldName;
		@AuraEnabled public String value;
		
		global EquationSide() {}
	}
	
	global class Equation {
		@AuraEnabled public LogicType type;
		@AuraEnabled public String operator;
		@AuraEnabled public EquationSide lhs;
		@AuraEnabled public EquationSide rhs;
		
		global Equation() {}
	}
	
	global class FormulaDefinition {
		@AuraEnabled public List<Equation> equations;
		@AuraEnabled public List<String> operators;
		
		global FormulaDefinition() {
			this.equations = new List<Equation>();
			this.operators = new List<String>();
		}
	}
	
}