public class CaseEmailParser {
    
    /**
     * Invocable method that extracts P-0000 pattern from a string using regex
     * @param inputString The string to search for the P- pattern
     * @return The found P- pattern or null if not found
     */
    @InvocableMethod(label='Extract P- Pattern' 
                     description='Extracts P-0000 pattern from a string using regex')
    public static List<String> extractPPattern(List<String> inputStrings) {
        List<String> results = new List<String>();
        
        for (String inputString : inputStrings) {
            if (String.isBlank(inputString)) {
                results.add(null);
                continue;
            }
            
            // Regex pattern to match P- followed by 4 or more digits
            // P-\d{4,} matches P- followed by 4 or more digits
            Pattern p = Pattern.compile('P-\\d{4,}');
            Matcher m = p.matcher(inputString);
            
            if (m.find()) {
                results.add(m.group());
            } else {
                results.add(null);
            }
        }
        
        return results;
    }
}