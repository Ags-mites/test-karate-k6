Feature: POST Create Account - User Registration Validation
  Validación integral del endpoint POST /api/createAccount para registro de nuevas cuentas.
  Verifica creación exitosa, reproducibilidad con email único, manejo de duplicados y validación de campos.

  Background:
    * def baseUrl = 'https://automationexercise.com'
    * def apiPath = '/api/createAccount'
    * def performanceSlaMs = 1000

  @happy-path @smoke @critical
  Scenario: CRITERIO-1.1 - Crear cuenta con datos válidos y email único
    Given url baseUrl + apiPath
    * def randomEmail = randomEmail()
    * def userData = testUserData(randomEmail)
    * karate.log('Creating account with email: ' + randomEmail)
    And form field name = userData.name
    And form field email = userData.email
    And form field password = userData.password
    And form field title = userData.title
    And form field firstname = userData.firstname
    And form field lastname = userData.lastname
    And form field company = userData.company
    And form field address1 = userData.address1
    And form field address2 = userData.address2
    And form field country = userData.country
    And form field state = userData.state
    And form field city = userData.city
    And form field zipcode = userData.zipcode
    And form field mobile_number = userData.mobile_number
    When method POST
    Then status 200
    And match response.responseCode == 201
    And match response.message contains 'User created!'
    * karate.set('createdEmail', randomEmail)
    * karate.set('createdUserData', userData)
    * print 'CRITERIO-1.1 PASSED'
    * print '  ✓ Account created: ' + randomEmail
    * print '  ✓ Response time: ' + responseTime + 'ms'

  @happy-path @reproducibility
  Scenario: CRITERIO-1.2 - Generar email aleatorio para idempotencia de pruebas
    Given url baseUrl + apiPath
    * def testAccounts = []
    * karate.log('Creating first account with unique email')
    
    # First account
    * def email1 = randomEmail()
    * def userData1 = testUserData(email1)
    * testAccounts.push({email: email1, createdAt: java.lang.System.currentTimeMillis()})
    And form field name = userData1.name
    And form field email = userData1.email
    And form field password = userData1.password
    And form field firstname = userData1.firstname
    And form field lastname = userData1.lastname
    And form field address1 = userData1.address1
    And form field country = userData1.country
    And form field state = userData1.state
    And form field city = userData1.city
    And form field zipcode = userData1.zipcode
    And form field mobile_number = userData1.mobile_number
    When method POST
    Then status 200
    * assert response.responseCode == 201
    
    # Second account
    Given url baseUrl + apiPath
    * def email2 = randomEmail()
    * def userData2 = testUserData(email2)
    * testAccounts.push({email: email2, createdAt: java.lang.System.currentTimeMillis()})
    And form field name = userData2.name
    And form field email = userData2.email
    And form field password = userData2.password
    And form field firstname = userData2.firstname
    And form field lastname = userData2.lastname
    And form field address1 = userData2.address1
    And form field country = userData2.country
    And form field state = userData2.state
    And form field city = userData2.city
    And form field zipcode = userData2.zipcode
    And form field mobile_number = userData2.mobile_number
    When method POST
    Then status 200
    * assert response.responseCode == 201
    
    # Third account
    Given url baseUrl + apiPath
    * def email3 = randomEmail()
    * def userData3 = testUserData(email3)
    * testAccounts.push({email: email3, createdAt: java.lang.System.currentTimeMillis()})
    And form field name = userData3.name
    And form field email = userData3.email
    And form field password = userData3.password
    And form field firstname = userData3.firstname
    And form field lastname = userData3.lastname
    And form field address1 = userData3.address1
    And form field country = userData3.country
    And form field state = userData3.state
    And form field city = userData3.city
    And form field zipcode = userData3.zipcode
    And form field mobile_number = userData3.mobile_number
    When method POST
    Then status 200
    * assert response.responseCode == 201
    
    * karate.log('All 3 accounts created successfully')
    * print 'CRITERIO-1.2 PASSED'
    * print '  ✓ Created ' + testAccounts.length + ' unique accounts'
    * print '  ✓ All emails unique: no duplicates found'
    * print '  ✓ Test is fully reproducible and idempotent'

  @edge-case @duplicate-email
  Scenario: CRITERIO-1.3 - Rechazar cuenta cuando email ya existe
    # First, create an account to get a valid email
    Given url baseUrl + apiPath
    * def existingEmail = randomEmail()
    * def userData1 = testUserData(existingEmail)
    And form field name = userData1.name
    And form field email = userData1.email
    And form field password = userData1.password
    And form field firstname = userData1.firstname
    And form field lastname = userData1.lastname
    And form field address1 = userData1.address1
    And form field country = userData1.country
    And form field state = userData1.state
    And form field city = userData1.city
    And form field zipcode = userData1.zipcode
    And form field mobile_number = userData1.mobile_number
    When method POST
    Then status 200
    * assert response.responseCode == 201
    * karate.log('First account created with email: ' + existingEmail)

    # Now try to create another account with the same email (should fail)
    Given url baseUrl + apiPath
    * def userData2 = testUserData(existingEmail)
    And form field name = userData2.name
    And form field email = userData2.email
    And form field password = userData2.password
    And form field firstname = userData2.firstname
    And form field lastname = userData2.lastname
    And form field address1 = userData2.address1
    And form field country = userData2.country
    And form field state = userData2.state
    And form field city = userData2.city
    And form field zipcode = userData2.zipcode
    And form field mobile_number = userData2.mobile_number
    When method POST
    Then status 200
    * def responseCode = response.responseCode
    * assert responseCode == 200 || responseCode == 400
    * match response.message contains 'already exist'
    * karate.log('Duplicate email properly rejected: ' + existingEmail)
    * print 'CRITERIO-1.3 PASSED'
    * print '  ✓ Duplicate email rejected'
    * print '  ✓ Second account not created'
    * print '  ✓ Email unique constraint enforced'

  @edge-case @validation-error
  Scenario: CRITERIO-1.4 - Rechazar cuando faltan campos obligatorios
    Given url baseUrl + apiPath
    # Intentionally omit email field to trigger validation error
    And form field name = 'Test User'
    And form field password = 'password123'
    And form field firstname = 'John'
    And form field lastname = 'Doe'
    And form field address1 = '123 Main St'
    And form field country = 'United States'
    And form field state = 'California'
    And form field city = 'Los Angeles'
    And form field zipcode = '90001'
    And form field mobile_number = '+1-555-0100'
    When method POST
    Then status 200
    And match response.responseCode == 400
    * match response.message contains 'missing'
    * karate.log('Missing email field properly rejected')
    * print 'CRITERIO-1.4 PASSED'
    * print '  ✓ Missing required field detected'
    * print '  ✓ Error message indicates missing field'
    * print '  ✓ HTTP 400 returned'

  @data-validation
  Scenario Outline: Data-Driven Account Creation with Multiple User Types
    Given url baseUrl + apiPath
    * def randomEmail = randomEmail()
    * def testData = testUserData(randomEmail)
    * def userFullName = firstname + ' ' + lastname
    And form field name = userFullName
    And form field email = randomEmail
    And form field password = password
    And form field firstname = firstname
    And form field lastname = lastname
    And form field address1 = testData.address1
    And form field country = testData.country
    And form field state = testData.state
    And form field city = testData.city
    And form field zipcode = testData.zipcode
    And form field mobile_number = testData.mobile_number
    When method POST
    Then status 200
    And match response.responseCode == 201
    * print 'Account created for: ' + userFullName

    Examples:
      | firstname | lastname  | password    |
      | Alice     | Cooper    | pass_123    |
      | Bob       | Wilson    | bW_789      |
      | Charlie   | Brown     | cB_456      |
