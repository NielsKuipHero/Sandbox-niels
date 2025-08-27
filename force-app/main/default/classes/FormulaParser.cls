public with sharing class FormulaParser {
    private List<ParsingToken> outputTokens;
    private Map<String, Set<String>> fieldNamesByTag;
    
    public class FormulaParsingException extends Exception{}
    
    // Operators mapping
    private static Map<String, String> operatorMap = new Map<String, String>{
        '==' => 'EQUAL', 
        '!=' => 'NE',
        '<' => 'LT',
        '>' => 'GT',
        '<=' => 'LE',
        '>=' => 'GE',
        'CONTAINS' => 'CONTAINS'
    };

    public class ParsingToken {
        @AuraEnabled
        public FormulaDomain.TokenType type;
        @AuraEnabled
        public String value;
        @AuraEnabled
        public FormulaDomain.Equation eq;

        public ParsingToken(String value, FormulaDomain.TokenType t) {
            this.value = value;
            this.type = t;

            if (this.type == FormulaDomain.TokenType.LOGIC) {
                this.eq = FormulaParser.parseEquation(value);
            }
        }

        public ParsingToken(Criterium criterium, FormulaDomain.TokenType t) {
            this.value = criterium.lhs + criterium.operator + criterium.rhs;
            this.type = FormulaDomain.TokenType.LOGIC;
            this.eq = FormulaParser.parseEquation(criterium);
        }
    }

    public class Criterium {
        @AuraEnabled
        public String lhs; // Ex: {!Record.Name}
        @AuraEnabled
        public String rhs; // Ex: "John Doe"
        @AuraEnabled
        public String operator; // Ex: EQUAL
    
        public Criterium(String lhs, String rhs, String operator) {
            this.lhs = lhs;
            this.rhs = rhs;
            this.operator = operator;
        }
    }

    public class Logic {
        public String formula; // Ex: (1 AND 2) OR (3 AND 4)
        public List<Criterium> criteria;

        public Logic(String formula) {
            this.formula = formula.replace(' ', '');
            this.criteria = new List<Criterium>();
        }

        public Logic(String formula, List<Criterium> criteria) {
            this.formula = formula.replace(' ', '');
            this.criteria = criteria;
        }
    }
    
    // Main constructor for string formulas
    public FormulaParser(String formula) {
        formula = DeveloperUtils.removeWhiteSpaceUnless(formula, '"');
        List<String> tokens = this.tokenize(formula);
        this.toRPN(tokens);
        setFieldNames();
    }
    
    // Constructor for Logic objects with criteria
    public FormulaParser(Logic logic) {
        List<String> tokens = this.tokenize(logic.formula);
        this.toRPN(tokens);
        List<ParsingToken> newOutputTokens = new List<ParsingToken>();
        for (ParsingToken token: this.outputTokens) {
            if (token.type == FormulaDomain.TokenType.LOGIC) {
                Integer index = Integer.valueOf(token.value);
                ParsingToken newToken = new ParsingToken(logic.criteria[index - 1], FormulaDomain.TokenType.LOGIC);
                newOutputTokens.add(newToken);
            }
            else {
                newOutputTokens.add(token);
            }
        }
        this.outputTokens = newOutputTokens;
        setFieldNames();
    }
    
    // Core parsing methods moved from Formula class
    private static FormulaDomain.Equation parseEquation(String equationString) {
        FormulaDomain.Equation equation = new FormulaDomain.Equation();
        equation.type = FormulaDomain.LogicType.LOGIC;
        
        Pattern p = Pattern.compile('\\"[^\\"]*"|(==)|(!=)|(<=)|(>=)|(<)|(>)|(CONTAINS)');
        Matcher m = p.matcher(equationString);

        if (m.find()) {
            String operatorString = equationString.substring(m.start(), m.end());
            equation.operator = operatorMap.get(operatorString);
            String lhs = equationString.substring(0, m.start());
            String rhs = equationString.substring(m.end(), equationString.length());

            equation.lhs = parseEquationSide(lhs);
            equation.rhs = parseEquationSide(rhs);
        }
        
        return equation;
    }
    
    private static FormulaDomain.Equation parseEquation(Criterium criterium) {
        FormulaDomain.Equation equation = new FormulaDomain.Equation();
        equation.type = FormulaDomain.LogicType.LOGIC;
        equation.operator = criterium.operator;
        equation.lhs = parseEquationSide(criterium.lhs);
        equation.rhs = parseEquationSide(criterium.rhs);
        return equation;
    }
    
    private static FormulaDomain.EquationSide parseEquationSide(String equationString) {
        FormulaDomain.EquationSide side = new FormulaDomain.EquationSide();
        
        Pattern p = Pattern.compile('\\{\\!(.*?)\\}');
        Matcher m = p.matcher(equationString);

        if (m.find()) {
            String matchResult = m.group(1);
            String identifier = getIdentifier(matchResult);
            
            if (identifier.equalsIgnoreCase('runninguser')) {
                side.sideType = FormulaDomain.EquationType.USER;
                side.fieldName = getFieldName(matchResult);
            }
            else {
                side.sideType = FormulaDomain.EquationType.RECORD;
                side.equationKey = identifier.toLowerCase();
                side.fieldName = getFieldName(matchResult);
            }
        }
        else {
            side.sideType = FormulaDomain.EquationType.VALUE;
            if (equationString.startsWith('"')) {
                side.value = equationString.substring(1, equationString.length() - 1);
            }
            else if (equationString.toLowerCase() == 'null') {
                side.value = null;
            }
            else {
                side.value = equationString;
            }
        }
        
        return side;
    }
    
    // Public getters
    public List<ParsingToken> getTokens() {
        return this.outputTokens;
    }

    public Map<String, Set<String>> getFieldNamesByTag() {
        return this.fieldNamesByTag;
    }

    public Set<String> getFieldNames(String tag) {
        return fieldNamesByTag.get(tag);
    }

    public Set<String> getTags() {
        return fieldNamesByTag.keySet();
    }

    @TestVisible // Purely for testing purposes
    public FormulaDomain.Equation getFirstEquation() {
        return this.outputTokens[0].eq;
    }
    
    // Tokenizer implementation
    @TestVisible
    private List<String> tokenize(String input) {
        List<String> tokens = new List<String>();
        String currentToken = '';
        Boolean inQuotes = false;
        
        for (Integer i = 0; i < input.length(); i++) {
            String currentChar = input.substring(i, i + 1);
            
            if (currentChar.equals('"')) {
                inQuotes = !inQuotes;
                currentToken += currentChar;
                continue;
            }
            
            if (inQuotes) {
                currentToken += currentChar;
                continue;
            }
            
            if (!inQuotes) {
                if (currentChar.equals('(') || currentChar.equals(')')) {
                    if (String.isNotBlank(currentToken)) {
                        tokens.add(currentToken.trim());
                    }
                    tokens.add(currentChar);
                    currentToken = '';
                    continue;
                }
                
                if (i + 2 < input.length() && input.substring(i, i + 3).equals('AND')) {
                    if (String.isNotBlank(currentToken)) {
                        tokens.add(currentToken.trim());
                    }
                    tokens.add('AND');
                    currentToken = '';
                    i += 2;
                    continue;
                }
                
                if (i + 1 < input.length() && input.substring(i, i + 2).equals('OR')) {
                    if (String.isNotBlank(currentToken)) {
                        tokens.add(currentToken.trim());
                    }
                    tokens.add('OR');
                    currentToken = '';
                    i += 1;
                    continue;
                }
            }
            
            currentToken += currentChar;
        }
        
        if (String.isNotBlank(currentToken)) {
            tokens.add(currentToken.trim());
        }
        
        if (tokens.isEmpty()) {
            throw new FormulaParsingException('No valid tokens found in input: ' + input);
        }

        return tokens;
    }

    // Converting to Reverse Polish Notation
    private void toRPN(List<String> parsingTokens) {
        this.outputTokens = new List<ParsingToken>();
        Stack operatorStack = new Stack();

        while (parsingTokens.size() != 0) { 
            String token = parsingTokens.remove(0);

            if (isOperator(token)) {
                handleOperator(token, operatorStack);
            }
            else if (token.equals('(')) {
                operatorStack.push(token);
            }
            else if (token.equals(')')) {
                handleClosingParenthesis(operatorStack);
            }
            else { // has to be logic
                outputTokens.add(new ParsingToken(token, FormulaDomain.TokenType.LOGIC));
            }
        }

        // Process remaining operators
        while (!operatorStack.isEmpty()) {
            String operator = (String)operatorStack.peek();
            if (operator == '(') {
                throw new FormulaParsingException('Mismatched parentheses in logic');
            }
            outputTokens.add(new ParsingToken((String)operatorStack.pop(), FormulaDomain.TokenType.OPERATOR));
        }
    }

    private Boolean isOperator(String token) {
        return token == 'AND' || token == 'OR';
    }
    
    private void handleOperator(String operator, Stack operatorStack) {
        while (!operatorStack.isEmpty() && (String)operatorStack.peek() != '(') {
            outputTokens.add(new ParsingToken((String)operatorStack.pop(), FormulaDomain.TokenType.OPERATOR));
        }
        operatorStack.push(operator);
    }
    
    private void handleClosingParenthesis(Stack operatorStack) {
        if (operatorStack.isEmpty()) {
            throw new FormulaParsingException('Mismatched parentheses in logic');
        }
    
        while (!operatorStack.isEmpty() && (String)operatorStack.peek() != '(') {
            outputTokens.add(new ParsingToken((String)operatorStack.pop(), FormulaDomain.TokenType.OPERATOR));
            if (operatorStack.isEmpty()) {
                throw new FormulaParsingException('Mismatched parentheses in logic');
            }
        }
    
        if (operatorStack.isEmpty() || (String)operatorStack.peek() != '(') {
            throw new FormulaParsingException('Mismatched parentheses in logic');
        }
        operatorStack.pop(); // Remove the '('
    }

    // Utility methods
    private static String getIdentifier(String matchResult) {
        return matchResult.substringBefore('.');
    }

    private static String getFieldName(String matchResult) {
        return matchResult.substringAfter('.');
    }

    // Extract all field names used in the formula
    private void setFieldNames() {
        this.fieldNamesByTag = new Map<String, Set<String>>();
        for (ParsingToken token: this.outputTokens) {
            if (token.type == FormulaDomain.TokenType.LOGIC) {
                getFieldNamesEquationSide(token.eq.lhs);
                getFieldNamesEquationSide(token.eq.rhs);
            }
        }
    }

    private void getFieldNamesEquationSide(FormulaDomain.EquationSide eqSide) {
        if (eqSide.sideType == FormulaDomain.EquationType.RECORD) {
            String key = eqSide.equationKey;
            if (!this.fieldNamesByTag.containsKey(key)) {
                this.fieldNamesByTag.put(key, new Set<String>());
            }
            this.fieldNamesByTag.get(key).add(eqSide.fieldName);
        }
    }
}