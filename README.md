# spinel-oauth-x

Sign-in with X for [Spinel](https://github.com/matz/spinel) and
[CyberTrain](https://github.com/saeki-mototsune/CyberTrain): a provider for
[spinel-oauth](https://github.com/saeki-mototsune/spinel-oauth).

In a CyberTrain application, `cybertrain generate oauth x`
([how](https://github.com/saeki-mototsune/spinel-oauth#in-a-cybertrain-application))
adds this package and everything around it. Without CyberTrain:

```toml
[dependencies]
spinel-oauth = { git = "https://github.com/saeki-mototsune/spinel-oauth", ref = "v0.1.0" }
spinel-oauth-x = { git = "https://github.com/saeki-mototsune/spinel-oauth-x", ref = "v0.1.0" }
```

```ruby
require "spinel-oauth-x"

provider = SpinelOauth::XProvider.new(client_id, client_secret)
```

## Setting up X

In X's [developer console](https://console.x.com), set the app up for user
authentication:

- Type of app: **Web App** (a confidential client). Its OAuth 2.0 client id and
  secret are the two values above.
- Callback URL: `https://app.example.com/auth/x/callback`. For development, X
  takes `http://127.0.0.1:PORT/auth/x/callback`, not `localhost`.
- **Request email from users** on, for the address.

The provider asks for `tweet.read users.read users.email`; X wants the first two
for reading the profile. The X API is billed by use.

## What it gives

The address is X's `confirmed_email`, so the profile says it is verified. An
account without one gives no address.

## Development

`script/test` runs the tests against a checkout of spinel-oauth beside this
one, under Ruby and under Spinel.

## License

MIT, see [LICENSE](LICENSE).
