/**
 * @description Comprehensive unit, bulk, and negative tests for TriggerHandler framework.
 * @author Smart Campus Engineering
 * @group FoundationTests
 */
@IsTest
private class TriggerHandlerTest {

    /**
     * @description Concrete test double extending TriggerHandler to record invoked operations.
     */
    private class MockTriggerHandler extends TriggerHandler {
        public List<String> executedMethods = new List<String>();

        protected override void beforeInsert() {
            executedMethods.add('beforeInsert');
        }

        protected override void afterInsert() {
            executedMethods.add('afterInsert');
        }

        protected override void beforeUpdate() {
            executedMethods.add('beforeUpdate');
        }

        protected override void afterUpdate() {
            executedMethods.add('afterUpdate');
        }

        protected override void beforeDelete() {
            executedMethods.add('beforeDelete');
        }

        protected override void afterDelete() {
            executedMethods.add('afterDelete');
        }

        protected override void afterUndelete() {
            executedMethods.add('afterUndelete');
        }
    }

    /**
     * @description Default handler subclass that exercises base virtual no-op methods.
     */
    private class DefaultVirtualHandler extends TriggerHandler {
    }

    @IsTest
    static void testAllTriggerOperationsDispatch() {
        TriggerHandler.clearAllBypasses();
        TriggerHandler.clearAllLoopCounts();

        MockTriggerHandler handler = new MockTriggerHandler();
        handler.setMaxLoopCount(10);

        List<System.TriggerOperation> ops = new List<System.TriggerOperation>{
            System.TriggerOperation.BEFORE_INSERT,
            System.TriggerOperation.AFTER_INSERT,
            System.TriggerOperation.BEFORE_UPDATE,
            System.TriggerOperation.AFTER_UPDATE,
            System.TriggerOperation.BEFORE_DELETE,
            System.TriggerOperation.AFTER_DELETE,
            System.TriggerOperation.AFTER_UNDELETE
        };

        Test.startTest();
        for (System.TriggerOperation op : ops) {
            handler.setTestTriggerContext(op);
            handler.run();
        }
        Test.stopTest();

        System.assertEquals(
            new List<String>{
                'beforeInsert',
                'afterInsert',
                'beforeUpdate',
                'afterUpdate',
                'beforeDelete',
                'afterDelete',
                'afterUndelete'
            },
            handler.executedMethods,
            'All 7 trigger operations should dispatch to their corresponding lifecycle methods.'
        );
    }

    @IsTest
    static void testBaseVirtualMethodsNoOp() {
        TriggerHandler.clearAllBypasses();
        TriggerHandler.clearAllLoopCounts();

        DefaultVirtualHandler handler = new DefaultVirtualHandler();
        handler.setMaxLoopCount(10);

        Test.startTest();
        for (System.TriggerOperation op : System.TriggerOperation.values()) {
            handler.setTestTriggerContext(op);
            handler.run();
        }
        Test.stopTest();

        System.assertEquals(
            7,
            TriggerHandler.getLoopCount('DefaultVirtualHandler').getCount(),
            'Base virtual methods should execute cleanly without error.'
        );
    }

    @IsTest
    static void testBypassLifecycle() {
        TriggerHandler.clearAllBypasses();
        TriggerHandler.clearAllLoopCounts();

        MockTriggerHandler handler = new MockTriggerHandler();
        handler.setTestTriggerContext(System.TriggerOperation.BEFORE_INSERT);

        TriggerHandler.bypass('MockTriggerHandler');
        System.assertEquals(true, TriggerHandler.isBypassed('MockTriggerHandler'), 'Handler should be bypassed.');
        handler.run();
        System.assertEquals(0, handler.executedMethods.size(), 'Bypassed handler should not execute.');

        TriggerHandler.clearBypass('MockTriggerHandler');
        System.assertEquals(false, TriggerHandler.isBypassed('MockTriggerHandler'), 'Handler bypass should be cleared.');
        handler.run();
        System.assertEquals(1, handler.executedMethods.size(), 'Unbypassed handler should execute.');

        TriggerHandler.bypass('MockTriggerHandler');
        TriggerHandler.clearAllBypasses();
        System.assertEquals(false, TriggerHandler.isBypassed('MockTriggerHandler'), 'clearAllBypasses should clear all bypasses.');
    }

    @IsTest
    static void testLoopCountEnforcementAndClear() {
        TriggerHandler.clearAllBypasses();
        TriggerHandler.clearAllLoopCounts();

        MockTriggerHandler handler = new MockTriggerHandler();
        handler.setMaxLoopCount(2);
        handler.setTestTriggerContext(System.TriggerOperation.AFTER_INSERT);

        handler.run();
        handler.run();

        Boolean exceptionThrown = false;
        try {
            handler.run();
        } catch (TriggerHandler.TriggerHandlerException ex) {
            exceptionThrown = true;
            System.assert(ex.getMessage().contains('Maximum loop count of 2'), 'Unexpected message: ' + ex.getMessage());
        }
        System.assertEquals(true, exceptionThrown, 'Exceeding max loop count should throw TriggerHandlerException.');

        handler.clearMaxLoopCount();
        handler.run();
        System.assertEquals(3, handler.executedMethods.size(), 'Clearing max loop count should allow further executions.');
    }

    @IsTest
    static void testLoopCountClassDirect() {
        TriggerHandler.LoopCount lc = new TriggerHandler.LoopCount();
        System.assertEquals(CampusConstants.DEFAULT_TRIGGER_LOOP_LIMIT, lc.getMax(), 'Default max should match CampusConstants.');
        System.assertEquals(0, lc.getCount(), 'Initial count should be 0.');

        lc.setMax(1);
        System.assertEquals(true, lc.increment(), 'First increment should be within limit.');
        System.assertEquals(false, lc.increment(), 'Second increment should exceed limit.');
        System.assertEquals(true, lc.exceeded(), 'exceeded() should be true.');
        System.assertEquals(2, lc.getCount(), 'Count should be 2.');
    }

    @IsTest
    static void testRunOutsideTriggerContextThrows() {
        TriggerHandler.clearAllBypasses();
        TriggerHandler.clearAllLoopCounts();

        MockTriggerHandler handler = new MockTriggerHandler();
        Boolean exceptionThrown = false;
        try {
            handler.run();
        } catch (TriggerHandler.TriggerHandlerException ex) {
            exceptionThrown = true;
            System.assert(
                ex.getMessage().contains('outside of a trigger execution context'),
                'Expected context error message.'
            );
        }
        System.assertEquals(true, exceptionThrown, 'Running outside trigger context must throw TriggerHandlerException.');
    }
}
