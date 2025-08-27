export function evaluateVisibilityRule(tokens, recordData) {
    if (!tokens?.length) return true;
    
    let stack = [];
    
    for (let token of tokens) {
        if (token.type === 'LOGIC') {
            const result = evaluateLogicToken(token, recordData);
            stack.push(result);
        } 
        else if (token.type === 'OPERATOR') {
            const result = evaluateOperatorToken(token, stack);
            stack.push(result);
        }
        else {
            console.error('Unknown token type:', token.type);
            return false;
        }
    }

    return stack.length === 1 ? stack[0] : false;
}

// New helper methods to break down complex logic
function evaluateLogicToken(token, recordData) {
    const { eq } = token;
    if (!eq) {
        return false;
    }

    const fieldData = recordData[eq.lhs.fieldName];

    let leftValue;
    if (!fieldData) {
        leftValue = null;
    }
    else {
        leftValue = fieldData.value;
    }

    const rightValue = (eq.rhs.value == '\'\'') ? '' : eq.rhs.value;
    
    const leftNum = Number(leftValue);
    const rightNum = Number(rightValue);
    const useNumericComparison = !isNaN(leftNum) && !isNaN(rightNum);

    return compareValues(leftValue, rightValue, eq.operator, useNumericComparison);
}

function compareValues(leftValue, rightValue, operator, useNumericComparison) {
    const leftNum = Number(leftValue);
    const rightNum = Number(rightValue);

    switch (operator) {
        case 'EQUAL':
            return typeof leftValue === 'boolean' 
                ? leftValue === (rightValue.toLowerCase() === 'true')
                : useNumericComparison 
                    ? leftNum === rightNum 
                    : String(leftValue).toLowerCase() === rightValue.toLowerCase();
        case 'NE':
            return typeof leftValue === 'boolean'
                ? leftValue !== (rightValue.toLowerCase() === 'true')
                : useNumericComparison
                    ? leftNum !== rightNum
                    : String(leftValue).toLowerCase() !== rightValue.toLowerCase();
        case 'LT':
            return useNumericComparison ? leftNum < rightNum : String(leftValue).toLowerCase() < rightValue.toLowerCase();
        case 'GT':
            return useNumericComparison ? leftNum > rightNum : String(leftValue).toLowerCase() > rightValue.toLowerCase();
        case 'LE':
            return useNumericComparison ? leftNum <= rightNum : String(leftValue).toLowerCase() <= rightValue.toLowerCase();
        case 'GE':
            return useNumericComparison ? leftNum >= rightNum : String(leftValue).toLowerCase() >= rightValue.toLowerCase();
        default:
            console.error('Unknown operator:', operator);
            return false;
    }
}

function evaluateOperatorToken(token, stack) {
    const right = stack.pop();
    const left = stack.pop();
    
    switch (token.value.toUpperCase()) {
        case 'AND':
            return left && right;
        case 'OR':
            return left || right;
        default:
            return false;
    }
}