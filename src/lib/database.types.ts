export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

type Timestamp = string;

export type Database = {
  public: {
    Tables: {
      admins: {
        Row: {
          user_id: string;
          email: string | null;
          created_at: Timestamp;
        };
        Insert: {
          user_id: string;
          email?: string | null;
          created_at?: Timestamp;
        };
        Update: {
          user_id?: string;
          email?: string | null;
          created_at?: Timestamp;
        };
      };
      categories: {
        Row: {
          id: string;
          name: string;
          slug: string;
          description: string | null;
          sort_order: number;
          is_active: boolean;
          created_at: Timestamp;
          updated_at: Timestamp;
        };
        Insert: {
          id?: string;
          name: string;
          slug: string;
          description?: string | null;
          sort_order?: number;
          is_active?: boolean;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
        Update: {
          id?: string;
          name?: string;
          slug?: string;
          description?: string | null;
          sort_order?: number;
          is_active?: boolean;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
      };
      delivery_zones: {
        Row: {
          id: string;
          name: string;
          slug: string;
          indicative_fee: number | null;
          requires_confirmation: boolean;
          description: string | null;
          sort_order: number;
          is_active: boolean;
          created_at: Timestamp;
          updated_at: Timestamp;
        };
        Insert: {
          id?: string;
          name: string;
          slug: string;
          indicative_fee?: number | null;
          requires_confirmation?: boolean;
          description?: string | null;
          sort_order?: number;
          is_active?: boolean;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
        Update: {
          id?: string;
          name?: string;
          slug?: string;
          indicative_fee?: number | null;
          requires_confirmation?: boolean;
          description?: string | null;
          sort_order?: number;
          is_active?: boolean;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
      };
      product_images: {
        Row: {
          id: string;
          product_id: string;
          storage_path: string;
          public_url: string | null;
          alt: string | null;
          is_primary: boolean;
          sort_order: number;
          created_at: Timestamp;
          updated_at: Timestamp;
        };
        Insert: {
          id?: string;
          product_id: string;
          storage_path: string;
          public_url?: string | null;
          alt?: string | null;
          is_primary?: boolean;
          sort_order?: number;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
        Update: {
          id?: string;
          product_id?: string;
          storage_path?: string;
          public_url?: string | null;
          alt?: string | null;
          is_primary?: boolean;
          sort_order?: number;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
      };
      products: {
        Row: {
          id: string;
          category_id: string;
          name: string;
          slug: string;
          reference: string | null;
          description: string | null;
          materials: string | null;
          dimensions: string | null;
          options: Json;
          price: number;
          stock: number;
          lead_time: string | null;
          is_active: boolean;
          created_at: Timestamp;
          updated_at: Timestamp;
        };
        Insert: {
          id?: string;
          category_id: string;
          name: string;
          slug: string;
          reference?: string | null;
          description?: string | null;
          materials?: string | null;
          dimensions?: string | null;
          options?: Json;
          price: number;
          stock?: number;
          lead_time?: string | null;
          is_active?: boolean;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
        Update: {
          id?: string;
          category_id?: string;
          name?: string;
          slug?: string;
          reference?: string | null;
          description?: string | null;
          materials?: string | null;
          dimensions?: string | null;
          options?: Json;
          price?: number;
          stock?: number;
          lead_time?: string | null;
          is_active?: boolean;
          created_at?: Timestamp;
          updated_at?: Timestamp;
        };
      };
    };
    Views: Record<string, never>;
    Functions: {
      is_admin: {
        Args: Record<string, never>;
        Returns: boolean;
      };
    };
    Enums: Record<string, never>;
    CompositeTypes: Record<string, never>;
  };
};

