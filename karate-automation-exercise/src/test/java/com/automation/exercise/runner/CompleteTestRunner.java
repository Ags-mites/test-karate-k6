package com.automation.exercise.runner;

import com.intuit.karate.junit5.Karate;

public class CompleteTestRunner {
    
    @Karate.Test
    public Karate testCompleteOperations() {
        return Karate.run(
            "../account/create-account.feature",
            "../account/put-update-account.feature",
            "../account/delete-account.feature",
            "../products/list.products.feature"
        ).relativeTo(getClass());
    }
}
