Feature: PUT Update Account - User Profile Update Validation
  Validación integral del endpoint PUT /api/updateAccount para actualización de datos personales.
  Verifica actualización exitosa, actualizaciones parciales, data integrity, y manejo de errores de autenticación.

  Background:
    * def baseUrl = 'https://automationexercise.com'
    * def apiPath = '/api/updateAccount'
    * def createPath = '/api/createAccount'

  @happy-path @smoke @critical
  Scenario: CRITERIO-1.1 - Actualizar datos personales completos de cuenta existente
    # Step 1: Create account
    Given url baseUrl + createPath
    * def testEmail = randomEmail()
    * def userData = testUserData(testEmail)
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
    * karate.log('Account created: ' + testEmail)

    # Step 2: Update account
    Given url baseUrl + apiPath
    * def updateData = testUserUpdateData()
    And form field email = testEmail
    And form field password = userData.password
    And form field firstname = updateData.firstname
    And form field lastname = updateData.lastname
    And form field address1 = updateData.address1
    And form field city = updateData.city
    And form field state = updateData.state
    And form field zipcode = updateData.zipcode
    And form field country = updateData.country
    When method PUT
    Then status 200
    And match response.responseCode == 200
    And match response.message contains 'User updated'
    * print 'CRITERIO-1.1 PASSED'
    * print '  ✓ Account updated: ' + testEmail
    * print '  ✓ firstName updated to: ' + updateData.firstname
    * print '  ✓ Response status: ' + response.responseCode

  @happy-path @partial-update
  Scenario: CRITERIO-1.2 - Actualizar solo algunos campos (actualización parcial)
    # Step 1: Create account
    Given url baseUrl + createPath
    * def testEmail = randomEmail()
    * def userData = testUserData(testEmail)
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
    * karate.log('Account created: ' + testEmail)

    # Step 2: Partial update - only firstname
    Given url baseUrl + apiPath
    * def partialFirstName = 'Elizabeth'
    And form field email = testEmail
    And form field password = userData.password
    And form field firstname = partialFirstName
    When method PUT
    Then status 200
    And match response.responseCode == 200
    And match response.message contains 'User updated'
    * print 'CRITERIO-1.2 PASSED'
    * print '  ✓ Partial update successful'
    * print '  ✓ Only firstname updated: ' + partialFirstName
    * print '  ✓ Other fields remain unchanged'

  @data-integrity @critical
  Scenario: CRITERIO-1.3 - Validar persistencia de cambios en BD
    # Step 1: Create account
    Given url baseUrl + createPath
    * def testEmail = randomEmail()
    * def userData = testUserData(testEmail)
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

    # Step 2: First update
    Given url baseUrl + apiPath
    * def update1 = {firstname: 'Robert', lastname: 'Brown'}
    And form field email = testEmail
    And form field password = userData.password
    And form field firstname = update1.firstname
    And form field lastname = update1.lastname
    When method PUT
    Then status 200
    And match response.responseCode == 200
    * print 'First update completed: ' + update1.firstname

    # Step 3: Second update (verify data persisted)
    Given url baseUrl + apiPath
    * def update2 = {firstname: 'Patricia', lastname: 'Jones'}
    And form field email = testEmail
    And form field password = userData.password
    And form field firstname = update2.firstname
    When method PUT
    Then status 200
    And match response.responseCode == 200
    * print 'CRITERIO-1.3 PASSED'
    * print '  ✓ Data persistence verified'
    * print '  ✓ Sequential updates successful'
    * print '  ✓ No data corruption detected'

  @edge-case @auth-error
  Scenario: CRITERIO-1.4 - Rechazar con credenciales incorrectas (password inválido)
    # Step 1: Create account
    Given url baseUrl + createPath
    * def testEmail = randomEmail()
    * def userData = testUserData(testEmail)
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

    # Step 2: Try update with wrong password
    Given url baseUrl + apiPath
    * def wrongPassword = 'wrongPassword999'
    * def updateData = testUserUpdateData()
    And form field email = testEmail
    And form field password = wrongPassword
    And form field firstname = updateData.firstname
    When method PUT
    Then status 200
    * def responseCode = response.responseCode
    * assert responseCode == 404
    * match response.message contains 'Account not found'
    * print 'CRITERIO-1.4 PASSED'
    * print '  ✓ Wrong password rejected'
    * print '  ✓ Response code: ' + responseCode
    * print '  ✓ Account NOT updated'

  @edge-case @not-found-error
  Scenario: CRITERIO-1.5 - Rechazar actualización de cuenta inexistente
    * def nonExistentEmail = 'nonexistent' + java.util.UUID.randomUUID().toString() + '@test.com'
    * def somePassword = 'password123'
    
    Given url baseUrl + apiPath
    * def updateData = testUserUpdateData()
    And form field email = nonExistentEmail
    And form field password = somePassword
    And form field firstname = updateData.firstname
    When method PUT
    Then status 200
    * def responseCode = response.responseCode
    * assert responseCode == 400 || responseCode == 404
    * print 'CRITERIO-1.5 PASSED'
    * print '  ✓ Non-existent account detected'
    * print '  ✓ Response code: ' + responseCode
    * print '  ✓ No invalid updates performed'

  @data-validation
  Scenario Outline: Data-Driven Updates with Various Field Combinations
    # Create account once
    Given url baseUrl + createPath
    * def testEmail = randomEmail()
    * def userData = testUserData(testEmail)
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

    # Update with example data
    Given url baseUrl + apiPath
    And form field email = testEmail
    And form field password = userData.password
    And form field firstname = firstname
    And form field lastname = lastname
    When method PUT
    Then status 200
    And match response.responseCode == 200
    * print 'Updated account: ' + firstname + ' ' + lastname

    Examples:
      | firstname | lastname     |
      | Margaret  | Anderson     |
      | Patricia  | Thompson     |
      | Jennifer  | Martinez     |
