-- ============================================================
-- Update 0004: Cleanup leftovers after the 13-slide content update
-- Run once against an existing Supabase database.
-- Fully idempotent: safe to run multiple times.
-- DO NOT RUN AUTOMATICALLY: user must review and execute.
--
-- Touches only existing rows (no inserts, no deletes).
-- ============================================================

-- ------------------------------------------------------------
-- 1. Remove the stale badge "المربعات من 5 لـ 7"
--    It belonged to the removed "Outside" slide and is now shown
--    on three separate chapters (offline / billboards / video).
--    The component already hides the badge when badge_text is empty.
-- ------------------------------------------------------------
update public.chapters
set badge_text = null
where slug in ('offline', 'billboards', 'video')
  and badge_text is not null;

-- ------------------------------------------------------------
-- 2. Unpublish the leftover project
--    "تجربة Spa · فيتارو · أورورا" (old Outside project that was
--    moved to the video chapter in 0003).
--    The row is kept in place, only hidden from the public site.
-- ------------------------------------------------------------
update public.projects
set published = false
where title like 'تجربة Spa%'
  and published is distinct from false;

-- ------------------------------------------------------------
-- 3. Final slide copy
--    The final slide no longer shows the label
--    "المربع الثامن · النقلة الجاية" and no longer shows the two
--    legacy paragraphs. Only the three client paragraphs stay.
-- ------------------------------------------------------------
insert into public.site_settings (key, value)
values
  ('final_body_html', $final_body$<p class="final-soft-big hl-soft">ولسه.. اللعبة مخلصتش.</p>
<p>لأن كل مشروع جديد ممكن يكون نقلة جديدة، وممكن يكون <span class="hl-ladder">سُلم</span>، وممكن حتى يكون <span class="hl-snake">تعبان</span>.</p>
<p>ومين عارف.. يمكن <span class="hl-ladder">النقلة الجاية تكون معاك</span>.</p>$final_body$)
on conflict (key) do update set
  value = excluded.value;

-- Keep the old label text out of the database as well, the final
-- slide does not render a label anymore.
update public.chapters
set badge_text = null
where slug = 'final'
  and badge_text is not null;
