---@meta

---Build information, runtime features, system clock and environment.
---@class syslib
sys = {}

---The build type of the running DLL: "dev" or "prod".
---@return string
function sys.build() end

---The processor architecture of the running DLL. Always "x64".
---@return string
function sys.arch() end

---The runtime environment as `{build, arch, trusted, script, dll}`. `trusted` and `script` describe the calling script.
---@return table
function sys.env() end

---Names of the features the running build supports.
---@return string[]
function sys.features() end

---Whether the running build supports `feature`. Use `script.has_capability` for gated capabilities.
---@param feature string
---@return boolean
---@nodiscard
function sys.has_feature(feature) end

---The version of `feature` as "major.minor", or nil when the feature is unknown.
---@param feature string
---@return string?
function sys.version(feature) end

---The major version of `feature`, or 0 when the feature is unknown.
---@param feature string
---@return integer
function sys.version_major(feature) end

---The minor version of `feature`, or 0 when the feature is unknown.
---@param feature string
---@return integer
function sys.version_minor(feature) end

---Seconds since the system started. It never runs backwards and does not depend on game time. Use `os.time` for the date.
---@return number
function sys.time() end

---Milliseconds since the system started. Same clock as `sys.time`.
---@return number
function sys.time_ms() end

---A non-negative integer drawn once per game process. It is predictable, so do not use it for security.
---@return integer
function sys.session_seed() end

---The Windows user name, or "unknown" when it cannot be read.
---@return string
function sys.username() end

---The folder of the game executable without a trailing slash, or an empty string when it cannot be read.
---@return string
function sys.game_dir() end

---Whether script developer mode is on. Scripts set it with `sys.set_dev_mode`; it is unrelated to `sys.build`.
---@return boolean
---@nodiscard
function sys.is_dev_mode() end

---Turns script developer mode on or off for all scripts.
---@param enabled boolean
function sys.set_dev_mode(enabled) end
