---@meta

---The network channel: latency and traffic figures, sending a net message, and the user and net message events. Flow 0 is outgoing, flow 1 is incoming. Times are seconds.
---@class netlib
net = {}

---Channel latency for `flow` in seconds.
---@param flow? integer
---@return number
function net.latency(flow) end

---Average data rate for `flow` in bytes per second.
---@param flow? integer
---@return number
function net.avg_bytes(flow) end

---Average packet rate for `flow` in packets per second.
---@param flow? integer
---@return number
function net.avg_packets(flow) end

---Average of the incoming and outgoing data rates in bytes per second.
---@return number
function net.bandwidth() end

---Choke for `flow`, 0..1.
---@param flow? integer
---@return number
function net.choke(flow) end

---Packet loss for `flow`, 0..1.
---@param flow? integer
---@return number
function net.packet_loss(flow) end

---Channel statistics.
---@return table
function net.stats() end

---Sends net message `name` with a fields table or a JSON string.
---@param name string
---@param fields any
---@return boolean?
---@return string? error
function net.send(name, fields) end

---A user message arrived; `message` is the decoded payload.
---@class Event_user_message_received : Event
local Event_user_message_received = {}

---@param handler fun(message: table, name: string, id: integer)
---@param opts? EventOptions
---@return Subscription
function Event_user_message_received:on(handler, opts) end

---@type Event_user_message_received
events.user_message_received = nil

---A net message arrived.
---@class Event_net_message_received : Event
local Event_net_message_received = {}

---@param handler fun(id: integer)
---@param opts? EventOptions
---@return Subscription
function Event_net_message_received:on(handler, opts) end

---@type Event_net_message_received
events.net_message_received = nil
