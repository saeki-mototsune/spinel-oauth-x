# spinel-oauth-x: sign-in with X (OAuth 2.0 with PKCE), a provider for
# spinel-oauth.
require "spinel-oauth"

module SpinelOauth
  # https://docs.x.com/fundamentals/authentication/oauth-2-0/authorization-code
  # The client is a "Web App" (confidential) in X's developer console: the
  # token request carries HTTP Basic authentication as well as the PKCE
  # verifier. X's codes expire after 30 seconds.
  class XProvider < Provider
    # @return [String]
    def provider_name = "x"

    # @return [String]
    def provider_label = "X"

    # @return [String]
    def authorize_endpoint = "https://x.com/i/oauth2/authorize"

    # @return [String]
    def token_endpoint = "https://api.x.com/2/oauth2/token"

    # @return [String]
    def profile_endpoint = "https://api.x.com/2/users/me?user.fields=confirmed_email,profile_image_url"

    # /2/users/me asks for tweet.read beside users.read; users.email gives
    # confirmed_email.
    # @return [String]
    def scope_text = "tweet.read users.read users.email"

    # The profile is under "data". confirmed_email is an address X has
    # confirmed; it is missing when the account has none.
    # @return [Profile]
    def read_profile(document)
      user = document.field_document("data")
      # Bound first: spinel-oauth's NOTES.md rule 58.
      uid = user.field_text("id")
      full_name = user.field_text("name")
      email = user.field_text("confirmed_email")
      image = user.field_text("profile_image_url")
      Profile.new(uid, full_name, email, !email.empty?, image)
    end
  end
end
