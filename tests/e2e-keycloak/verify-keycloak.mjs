#!/usr/bin/env node
/**
 * Live Keycloak 26 Admin REST API verification script for terraform-keycloak-23pass.
 * Queries the real ephemeral Keycloak container provisioned by Terraform and asserts
 * all RBAC groups, OIDC SSO client & mappers, SAML 2.0 SSO client & mappers, and
 * 23Pass upstream OIDC Identity Provider broker & 4 claim importer mappers.
 */

import assert from "node:assert/strict";

const KEYCLOAK_URL = (process.env.KEYCLOAK_URL || "http://127.0.0.1:8080").replace(/\/$/, "");
const ADMIN_USER = process.env.KEYCLOAK_ADMIN_USERNAME || "admin";
const ADMIN_PASSWORD = process.env.KEYCLOAK_ADMIN_PASSWORD;
const REALM = process.env.TEST_REALM_NAME || "pass23-e2e";
const OIDC_ORG_SLUG = process.env.OIDC_ORG_SLUG || "e2e-oidc";
const SAML_ORG_SLUG = process.env.SAML_ORG_SLUG || "e2e-saml";

assert.ok(ADMIN_PASSWORD, "KEYCLOAK_ADMIN_PASSWORD env var must be set");

const EXPECTED_RBAC_GROUPS = [
  "23pass-owners",
  "23pass-admins",
  "23pass-developers",
  "23pass-identity-operators",
  "23pass-auditors",
  "23pass-sso-admins",
  "23pass-billing-admins",
  "23pass-billing-viewers",
  "23pass-members",
  "23pass-verify-admins",
  "23pass-verify-viewers",
  "23pass-vault-admins",
  "23pass-vault-viewers",
  "23pass-aml-admins",
  "23pass-aml-viewers",
];

async function getAdminToken() {
  const body = new URLSearchParams({
    client_id: "admin-cli",
    grant_type: "password",
    username: ADMIN_USER,
    password: ADMIN_PASSWORD,
  });

  const res = await fetch(`${KEYCLOAK_URL}/realms/master/protocol/openid-connect/token`, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body,
  });

  assert.equal(res.status, 200, `Failed to obtain admin token (HTTP ${res.status})`);
  const json = await res.json();
  assert.ok(json.access_token, "Admin token response missing access_token");
  return json.access_token;
}

async function adminGet(token, path) {
  const res = await fetch(`${KEYCLOAK_URL}${path}`, {
    headers: { Authorization: `Bearer ${token}`, Accept: "application/json" },
  });
  assert.equal(res.status, 200, `GET ${path} returned HTTP ${res.status}`);
  return res.json();
}

async function main() {
  const token = await getAdminToken();
  console.log(`Authenticated against live Keycloak Admin API at ${KEYCLOAK_URL}`);

  // 1. Verify all 15 RBAC groups exist in the realm
  const groups = await adminGet(token, `/admin/realms/${encodeURIComponent(REALM)}/groups?max=100`);
  const groupNames = new Set(groups.map((g) => g.name));
  for (const expectedGroup of EXPECTED_RBAC_GROUPS) {
    assert.ok(
      groupNames.has(expectedGroup),
      `Missing expected RBAC group "${expectedGroup}" in realm "${REALM}". Found: ${[...groupNames].join(", ")}`
    );
  }
  assert.equal(
    EXPECTED_RBAC_GROUPS.length,
    15,
    "Expected canonical RBAC group count to be 15"
  );
  console.log(`PASS [1/4]: All 15 canonical 23Pass/23Verify/23Vault/23AML RBAC groups verified in realm "${REALM}"`);

  // 2. Verify OIDC SSO client + PKCE S256 + callback URI + groups mapper
  const expectedOidcClientId = `23pass-${OIDC_ORG_SLUG}`;
  const oidcClients = await adminGet(
    token,
    `/admin/realms/${encodeURIComponent(REALM)}/clients?clientId=${encodeURIComponent(expectedOidcClientId)}`
  );
  assert.equal(oidcClients.length, 1, `Expected exactly 1 OIDC client "${expectedOidcClientId}"`);
  const oidcClient = oidcClients[0];
  assert.equal(oidcClient.protocol, "openid-connect", "OIDC client protocol must be openid-connect");
  assert.equal(oidcClient.publicClient, false, "OIDC client must be CONFIDENTIAL (publicClient=false)");
  assert.equal(oidcClient.bearerOnly, false, "OIDC client must not be bearerOnly");
  assert.equal(oidcClient.standardFlowEnabled, true, "OIDC client must enable standardFlowEnabled");
  assert.equal(oidcClient.implicitFlowEnabled, false, "OIDC client must disable implicitFlowEnabled");
  assert.equal(oidcClient.directAccessGrantsEnabled, false, "OIDC client must disable directAccessGrantsEnabled");
  assert.equal(
    oidcClient.attributes?.["pkce.code.challenge.method"],
    "S256",
    "OIDC client must enforce pkce.code.challenge.method = S256"
  );
  assert.ok(
    Array.isArray(oidcClient.redirectUris) &&
      oidcClient.redirectUris.includes("https://app.23pass.com.au/api/auth/dashboard/sso/oidc/callback"),
    `OIDC client redirectUris missing exact 23Pass callback URI: ${JSON.stringify(oidcClient.redirectUris)}`
  );

  const oidcMappers = await adminGet(
    token,
    `/admin/realms/${encodeURIComponent(REALM)}/clients/${encodeURIComponent(oidcClient.id)}/protocol-mappers/models`
  );
  const groupsMapper = oidcMappers.find(
    (m) => m.name === "23pass-groups" && m.protocolMapper === "oidc-group-membership-mapper"
  );
  assert.ok(groupsMapper, "OIDC client missing 23pass-groups oidc-group-membership-mapper");
  assert.equal(groupsMapper.config?.["claim.name"], "groups", "OIDC groups mapper must emit claim.name = groups");
  assert.equal(groupsMapper.config?.["full.path"], "false", "OIDC groups mapper must set full.path = false");
  assert.equal(groupsMapper.config?.["id.token.claim"], "true", "OIDC groups mapper must include groups in ID token");
  assert.equal(groupsMapper.config?.["access.token.claim"], "true", "OIDC groups mapper must include groups in Access token");
  assert.equal(groupsMapper.config?.["userinfo.token.claim"], "true", "OIDC groups mapper must include groups in UserInfo");
  console.log(`PASS [2/4]: OIDC SSO client "${expectedOidcClientId}" (CONFIDENTIAL, PKCE S256, callback URI, groups mapper) verified`);

  // 3. Verify SAML 2.0 SSO client + RSA_SHA256 signing + exact ACS URL + mappers
  const expectedSamlEntityId = `https://app.23pass.com.au/api/auth/dashboard/sso/saml/metadata/${SAML_ORG_SLUG}`;
  const expectedSamlAcsUrl = `https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/${SAML_ORG_SLUG}`;
  const samlClients = await adminGet(
    token,
    `/admin/realms/${encodeURIComponent(REALM)}/clients?clientId=${encodeURIComponent(expectedSamlEntityId)}`
  );
  assert.equal(samlClients.length, 1, `Expected exactly 1 SAML client "${expectedSamlEntityId}"`);
  const samlClient = samlClients[0];
  assert.equal(samlClient.protocol, "saml", "SAML client protocol must be saml");
  assert.equal(
    samlClient.attributes?.["saml.signature.algorithm"],
    "RSA_SHA256",
    "SAML client must use saml.signature.algorithm = RSA_SHA256"
  );
  assert.equal(
    samlClient.attributes?.["saml.server.signature"],
    "true",
    "SAML client must sign documents (saml.server.signature = true)"
  );
  assert.equal(
    samlClient.attributes?.["saml.assertion.signature"],
    "true",
    "SAML client must sign assertions (saml.assertion.signature = true)"
  );
  assert.equal(
    samlClient.attributes?.["saml_assertion_consumer_url_post"],
    expectedSamlAcsUrl,
    `SAML client must configure exact POST ACS URL (${expectedSamlAcsUrl})`
  );
  assert.ok(
    Array.isArray(samlClient.redirectUris) && samlClient.redirectUris.includes(expectedSamlAcsUrl),
    `SAML client redirectUris missing exact ACS URL: ${JSON.stringify(samlClient.redirectUris)}`
  );

  const samlMappers = await adminGet(
    token,
    `/admin/realms/${encodeURIComponent(REALM)}/clients/${encodeURIComponent(samlClient.id)}/protocol-mappers/models`
  );
  const samlGroupsMapper = samlMappers.find(
    (m) => m.name === "23pass-saml-groups" && m.protocolMapper === "saml-group-membership-mapper"
  );
  assert.ok(samlGroupsMapper, "SAML client missing 23pass-saml-groups mapper");
  assert.equal(samlGroupsMapper.config?.["attribute.name"], "groups", "SAML groups mapper must emit attribute.name = groups");
  console.log(`PASS [3/4]: SAML 2.0 SSO client "${expectedSamlEntityId}" (RSA_SHA256 signing, exact ACS URL, groups mapper) verified`);

  // 4. Verify 23Pass upstream OIDC Identity Provider broker + 4 attribute importer mappers
  const idp = await adminGet(
    token,
    `/admin/realms/${encodeURIComponent(REALM)}/identity-provider/instances/23pass`
  );
  assert.equal(idp.alias, "23pass", "Expected broker IdP alias 23pass");
  assert.equal(idp.providerId, "oidc", "Expected broker IdP providerId oidc");
  assert.equal(idp.enabled, true, "Expected broker IdP enabled = true");
  assert.equal(idp.storeToken, false, "Expected broker IdP storeToken = false");
  assert.equal(idp.config?.validateSignature, "true", "Expected broker IdP config.validateSignature = true");
  assert.equal(idp.config?.issuer, "https://auth.23pass.com", "Expected broker IdP issuer = https://auth.23pass.com");
  assert.equal(idp.config?.pkceEnabled, "true", "Expected broker IdP config.pkceEnabled = true");
  assert.equal(idp.config?.pkceMethod, "S256", "Expected broker IdP config.pkceMethod = S256");

  const idpMappers = await adminGet(
    token,
    `/admin/realms/${encodeURIComponent(REALM)}/identity-provider/instances/23pass/mappers`
  );
  const expectedClaimMappings = {
    kyc_strength: "pass23_kyc_strength",
    kyc_lane: "pass23_kyc_lane",
    country: "pass23_country",
    hardware_key_verified: "pass23_hardware_key_verified",
  };
  for (const [claimName, userAttribute] of Object.entries(expectedClaimMappings)) {
    const mapper = idpMappers.find(
      (m) =>
        m.identityProviderMapper === "oidc-user-attribute-idp-mapper" &&
        m.config?.claim === claimName &&
        m.config?.["user.attribute"] === userAttribute
    );
    assert.ok(
      mapper,
      `Broker IdP missing attribute importer mapper for claim "${claimName}" -> "${userAttribute}". Found: ${JSON.stringify(idpMappers)}`
    );
  }
  console.log("PASS [4/4]: 23Pass upstream OIDC broker (validateSignature=true, storeToken=false, PKCE S256, 4 claim mappers) verified");
  console.log("ALL LIVE KEYCLOAK 26 E2E ASSERTIONS PASSED!");
}

main().catch((err) => {
  console.error("LIVE KEYCLOAK E2E VERIFICATION FAILED:", err);
  process.exit(1);
});
