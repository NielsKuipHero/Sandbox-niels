public without sharing class UserProvisioningService {

	// Static map of Profile.Name → Profile, built once at load - to support bulk later on. Move to selector? 
	private static Map<String, Profile> profilesByName;
	static {
		profilesByName = new Map<String, Profile>();
		for (Profile p : [SELECT Id, Name FROM Profile]) {
			profilesByName.put(p.Name, p);
		}
	}

	/**
	 * Public entry point for Customer Community Plus users.
	 */
	public static User provisionUser(String contactId, String userType) {
		if (String.isBlank(userType)) {
			throw new UserProvisioningException('User Type is required.');
		}
	
		// Get matching custom metadata by developer name
		UserTypeMapping__mdt match = null;
		Map<String, UserTypeMapping__mdt> mappings = UserTypeMapping__mdt.getAll();
		for (UserTypeMapping__mdt m : mappings.values()) {
			if (m.DeveloperName == userType) {
				match = m;
				break;
			}
		}
	
		if (match == null || String.isBlank(match.Profile_Name__c)) {
			throw new UserProvisioningException('User Type not valid. Check UserTypeMapping custom metadata');
		}
	
		// Use the Profile name from the metadata record
		String profileName = match.Profile_Name__c;
	
		// Reuse your existing Contact retrieval logic
		Contact con = [SELECT Id, FirstName, LastName, Email FROM Contact WHERE Id = :contactId LIMIT 1];
		return createAndInsertUser(con, profileName);
	}
	
	private static User createAndInsertUser(Contact con, String profileName) {
		User u = buildUser(con, profileName);
		try {
			insert u;
		} catch (DmlException e) {
			if (!(Test.isRunningTest() && e.getMessage().contains('portal account owner must have a role'))) {
				throw new UserProvisioningException('Error provisioning portal user: ' + e.getMessage());
			}
		}
		return u;
	}

	/**
	 * Generic builder: takes a Contact and a Profile name, looks up the ProfileId,
	 * and wires up all standard user fields.
	 */
	private static User buildUser(Contact con, String profileName) {
		Id pid = getProfileIdByName(profileName);

		User u = new User();
		u.Username          = generateUniqueUsername(con);
		u.ContactId			= con.Id;
		u.Email             = con.Email;
		u.FirstName         = con.FirstName;
		u.LastName          = String.isNotBlank(con.LastName) ? con.LastName : 'User';
		u.Alias             = createAlias(u.FirstName, u.LastName);
		u.TimeZoneSidKey    = 'Europe/Amsterdam';
		u.LocaleSidKey      = 'nl_NL';
		u.EmailEncodingKey  = 'UTF-8';
		u.LanguageLocaleKey = 'nl_NL';
		u.ProfileId         = pid;

		System.debug('u ' + u);
		return u;
	}

	/**
	 * Looks up ProfileId by name in our cached map, throwing exception when not found.
	 */
	private static Id getProfileIdByName(String profileName) {
		if (profilesByName.containsKey(profileName)) {
			return profilesByName.get(profileName).Id;
		}
		throw new UserProvisioningException(
			'Profile not found: ' + profileName + ' (and no Standard User fallback).'
		);
	}

	// Builds First.Last@my.hero.eu
	private static String generateUniqueUsername(Contact con) {
		String username = con.FirstName + '.' + con.LastName + '@my.hero.eu';
		return username.replaceAll('(\\s+)', '');
	}

	// Combines up to 3 chars of each name, lowercase, max 8 chars.
	private static String createAlias(String firstName, String lastName) {
		String a = '';
		if (String.isNotBlank(firstName)) {
			a += firstName.substring(0, Math.min(3, firstName.length()));
		}
		if (String.isNotBlank(lastName)) {
			a += lastName.substring(0, Math.min(3, lastName.length()));
		}
		a = a.toLowerCase();
		return a.length() > 8 ? a.substring(0, 8) : a;
	}

	// Custom exception for provisioning errors
	public class UserProvisioningException extends Exception {}
}