import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_screenshot';
export const description = 'Not served by current game builds (raises until a build adds screenshots). Live: capture a screenshot of the running game. Returns a base64 image blob.';
export const readOnly = true;

export const inputShape = {
    format: z.enum(['png', 'jpg']).optional().describe('png (default) or jpg.'),
    quality: z.number().int().min(1).max(100).optional().describe('JPG quality (1-100, default 85). Ignored for PNG.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await bridgeCall({
        op: 'screenshot.capture',
        args: { format: args.format ?? 'png', quality: args.quality ?? 85 },
    });
}
