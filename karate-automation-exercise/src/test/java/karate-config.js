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
    apiUrl: 'https://automationexercise.com/api',
    baseUrl: 'https://automationexercise.com/api',
    contentType: 'application/x-www-form-urlencoded',
    timestamp: timestamp,
    uuid: uuid,
    domain: 'qatest.example.com'
  };

  // Read .env file variables
  try {
    var envContent = karate.read('classpath:.env');
    var lines = envContent.split('\n');
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i].trim();
      if (line && !line.startsWith('#')) {
        var eqIndex = line.indexOf('=');
        if (eqIndex > 0) {
          var key = line.substring(0, eqIndex).trim();
          var value = line.substring(eqIndex + 1).trim();
          if (value) {
            config[key] = value;
          }
        }
      }
    }
    karate.log('Loaded .env file variables');
  } catch (e) {
    karate.log('.env file not found, using defaults');
  }

  // Load environment-specific overrides
  var envConfig = {};
  try {
    envConfig = karate.read('classpath:karate-config-' + env + '.js');
    karate.log('Loaded environment config for:', env);
    for (var key in envConfig) {
      config[key] = envConfig[key];
    }
  } catch (e) {
    karate.log('No environment-specific config found for:', env);
  }

  // System properties have highest priority
  if (karate.properties['apiUrl']) config.apiUrl = karate.properties['apiUrl'];
  if (karate.properties['baseUrl']) config.baseUrl = karate.properties['baseUrl'];
  if (karate.properties['contentType']) config.contentType = karate.properties['contentType'];

  karate.configure('readTimeout', 30000);
  karate.configure('connectTimeout', 30000);

  karate.log('Configuration loaded for environment:', config.env);
  karate.log('API Base URL:', config.baseUrl);

  return config;
}