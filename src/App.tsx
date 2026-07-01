import { useEffect, useMemo, useState } from "react";
import { getMissingSupabaseEnv, hasSupabaseConfig } from "./lib/env";
import { supabase } from "./lib/supabase";
import { PRODUCT_IMAGES_BUCKET } from "./lib/storage";

type Category = {
  id: string;
  name: string;
  slug: string;
  sort_order: number;
};

function App() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [loadState, setLoadState] = useState<"idle" | "loading" | "ready" | "error">(
    "idle",
  );
  const missingEnv = useMemo(() => getMissingSupabaseEnv(), []);

  useEffect(() => {
    if (!hasSupabaseConfig) {
      return;
    }

    async function loadCategories() {
      setLoadState("loading");

      const { data, error } = await supabase
        .from("categories")
        .select("id,name,slug,sort_order")
        .eq("is_active", true)
        .order("sort_order", { ascending: true });

      if (error) {
        console.error(error);
        setLoadState("error");
        return;
      }

      setCategories(data ?? []);
      setLoadState("ready");
    }

    void loadCategories();
  }, []);

  return (
    <main className="min-h-screen bg-[#f7f4ef] text-[#172033]">
      <section className="mx-auto flex min-h-screen w-full max-w-6xl flex-col justify-center px-5 py-10">
        <div className="grid gap-8 lg:grid-cols-[1.1fr_0.9fr] lg:items-center">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.18em] text-[#9b6b35]">
              Socle technique
            </p>
            <h1 className="mt-4 max-w-3xl text-4xl font-semibold leading-tight text-[#162030] sm:text-5xl">
              JB DOOR est pret pour React, Tailwind et Supabase.
            </h1>
            <p className="mt-5 max-w-2xl text-lg leading-8 text-[#4b5870]">
              Le projet charge le client Supabase cote navigateur, expose les
              variables d'environnement attendues et pointe vers le bucket{" "}
              <span className="font-semibold text-[#162030]">
                {PRODUCT_IMAGES_BUCKET}
              </span>
              .
            </p>
          </div>

          <div className="rounded-lg border border-[#ded6ca] bg-white p-5 shadow-sm">
            <h2 className="text-base font-semibold text-[#162030]">
              Verification rapide
            </h2>
            <dl className="mt-4 space-y-3 text-sm">
              <StatusRow
                label="Variables Supabase"
                value={hasSupabaseConfig ? "configurees" : missingEnv.join(", ")}
                ok={hasSupabaseConfig}
              />
              <StatusRow
                label="Bucket images"
                value={PRODUCT_IMAGES_BUCKET}
                ok
              />
              <StatusRow
                label="Catalogue"
                value={
                  !hasSupabaseConfig
                    ? "en attente du .env.local"
                    : loadState === "ready"
                      ? `${categories.length} categorie(s)`
                      : loadState
                }
                ok={loadState === "ready"}
              />
            </dl>
          </div>
        </div>

        <div className="mt-10 grid gap-4 md:grid-cols-3">
          {["Portes blindees", "Portes acoustiques", "Portes standard"].map(
            (label) => (
              <article
                className="rounded-lg border border-[#ded6ca] bg-white p-5 shadow-sm"
                key={label}
              >
                <p className="text-sm font-medium text-[#9b6b35]">Categorie</p>
                <h2 className="mt-2 text-xl font-semibold text-[#162030]">
                  {label}
                </h2>
              </article>
            ),
          )}
        </div>
      </section>
    </main>
  );
}

function StatusRow({
  label,
  ok,
  value,
}: {
  label: string;
  ok: boolean;
  value: string;
}) {
  return (
    <div className="flex items-start justify-between gap-4 border-t border-[#eee8df] pt-3 first:border-t-0 first:pt-0">
      <dt className="font-medium text-[#4b5870]">{label}</dt>
      <dd className={ok ? "text-right text-emerald-700" : "text-right text-amber-700"}>
        {value}
      </dd>
    </div>
  );
}

export default App;

