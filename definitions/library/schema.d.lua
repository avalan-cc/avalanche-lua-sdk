---@meta

---The game's schema system: classes, fields, enums and live field reads by class and field name. Layout queries (offsets, sizes, hashes, type parsing) need the `schema.raw_read` capability.
---@class schemalib
schema = {}

---Whether the schema system is ready.
---@return boolean
---@nodiscard
function schema.is_available() end

---Lookup cache figures `{entries, capacity}`; capacity is always 0.
---@return table
function schema.cache_stats() end

---Every schema class name.
---@return string[]
function schema.classes() end

---Number of schema classes.
---@return integer
function schema.class_count() end

---Whether class `class_name` exists.
---@param class_name string
---@return boolean
---@nodiscard
function schema.has_class(class_name) end

---Whether class `class_name` has field `field`.
---@param class_name string
---@param field string
---@return boolean
---@nodiscard
function schema.has_field(class_name, field) end

---Class summary `{name, size, has_chain, field_count}`, or nil.
---@param class_name string
---@return table?
function schema.class_info(class_name) end

---Members of schema enum `enum_name` as `{name = value}`.
---@param enum_name string
---@return table?
function schema.enum_values(enum_name) end

---Class names from `class_name` up through its base classes.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@return string[]?
function schema.class_chain(class_name) end

---Hash of class `class_name`.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@return integer?
function schema.class_hash(class_name) end

---Size of class `class_name` in bytes.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@return integer?
function schema.class_size(class_name) end

---Full layout of class `class_name`.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@return table?
function schema.dump_class(class_name) end

---Fields of class `class_name`.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@return table?
function schema.fields(class_name) end

---Offset of field `field` in class `class_name`.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@param field string
---@return integer?
function schema.offset(class_name, field) end

---Hash of field `field` in class `class_name`.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@param field string
---@return integer?
function schema.field_hash(class_name, field) end

---Field details `{offset, type, kind}`.
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@param field string
---@return table?
function schema.field_info(class_name, field) end

---Type name of field `field`, or "unknown".
---
---Requires capability `schema.raw_read`.
---@param class_name string
---@param field string
---@return string
function schema.field_type(class_name, field) end

---Kind of schema type `type_name`.
---
---Requires capability `schema.raw_read`.
---@param type_name string
---@return string
function schema.type_kind(type_name) end

---Element type and count of an inline array type.
---
---Requires capability `schema.raw_read`.
---@param type_name string
---@return string?
---@return integer?
function schema.array_element_type(type_name) end

---Element type of a `CUtlVector` type.
---
---Requires capability `schema.raw_read`.
---@param type_name string
---@return string?
function schema.vector_element_type(type_name) end

---Type a pointer type points to.
---
---Requires capability `schema.raw_read`.
---@param type_name string
---@return string?
function schema.pointee_type(type_name) end

---Reads field `field` of class `class_name` from an entity, or from an address. Entity targets need no capability; an address target or a pointer field needs `schema.raw_read`, checked at run time.
---@param target any
---@param class_name string
---@param field string
---@return any
function schema.read(target, class_name, field) end
