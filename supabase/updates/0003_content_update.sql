-- ============================================================
-- Update 0003: Content & Chapters update (13 slides layout)
-- Run once against an existing Supabase database.
-- Fully idempotent: safe to run multiple times.
-- DO NOT RUN AUTOMATICALLY: user must review and execute.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Ensure brands table and projects.brand_id exist
-- ------------------------------------------------------------
create table if not exists public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_path text not null default '',
  position integer not null default 0,
  published boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists brands_position_idx on public.brands (position);
create index if not exists brands_published_idx on public.brands (published);

alter table public.projects
  add column if not exists brand_id uuid references public.brands(id) on delete set null;

create index if not exists projects_brand_id_idx on public.projects (brand_id);

alter table public.brands enable row level security;

drop policy if exists "brands_public_read" on public.brands;
create policy "brands_public_read"
  on public.brands for select
  to anon, authenticated
  using (published = true or public.is_admin());

drop policy if exists "brands_admin_insert" on public.brands;
create policy "brands_admin_insert"
  on public.brands for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "brands_admin_update" on public.brands;
create policy "brands_admin_update"
  on public.brands for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "brands_admin_delete" on public.brands;
create policy "brands_admin_delete"
  on public.brands for delete
  to authenticated
  using (public.is_admin());

-- ------------------------------------------------------------
-- 2. Update Chapters (news, seo, website, social)
-- ------------------------------------------------------------

-- News
update public.chapters
set
  title = 'الكتابة الصحفية',
  position = 1,
  square_number = 3,
  target_square = 22,
  kind = 'ladder',
  badge_text = '↑ سُلَّم · نقلة إيجابية',
  story_html = $news_story$<p>دي كانت أول مرة أتعامل فيها مع الكتابة باعتبارها <span class="hl-soft">شغل حقيقي</span>. أخبار لازم تتكتب في وقتها، معلومات لازم اتأكد منها، ومصادر حقيقية لازم أتعامل معاها.</p>
<p>اشتغلت على أخبار وتقارير وتغطيات ميدانية في أماكن مختلفة، وكل مرة كنت بتعلم إزاي <span class="hl-ladder">أجمع المعلومات، أراجعها، وأحولها لمحتوى واضح ودقيق.</span></p>
<p>ومع التغطيات الميدانية، بدأت أتعلم حاجة مختلفة تماماً عن الكتابة لوحدي وهي إزاي أشتغل وسط فريق وأكون جزء من دورة شغل حقيقية. كان لازم <span class="hl-soft">أفهم المطلوب</span>، <span class="hl-ladder">ألتزم بالوقت، أعرف أسأل مين، وإيه المعلومات اللي محتاجها</span>، وأكون مسئولة عن الجزء اللي عليا.</p>
<div class="story-highlight-box">ومن هنا بدأت أفهم إن الكتابة مش مجرد مهارة، دي منظومة شغل بتعتمد على <span class="hl-soft">الدقة والالتزام والمسئولية.</span></div>$news_story$,
  next_html = $news_next$<div class="next-card">
  <p class="next-big-lead">دي كانت <span class="hl-ladder">أول نقلة في اللعبة،</span></p>
  <p class="next-sub">ويمكن وقتها مكنتش أعرف أنا رايحة لفين، لكن كنت بدأت أتحرك.</p>
  <div class="next-divider"></div>
  <p class="next-white-big">مهتم تعرف روحت لفين؟</p>
  <p class="next-soft-bigger hl-soft">طب ما تيجي نشوف.</p>
</div>$news_next$,
  published = true
where slug = 'news';

-- SEO
update public.chapters
set
  title = 'SEO Articles',
  position = 2,
  square_number = 38,
  target_square = 14,
  kind = 'snake',
  badge_text = '↓ تعبان · رجعتني شوية لورا',
  story_html = $seo_story$<p>هنا قابلت <span class="hl-snake">أول تعبان في الرحلة</span>، بعد الكتابة الإخبارية، دخلت عالم الـ <span class="hl-soft">SEO</span>، وهنا اكتشفت إن الكتابة ليها لعبة تانية بقواعد مختلفة.</p>
<p>المقال مش بس لازم يكون مكتوب كويس، كان لازم أفهم الناس بتدور على إيه، وإزاي أستخدم الـ <span class="hl-ladder">Keywords</span>، وإزاي أخلي المحتوى يوصل للشخص الصح.</p>
<p>في البداية، غلطت كتير واتعدل عليا أكتر، وكنت بسمع محاضرات، أذاكر، أجرب اللي اتعلمته، وكل أسبوع كان عندي تقييم أعرف منه إيه اللي محتاجة أشتغل عليه. كانت مرحلة فيها تجارب كتير، ومرات كنت بحس إني برجع خطوة، لكن <span class="hl-ladder">مع كل تعديل وتقييم كنت بفهم أكتر وبعرف أكتب بشكل مختلف.</span></p>
<div class="story-highlight-box">ومن هنا بدأت أفهم إن المحتوى مش بس كلام مكتوب بشكل كويس، لازم يكون وراه <span class="hl-soft">هدف، وبحث، وفهم حقيقي للناس اللي بنكتب ليها.</span></div>$seo_story$,
  next_html = $seo_next$<div class="next-card">
  <p class="next-sub">التعبان ده <span class="hl-snake">رجعني شوية لورا</span>، بس علمني ألعب بشكل مختلف، ومن هنا بدأت أشوف إن اللعبة أكبر من مجرد الكتابة.</p>
  <div class="next-divider"></div>
  <p class="next-soft-big hl-soft">واتنقلت للمربع التالت.</p>
  <p class="next-white-big">وده بقى مرحلة جديدة خالص.</p>
</div>$seo_next$,
  published = true
where slug = 'seo';

-- Website Content
update public.chapters
set
  title = 'Website Content',
  position = 3,
  square_number = 16,
  target_square = 47,
  kind = 'ladder',
  badge_text = '↑ سُلَّم · نقلني لـ Freelance',
  story_html = $website_story$<p>هنا بدأت أكتب للموقع، بس مش مقالات. بعد الـ <span class="hl-soft">SEO</span>، بدأت أشتغل على نوع مختلف من المحتوى، وهو <span class="hl-ladder">محتوى المواقع الإلكترونية.</span></p>
<p>هنا الموضوع كان أكبر من كتابة صفحة بشكل كويس؛ كان لازم أفهم الموقع، والخدمة، والبراند، والناس اللي هتدخل تقرأ المحتوى ده.</p>
<p>اشتغلت على مواقع لبراندات في <span class="hl-key hl-scale-up">السعودية ومصر</span>، وكتبت صفحات مختلفة حسب احتياج كل موقع، من الصفحة الرئيسية وصفحات الخدمات، لصفحات من نحن والتعريف بالبراند وغيرها.</p>
<p>ومع كل موقع، كنت بتعلم إزاي أكتب محتوى يكون <span class="hl-ladder">واضح، مقنع، ومتناسق مع هوية البراند</span>، وفي نفس الوقت يساعد الشخص اللي داخل الموقع يعرف هو فين وإيه الخطوة اللي ممكن ياخدها بعد كده.</p>
<div class="story-highlight-box">هنا بدأت أفهم إن المحتوى مش بس اللي بنقوله.. لكن كمان <span class="hl-soft">المكان اللي بنقوله فيه، والرحلة اللي بيمشي فيها القارئ.</span></div>$website_story$,
  next_html = $website_next$<div class="next-card">
  <p class="next-big-lead">وهنا حصلت نقلة أكبر.</p>
  <p class="next-sub">الشغل ده فتحلي باب جديد بعيد عن بيئة الـ Agency. بدأت أشتغل <span class="hl-ladder">Freelance</span> بشكل مباشر مع <span class="hl-soft">Clients سعوديين</span>، وأتعامل مع البراند من البداية للنهاية، من فهم احتياجه لحد تسليم المحتوى.</p>
  <p class="next-highlight hl-ladder">السُّلَّم ده نقلني لأول مرة من شغل جوه فريق لشغل مباشر مع Clients.</p>
  <div class="next-highlight-box">كل ده احنا لسه جوه المقالات والمواقع والأخبار صح؟ طب ما تيجي ننقل لحاجة تانية خالص بقى.</div>
  <p class="next-soft-big hl-soft">جاهز للمربع الرابع؟</p>
  <p class="next-snake-small hl-snake">الرحلة بقت أصعب.</p>
</div>$website_next$,
  published = true
where slug = 'website';

-- Social Media Content
update public.chapters
set
  title = 'Social Media Content',
  position = 4,
  square_number = 49,
  target_square = 78,
  kind = 'ladder',
  badge_text = '↑ سُلَّم · مرحلة جديدة خالص',
  story_html = $social_story$<p>هنا بقى بدأت قصة جديدة بشكل مختلف تماماً وبدأت أشوف المحتوى بشكل مختلف فعلاً. بعد الـ SEO والمواقع، دخلت عالم <span class="hl-soft">Social Media</span>، والكتابة بقت جزء من صورة مكنتش متخيلة إنها هتكون أكبر للدرجة دي.</p>
<p>المحتوى لازم يكون عنده فكرة، وهدف، وصوت يناسب البراند، وطريقة تخلي الناس توقف عنده. بدأت أشتغل على محتوى لبراندات مختلفة، من أفكار البوستات والـ Reels، والـ Campaigns، وبدأت أتعلم إزاي أحول الـ <span class="hl-soft">Brief</span> لفكرة ممكن تتشاف وتتسمع ويتفاعل معاها الجمهور.</p>
<p>ومع الوقت بدأت أشارك في الجزء اللي بييجي قبل الكتابة نفسها زي الاستراتيجيات، والـ Content Plans، والـ Proposals. وبقيت أسأل نفسي قبل ما أكتب: <span class="hl-ladder">هنقول إيه؟ لمين؟ وليه؟ وإزاي نقوله بطريقة تخلي الشخص يهتم؟</span></p>
<div class="story-highlight-box">وهنا بدأت أفهم إن نفس الفكرة ممكن تتقال بأكتر من طريقة، لكن المهم نعرف إيه الطريقة اللي تناسب البراند والجمهور والمنصة. واشتغلت مع براندات في <span class="hl-key">مصر، الكويت، السعودية، قطر.</span></div>$social_story$,
  next_html = $social_next$<div class="next-card">
  <p class="next-sub">هنا بدأت الكتابة تتحول من مجرد كلمات لـ <span class="hl-ladder">محتوى بيتشاف، ويتسمع، ويتفاعل معاه الناس.</span></p>
  <div class="next-divider"></div>
  <p class="next-soft-big hl-soft">وبكده بدأ حاجات كتير أوي تانية.</p>
  <p class="next-small">تعالى نعرفها بقى، خلي بالك طويل معايا بقولك رحلة وسلم وتعبان.</p>
</div>$social_next$,
  published = true
where slug = 'social';

-- ------------------------------------------------------------
-- 3. Replace 'outside' with 3 separate chapters:
--    offline (83), billboards (88), video (94)
-- ------------------------------------------------------------

-- Rename and update existing 'outside' to 'offline'
update public.chapters
set
  slug = 'offline',
  title = 'Offline Marketing Content',
  position = 5,
  square_number = 83,
  target_square = null,
  kind = 'normal',
  badge_text = 'المربعات من 5 لـ 7',
  story_html = $offline_story$<p class="chapter-tagline hl-ladder">من شاشة.. لشيء بين إيدين العميل</p>
<p>هنا بدأت أشتغل على نوع مختلف من المحتوى بعيد عن منصات التواصل الاجتماعي. كتبت <span class="hl-soft">كارت بيتحط مع المنتج، و Flyer</span> لبراند، وبدأت أتعلم إزاي أوصل رسالة البراند بكلمات قليلة، وتكون في نفس الوقت معبرة عنه وجزء من تجربة العميل معاه.</p>
<div class="story-highlight-box">وهنا فهمت إن المحتوى مش مكانه الشاشة بس، لكنه ممكن يكون جزء من تجربة حقيقية العميل بيعيشها وبيمسكها بإيده.</div>$offline_story$,
  next_html = '',
  published = true
where slug in ('outside', 'offline');

-- If 'offline' does not exist yet (fresh DB), insert it
insert into public.chapters
  (id, slug, position, square_number, kind, title, badge_text, story_html, next_html, target_square, published)
select
  '11111111-1111-4111-8111-111111110005',
  'offline', 5, 83, 'normal', 'Offline Marketing Content', 'المربعات من 5 لـ 7',
  $offline_story$<p class="chapter-tagline hl-ladder">من شاشة.. لشيء بين إيدين العميل</p>
<p>هنا بدأت أشتغل على نوع مختلف من المحتوى بعيد عن منصات التواصل الاجتماعي. كتبت <span class="hl-soft">كارت بيتحط مع المنتج، و Flyer</span> لبراند، وبدأت أتعلم إزاي أوصل رسالة البراند بكلمات قليلة، وتكون في نفس الوقت معبرة عنه وجزء من تجربة العميل معاه.</p>
<div class="story-highlight-box">وهنا فهمت إن المحتوى مش مكانه الشاشة بس، لكنه ممكن يكون جزء من تجربة حقيقية العميل بيعيشها وبيمسكها بإيده.</div>$offline_story$,
  '', null, true
where not exists (select 1 from public.chapters where slug = 'offline');

-- Billboards & Outdoor Ads (Square 88)
insert into public.chapters
  (id, slug, position, square_number, kind, title, badge_text, story_html, next_html, target_square, published)
values
  (
    '11111111-1111-4111-8111-111111110007',
    'billboards', 6, 88, 'normal',
    'Billboards & Outdoor Ads',
    'المربعات من 5 لـ 7',
    $billboards_story$<p class="chapter-tagline hl-ladder">من إيدين عميل.. لملايين في الشارع</p>
<p>وفي التجربة دي طلعنا من بين إيدين عميل لإعلانات الشارع اللي بيشوفها ملايين. نفس المحتوى، لكن تجربة مختلفة ومساحة مختلفة تماما، وفي زمن ثواني معدودة.</p>
<p>ومن هنا بدأت أفهم إن الكتابة للإعلانات الخارجية محتاجة <span class="hl-soft">توصل الفكرة بسرعة</span>، وتسيب <span class="hl-soft">أثر</span> حتى لو الجمهور شافها لثواني.</p>$billboards_story$,
    '', null, true
  )
on conflict (slug) do update set
  title = excluded.title,
  position = excluded.position,
  square_number = excluded.square_number,
  kind = excluded.kind,
  badge_text = excluded.badge_text,
  story_html = excluded.story_html,
  next_html = excluded.next_html,
  target_square = excluded.target_square,
  published = excluded.published;

-- Video Production (Square 94)
insert into public.chapters
  (id, slug, position, square_number, kind, title, badge_text, story_html, next_html, target_square, published)
values
  (
    '11111111-1111-4111-8111-111111110008',
    'video', 7, 94, 'normal',
    'Video Production',
    'المربعات من 5 لـ 7',
    $video_story$<p class="chapter-tagline hl-ladder">من الفكرة والاسكريبت.. لفيديوز تخلي العميل يحس بالتجربة قبل ما يعيشها.</p>
<p>في المرحلة دي، بدأت أشتغل على المحتوى بشكل مختلف؛ مش بس كلمات بتتكتب، لكن كفكرة بتتحول لتجربة بصرية.</p>
<p>اشتغلت على كتابة اسكريبتات الفيديو، وتحديد الأفكار والزوايا اللي ممكن نحكي منها، وتوجيه التصوير بما يخدم الرسالة اللي عايزين نوصلها.</p>
<p>كنت بفكر في كل تفصيلة: <span class="hl-soft">إيه اللي يظهر في الفيديو؟</span> و<span class="hl-soft">إزاي نحكي التجربة؟</span> و<span class="hl-soft">إيه الإحساس اللي المفروض يوصل للمشاهد؟</span></p>
<p>وهنا بدأت أفهم إن الفيديو مش مجرد لقطات حلوة، لكنه طريقة نحكي بيها قصة، ونخلي العميل <span class="hl-ladder">يتخيل التجربة ويحس بيها قبل ما يعيشها.</span></p>$video_story$,
    '', null, true
  )
on conflict (slug) do update set
  title = excluded.title,
  position = excluded.position,
  square_number = excluded.square_number,
  kind = excluded.kind,
  badge_text = excluded.badge_text,
  story_html = excluded.story_html,
  next_html = excluded.next_html,
  target_square = excluded.target_square,
  published = excluded.published;

-- Final slide chapter (Square 100, Position 8)
update public.chapters
set
  position = 8,
  title = 'النقلة الجاية؟',
  badge_text = 'المربع الثامن · النقلة الجاية',
  square_number = 100,
  kind = 'end',
  target_square = null,
  published = true
where slug = 'final';

-- ------------------------------------------------------------
-- 4. Reassign projects from old 'outside' to new chapters
-- ------------------------------------------------------------

-- Move Project 'إعلانات الشارع' to billboards chapter
update public.projects
set
  chapter_id = (select id from public.chapters where slug = 'billboards'),
  position = 1
where title = 'إعلانات الشارع';

-- Move Project 'تجربة Spa · فيتارو · أورورا' to video chapter
update public.projects
set
  chapter_id = (select id from public.chapters where slug = 'video'),
  position = 1
where title like 'تجربة Spa%';

-- ------------------------------------------------------------
-- 5. Update site_settings
-- ------------------------------------------------------------
insert into public.site_settings (key, value)
values
  ('cv_url', 'https://canva.link/kpeda9os33x6e4s'),
  ('tab_next', 'النقلة الجاية'),
  ('board_labels', '{"news":"Journalistic Writing","seo":"SEO Articles","website":"Website Content","social":"Social Media Content","offline":"Offline Marketing Content","billboards":"Billboards","video":"Video Scripting & Creative Direction","final":"النهاية"}'),
  ('board_extra_squares', '[]'),
  ('cover_lede_1', 'اخترت أحكيها على شكل لعبة السُّلَّم والتعبان؛ لأن رحلتي في الشغل كانت واخدة نفس المبدأ زي اللعبة، مكنتش دايما ماشية في اتجاه واحد. فيه خطوات بتاخدني <span class="hl-ladder">لقدام</span>، وخطوات <span class="hl-snake">ترجعني شوية</span>، ومرات ألاقي نفسي واقفة في نفس المكان بحاول أعرف <span class="hl-soft">إيه النقلة الجاية؟</span> بس في كل مرة، كنت بتعلم حاجة جديدة.'),
  ('cover_lede_2', '<span class="hl-soft">هاخدك معايا في رحلة فيها شغف، وتجارب، ونجاحات، ووقعات.</span> رحلة كل نقلة فيها كانت بتعلمني حاجة؛ السُّلَّم كان بياخدني خطوة <span class="hl-ladder">لقدام</span>، والتعبان كان بيرجعني <span class="hl-snake">لورا شوية</span>، بس كل مرة كنت برجع <span class="hl-key">وأنا بعرف ألعب أحسن من الأول.</span>'),
  ('about_body_html', $about_body$<p>أنا <span class="hl-soft">هدير إسماعيل</span>، خريجة إعلام جامعة عين شمس قسم صحافة، وكاتبة محتوى بدأت بالكتابة الإخبارية في المواقع الإخبارية زي الوفد ودار الهلال، وعلى الرغم من إن ده كان ممتع جداً واتعلمت منه كتير؛ من <span class="hl-ladder">البحث والتدقيق والتأكد من المعلومات</span> إلا إني مع الوقت اكتشفت إن <span class="hl-snake">الكتابة لوحدها مش كفاية.</span></p>
<p>وبعدها اتنقلت لنوع تاني من التسويق شدني أكتر وهو <span class="hl-soft">SEO</span>، وده كان من بدايات دخولي الحقيقي لعالم الـ Digital Marketing. اشتغلت فيه فترة كبيرة، اتعلمت كتير، وفشلت كتير برضه، جربت، وغلطت، وبدأت أفهم إن الموضوع مش مجرد إنك تكتب مقال كويس؛ لكن إنك تعرف الناس بتدور على إيه، وإزاي توصلهم للمحتوى المناسب في الوقت المناسب.</p>
<p>ومع الوقت، جه السُّلَّم اللي نقلني لنقلة جديدة: <span class="hl-ladder">Social Media</span>، ومن هنا بدأت أشوف الصورة بشكل أكبر. الكتابة بقت جزء من حاجة أكبر؛ فكرة، وجمهور، وبراند، وهدف، وطريقة نحكي بيها كل ده.</p>
<div class="about-highlight-box">ومن هنا بدأت نقلتي من مجرد الكتابة، لفهم المحتوى كجزء من صورة أكبر.</div>
<p>وهنا الـ CV عشان تشوف نقلاتي بشكل أوضح.</p>$about_body$),
  ('about_cv_label', 'MY CV'),
  ('skills_slide', $skills_json${
  "title": "طيب، أنا بعرف أعمل إيه؟",
  "subtitle": "من أول ما الفكرة تكون مجرد Brief، لحد ما تتحول لمحتوى له هدف وشكل وصوت واضح.",
  "years_badge": "+4 Years of Experience in Digital Marketing",
  "groups": [
    {
      "number": "01",
      "title": "Content Writing",
      "items": [
        "SEO Articles",
        "Website Content",
        "Social Media Copywriting",
        "Captions & Scripts",
        "Advertising Copy"
      ]
    },
    {
      "number": "02",
      "title": "Content Strategy",
      "items": [
        "Social Media Strategies",
        "Content Plans & Calendars",
        "Content Pillars",
        "Audience Research & Personas",
        "Competitor Analysis",
        "Content Proposals"
      ]
    },
    {
      "number": "03",
      "title": "Creative Thinking",
      "items": [
        "Content Ideas & Concepts",
        "Campaign Concepts",
        "Creative Hooks",
        "Brand Tone of Voice",
        "Storytelling",
        "Visual Direction & Photography Concepts"
      ]
    },
    {
      "number": "04",
      "title": "Research & Planning",
      "items": [
        "Keyword Research",
        "SEO Research",
        "Market & Competitor Research",
        "Content Audits"
      ]
    }
  ],
  "footer": "دي <span class=\"hl-soft\">الأدوات</span> اللي بلعب بيها، واللي هتكتشف إزاي استخدمتها في كل نقلة من رحلتي."
}$skills_json$),
  ('beyond_slide', $beyond_json${
  "title": "Beyond The Published Work",
  "tagline": "مش كل الشغل بيظهر للنور.",
  "paragraphs": [
    "مش كل فكرة بتوصل لمرحلة التنفيذ، ومش كل مجهود بيكون ظاهر في النتيجة النهائية.",
    "فيه أفكار اتكتبت، واستراتيجيات اتبنت، وProposals اتقدمت، ومشاريع اشتغلت عليها لكن ما اتنشرتش أو ما كملتش لمرحلة التنفيذ.",
    "حبيت أشاركك جزء من الشغل ده؛ عشان تشوف مش بس النتيجة اللي ظهرت، لكن كمان التفكير والمجهود اللي بيحصل وراها."
  ],
  "prompt": "اختار وشوف جزء من الشغل:",
  "options": [
    {
      "id": "ideas",
      "label": "Ideas & Concepts",
      "icon": "bulb",
      "url": ""
    },
    {
      "id": "content",
      "label": "Content & Copy",
      "icon": "document",
      "url": ""
    },
    {
      "id": "strategies",
      "label": "Strategies",
      "icon": "chart",
      "url": ""
    },
    {
      "id": "proposals",
      "label": "Proposals",
      "icon": "presentation",
      "url": ""
    }
  ]
}$beyond_json$),
  ('final_heading_html', 'لحد هنا.<br>اللعبة <span class="accent">مخلصتش.</span>'),
  ('final_body_html', $final_body$<p>دي رحلة اتعلمت فيها كتير، وكل مرحلة فيها خلتني أشوف اللي بعمله بشكل مختلف.</p>
<p class="final-soft-big hl-soft">ولسه.. اللعبة مخلصتش.</p>
<p>لأن كل مشروع جديد ممكن يكون نقلة جديدة، وممكن يكون <span class="hl-ladder">سُلم</span>، وممكن حتى يكون <span class="hl-snake">تعبان</span>.</p>
<p>بس أكيد.. فيه مربع جديد مستنيني.</p>
<p>ومين عارف.. يمكن <span class="hl-ladder">النقلة الجاية تكون معاك</span>.</p>$final_body$),
  ('final_question', 'عندك نقلة نلعبها سوا؟'),
  ('final_cta', 'خلينا نتكلم')
on conflict (key) do update set
  value = excluded.value;
