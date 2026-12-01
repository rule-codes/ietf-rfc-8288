# ietf-rfc-8288

Use this package when you need to read the links in an HTTP Link header, for example to follow `next` pages in a paginated API. Start from `IETF.RFC.`8288`.Link.Parse`, and read each `IETF.RFC.`8288`.Link` it returns.

## Laws

- Every Link field in the headers is read, whatever the case of its name, and every comma-separated link in each field. Links come back in the order they appear. Empty list members are skipped.
- One malformed link fails the whole parse. No partial list is returned.
- The target must be a valid URI reference. A relative target is kept as written and is not resolved against any base, and an anchor parameter is kept as data without changing the link's context.
- A parameter value is a token or a quoted string. Quoted pairs are unescaped, and commas and semicolons inside quotes stay part of the value. A parameter without an equals sign has no value.
- Parameter names compare case-insensitively. Only the first `rel` parameter sets `IETF.RFC.`8288`.Link.relations`. Later ones stay in `IETF.RFC.`8288`.Link.parameters`.
- A `rel` value holds one or more relation types separated by spaces. A registered type, such as `next`, starts with a letter and compares case-insensitively. Any other relation type must be an absolute URI with a scheme. Anything else is refused.
