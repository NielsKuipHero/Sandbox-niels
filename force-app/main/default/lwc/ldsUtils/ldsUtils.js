/**
 * Reduces one or more LDS errors into a single string of error messages.
 * @param {FetchResponse|FetchResponse[]} errors
 * @return {String} Error messages
 */
export function reduceErrorMessage(err) {
    let errors = reduceErrors(err);
    let errMsg = '';
    if(errors) {
        errors.forEach(function(er) {
            errMsg += er;
        });
    }
    return errMsg;
  }
  /**
  * Reduces one or more LDS errors into a string[] of error messages.
  * @param {FetchResponse|FetchResponse[]} errors
  * @return {String[]} Error messages
  */
  export function reduceErrors(errors) {
    if (!Array.isArray(errors)) {
        errors = [errors];
    }
  
    return (
        errors
            // Remove null/undefined items
            .filter(error => !!error)
            // Extract an error message
            .map(error => {
                // UI API read errors
                if(error.body
                          && error.body.output
                          && error.body.output.fieldErrors
                          && Object.keys(error.body.output.fieldErrors).length > 0) {
                    return Object.values(error.body.output.fieldErrors)
                                 .flatMap(arr => arr.map(obj => obj.message))
                                 .join(', ');
                }
                else if(error.body 
                         && error.body.output 
                         && error.body.output.errors
                         && Array.isArray(error.body.output.errors)) {
                    return error.body.output.errors.map(e => e.message);
                }
                // UI API DML, Apex and network errors
                else if (error.body && typeof error.body.message === 'string') {
                    return error.body.message;
                } else if (Array.isArray(error.body)) {
                  return error.body.map(e => e.message);
                }
                // JS errors
                else if (typeof error.message === 'string') {
                    return error.message;
                }
                // Unknown error shape so try HTTP status text
                return error.statusText;
            })
            // Flatten
            .reduce((prev, curr) => prev.concat(curr), [])
            // Remove empty strings
            .filter(message => !!message)
    );
  }
/**
 * Used to format string in form of {0} to be replaced by values mentioned in params
 */
export function formatString(label, params) {
    return label.replace(/{(\d+)}/g, (match, index) => {
      return typeof params[index] !== 'undefined' ? params[index] : match;
    });
}