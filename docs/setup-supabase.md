# Setup Supabase JB DOOR

## 1. Variables d'environnement

Copier `.env.example` vers `.env.local`, puis renseigner les valeurs du projet Supabase :

```bash
VITE_SUPABASE_URL=https://your-project-ref.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
```

`VITE_SUPABASE_ANON_KEY` reste accepte en fallback si le projet utilise encore les anciennes cles anon.

## 2. Schema SQL

Executer la migration :

```text
supabase/migrations/20260701090000_initial_catalog_admin_storage.sql
```

Option A : coller le contenu dans le SQL Editor Supabase.

Option B : avec la CLI Supabase, lier le projet puis lancer :

```bash
supabase db push
```

La migration cree :

- `categories`
- `products`
- `product_images`
- `delivery_zones`
- `admins`
- la fonction `public.is_admin()`
- les policies RLS catalogue/admin
- le bucket public `product-images`
- les policies Storage pour lecture publique et ecriture admin

## 3. Premier administrateur

Creer d'abord l'utilisateur dans Supabase Auth, recuperer son UUID, puis executer :

```sql
insert into public.admins (user_id, email)
values ('00000000-0000-0000-0000-000000000000', 'admin@jbdoor.com');
```

Remplacer l'UUID et l'email par ceux du compte reel.

## 4. Convention images

Bucket : `product-images`

Chemin recommande :

```text
produits/{product_id}/{image_uuid}.webp
```

Les uploads sont limites aux images WebP, JPEG ou PNG de 5 Mo maximum. Convertir en WebP avant upload quand c'est possible.

