global with sharing class Formula {
    global class FormulaParsingException extends Exception{}
    global static List<String> functionNames = new List<String>{
        'CANAPPROVE',
        'HASROLE',
        'CONTAINS'
    };

    global enum TokenType {
        OPERATOR,
        LOGIC
    }

    global enum EquationType {
        RECORD,
        USER,
        VALUE
    }

    private static Map<String, String> operators = new Map<String, String>{
        '==' => 'EQUAL', 
        '!=' => 'NE',
        '<' => 'LT',
        '>' => 'GT',
        '<=' => 'LE',
        '>=' => 'GE'
    };

    public class EquationSide {
        public Formula.EquationType sideType;
        public String equationKey;
        public String fieldName;
        public String value;

        // TODO: update for UIFormula?
        // Example input: {!Record.Name}

        @TestVisible
        EquationSide(String equationString) {
            System.debug('equationString: ' + equationString);
            Pattern p = Pattern.compile('\\{\\!(.*?)\\}');
            Matcher m = p.matcher(equationString);

            if (m.find()) {
                String matchResult = m.group(1).toLowercase();
                System.debug('matchResult: ' + matchResult);
                String identifier = getIdentifier(matchResult);
                System.debug('identifier: ' + identifier);
                if (identifier.equals('user')) {
                    this.sideType = Formula.EquationType.USER;
                    this.fieldName = getFieldName(matchResult);
                }
                else {
                    this.sideType = Formula.EquationType.RECORD;
                    this.equationKey = identifier;//equationString.substring(m.start(1), m.end(1));
                    //result = equationString.substring(m.end(1) + 2, equationString.length());
                    this.fieldName = getFieldName(matchResult);
                    System.debug('this.fieldName: ' + this.fieldName);
                }
            }
            else {
                this.sideType = Formula.EquationType.VALUE;
                if (equationString.startsWith('"')) {
                    this.value = equationString.substring(1, equationString.length() - 1);
                }
                else {
                    this.value = equationString;                    
                }
            }
        }

        private String getIdentifier(String matchResult) {
            String identifier = matchResult.substringBefore('.');
            return identifier;
        }
    
        private String getFieldName(String matchResult) {
            String fieldName = matchResult.substringAfter('.');
            return fieldName;
        }
    }

    global enum LogicType {
        FUNCTION,
        LOGIC
    }
    
    public class Equation {
        public LogicType type;
        public String operator;
        public EquationSide lhs;
        public EquationSide rhs;

        // For custom formula which needs to be parsed
        // Example input: {!Record.Name}=="John Doe"
        public Equation(String equationString) {
            parseEquation(equationString);
        }

        public Equation(FormulaParser.Criterium criterium) {
            this.type = LogicType.LOGIC;
            this.operator = criterium.operator;
            this.lhs = new EquationSide(criterium.lhs);
            this.rhs = new EquationSide(criterium.rhs);
        }

        private Boolean isFunction(String equationString) {
            for (String functionName: functionNames) {
                if (equationString.startsWith(functionName)) {
                    return true;
                }
            }

            return false;
        }

        @TestVisible
        private void parseFunction(String equationString) {
            throw new FormulaParsingException('Function parsing not yet implemented');
            
            // Pattern p = Pattern.compile('([A-Z]+)\\((.*?)\\)');
            // Matcher m = p.matcher(equationString);

            // if (m.find()) {
            //     String functionName = m.group(1);
            //     String parameters = m.group(2);
                
            //     this.operator = functionName;
            //     // Parse parameters into lhs/rhs if needed
            //     if (parameters.contains(',')) {
            //         String[] params = parameters.split(',');
            //         this.lhs = new EquationSide(params[0].trim());
            //         this.rhs = new EquationSide(params[1].trim());
            //     } else {
            //         this.lhs = new EquationSide(parameters.trim());
            //         this.rhs = null;
            //     }
            // }
        }

        private void parseLogic(String equationString) {
            Pattern p = Pattern.compile('\\"[^\\"]*"|(==)|(!=)|(<=)|(>=)|(<)|(>)');
            Matcher m = p.matcher(equationString);

            if (m.find()) {
                this.operator = operators.get(equationString.substring(m.start(), m.end()));
                String lhs = equationString.substring(0, m.start());
                String rhs = equationString.substring(m.end(), equationString.length());

                this.lhs = new EquationSide(lhs);
                this.rhs = new EquationSide(rhs);
            }
        }

        private void parseEquation(String equationString) {
            if (isFunction(equationString)) {
                throw new FormulaParsingException('Function parsing not yet implemented');
                // this.type = LogicType.FUNCTION;
                // parseFunction(equationString);
            }
            else {
                this.type = LogicType.LOGIC;
                parseLogic(equationString);
            }
        }
    }
}