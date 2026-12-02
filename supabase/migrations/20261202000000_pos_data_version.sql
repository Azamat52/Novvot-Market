-- Katalog yoki savdo o'zgarganda yangi versiyani tranzaksiya bilan birga saqlaymiz.
INSERT INTO public.app_settings (key, value) VALUES ('posDataVersion', to_jsonb(gen_random_uuid()))
ON CONFLICT (key) DO NOTHING;

CREATE OR REPLACE FUNCTION public.bump_pos_data_version() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
  UPDATE public.app_settings SET value = to_jsonb(gen_random_uuid()) WHERE key = 'posDataVersion';
  RETURN NULL;
END;
$$;

DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['categories','products','pos_sales','pos_sale_items'] LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS refresh_pos_version ON public.%I', table_name);
    EXECUTE format('CREATE TRIGGER refresh_pos_version AFTER INSERT OR UPDATE OR DELETE OR TRUNCATE ON public.%I FOR EACH STATEMENT EXECUTE FUNCTION public.bump_pos_data_version()', table_name);
  END LOOP;
END;
$$;
