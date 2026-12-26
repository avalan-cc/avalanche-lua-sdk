import { z, type ZodRawShape } from 'zod';

/**
 * Strict-parse tool args against the registered input shape.
 *
 * The MCP SDK registers tools with a raw `ZodRawShape` and wraps it as a
 * `.strip()` object, which silently drops unknown keys. Rubric 5 requires
 * unknown keys to be rejected at the tool boundary, so every tool's `run`
 * calls this helper before trusting its input.
 */
export function strictValidate<S extends ZodRawShape>(shape: S, input: unknown) {
    return z.object(shape).strict().parse(input);
}
