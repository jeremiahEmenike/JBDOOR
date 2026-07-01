insert into public.categories (name, slug, description, sort_order)
values
  ('Portes blindees', 'portes-blindees', 'Securite renforcee pour logements, bureaux et sites sensibles.', 10),
  ('Portes acoustiques', 'portes-acoustiques', 'Isolation phonique pour bureaux, hotels, logements et espaces professionnels.', 20),
  ('Portes standard', 'portes-standard', 'Gamme courante de portes modernes pour construction et renovation.', 30)
on conflict (slug) do update
set
  name = excluded.name,
  description = excluded.description,
  sort_order = excluded.sort_order,
  is_active = true;

insert into public.delivery_zones (
  name,
  slug,
  indicative_fee,
  requires_confirmation,
  description,
  sort_order
)
values
  ('Retrait boutique', 'retrait-boutique', 0, false, 'Retrait en boutique apres validation du paiement.', 10),
  ('Lome et environs', 'lome-et-environs', null, true, 'Frais variables selon le quartier, le livreur, le volume et le nombre de colis.', 20),
  ('Autres villes du Togo', 'autres-villes-togo', null, true, 'Frais a confirmer selon la destination et le transporteur.', 30),
  ('Dapaong', 'dapaong', 100000, true, 'Exemple indicatif pouvant atteindre 100 000 FCFA.', 40),
  ('Export international', 'export-international', null, true, 'Etude logistique obligatoire avec delai maritime indicatif de deux a trois mois.', 50)
on conflict (slug) do update
set
  name = excluded.name,
  indicative_fee = excluded.indicative_fee,
  requires_confirmation = excluded.requires_confirmation,
  description = excluded.description,
  sort_order = excluded.sort_order,
  is_active = true;

