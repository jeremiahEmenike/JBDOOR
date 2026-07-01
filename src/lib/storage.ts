import { supabase } from "./supabase";

export const PRODUCT_IMAGES_BUCKET = "product-images";

export function getProductImageUrl(storagePath: string): string {
  const { data } = supabase.storage
    .from(PRODUCT_IMAGES_BUCKET)
    .getPublicUrl(storagePath);

  return data.publicUrl;
}

