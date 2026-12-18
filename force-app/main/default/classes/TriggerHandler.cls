/**
 * @description Enterprise Trigger Framework for Smart Campus Management.
 *              Provides System.TriggerOperation dispatch, handler bypass controls,
 *              and per-handler LoopCount recursion protection.
 * @author Smart Campus Engineering
 * @group Foundation
 */
public virtual with sharing class TriggerHandler {

    private static Map<String, LoopCount> loopCountMap = new Map<String, LoopCount>();
    private static Set<String> bypassedHandlers = new Set<String>();

    @TestVisible
    private System.TriggerOperation contextOverride;

    @TestVisible
    private Boolean isTriggerExecutingOverride = false;

    /**
     * @description Exception thrown for TriggerHandler framework violations such as
     *              exceeding the configured maximum loop count or invalid execution context.
     */
    public class TriggerHandlerException extends CampusException {
    }

    /**
     * @description Default constructor.
     */
    public TriggerHandler() {
    }

    /**
     * @description Main entry point called from Apex triggers to dispatch execution
     *              to the appropriate virtual lifecycle method.
     */
    public void run() {
        if (!validateRun()) {
            return;
        }

        String handlerName = getHandlerName();
        addToLoopCount(handlerName);

        System.TriggerOperation op = getTriggerOperation();
        if (op == null) {
            return;
        }

        switch on op {
            when BEFORE_INSERT {
                this.beforeInsert();
            }
            when AFTER_INSERT {
                this.afterInsert();
            }
            when BEFORE_UPDATE {
                this.beforeUpdate();
            }
            when AFTER_UPDATE {
                this.afterUpdate();
            }
            when BEFORE_DELETE {
                this.beforeDelete();
            }
            when AFTER_DELETE {
                this.afterDelete();
            }
            when AFTER_UNDELETE {
                this.afterUndelete();
            }
        }
    }

    /**
     * @description Configures the maximum number of times this handler may execute
     *              in a single transaction before throwing TriggerHandlerException.
     * @param max Maximum allowed executions (negative values disable the cap).
     * @return Current TriggerHandler instance for fluent chaining.
     */
    public TriggerHandler setMaxLoopCount(Integer max) {
        String handlerName = getHandlerName();
        if (!loopCountMap.containsKey(handlerName)) {
            loopCountMap.put(handlerName, new LoopCount(max));
        } else {
            loopCountMap.get(handlerName).setMax(max);
        }
        return this;
    }

    /**
     * @description Removes the maximum loop count restriction for this handler.
     */
    public void clearMaxLoopCount() {
        this.setMaxLoopCount(-1);
    }

    /**
     * @description Bypasses execution for the specified handler class name.
     * @param handlerName Apex class name of the handler to bypass.
     */
    public static void bypass(String handlerName) {
        if (String.isNotBlank(handlerName)) {
            bypassedHandlers.add(handlerName);
        }
    }

    /**
     * @description Clears bypass for the specified handler class name.
     * @param handlerName Apex class name of the handler to re-enable.
     */
    public static void clearBypass(String handlerName) {
        if (String.isNotBlank(handlerName)) {
            bypassedHandlers.remove(handlerName);
        }
    }

    /**
     * @description Checks whether the specified handler class name is currently bypassed.
     * @param handlerName Apex class name to check.
     * @return True if bypassed, false otherwise.
     */
    public static Boolean isBypassed(String handlerName) {
        return String.isNotBlank(handlerName) && bypassedHandlers.contains(handlerName);
    }

    /**
     * @description Clears all currently registered handler bypasses.
     */
    public static void clearAllBypasses() {
        bypassedHandlers.clear();
    }

    /**
     * @description Resets loop counts for all handlers (primarily for test isolation).
     */
    @TestVisible
    private static void clearAllLoopCounts() {
        loopCountMap.clear();
    }

    /**
     * @description Returns the LoopCount tracker for a given handler name, if present.
     * @param handlerName Apex class name of the handler.
     * @return LoopCount instance or null if not yet initialized.
     */
    @TestVisible
    private static LoopCount getLoopCount(String handlerName) {
        return loopCountMap.get(handlerName);
    }

    /**
     * @description Sets a test-only trigger operation override so all operations can be unit tested.
     * @param operation System.TriggerOperation to simulate.
     */
    @TestVisible
    protected void setTestTriggerContext(System.TriggerOperation operation) {
        this.contextOverride = operation;
        this.isTriggerExecutingOverride = (operation != null);
    }

    // -------------------------------------------------------------------------
    // Virtual Lifecycle Hooks
    // -------------------------------------------------------------------------

    /**
     * @description Virtual hook for BEFORE_INSERT trigger context.
     */
    protected virtual void beforeInsert() {
    }

    /**
     * @description Virtual hook for AFTER_INSERT trigger context.
     */
    protected virtual void afterInsert() {
    }

    /**
     * @description Virtual hook for BEFORE_UPDATE trigger context.
     */
    protected virtual void beforeUpdate() {
    }

    /**
     * @description Virtual hook for AFTER_UPDATE trigger context.
     */
    protected virtual void afterUpdate() {
    }

    /**
     * @description Virtual hook for BEFORE_DELETE trigger context.
     */
    protected virtual void beforeDelete() {
    }

    /**
     * @description Virtual hook for AFTER_DELETE trigger context.
     */
    protected virtual void afterDelete() {
    }

    /**
     * @description Virtual hook for AFTER_UNDELETE trigger context.
     */
    protected virtual void afterUndelete() {
    }

    // -------------------------------------------------------------------------
    // Private Helpers
    // -------------------------------------------------------------------------

    private Boolean validateRun() {
        if (!isExecuting()) {
            throw new TriggerHandlerException('TriggerHandler.run() called outside of a trigger execution context.');
        }
        return !isBypassed(getHandlerName());
    }

    private Boolean isExecuting() {
        return Trigger.isExecuting || this.isTriggerExecutingOverride;
    }

    private System.TriggerOperation getTriggerOperation() {
        if (this.contextOverride != null) {
            return this.contextOverride;
        }
        return Trigger.operationType;
    }

    private void addToLoopCount(String handlerName) {
        if (!loopCountMap.containsKey(handlerName)) {
            loopCountMap.put(handlerName, new LoopCount());
        }
        if (!loopCountMap.get(handlerName).increment()) {
            Integer max = loopCountMap.get(handlerName).getMax();
            throw new TriggerHandlerException(
                'Maximum loop count of ' + max + ' reached in ' + handlerName + '.'
            );
        }
    }

    /**
     * @description Resolves the concrete class name of this TriggerHandler instance.
     * @return Concrete Apex class name.
     */
    @TestVisible
    protected String getHandlerName() {
        String raw = String.valueOf(this);
        Integer colonIdx = raw.indexOf(':');
        return colonIdx > 0 ? raw.substring(0, colonIdx) : raw;
    }

    /**
     * @description Tracks execution count against a configurable maximum per transaction.
     */
    public class LoopCount {
        private Integer max;
        private Integer count;

        /**
         * @description Initializes LoopCount with default maximum from CampusConstants.
         */
        public LoopCount() {
            this.max = CampusConstants.DEFAULT_TRIGGER_LOOP_LIMIT;
            this.count = 0;
        }

        /**
         * @description Initializes LoopCount with an explicit maximum.
         * @param max Maximum executions allowed (negative disables cap).
         */
        public LoopCount(Integer max) {
            this.max = max;
            this.count = 0;
        }

        /**
         * @description Increments the counter and returns whether execution is still within limit.
         * @return True if within limit (or unlimited), false if exceeded.
         */
        public Boolean increment() {
            this.count++;
            return !exceeded();
        }

        /**
         * @description Checks whether the execution count has exceeded the configured maximum.
         * @return True if exceeded, false otherwise.
         */
        public Boolean exceeded() {
            return this.max >= 0 && this.count > this.max;
        }

        /**
         * @description Returns the configured maximum loop count.
         * @return Maximum loop count.
         */
        public Integer getMax() {
            return this.max;
        }

        /**
         * @description Returns the current execution count.
         * @return Current count.
         */
        public Integer getCount() {
            return this.count;
        }

        /**
         * @description Updates the maximum loop count.
         * @param max New maximum value.
         */
        public void setMax(Integer max) {
            this.max = max;
        }
    }
}
