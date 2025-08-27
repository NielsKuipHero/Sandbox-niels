public with sharing class SelectorUtils {
    public SelectorUtils() {

    }

    public class DMLTracker {
        public Decimal recordsUpdated = 0;
        public Decimal recordsInserted = 0;
        public Decimal recordsDeleted = 0;
    }
}