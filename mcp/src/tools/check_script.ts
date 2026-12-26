import { z } from 'zod';
export const inputSchema = z.object({ path: z.string().min(1) });
export async function run(_input: z.infer<typeof inputSchema>) {
    return { ok: false, error: 'check_script: wire a language-server call here' };
}
