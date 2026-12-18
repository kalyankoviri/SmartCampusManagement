/**
 * @description Custom exception hierarchy for Smart Campus Management.
 *              Provides typed exceptions for security, validation, and integration errors.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public virtual class CampusException extends Exception {

    /**
     * @description Exception thrown when CRUD, FLS, or sharing security checks fail.
     */
    public class SecurityException extends CampusException {
    }

    /**
     * @description Exception thrown when domain or input validation rules fail.
     */
    public class ValidationException extends CampusException {
    }

    /**
     * @description Exception thrown when external or internal integration operations fail.
     */
    public class IntegrationException extends CampusException {
    }
}
