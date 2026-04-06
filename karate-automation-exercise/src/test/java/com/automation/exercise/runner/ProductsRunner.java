package com.automation.exercise.runner;

import com.intuit.karate.junit5.Karate;

public class ProductsRunner {
    
    @Karate.Test
    public Karate testProducts() {
        return Karate.run("../products/list.products.feature").relativeTo(getClass());
    }
}

