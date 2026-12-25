-- Supabase SQL Editor，初始化或修复首页统计。保留已有下载次数。
BEGIN;
CREATE TABLE IF NOT EXISTS public.downloads (
    filename text PRIMARY KEY,
    count integer NOT NULL DEFAULT 0,
    last_downloaded timestamptz DEFAULT now()
);

INSERT INTO public.downloads (filename, count, last_downloaded) VALUES
    ('TOPIK大作文范例100篇-中文翻译.pdf', 0, NULL),
    ('TOPIK必备词汇2017-初高中--正序版词汇表.pdf', 0, NULL)
ON CONFLICT (filename) DO NOTHING;

ALTER TABLE public.downloads ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS public_read ON public.downloads;
CREATE POLICY public_read ON public.downloads FOR SELECT TO anon
USING (filename IN ('TOPIK大作文范例100篇-中文翻译.pdf',
                    'TOPIK必备词汇2017-初高中--正序版词汇表.pdf'));
REVOKE ALL ON public.downloads FROM anon;
GRANT SELECT (filename, count) ON public.downloads TO anon;

CREATE OR REPLACE FUNCTION public.increment_download(fname text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    UPDATE public.downloads SET count = count + 1, last_downloaded = now()
    WHERE filename = fname AND filename IN (
        'TOPIK大作文范例100篇-中文翻译.pdf',
        'TOPIK必备词汇2017-初高中--正序版词汇表.pdf'
    );
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Unknown download';
    END IF;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.increment_download(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.increment_download(text) TO anon;
COMMIT;
