package com.automation.exercise.runner;

import com.intuit.karate.junit5.Karate;

public class AccountRunner {
    
    @Karate.Test
    public Karate testAccountOperations() {
        return Karate.run(
            "../account/create-account.feature",
            "../account/put-update-account.feature",
            "../account/delete-account.feature"
        ).relativeTo(getClass());
    }
}
