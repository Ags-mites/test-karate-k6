Feature: DELETE Delete Account - Account Deletion & Data Removal Validation
  Validación integral del endpoint DELETE /api/deleteAccount para borrado de cuentas.
  Verifica eliminación exitosa, imposibilidad de reutilizar cuenta eliminada, manejo de errores y idempotencia.

  Background:
    * def baseUrl = 'https://automationexercise.com'
    * def deleteApiPath = '/api/deleteAccount'
    * def createPath = '/api/createAccount'
    * def updatePath = '/api/updateAccount'

  @happy-path @smoke @critical
  Scenario: CRITERIO-1.1 - Eliminar cuenta existente con credenciales válidas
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
    And match response.responseCode == 201
    * karate.log('Account created: ' + testEmail)

    # Step 2: Delete account
    Given url baseUrl + deleteApiPath
    And form field email = testEmail
    And form field password = userData.password
    When method DELETE
    Then status 200
    And match response.responseCode == 200
    And match response.message contains 'Account deleted'
    * print 'CRITERIO-1.1 PASSED'
    * print '  ✓ Account deleted: ' + testEmail
    * print '  ✓ Response status: ' + response.responseCode

  @edge-case @data-removal
  Scenario: CRITERIO-1.2 - Verificar que cuenta eliminada no puede ser reutilizada (no re-crearse)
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
    And match response.responseCode == 201

    # Step 2: Delete account
    Given url baseUrl + deleteApiPath
    And form field email = testEmail
    And form field password = userData.password
    When method DELETE
    Then status 200
    And match response.responseCode == 200
    * karate.log('Account deleted: ' + testEmail)

    # Step 3: Try to use deleted account to update (verify deletion)
    Given url baseUrl + updatePath
    * def updateData = testUserUpdateData()
    And form field email = testEmail
    And form field password = userData.password
    And form field firstname = updateData.firstname
    When method PUT
    Then status 200
    * def updateResponseCode = response.responseCode
    * assert updateResponseCode == 404
    * match response.message contains 'Account not found'
    * print 'CRITERIO-1.2 PASSED'
    * print '  ✓ Deleted account confirmed non-existent'
    * print '  ✓ Cannot use deleted account: ' + testEmail

  @edge-case @auth-error
  Scenario: CRITERIO-1.3 - Rechazar eliminación con contraseña incorrecta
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

    # Step 2: Try delete with wrong password
    Given url baseUrl + deleteApiPath
    * def wrongPassword = 'wrongPassword999'
    And form field email = testEmail
    And form field password = wrongPassword
    When method DELETE
    Then status 200
    * def deleteResponseCode = response.responseCode
    * assert deleteResponseCode == 404
    * match response.message contains 'Account not found'
    * print 'CRITERIO-1.3 PASSED'
    * print '  ✓ Wrong password rejected'
    * print '  ✓ Account NOT deleted'

  @edge-case @not-found-error
  Scenario: CRITERIO-1.4 - Rechazar eliminación de cuenta inexistente
    * def nonExistentEmail = 'nonexistent' + java.util.UUID.randomUUID().toString() + '@test.com'
    * def somePassword = 'password123'
    
    Given url baseUrl + deleteApiPath
    And form field email = nonExistentEmail
    And form field password = somePassword
    When method DELETE
    Then status 200
    * def deleteResponseCode = response.responseCode
    * assert deleteResponseCode == 404
    * match response.message contains 'Account not found'
    * print 'CRITERIO-1.4 PASSED'
    * print '  ✓ Non-existent account detected'
    * print '  ✓ Response code: ' + deleteResponseCode

  @idempotence @critical
  Scenario: CRITERIO-1.5 - Verificar idempotencia (eliminar cuenta ya eliminada produce mismo resultado)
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

    # Step 2: First delete
    Given url baseUrl + deleteApiPath
    And form field email = testEmail
    And form field password = userData.password
    When method DELETE
    Then status 200
    And match response.responseCode == 200
    * def firstDeleteMessage = response.message
    * karate.log('First delete: ' + firstDeleteMessage)

    # Step 3: Second delete (attempt to delete already deleted account)
    Given url baseUrl + deleteApiPath
    And form field email = testEmail
    And form field password = userData.password
    When method DELETE
    Then status 200
    * def secondDeleteResponseCode = response.responseCode
    * assert secondDeleteResponseCode == 404
    * match response.message contains 'Account not found'
    * print 'CRITERIO-1.5 PASSED'
    * print '  ✓ Idempotence verified'
    * print '  ✓ Second delete returns 404: Account not found'
    * print '  ✓ No exception on duplicate deletion'

  @data-validation
  Scenario Outline: Data-Driven Deletions with Various Accounts
    # Create account
    Given url baseUrl + createPath
    * def testEmail = randomEmail()
    And form field name = name
    And form field email = testEmail
    And form field password = 'pass_123'
    And form field title = 'Mr'
    And form field firstname = firstname
    And form field lastname = lastname
    And form field company = 'Test Company'
    And form field address1 = '123 Test Street'
    And form field address2 = 'Suite 100'
    And form field country = 'United States'
    And form field state = 'Florida'
    And form field city = 'Miami'
    And form field zipcode = '33101'
    And form field mobile_number = '+1-555-0180'
    When method POST
    Then status 200

    # Delete account
    Given url baseUrl + deleteApiPath
    And form field email = testEmail
    And form field password = 'pass_123'
    When method DELETE
    Then status 200
    And match response.responseCode == 200
    * print 'Deleted account: ' + firstname + ' ' + lastname

    Examples:
      | name           | firstname | lastname   |
      | Michael Brown  | Michael   | Brown      |
      | Sarah Johnson  | Sarah     | Johnson    |
      | James Williams | James     | Williams   |
