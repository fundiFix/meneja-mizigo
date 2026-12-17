-- MENEJA MIZIGO: majedwali yaliyotenganishwa na ROK ORDER
-- Tumia SQL hii kama unahitaji kurejesha schema; majedwali haya tayari yaliundwa.

CREATE TABLE IF NOT EXISTS public.mizigo_permits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id),
  permit_no text NOT NULL,
  scan_code text,
  status text DEFAULT 'scan',
  quantity numeric DEFAULT 1,
  total_tons numeric NOT NULL,
  date date NOT NULL,
  notes text,
  scan_image text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mizigo_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id),
  permit_id uuid REFERENCES public.mizigo_permits(id) ON DELETE SET NULL,
  customer_name text NOT NULL,
  customer_phone text,
  destination text,
  quantity numeric DEFAULT 1,
  tons numeric NOT NULL,
  order_date date NOT NULL,
  status text DEFAULT 'pending',
  signature_data text,
  delivered_at timestamptz,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.mizigo_permits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mizigo_orders ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS mizigo_permits_owner_access ON public.mizigo_permits;
CREATE POLICY mizigo_permits_owner_access ON public.mizigo_permits
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS mizigo_orders_owner_access ON public.mizigo_orders;
CREATE POLICY mizigo_orders_owner_access ON public.mizigo_orders
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.mizigo_permits TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.mizigo_orders TO authenticated;
