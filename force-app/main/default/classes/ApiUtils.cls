global with sharing class ApiUtils {
    public class ApiUtilsException extends Exception {}
    global enum ContentType {
        JSON,
        PDF
    }

    public static String getContentTypeName(ContentType contentType) {
        switch on contentType {
            when JSON {
                return 'application/json';
            }
            when PDF {
                return 'application/pdf';
            }
            when else {
                throw new ApiUtilsException('Invalid content type provided ' + String.valueOf(contentType));
            }
        }
    }

    global enum CacheControl {
        PUB,
        PRIV
    }

    public static String getCacheControlName(CacheControl cacheControl) {
        switch on cacheControl {
            when PUB {
                return 'public';
            }
            when PRIV {
                return 'private';
            }
            when else {
                throw new ApiUtilsException('Invalid cache control provided ' + String.valueOf(cacheControl));
            }
        }
    }
}