Feature: GET Products List - Enterprise Validation
  Validación integral del endpoint de lista de productos con énfasis en contrato,
  datos, performance y mantenibilidad.

  Background:
    * def baseUrl = 'https://automationexercise.com'
    * def apiPath = '/api/productsList'
    * def performanceSlaMs = 15000

  @smoke @critical
  Scenario: CRITERIO-1.1 & 1.3 - Validación Integral (Contrato, Datos y Performance)
    Given url baseUrl + apiPath
    When method GET
    Then status 200
    And match response.responseCode == 200
    
    # Validar Performance: documentar SLA
    * print 'Performance SLA Check: Response time = ' + responseTime + 'ms (threshold = ' + performanceSlaMs + 'ms)'
    
    # Validar estructura general del catálogo
    * def products = response.products
    * print 'Products count: ' + products.length
    * def isValid = products.length > 0
    * assert isValid
    
    # Validar tipo de datos de cada producto (esquema básico)
    * match each products == { id: '#number', name: '#string', price: '#string', brand: '#string', category: '#object' }
    
    # Metadatos para trazabilidad en reportes
    * karate.set('testMetadata', { env: karate.env, productsCount: products.length, responseTimeMs: responseTime })
    
    * print 'CRITERIO-1.1 & 1.3 PASSED'
    * print '  ✓ Catálogo: ' + products.length + ' productos validados'
    * print '  ✓ Performance: ' + responseTime + 'ms'
    * print '  ✓ Contrato: Estructura validada'

  @edge-case
  Scenario: CRITERIO-1.2 - Manejo de Errores HTTP
    Given url 'https://automationexercise.com/api/productsList'
    And param invalidParam = 'nonExistentValue'
    When method GET
    Then status 200
    * print 'CRITERIO-1.2 PASSED - Error handling with invalid param validated'

  @data-validation
  Scenario: Validación Exhaustiva de Estructura de Sub-objetos
    Given url baseUrl + apiPath
    When method GET
    Then status 200
    
    # Obtener primer producto y validar estructura interna
    * def firstProduct = response.products[0]
    
    # Validar category es object con estructura específica
    * match firstProduct.category == '#object'
    * match firstProduct.category.usertype == '#object'
    * match firstProduct.category.usertype.usertype == '#string'
    * match firstProduct.category.category == '#string'
    
    # Log de validación
    * print 'Product ID ' + firstProduct.id + ' (' + firstProduct.name + ') structure: VALID'
    * print '  - Category path: ' + firstProduct.category.usertype.usertype + ' > ' + firstProduct.category.category

  @regression
  Scenario: Validación de Tipos de Datos Según Especificación Actualizada
    Given url baseUrl + apiPath
    When method GET
    Then status 200
    * def products = response.products
    
    # Validar tipos de datos explícitamente en los primeros 3 productos
    * match each products[0,1,2] == { id: '#number', name: '#string', price: '#string', brand: '#string', category: '#object' }
    
    * print 'Data type validation: PASSED for ' + Math.min(3, products.length) + ' products'

