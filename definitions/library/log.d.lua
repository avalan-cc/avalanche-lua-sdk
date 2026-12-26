---@meta

---Script console output and crash breadcrumbs.
---@class loglib
log = {}

---Writes the values to the script console at debug severity, separated by single spaces.
---
---Tables, functions, userdata and threads print as their type name in angle brackets.
---@param values any
function log.debug(values) end

---Writes the values to the script console at info severity, separated by single spaces.
---@param values any
function log.info(values) end

---Writes the values to the script console at warning severity, separated by single spaces.
---@param values any
function log.warn(values) end

---Writes the values to the script console at error severity, separated by single spaces. Does not raise.
---@param values any
function log.error(values) end

---Records a crash breadcrumb. It is not printed; it appears in the crash report if the process crashes later.
---
---`a` and `b` are two free values stored with the breadcrumb as whole numbers.
---@param tag string
---@param text string
---@param a number?
---@param b number?
function log.breadcrumb(tag, text, a, b) end

---Writes `text` to the script console at info severity and shows it as an on-screen diagnostic message.
---@param text string
function log.dev_notify(text) end
