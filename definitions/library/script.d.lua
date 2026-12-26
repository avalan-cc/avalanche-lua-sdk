---@meta

---Information about the calling script and the API it runs against.
---@class scriptlib
script = {}

---The API version of the running build. Compare it with the version a script was written for.
---
---```lua
---if script.api_version() < 2 then return end
---```
---@return integer
function script.api_version() end

---The name of the calling script.
---@return string
function script.name() end

---Whether the calling script is trusted and can hold gated capabilities.
---@return boolean
---@nodiscard
function script.is_trusted() end

---Whether the calling script holds `capability`.
---@param capability string
---@return boolean
---@nodiscard
function script.has_capability(capability) end
