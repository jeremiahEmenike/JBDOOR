const env = import.meta.env;

export const supabaseUrl = env.VITE_SUPABASE_URL ?? "";
export const supabasePublishableKey =
  env.VITE_SUPABASE_PUBLISHABLE_KEY ?? env.VITE_SUPABASE_ANON_KEY ?? "";

export const hasSupabaseConfig = Boolean(supabaseUrl && supabasePublishableKey);

export function getMissingSupabaseEnv(): string[] {
  const missing: string[] = [];

  if (!supabaseUrl) {
    missing.push("VITE_SUPABASE_URL");
  }

  if (!supabasePublishableKey) {
    missing.push("VITE_SUPABASE_PUBLISHABLE_KEY");
  }

  return missing;
}

