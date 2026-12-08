# linkedin-api

Use this package when a program posts a video on a LinkedIn Page by itself. It builds the address where a member signs in with LinkedIn, exchanges the code for tokens and refreshes them, finds the Pages the member administers, uploads a video in the parts LinkedIn gives, posts it with text as the Page, and lists the Page's latest posts. It goes out on an `HTTP.Client` you give it and keeps nothing between calls.

## Laws

- Every call goes to LinkedIn's REST API at `api.linkedin.com/rest` and names one version in `LinkedIn-Version` (`LinkedIn.API.Client.version` unless given) with Rest.li protocol 2.0.0; consent and tokens go to `www.linkedin.com/oauth/v2`.
- The token endpoint gets a form with the app's id and secret in it. A refresh token comes only to apps LinkedIn approved for one; its lifetime counts from the consent and a refresh does not extend it.
- Every call to the REST API sends its token in the Authorization header as `Bearer`, never in an address. A part of an upload goes to the address LinkedIn gave for it, without a token.
- `initialize`, `send`, `finalize` and `video` upload a video in the byte ranges LinkedIn gives; `send` gives the part's ETag, and `finalize` takes them in the order of the parts. Statuses are LinkedIn's own words, kept as strings.
- `post(_:author:video:access:)` writes the text in the little text format (`LinkedIn.API.commentary(_:)`: every reserved character escaped with a backslash, except a `#` that begins a word and stays a hashtag) and gives the post's URN; `LinkedIn.API.Post.address` is its address on LinkedIn.
- `posts(of:count:access:)` gives the Page's latest posts with the URN of their media, so a caller finds a post it made before.
- An answer outside 2xx is `Error.refused` with the status and LinkedIn's code and message, or its OAuth error and description.
