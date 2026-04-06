function fn() {
  var env = karate.env;
  karate.log('karate.env system property was:', env);

  if (!env) {
    env = 'dev';
  }

  var timestamp = java.lang.System.currentTimeMillis();
  var uuid = java.util.UUID.randomUUID().toString();

  var config = {
    env: env,
    baseUrl: 'https://automationexercise.com',
    apiUrl: 'https://automationexercise.com/api',
    contentType: 'application/x-www-form-urlencoded',
    timestamp: timestamp,
    uuid: uuid,
    domain: 'qatest.example.com',
    readTimeout: 5000,
    connectTimeout: 5000,
    // Shared state between feature files
    sharedTestEmail: null,
    sharedTestPassword: null
  };

  // System properties have highest priority
  if (karate.properties['baseUrl']) config.baseUrl = karate.properties['baseUrl'];
  if (karate.properties['readTimeout']) config.readTimeout = karate.properties['readTimeout'];
  if (karate.properties['connectTimeout']) config.connectTimeout = karate.properties['connectTimeout'];

  // Configure Karate with timeouts from config
  karate.configure('readTimeout', config.readTimeout);
  karate.configure('connectTimeout', config.connectTimeout);

  // Helper functions for data generation
  config.randomEmail = function() {
    var uuid = java.util.UUID.randomUUID().toString();
    return 'test-' + uuid + '@automationexercise.com';
  };

  config.testUserData = function(email) {
    var randomNum = Math.floor(Math.random() * 10000);
    return {
      name: 'Test User ' + randomNum,
      email: email || config.randomEmail(),
      password: 'password123',
      title: 'Mr.',
      firstname: 'John',
      lastname: 'Doe',
      company: 'ACME Corp',
      address1: '123 Main Street',
      address2: 'Apt 4B',
      country: 'United States',
      state: 'California',
      city: 'Los Angeles',
      zipcode: '90001',
      mobile_number: '+1-555-0100'
    };
  };

  config.testUserUpdateData = function() {
    return {
      firstname: 'Jane',
      lastname: 'Smith',
      address1: '456 Oak Avenue',
      city: 'San Francisco',
      state: 'California',
      zipcode: '94102',
      country: 'United States'
    };
  };

  karate.log('Configuration loaded');
  karate.log('  - Environment: ' + config.env);
  karate.log('  - Base URL: ' + config.baseUrl);
  karate.log('  - Read Timeout: ' + config.readTimeout + 'ms');

  return config;
}