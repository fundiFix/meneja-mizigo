-- MENEJA MIZIGO: schema ya ziada ya wateja na historia ya oda
-- Inaacha tables za ROK ORDER bila kubadilishwa.

CREATE TABLE IF NOT EXISTS public.mizigo_customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id),
  name text NOT NULL,
  phone text,
  created_at timestamptz DEFAULT now()
);

-- Ongeza uhusiano wa oda na mteja bila kufuta taarifa za oda za zamani.
ALTER TABLE public.mizigo_orders
  ADD COLUMN IF NOT EXISTS customer_id uuid;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'mizigo_orders_customer_id_fkey'
      AND conrelid = 'public.mizigo_orders'::regclass
  ) THEN
    ALTER TABLE public.mizigo_orders
      ADD CONSTRAINT mizigo_orders_customer_id_fkey
      FOREIGN KEY (customer_id)
      REFERENCES public.mizigo_customers(id)
      ON DELETE SET NULL;
  END IF;
END $$;

-- Hamisha majina ya wateja waliopo tayari kutoka kwenye oda za zamani.
INSERT INTO public.mizigo_customers (user_id, name, phone)
SELECT
  o.user_id,
  MIN(TRIM(o.customer_name)) AS name,
  MAX(NULLIF(TRIM(o.customer_phone), '')) AS phone
FROM public.mizigo_orders o
WHERE o.customer_name IS NOT NULL
  AND TRIM(o.customer_name) <> ''
  AND o.user_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM public.mizigo_customers c
    WHERE c.user_id = o.user_id
      AND LOWER(TRIM(c.name)) = LOWER(TRIM(o.customer_name))
  )
GROUP BY o.user_id, LOWER(TRIM(o.customer_name));

-- Unganisha oda za zamani na rekodi za wateja zilizohamishwa.
UPDATE public.mizigo_orders o
SET customer_id = c.id
FROM public.mizigo_customers c
WHERE o.customer_id IS NULL
  AND o.user_id = c.user_id
  AND LOWER(TRIM(o.customer_name)) = LOWER(TRIM(c.name));

CREATE INDEX IF NOT EXISTS mizigo_customers_user_name_idx
  ON public.mizigo_customers (user_id, LOWER(name));
CREATE INDEX IF NOT EXISTS mizigo_orders_customer_id_idx
  ON public.mizigo_orders (customer_id);

ALTER TABLE public.mizigo_customers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS mizigo_customers_owner_access
  ON public.mizigo_customers;
CREATE POLICY mizigo_customers_owner_access
  ON public.mizigo_customers
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

GRANT SELECT, INSERT, UPDATE, DELETE
  ON public.mizigo_customers TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON public.mizigo_orders TO authenticated;
