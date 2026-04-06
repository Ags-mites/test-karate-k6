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
    connectTimeout: 5000
  };

  // System properties have highest priority
  if (karate.properties['baseUrl']) config.baseUrl = karate.properties['baseUrl'];
  if (karate.properties['readTimeout']) config.readTimeout = karate.properties['readTimeout'];
  if (karate.properties['connectTimeout']) config.connectTimeout = karate.properties['connectTimeout'];

  // Configure Karate with timeouts from config
  karate.configure('readTimeout', config.readTimeout);
  karate.configure('connectTimeout', config.connectTimeout);

  karate.log('Configuration loaded');
  karate.log('  - Environment: ' + config.env);
  karate.log('  - Base URL: ' + config.baseUrl);
  karate.log('  - Read Timeout: ' + config.readTimeout + 'ms');

  return config;
}