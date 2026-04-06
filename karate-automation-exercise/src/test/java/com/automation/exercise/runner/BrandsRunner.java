package com.automation.exercise.runner;

import com.intuit.karate.junit5.Karate;

class BrandsRunner {
    
    @Karate.Test
    Karate testBrands() {
        return Karate.run("brands").relativeTo(getClass());
    }
}
