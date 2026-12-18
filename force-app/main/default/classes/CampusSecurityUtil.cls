/**
 * @description Security utility enforcing CRUD and Field-Level Security (FLS) across
 *              Smart Campus Management operations using Describe checks and Security.stripInaccessible.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public with sharing class CampusSecurityUtil {

    /**
     * @description Object-level CRUD operations supported for access checks.
     */
    public enum AccessType {
        READABLE,
        CREATABLE,
        UPDATABLE,
        DELETABLE
    }

    /**
     * @description Verifies that the current user has the requested object-level CRUD permission.
     *              Throws CampusException.SecurityException when access is denied.
     * @param sObjectType Target SObjectType token.
     * @param accessType CRUD operation to verify.
     */
    public static void checkObjectAccess(Schema.SObjectType sObjectType, AccessType operation) {
        if (sObjectType == null || operation == null) {
            throw new CampusException.SecurityException('SObjectType and AccessType are required for security checks.');
        }

        Schema.DescribeSObjectResult describe = sObjectType.getDescribe(SObjectDescribeOptions.DEFERRED);
        Boolean hasAccess = false;
        if (operation == CampusSecurityUtil.AccessType.READABLE) {
            hasAccess = describe.isAccessible();
        } else if (operation == CampusSecurityUtil.AccessType.CREATABLE) {
            hasAccess = describe.isCreateable();
        } else if (operation == CampusSecurityUtil.AccessType.UPDATABLE) {
            hasAccess = describe.isUpdateable();
        } else if (operation == CampusSecurityUtil.AccessType.DELETABLE) {
            hasAccess = describe.isDeletable();
        }

        if (!hasAccess) {
            throw new CampusException.SecurityException(
                'Insufficient ' + operation.name() + ' permissions on ' + describe.getName() + '.'
            );
        }
    }

    /**
     * @description Strips inaccessible fields from a list of SObjects using Security.stripInaccessible.
     * @param accessType System.AccessType (READABLE, CREATABLE, UPDATABLE, UPSERTABLE).
     * @param records List of SObject records to sanitize.
     * @return Sanitized list of SObjects with inaccessible fields removed.
     */
    public static List<SObject> stripInaccessibleRecords(System.AccessType accessType, List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return new List<SObject>();
        }
        if (accessType == null) {
            throw new CampusException.SecurityException('System.AccessType is required for stripInaccessibleRecords.');
        }
        SObjectAccessDecision decision = Security.stripInaccessible(accessType, records);
        return decision.getRecords();
    }

    /**
     * @description Enforces READABLE CRUD access on an SObjectType.
     * @param sObjectType Target SObjectType token.
     */
    public static void enforceReadable(Schema.SObjectType sObjectType) {
        checkObjectAccess(sObjectType, AccessType.READABLE);
    }

    /**
     * @description Enforces CREATABLE CRUD access on an SObjectType.
     * @param sObjectType Target SObjectType token.
     */
    public static void enforceCreatable(Schema.SObjectType sObjectType) {
        checkObjectAccess(sObjectType, AccessType.CREATABLE);
    }

    /**
     * @description Enforces UPDATABLE CRUD access on an SObjectType.
     * @param sObjectType Target SObjectType token.
     */
    public static void enforceUpdatable(Schema.SObjectType sObjectType) {
        checkObjectAccess(sObjectType, AccessType.UPDATABLE);
    }

    /**
     * @description Enforces DELETABLE CRUD access on an SObjectType.
     * @param sObjectType Target SObjectType token.
     */
    public static void enforceDeletable(Schema.SObjectType sObjectType) {
        checkObjectAccess(sObjectType, AccessType.DELETABLE);
    }

    /**
     * @description Enforces READABLE CRUD and strips unreadable fields from records.
     * @param records List of SObjects to validate and sanitize.
     * @return Sanitized list of readable SObjects.
     */
    public static List<SObject> enforceReadable(List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return new List<SObject>();
        }
        enforceReadable(records[0].getSObjectType());
        return stripInaccessibleRecords(System.AccessType.READABLE, records);
    }

    /**
     * @description Enforces CREATABLE CRUD and strips non-creatable fields from records.
     * @param records List of SObjects to validate and sanitize.
     * @return Sanitized list of creatable SObjects.
     */
    public static List<SObject> enforceCreatable(List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return new List<SObject>();
        }
        enforceCreatable(records[0].getSObjectType());
        return stripInaccessibleRecords(System.AccessType.CREATABLE, records);
    }

    /**
     * @description Enforces UPDATABLE CRUD and strips non-updatable fields from records.
     * @param records List of SObjects to validate and sanitize.
     * @return Sanitized list of updatable SObjects.
     */
    public static List<SObject> enforceUpdatable(List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return new List<SObject>();
        }
        enforceUpdatable(records[0].getSObjectType());
        return stripInaccessibleRecords(System.AccessType.UPDATABLE, records);
    }
}
