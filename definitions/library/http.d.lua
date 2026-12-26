---@meta

---Asynchronous HTTP requests and URL helpers.
---A request callback receives one table: `{status, ok, body, error, bytes, elapsed_ms, content_type, headers}`, plus `json` after `HttpRequest:accept_json`. `error` is nil unless the request failed.
---Requests need the capability `http`, except to the exact URL returned by `http.proxy_url`. A refused request still returns an id and reports the error "unauthorized-url" to its callback.
---@class httplib
http = {}

---Timeout of a request that sets none, in milliseconds.
http.DEFAULT_TIMEOUT_MS = 15000

---Longest timeout a request can set, in milliseconds.
http.MAX_TIMEOUT_MS = 120000

---Largest request body, in bytes.
http.MAX_BODY_BYTES = 131072

---A request being built, returned by `http.request`. Every method except `send` changes the request and returns it, so calls can be chained.
---@class HttpRequest
local HttpRequest = {}

---Sets the HTTP method. The default is "GET".
---@param verb string
---@return HttpRequest
function HttpRequest:method(verb) end

---Adds a request header.
---@param name string
---@param value string
---@return HttpRequest
function HttpRequest:header(name, value) end

---Sets the request body.
---@param text string
---@return HttpRequest
function HttpRequest:body(text) end

---Parses the response body as JSON into the `json` field of the callback's table. The field is absent when parsing fails.
---@return HttpRequest
function HttpRequest:accept_json() end

---Sets the timeout in milliseconds, clamped to 250..120000.
---@param timeout integer
---@return HttpRequest
function HttpRequest:timeout_ms(timeout) end

---Sends the request and returns its id for `http.cancel`.
---@param callback? function
---@return integer
function HttpRequest:send(callback) end

---Starts building a request. Nothing is sent until `HttpRequest:send`.
---
---```lua
---http.request(http.proxy_url()):method("POST"):body("{}"):accept_json():send(function(res)
---  if res.ok then log.info(res.status) end
---end)
---
---# gate=http unless url is http.proxy_url()
---```
---@param url string
---@return HttpRequest
function http.request(url) end

---Sends a GET request and returns its id. `headers` maps header names to strings.
---@param url string
---@param callback? function
---@param headers? table
---@return integer
function http.get(url, callback, headers) end

---Sends a POST request and returns its id. `headers` maps header names to strings.
---@param url string
---@param body string
---@param callback? function
---@param headers? table
---@return integer
function http.post(url, body, callback, headers) end

---Sends a PUT request and returns its id. `headers` maps header names to strings.
---@param url string
---@param body string
---@param callback? function
---@param headers? table
---@return integer
function http.put(url, body, callback, headers) end

---Sends a DELETE request and returns its id. `headers` maps header names to strings.
---@param url string
---@param callback? function
---@param headers? table
---@return integer
function http.delete(url, callback, headers) end

---Sends a HEAD request and returns its id. `headers` maps header names to strings.
---@param url string
---@param callback? function
---@param headers? table
---@return integer
function http.head(url, callback, headers) end

---Sends an OPTIONS request and returns its id. `headers` maps header names to strings.
---@param url string
---@param callback? function
---@param headers? table
---@return integer
function http.options(url, callback, headers) end

---Sends a request with any HTTP method and returns its id. `headers` maps header names to strings.
---@param method string
---@param url string
---@param body? string
---@param callback? function
---@param headers? table
---@return integer
function http.send(method, url, body, callback, headers) end

---Cancels a request, so its callback never runs. Returns false when it already finished or belongs to another script.
---@param id integer
---@return boolean
function http.cancel(id) end

---The Avalanche proxy URL that every script may call, or an empty string when there is none.
---@return string
function http.proxy_url() end

---How many requests are in progress, over all scripts.
---@return integer
function http.in_flight() end

---How many requests can be in progress at the same time, over all scripts. Further requests fail with the error "too-many-concurrent".
---@return integer
function http.max_concurrent() end

---Sets `http.max_concurrent`, clamped to 1..32. Returns false without changing it when the script is not trusted.
---@param count integer
---@return boolean
function http.set_max_concurrent(count) end

---Request totals over all scripts as `{sent, ok, failed, in_flight, bytes_up, bytes_down}`.
---@return table
function http.metrics() end

---Sets the totals of `http.metrics` to 0. Returns false without changing them when the script is not trusted.
---@return boolean
function http.reset_metrics() end

---Percent-encodes `text` for use in a URL.
---@param text string
---@return string
function http.url_encode(text) end

---Decodes percent-encoded text and turns `+` into a space.
---@param text string
---@return string
function http.url_decode(text) end

---Splits a URL into `{scheme, host, path, query, port}`. Missing text parts are empty strings. Without a port in the URL, `port` is 443 for https, 80 for http and 0 otherwise.
---@param url string
---@return table
function http.parse_url(url) end

---Replaces `&`, `<`, `>`, `"` and `'` with HTML entities.
---@param text string
---@return string
function http.escape_html(text) end

---Reverses `http.escape_html`. Other entities are left as they are.
---@param text string
---@return string
function http.unescape_html(text) end
