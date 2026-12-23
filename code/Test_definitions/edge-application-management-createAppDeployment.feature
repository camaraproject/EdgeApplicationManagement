Feature: CAMARA Edge Application Management API, vwip - Operation createAppDeployment
  # Input to be provided by the implementation to the tester
  #
  # Implementation indications:
  # * apiRoot: API root of the server URL
  #
  # Testing assets:
  # * An AppId of an application already submitted by the operation submitApp
  # * At least one edgeCloudZoneId available to deploy the application
  # * An AppId of an application requiring Kubernetes resources, already submitted by the operation submitApp
  # * At least one kubernetesClusterRef available to deploy the application requiring Kubernetes resources
  # * The identifier of an Edge Cloud Zone with status "inactive"
  #
  # References to OAS spec schemas refer to schemas specified in edge-application-management.yaml
  Background: Common createAppDeployment setup
    Given an environment at "apiRoot"
    And the resource "/edge-application-management/vwip/deployments"
    And the header "Content-Type" is set to "application/json"
    And the header "Authorization" is set to a valid access token
    And the header "x-correlator" complies with the schema at "#/components/schemas/XCorrelator"
  # Properties not explicitly overwritten in the Scenarios can take any values compliant with the schema
    And the request body is set by default to a request body compliant with the request body schema for this operation
  # Success scenarios
  @eam_createAppDeployment_01_generic_success_scenario
  Scenario: Instantiate an Application with just mandatory parameters ("appDeploymentName", "appId" and "edgeCloudZones" in body)
    Given an application has already been submitted by operation submitApp
    And the request body property "$.appDeploymentName" is set to a valid name
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.edgeCloudZones" is set to a valid list of edge zone ids
    When the request "createAppDeployment" is sent
    Then the response status code is 202
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Location" is present
    And the response body complies with the OAS schema for this operation and status code
    And the response body contains the "appDeploymentId"
  @eam_createAppDeployment_02_success_scenario_kubernetes_clusters
  Scenario: Instantiate a Kubernetes application with mandatory parameters ("appDeploymentName", "appId" and "kubernetesClusterRefs" in body)
    Given an application requiring Kubernetes resources has already been submitted by operation submitApp
    And the request body property "$.appDeploymentName" is set to a valid name
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.kubernetesClusterRefs" is set to a valid list of kubernetes cluster refs
    When the request "createAppDeployment" is sent
    Then the response status code is 202
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Location" is present
    And the response body complies with the OAS schema for this operation and status code
    And the response body contains the "appDeploymentId"
  # Error scenarios
  #Error 409
  @eam_createAppDeployment_409.1_already_exists
  Scenario: Instantiate an existing application with mandatory parameters ("appDeploymentName", "appId" and "edgeCloudZones" in body)
    Given there are application deployments running
    And the request body property "$.appDeploymentName" is set to a valid name
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.edgeCloudZones" is set to a valid list of edge zone ids
    And an application deployment with "$.appDeploymentName" and "$.appId" is already running in "$.edgeCloudZones"
    When the request "createAppDeployment" is sent
    Then the response status code is 409
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 409
    And the response property "$.code" is "ALREADY_EXISTS"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_409.2_edge_cloud_zone_not_available
  Scenario: Error response when edgeCloudZones contains the ID of an inactive Edge Cloud Zone
    Given an application not requiring Kubernetes resources has already been submitted by operation submitApp
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.kubernetesClusterRefs" is not included
    And the request body property "$.edgeCloudZones" is set to a list containing the ID of an Edge Cloud Zone with status "inactive"
    When the request "createAppDeployment" is sent
    Then the response status code is 409
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 409
    And the response property "$.code" is "INCOMPATIBLE_STATE"
    And the response property "$.message" contains a user friendly text
  # Error 400
  @eam_createAppDeployment_400.1_schema_not_compliant
  Scenario: Invalid Argument. Generic Syntax Exception
    Given the request body is set to any value which is not compliant with the request body schema for this operation
    When the request "createAppDeployment" is sent
    Then the response status code is 400
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_400.2_no_request_body
  Scenario: Missing request body
    Given the request body is not included
    When the request "createAppDeployment" is sent
    Then the response status code is 400
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_400.3_empty_request_body
  Scenario: Empty object as request body
    Given the request body is set to {}
    When the request "createAppDeployment" is sent
    Then the response status code is 400
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_400.4_empty_property
  Scenario Outline: Error response for empty required property "<required_property>" in request body
    Given the request body property "<required_property>" is set to {}
    When the request "createAppDeployment" is sent
    Then the response status code is 400
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text

    Examples:
      | required_property       |
      | $.appDeploymentName     |
      | $.appId                 |
      | $.edgeCloudZones        |
      | $.kubernetesClusterRefs |
  @eam_createAppDeployment_400.5_both_zones_and_clusters_specified
  Scenario: Error response when both edgeCloudZones and kubernetesClusterRefs are specified
    Given the request body property "$.edgeCloudZones" is set to a valid list of edge zone ids
    And the request body property "$.kubernetesClusterRefs" is set to a valid list of kubernetes cluster refs
    When the request "createAppDeployment" is sent
    Then the response status code is 400
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_400.6_neither_zones_nor_clusters_specified
  Scenario: Error response when neither edgeCloudZones nor kubernetesClusterRefs is specified
    Given the request body property "$.edgeCloudZones" is not included
    And the request body property "$.kubernetesClusterRefs" is not included
    When the request "createAppDeployment" is sent
    Then the response status code is 400
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text
  # Error 422
  @eam_createAppDeployment_422.1_kubernetes_clusters_for_non_kubernetes_app
  Scenario: Error response when kubernetesClusterRefs is specified for a non-Kubernetes application
    Given an application not requiring Kubernetes resources has already been submitted by operation submitApp
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.edgeCloudZones" is not included
    And the request body property "$.kubernetesClusterRefs" is set to a valid list of kubernetes cluster refs
    When the request "createAppDeployment" is sent
    Then the response status code is 422
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 422
    And the response property "$.code" is "EDGE_APPLICATION_MANAGEMENT.PLACEMENT_KIND_MISMATCH"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_422.2_edge_cloud_zones_for_kubernetes_app
  Scenario: Error response when edgeCloudZones is specified for a Kubernetes application
    Given an application requiring Kubernetes resources has already been submitted by operation submitApp
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.kubernetesClusterRefs" is not included
    And the request body property "$.edgeCloudZones" is set to a valid list of edge zone ids
    When the request "createAppDeployment" is sent
    Then the response status code is 422
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 422
    And the response property "$.code" is "EDGE_APPLICATION_MANAGEMENT.PLACEMENT_KIND_MISMATCH"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_422.3_app_not_found
  Scenario: Error response when appId does not identify an existing application
    Given the request body property "$.appId" is set to the ID of a non-existing application
    And the request body property "$.kubernetesClusterRefs" is not included
    And the request body property "$.edgeCloudZones" is set to a valid list of edge zone ids
    When the request "createAppDeployment" is sent
    Then the response status code is 422
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 422
    And the response property "$.code" is "EDGE_APPLICATION_MANAGEMENT.REFERENCED_RESOURCE_NOT_FOUND"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_422.4_edge_cloud_zone_not_found
  Scenario: Error response when edgeCloudZones contains the ID of a non-existing Edge Cloud Zone
    Given an application not requiring Kubernetes resources has already been submitted by operation submitApp
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.kubernetesClusterRefs" is not included
    And the request body property "$.edgeCloudZones" is set to a list containing the ID of a non-existing Edge Cloud Zone
    When the request "createAppDeployment" is sent
    Then the response status code is 422
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 422
    And the response property "$.code" is "EDGE_APPLICATION_MANAGEMENT.REFERENCED_RESOURCE_NOT_FOUND"
    And the response property "$.message" contains a user friendly text
  @eam_createAppDeployment_422.5_kubernetes_cluster_not_found
  Scenario: Error response when kubernetesClusterRefs contains the ID of a non-existing Kubernetes cluster
    Given an application requiring Kubernetes resources has already been submitted by operation submitApp
    And the request body property "$.appId" is set to a valid application ID
    And the request body property "$.edgeCloudZones" is not included
    And the request body property "$.kubernetesClusterRefs" is set to a list containing the ID of a non-existing Kubernetes cluster
    When the request "createAppDeployment" is sent
    Then the response status code is 422
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 422
    And the response property "$.code" is "EDGE_APPLICATION_MANAGEMENT.REFERENCED_RESOURCE_NOT_FOUND"
    And the response property "$.message" contains a user friendly text
  # Error 401
  @eam_createAppDeployment_401.1_missing_access_token
  Scenario: Missing access token
    Given the header "Authorization" is not included
    When the request "createAppDeployment" is sent
    Then the response status code is 401
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text
  # Errors 403
  @eam_createAppDeployment_403.1_missing_access_token_scope
  Scenario: Missing access token scope
    Given the header "Authorization" is set to an access token that does not include the required scope
    When the request "createAppDeployment" is sent
    Then the response status code is 403
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response header "Content-Type" is "application/json"
    And the response property "$.status" is 403
    And the response property "$.code" is "PERMISSION_DENIED"
    And the response property "$.message" contains a user friendly text
