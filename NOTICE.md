# Notices

- `tools/check`, `tools/goldens`, `.githooks` and the CI file come from Atrium, and
  `assets/icon/export.swift` from Lubdub. Both are ours, under the MIT licence.

What we plan to port, and from where, is in `docs/architecture.md`. Licence texts go here in the same
commit as the code.

## whatsapp-rust

Everything in `wire` and `crypt`, except `wire/node.blood`, `wire/account.blood`, `crypt/keys.blood`,
`crypt/prekeys.blood` and `crypt/record.blood`, and also `cipher/signature.blood`, is ported from
[whatsapp-rust](https://github.com/oxidezap/whatsapp-rust) v0.9.0
(commit `8574c261646cdfce780f0bb8a67dd592291852d2`). `goldens/crypt/historical.talk` holds its test
data, and `wire/tokens.blood` its list of words.

```
MIT License

Copyright (c) 2025 João Lucas de Oliveira Lopes

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
