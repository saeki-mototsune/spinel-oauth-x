# X's requests and its profile, as docs.x.com gives them.
require "spinel-oauth-x"
require "spinel-oauth/testing"
require_relative "support/check"

NOW = 1_800_000_000
BACK = "https://app.example/auth/x/callback"

def sign_in(transport, body)
  transport.queue_answer(200, "{\"token_type\":\"bearer\",\"expires_in\":7200,\"access_token\":\"tok\",\"scope\":\"users.read\"}")
  transport.queue_answer(200, body)
  client = SpinelOauth::Client.new(SpinelOauth::XProvider.new("cid", "sec"), transport)
  attempt = SpinelOauth::Attempt.new("x", "st", "ver", "", NOW)
  client.finish(attempt, "", BACK, SpinelOauth::CallbackQuery.new("c", "st", ""), NOW)
end

SpinelOauthTest.test "the authorize URL" do
  client = SpinelOauth::Client.new(SpinelOauth::XProvider.new("cid", "sec"), SpinelOauth::FakeTransport.new)
  attempt = SpinelOauth::Attempt.new("x", "st", "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk", "", NOW)
  assert_equal(
    "https://x.com/i/oauth2/authorize?response_type=code&client_id=cid" \
    "&redirect_uri=https%3A%2F%2Fapp.example%2Fauth%2Fx%2Fcallback&scope=tweet.read%20users.read%20users.email" \
    "&state=st&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256",
    client.authorize_url_for(attempt, BACK)
  )
  assert_equal("X", SpinelOauth::XProvider.new("", "").provider_label)
end

SpinelOauthTest.test "the token and the profile requests" do
  transport = SpinelOauth::FakeTransport.new
  sign_in(transport, "{\"data\":{\"id\":\"2244994945\",\"name\":\"X Dev\",\"username\":\"XDevelopers\"}}")
  token = transport.fake_requests[0]
  assert_equal("POST", token.request_verb)
  assert_equal("https://api.x.com/2/oauth2/token", token.request_url)
  assert_equal("Basic Y2lkOnNlYw==", token.request_header_map["Authorization"].to_s)
  assert_equal("grant_type=authorization_code&code=c&redirect_uri=https%3A%2F%2Fapp.example%2Fauth%2Fx%2Fcallback&code_verifier=ver",
               token.request_form_body)
  profile = transport.fake_requests[1]
  assert_equal("GET", profile.request_verb)
  assert_equal("https://api.x.com/2/users/me?user.fields=confirmed_email,profile_image_url", profile.request_url)
  assert_equal("Bearer tok", profile.request_header_map["Authorization"].to_s)
end

SpinelOauthTest.test "a profile with a confirmed address, and one without" do
  full = sign_in(SpinelOauth::FakeTransport.new,
                 "{\"data\":{\"id\":\"2244994945\",\"name\":\"X Dev\",\"username\":\"XDevelopers\"," \
                 "\"confirmed_email\":\"dev@example.com\",\"profile_image_url\":\"https://pbs.example/a.jpg\"}}").grant_profile
  assert_equal("2244994945", full.profile_uid)
  assert_equal("X Dev", full.profile_name)
  assert_equal("dev@example.com", full.profile_email)
  assert(full.profile_email_verified?)
  assert_equal("https://pbs.example/a.jpg", full.profile_image_url)
  bare = sign_in(SpinelOauth::FakeTransport.new, "{\"data\":{\"id\":\"1\",\"name\":\"N\"}}").grant_profile
  assert_equal("", bare.profile_email)
  refute(bare.profile_email_verified?)
end

SpinelOauthTest.test "an answer of errors only is refused" do
  message = begin
    sign_in(SpinelOauth::FakeTransport.new, "{\"errors\":[{\"title\":\"Forbidden\"}]}")
    ""
  rescue SpinelOauth::Error => e
    e.message
  end
  assert_equal("the profile has no id", message)
end

SpinelOauthTest.summary
