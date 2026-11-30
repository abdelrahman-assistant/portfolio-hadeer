-- ============================================================
-- Hadeer Portfolio — seed data
-- Run once after 0001_init.sql and 0002_brands.sql.
-- ============================================================

-- ---------- Brands ----------
insert into public.brands (id, name, logo_path, position, published)
values
  ('44444444-4444-4444-8444-000000000001', 'براند سعودي', '', 1, true),
  ('44444444-4444-4444-8444-000000000002', 'براند مصري', '', 2, true),
  ('44444444-4444-4444-8444-000000000003', 'براند كويتي', '', 3, true),
  ('44444444-4444-4444-8444-000000000004', 'براند قطري', '', 4, true)
on conflict (id) do nothing;

-- ---------- Chapters ----------
insert into public.chapters
  (id, slug, position, square_number, kind, title, badge_text, story_html, next_html, target_square, published)
values
(
  '11111111-1111-4111-8111-111111110001',
  'news', 1, 3, 'ladder',
  'الكتابة الصحفية',
  '↑ سُلَّم · نقلة إيجابية',
  $news_story$<p>دي كانت أول مرة أتعامل فيها مع الكتابة باعتبارها <span class="hl-soft">شغل حقيقي</span>. أخبار لازم تتكتب في وقتها، معلومات لازم اتأكد منها، ومصادر حقيقية لازم أتعامل معاها.</p>
<p>اشتغلت على أخبار وتقارير وتغطيات ميدانية في أماكن مختلفة، وكل مرة كنت بتعلم إزاي <span class="hl-ladder">أجمع المعلومات، أراجعها، وأحولها لمحتوى واضح ودقيق.</span></p>
<p>ومع التغطيات الميدانية، بدأت أتعلم حاجة مختلفة تماماً عن الكتابة لوحدي وهي إزاي أشتغل وسط فريق وأكون جزء من دورة شغل حقيقية. كان لازم <span class="hl-soft">أفهم المطلوب</span>، <span class="hl-ladder">ألتزم بالوقت، أعرف أسأل مين، وإيه المعلومات اللي محتاجها</span>، وأكون مسئولة عن الجزء اللي عليا.</p>
<div class="story-highlight-box">ومن هنا بدأت أفهم إن الكتابة مش مجرد مهارة، دي منظومة شغل بتعتمد على <span class="hl-soft">الدقة والالتزام والمسئولية.</span></div>$news_story$,
  $news_next$<div class="next-card">
  <p class="next-big-lead">دي كانت <span class="hl-ladder">أول نقلة في اللعبة،</span></p>
  <p class="next-sub">ويمكن وقتها مكنتش أعرف أنا رايحة لفين، لكن كنت بدأت أتحرك.</p>
  <div class="next-divider"></div>
  <p class="next-white-big">مهتم تعرف روحت لفين؟</p>
  <p class="next-soft-bigger hl-soft">طب ما تيجي نشوف.</p>
</div>$news_next$,
  22, true
),
(
  '11111111-1111-4111-8111-111111110002',
  'seo', 2, 38, 'snake',
  'SEO Articles',
  '↓ تعبان · رجعتني شوية لورا',
  $seo_story$<p>هنا قابلت <span class="hl-snake">أول تعبان في الرحلة</span>، بعد الكتابة الإخبارية، دخلت عالم الـ <span class="hl-soft">SEO</span>، وهنا اكتشفت إن الكتابة ليها لعبة تانية بقواعد مختلفة.</p>
<p>المقال مش بس لازم يكون مكتوب كويس، كان لازم أفهم الناس بتدور على إيه، وإزاي أستخدم الـ <span class="hl-ladder">Keywords</span>، وإزاي أخلي المحتوى يوصل للشخص الصح.</p>
<p>في البداية، غلطت كتير واتعدل عليا أكتر، وكنت بسمع محاضرات، أذاكر، أجرب اللي اتعلمته، وكل أسبوع كان عندي تقييم أعرف منه إيه اللي محتاجة أشتغل عليه. كانت مرحلة فيها تجارب كتير، ومرات كنت بحس إني برجع خطوة، لكن <span class="hl-ladder">مع كل تعديل وتقييم كنت بفهم أكتر وبعرف أكتب بشكل مختلف.</span></p>
<div class="story-highlight-box">ومن هنا بدأت أفهم إن المحتوى مش بس كلام مكتوب بشكل كويس، لازم يكون وراه <span class="hl-soft">هدف، وبحث، وفهم حقيقي للناس اللي بنكتب ليها.</span></div>$seo_story$,
  $seo_next$<div class="next-card">
  <p class="next-sub">التعبان ده <span class="hl-snake">رجعني شوية لورا</span>، بس علمني ألعب بشكل مختلف، ومن هنا بدأت أشوف إن اللعبة أكبر من مجرد الكتابة.</p>
  <div class="next-divider"></div>
  <p class="next-soft-big hl-soft">واتنقلت للمربع التالت.</p>
  <p class="next-white-big">وده بقى مرحلة جديدة خالص.</p>
</div>$seo_next$,
  14, true
),
(
  '11111111-1111-4111-8111-111111110003',
  'website', 3, 16, 'ladder',
  'Website Content',
  '↑ سُلَّم · نقلني لـ Freelance',
  $website_story$<p>هنا بدأت أكتب للموقع، بس مش مقالات. بعد الـ <span class="hl-soft">SEO</span>، بدأت أشتغل على نوع مختلف من المحتوى، وهو <span class="hl-ladder">محتوى المواقع الإلكترونية.</span></p>
<p>هنا الموضوع كان أكبر من كتابة صفحة بشكل كويس؛ كان لازم أفهم الموقع، والخدمة، والبراند، والناس اللي هتدخل تقرأ المحتوى ده.</p>
<p>اشتغلت على مواقع لبراندات في <span class="hl-key hl-scale-up">السعودية ومصر</span>، وكتبت صفحات مختلفة حسب احتياج كل موقع، من الصفحة الرئيسية وصفحات الخدمات، لصفحات من نحن والتعريف بالبراند وغيرها.</p>
<p>ومع كل موقع، كنت بتعلم إزاي أكتب محتوى يكون <span class="hl-ladder">واضح، مقنع، ومتناسق مع هوية البراند</span>، وفي نفس الوقت يساعد الشخص اللي داخل الموقع يعرف هو فين وإيه الخطوة اللي ممكن ياخدها بعد كده.</p>
<div class="story-highlight-box">هنا بدأت أفهم إن المحتوى مش بس اللي بنقوله.. لكن كمان <span class="hl-soft">المكان اللي بنقوله فيه، والرحلة اللي بيمشي فيها القارئ.</span></div>$website_story$,
  $website_next$<div class="next-card">
  <p class="next-big-lead">وهنا حصلت نقلة أكبر.</p>
  <p class="next-sub">الشغل ده فتحلي باب جديد بعيد عن بيئة الـ Agency. بدأت أشتغل <span class="hl-ladder">Freelance</span> بشكل مباشر مع <span class="hl-soft">Clients سعوديين</span>، وأتعامل مع البراند من البداية للنهاية، من فهم احتياجه لحد تسليم المحتوى.</p>
  <p class="next-highlight hl-ladder">السُّلَّم ده نقلني لأول مرة من شغل جوه فريق لشغل مباشر مع Clients.</p>
  <div class="next-highlight-box">كل ده احنا لسه جوه المقالات والمواقع والأخبار صح؟ طب ما تيجي ننقل لحاجة تانية خالص بقى.</div>
  <p class="next-soft-big hl-soft">جاهز للمربع الرابع؟</p>
  <p class="next-snake-small hl-snake">الرحلة بقت أصعب.</p>
</div>$website_next$,
  47, true
),
(
  '11111111-1111-4111-8111-111111110004',
  'social', 4, 49, 'ladder',
  'Social Media Content',
  '↑ سُلَّم · مرحلة جديدة خالص',
  $social_story$<p>هنا بقى بدأت قصة جديدة بشكل مختلف تماماً وبدأت أشوف المحتوى بشكل مختلف فعلاً. بعد الـ SEO والمواقع، دخلت عالم <span class="hl-soft">Social Media</span>، والكتابة بقت جزء من صورة مكنتش متخيلة إنها هتكون أكبر للدرجة دي.</p>
<p>المحتوى لازم يكون عنده فكرة، وهدف، وصوت يناسب البراند، وطريقة تخلي الناس توقف عنده. بدأت أشتغل على محتوى لبراندات مختلفة، من أفكار البوستات والـ Reels، والـ Campaigns، وبدأت أتعلم إزاي أحول الـ <span class="hl-soft">Brief</span> لفكرة ممكن تتشاف وتتسمع ويتفاعل معاها الجمهور.</p>
<p>ومع الوقت بدأت أشارك في الجزء اللي بييجي قبل الكتابة نفسها زي الاستراتيجيات، والـ Content Plans، والـ Proposals. وبقيت أسأل نفسي قبل ما أكتب: <span class="hl-ladder">هنقول إيه؟ لمين؟ وليه؟ وإزاي نقوله بطريقة تخلي الشخص يهتم؟</span></p>
<div class="story-highlight-box">وهنا بدأت أفهم إن نفس الفكرة ممكن تتقال بأكتر من طريقة، لكن المهم نعرف إيه الطريقة اللي تناسب البراند والجمهور والمنصة. واشتغلت مع براندات في <span class="hl-key">مصر، الكويت، السعودية، قطر.</span></div>$social_story$,
  $social_next$<div class="next-card">
  <p class="next-sub">هنا بدأت الكتابة تتحول من مجرد كلمات لـ <span class="hl-ladder">محتوى بيتشاف، ويتسمع، ويتفاعل معاه الناس.</span></p>
  <div class="next-divider"></div>
  <p class="next-soft-big hl-soft">وبكده بدأ حاجات كتير أوي تانية.</p>
  <p class="next-small">تعالى نعرفها بقى، خلي بالك طويل معايا بقولك رحلة وسلم وتعبان.</p>
</div>$social_next$,
  78, true
),
(
  '11111111-1111-4111-8111-111111110005',
  'offline', 5, 83, 'normal',
  'Offline Marketing Content',
  'المربعات من 5 لـ 7',
  $offline_story$<p class="chapter-tagline hl-ladder">من شاشة.. لشيء بين إيدين العميل</p>
<p>هنا بدأت أشتغل على نوع مختلف من المحتوى بعيد عن منصات التواصل الاجتماعي. كتبت <span class="hl-soft">كارت بيتحط مع المنتج، و Flyer</span> لبراند، وبدأت أتعلم إزاي أوصل رسالة البراند بكلمات قليلة، وتكون في نفس الوقت معبرة عنه وجزء من تجربة العميل معاه.</p>
<div class="story-highlight-box">وهنا فهمت إن المحتوى مش مكانه الشاشة بس، لكنه ممكن يكون جزء من تجربة حقيقية العميل بيعيشها وبيمسكها بإيده.</div>$offline_story$,
  '', null, true
),
(
  '11111111-1111-4111-8111-111111110007',
  'billboards', 6, 88, 'normal',
  'Billboards & Outdoor Ads',
  'المربعات من 5 لـ 7',
  $billboards_story$<p class="chapter-tagline hl-ladder">من إيدين عميل.. لملايين في الشارع</p>
<p>وفي التجربة دي طلعنا من بين إيدين عميل لإعلانات الشارع اللي بيشوفها ملايين. نفس المحتوى، لكن تجربة مختلفة ومساحة مختلفة تماما، وفي زمن ثواني معدودة.</p>
<p>ومن هنا بدأت أفهم إن الكتابة للإعلانات الخارجية محتاجة <span class="hl-soft">توصل الفكرة بسرعة</span>، وتسيب <span class="hl-soft">أثر</span> حتى لو الجمهور شافها لثواني.</p>$billboards_story$,
  '', null, true
),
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
),
(
  '11111111-1111-4111-8111-111111110006',
  'final', 8, 100, 'end',
  'النقلة الجاية؟',
  'المربع الثامن · النقلة الجاية',
  '', '', null, true
)
on conflict (id) do nothing;

-- ---------- Skills ----------
insert into public.skills (id, chapter_id, name, description, position)
values
  ('22222222-2222-4222-8222-000000000001', '11111111-1111-4111-8111-111111110001', 'البحث والتحقق', 'إزاي أوصل للمعلومة وأتأكد منها قبل ما أكتبها.', 1),
  ('22222222-2222-4222-8222-000000000002', '11111111-1111-4111-8111-111111110001', 'التعامل مع المصادر', 'إزاي أسأل، أسمع، وأعرف المعلومة اللي محتاجاها.', 2),
  ('22222222-2222-4222-8222-000000000003', '11111111-1111-4111-8111-111111110001', 'التغطية الميدانية', 'إزاي أنقل الحدث وأنا جزء منه، مش بس بتابعه من بعيد.', 3),
  ('22222222-2222-4222-8222-000000000004', '11111111-1111-4111-8111-111111110001', 'العمل وسط فريق', 'إزاي يكون ليا دور واضح وسط فريق وكل واحد فينا جزء من الصورة.', 4),

  ('22222222-2222-4222-8222-000000000005', '11111111-1111-4111-8111-111111110002', 'البحث عن الكلمات المفتاحية', 'إزاي أفهم الناس بتدور على إيه قبل ما أبدأ أكتب.', 1),
  ('22222222-2222-4222-8222-000000000006', '11111111-1111-4111-8111-111111110002', 'كتابة محتوى متوافق مع SEO', 'إزاي أوازن بين الكتابة بشكل طبيعي ومتطلبات محركات البحث.', 2),
  ('22222222-2222-4222-8222-000000000007', '11111111-1111-4111-8111-111111110002', 'التعديل والتطوير', 'إزاي أتعامل مع الـ Feedback وأحوّله لتحسين حقيقي في شغلي.', 3),
  ('22222222-2222-4222-8222-000000000008', '11111111-1111-4111-8111-111111110002', 'التقييم المستمر', 'إزاي أعرف أخطائي وأشتغل عليها بدل ما أكررها.', 4),

  ('22222222-2222-4222-8222-000000000009', '11111111-1111-4111-8111-111111110003', 'فهم البراند', 'إزاي أفهم طبيعة البراند قبل ما أبدأ أكتب عنه.', 1),
  ('22222222-2222-4222-8222-000000000010', '11111111-1111-4111-8111-111111110003', 'كتابة صفحات المواقع', 'إزاي أكتب لكل صفحة هدفها، مش مجرد كلام يملأ المكان بحيث أسهل على القارئ.', 2),
  ('22222222-2222-4222-8222-000000000011', '11111111-1111-4111-8111-111111110003', 'تنظيم المحتوى', 'إزاي أخلي المعلومات مرتبة وواضحة وسهلة في القراءة.', 3),
  ('22222222-2222-4222-8222-000000000012', '11111111-1111-4111-8111-111111110003', 'الكتابة للجمهور', 'إزاي أغير طريقة الكتابة حسب البراند والسوق، سواء مصري أو سعودي.', 4),

  ('22222222-2222-4222-8222-000000000013', '11111111-1111-4111-8111-111111110004', 'صناعة الأفكار', 'إزاي أحول الـ Brief لفكرة محتوى قابلة للتنفيذ.', 1),
  ('22222222-2222-4222-8222-000000000014', '11111111-1111-4111-8111-111111110004', 'Social Media Copywriting', 'من الـ Hooks والـ Scripts لحد الـ Reels والـ Campaigns.', 2),
  ('22222222-2222-4222-8222-000000000015', '11111111-1111-4111-8111-111111110004', 'صوت البراند', 'إزاي أخلي المحتوى له شخصية واضحة ومتسقة.', 3),
  ('22222222-2222-4222-8222-000000000016', '11111111-1111-4111-8111-111111110004', 'فهم الجمهور', 'إزاي أكتب حاجة تخاطب الناس، مش بس تعجبني أنا.', 4)
on conflict (id) do nothing;

-- ---------- Projects ----------
insert into public.projects
  (id, chapter_id, brand_id, title, marker, subtitle, url, cta_label, cover_image_path, result_text, brand_group, position, published)
values
  -- News
  ('33333333-3333-4333-8333-000000000001', '11111111-1111-4111-8111-111111110001',
   null,
   'تغطية إخبارية', 'مقال · الوفد', 'alwafd.news · خبر وتقرير',
   'https://www.alwafd.news/2324951', 'اقرأ المقال', '', '', null, 1, true),
  ('33333333-3333-4333-8333-000000000002', '11111111-1111-4111-8111-111111110001',
   null,
   'تقرير وتغطية', 'تقرير · دار الهلال', 'daralhilal.com · ميداني',
   '', 'اقرأ المقال', '', '', null, 2, true),
  ('33333333-3333-4333-8333-000000000003', '11111111-1111-4111-8111-111111110001',
   null,
   'حدث على الأرض', 'تغطية ميدانية', 'تغطيات ميدانية متفرقة',
   '', 'اقرأ المقال', '', '', null, 3, true),

  -- SEO
  ('33333333-3333-4333-8333-000000000004', '11111111-1111-4111-8111-111111110002',
   null,
   'مقالات SEO', 'SEO · مجلات رجالية', 'مجلة الرجل · مجلة عالم الرجل',
   '', 'اقرأ المقال', '', '', null, 1, true),
  ('33333333-3333-4333-8333-000000000005', '11111111-1111-4111-8111-111111110002',
   null,
   'مقالات صحية', 'SEO · محتوى صحي', 'manycares · دليلك',
   '', 'اقرأ المقال', '', '', null, 2, true),
  ('33333333-3333-4333-8333-000000000006', '11111111-1111-4111-8111-111111110002',
   null,
   'محتوى سياحي وسفر', 'SEO · محتوى سفر', 'Destination · Strive me · Arabian Drive',
   '', 'اقرأ المقال', '', '', null, 3, true),

  -- Website
  ('33333333-3333-4333-8333-000000000007', '11111111-1111-4111-8111-111111110003',
   null,
   'صفحات المواقع', 'Web · براندات سعودية', 'Home · About · Services',
   '', 'افتح الموقع', '', '', null, 1, true),
  ('33333333-3333-4333-8333-000000000008', '11111111-1111-4111-8111-111111110003',
   null,
   'Brand Pages', 'Web · براندات مصرية', 'EG · KSA · Brand Identity',
   '', 'افتح الموقع', '', '', null, 2, true),
  ('33333333-3333-4333-8333-000000000009', '11111111-1111-4111-8111-111111110003',
   null,
   'Brief → Final Delivery', 'Freelance · Direct Clients', 'من فهم الاحتياج لحد التسليم',
   '', 'شوف التفاصيل', '', '', null, 3, true),

  -- Social
  ('33333333-3333-4333-8333-000000000010', '11111111-1111-4111-8111-111111110004',
   '44444444-4444-4444-8444-000000000001',
   'Reels · Posts · Campaigns', 'Social · KSA', 'من الـ Brief للتنفيذ',
   '', 'شوف الأمثلة', '', '', 'براند سعودي|KSA · Beauty', 1, true),
  ('33333333-3333-4333-8333-000000000011', '11111111-1111-4111-8111-111111110004',
   '44444444-4444-4444-8444-000000000002',
   'Reels · Posts · Campaigns', 'Social · EG', 'EG · F&B',
   '', 'شوف الأمثلة', '', '', 'براند مصري|EG · F&B', 2, true),
  ('33333333-3333-4333-8333-000000000012', '11111111-1111-4111-8111-111111110004',
   '44444444-4444-4444-8444-000000000003',
   'Reels · Posts · Campaigns', 'Social · KW', 'KW · Fashion',
   '', 'شوف الأمثلة', '', '', 'براند كويتي|KW · Fashion', 3, true),
  ('33333333-3333-4333-8333-000000000013', '11111111-1111-4111-8111-111111110004',
   '44444444-4444-4444-8444-000000000004',
   'Reels · Posts · Campaigns', 'Social · QA', 'QA · Services',
   '', 'شوف الأمثلة', '', '', 'براند قطري|QA · Services', 4, true),
  ('33333333-3333-4333-8333-000000000014', '11111111-1111-4111-8111-111111110004',
   '44444444-4444-4444-8444-000000000001',
   'Strategies · Plans · Proposals', 'Strategy', 'قبل الكتابة نفسها',
   '', 'شوف التفاصيل', '', '', 'براند سعودي|KSA · Health', 5, true),
  ('33333333-3333-4333-8333-000000000015', '11111111-1111-4111-8111-111111110004',
   '44444444-4444-4444-8444-000000000002',
   'صناعة الأفكار', 'Brief → Idea', 'Brief → فكرة قابلة للتنفيذ',
   '', 'شوف التفاصيل', '', '', 'براند مصري|EG · Tech', 6, true),

  -- Offline Marketing Content
  ('33333333-3333-4333-8333-000000000016', '11111111-1111-4111-8111-111111110005',
   null,
   'Packaging Card', '05', 'من شاشة.. لشيء بين إيدين العميل',
   '', '', '',
   'كتبت Packaging Card لبراند عطور سعودي، وكان الكارت جزء من تجربة استلام المنتج، من أول ما يفتح العميل البوكس لحد ما يقرأ الرسالة اللي جواه. وهنا كان التحدي مختلف: إزاي أكتب حاجة قصيرة، بس تفضل محافظة على روح البراند وتكون جزء من تجربة المنتج؟',
   null, 1, true),

  -- Billboards & Outdoor Ads
  ('33333333-3333-4333-8333-000000000017', '11111111-1111-4111-8111-111111110007',
   null,
   'إعلانات الشارع', '06', 'من إيدين عميل.. لملايين في الشارع',
   '', '', '',
   'وفي التجربة دي طلعنا من بين إيدين عميل لإعلانات الشارع اللي بيشوفها ملايين. نفس المحتوى، لكن تجربة مختلفة ومساحة مختلفة تماماً، وفي زمن ثواني معدودة.',
   null, 1, true),

  -- Video Production
  ('33333333-3333-4333-8333-000000000018', '11111111-1111-4111-8111-111111110008',
   null,
   'تجربة Spa · فيتارو · أورورا', '07', 'فيتارو · أورورا',
   '', '', '',
   'وبعد إعلانات الشارع روحت لتحدي جديد وهو إني أنقل تجربة Spa للعميل عشان يتحمس إنه يروح ويجرب بنفسه وفي نفس الوقت ميحسش إني بجبره على الخدمة. كتابة تبيع بلا ما تبيع.',
   null, 1, true)
on conflict (id) do nothing;

-- ---------- Site settings ----------
insert into public.site_settings (key, value)
values
  ('seo_title', 'هدير إسماعيل | رحلة في الـ Digital Marketing'),
  ('seo_description', 'رحلة هدير إسماعيل في الـ Digital Marketing — الكتابة الإخبارية، SEO، محتوى المواقع، والسوشيال ميديا.'),
  ('og_title', 'هدير إسماعيل | رحلة في الـ Digital Marketing'),
  ('og_description', 'رحلة هدير إسماعيل في الـ Digital Marketing — الكتابة الإخبارية، SEO، محتوى المواقع، والسوشيال ميديا.'),

  ('loader_text', 'جارٍ تجهيز الرحلة...'),

  ('profile_image_path', ''),
  ('cover_pre', 'دي البداية'),
  ('cover_line1', 'دي مش لعبة،'),
  ('cover_line2', 'دي رحلتي'),
  ('cover_line3', 'في الـ Digital Marketing'),
  ('cover_lede_1', 'اخترت أحكيها على شكل لعبة السُّلَّم والتعبان؛ لأن رحلتي في الشغل كانت واخدة نفس المبدأ زي اللعبة، مكنتش دايما ماشية في اتجاه واحد. فيه خطوات بتاخدني <span class="hl-ladder">لقدام</span>، وخطوات <span class="hl-snake">ترجعني شوية</span>، ومرات ألاقي نفسي واقفة في نفس المكان بحاول أعرف <span class="hl-soft">إيه النقلة الجاية؟</span> بس في كل مرة، كنت بتعلم حاجة جديدة.'),
  ('cover_lede_2', '<span class="hl-soft">هاخدك معايا في رحلة فيها شغف، وتجارب، ونجاحات، ووقعات.</span> رحلة كل نقلة فيها كانت بتعلمني حاجة؛ السُّلَّم كان بياخدني خطوة <span class="hl-ladder">لقدام</span>، والتعبان كان بيرجعني <span class="hl-snake">لورا شوية</span>، بس كل مرة كنت برجع <span class="hl-key">وأنا بعرف ألعب أحسن من الأول.</span>'),
  ('cover_cta', 'ابدأ الرحلة'),

  ('about_heading', 'خليني احكيلك أنا مين.'),
  ('about_body_html', $about_body$<p>أنا <span class="hl-soft">هدير إسماعيل</span>، خريجة إعلام جامعة عين شمس قسم صحافة، وكاتبة محتوى بدأت بالكتابة الإخبارية في المواقع الإخبارية زي الوفد ودار الهلال، وعلى الرغم من إن ده كان ممتع جداً واتعلمت منه كتير؛ من <span class="hl-ladder">البحث والتدقيق والتأكد من المعلومات</span> إلا إني مع الوقت اكتشفت إن <span class="hl-snake">الكتابة لوحدها مش كفاية.</span></p>
<p>وبعدها اتنقلت لنوع تاني من التسويق شدني أكتر وهو <span class="hl-soft">SEO</span>، وده كان من بدايات دخولي الحقيقي لعالم الـ Digital Marketing. اشتغلت فيه فترة كبيرة، اتعلمت كتير، وفشلت كتير برضه، جربت، وغلطت، وبدأت أفهم إن الموضوع مش مجرد إنك تكتب مقال كويس؛ لكن إنك تعرف الناس بتدور على إيه، وإزاي توصلهم للمحتوى المناسب في الوقت المناسب.</p>
<p>ومع الوقت، جه السُّلَّم اللي نقلني لنقلة جديدة: <span class="hl-ladder">Social Media</span>، ومن هنا بدأت أشوف الصورة بشكل أكبر. الكتابة بقت جزء من حاجة أكبر؛ فكرة، وجمهور، وبراند، وهدف، وطريقة نحكي بيها كل ده.</p>
<div class="about-highlight-box">ومن هنا بدأت نقلتي من مجرد الكتابة، لفهم المحتوى كجزء من صورة أكبر.</div>
<p>وهنا الـ CV عشان تشوف نقلاتي بشكل أوضح.</p>$about_body$),
  ('about_cv_label', 'MY CV'),
  ('id_monogram', 'ه.إ'),
  ('id_name', 'هدير إسماعيل'),
  ('id_role_html', 'Content Writer<br>SEO · Social Media · Brand'),
  ('id_meta_1', 'خريجة إعلام · عين شمس'),
  ('id_meta_2', 'EG · KSA · KW · QA'),
  ('id_tag_1', '+4 سنين خبرة'),
  ('id_tag_2', 'Content Strategist'),

  ('board_hint_label', 'يلا بينا نلعب؟'),
  ('board_hint_title', 'دي لوحة رحلتي.'),
  ('board_hint_sub_html', 'كل محطة هنا بتمثل خطوة حقيقية في مشواري... دور على المربعات المميزة واضغط على أي <strong class="hl-key">مربع مضيء</strong> عشان تشوف تفاصيل أكتر.'),
  ('board_start_label', 'ابدأ'),
  ('board_labels', '{"news":"Journalistic Writing","seo":"SEO Articles","website":"Website Content","social":"Social Media Content","offline":"Offline Marketing Content","billboards":"Billboards","video":"Video Scripting & Creative Direction","final":"النهاية"}'),
  ('board_extra_squares', '[]'),
  ('board_decor_snakes', '[{"head":91,"tail":68,"seed":1.9},{"head":87,"tail":64,"seed":3.1}]'),
  ('kind_ladder', 'سُلَّم'),
  ('kind_snake', 'تعبان'),
  ('kind_normal', 'مربع عادي'),
  ('kind_end', 'النهاية'),
  ('tooltip_prefix', 'مربع'),

  ('tab_story', 'الحكاية'),
  ('tab_skills', 'اللي أخدته معايا'),
  ('tab_next', 'النقلة الجاية'),
  ('tab_work', 'شغلي'),
  ('skills_title_news', 'من النقلة دي أخدت معايا:'),
  ('skills_title_seo', 'من التعبان ده أخدت معايا:'),
  ('skills_title_website', 'من النقلة دي أخدت معايا:'),
  ('skills_title_social', 'من النقلة دي أخدت معايا:'),
  ('showcase_prev_label', 'السابق'),
  ('showcase_next_label', 'التالي'),
  ('brand_section_label', 'لوجوهات البراندات · اضغط للتفاصيل'),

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
  ('final_cta', 'خلينا نتكلم'),

  ('email', 'hadeer.ismail@example.com'),
  ('whatsapp', ''),
  ('linkedin', ''),
  ('cv_url', 'https://canva.link/kpeda9os33x6e4s'),
  ('contact_whatsapp_label', 'WhatsApp'),
  ('contact_linkedin_label', 'LinkedIn'),

  ('nav_prev_label', 'السابق'),
  ('nav_next_label', 'التالي'),
  ('back_label', 'للوحة'),
  ('track_prefix', 'المربع')
on conflict (key) do update set
  value = excluded.value;

-- ---------- English (i18n) ----------
-- The full bilingual copy (including chapters, skills, projects, brands and
-- all site_settings *_en keys) lives in updates/0005_i18n.sql. These core rows
-- are included here so a freshly seeded database already has the main EN text.
insert into public.site_settings (key, value)
values
  ($en$seo_title_en$en$, $en$Hadeer Ismail | A Journey in Digital Marketing$en$),
  ($en$seo_description_en$en$, $en$Hadeer Ismail’s journey in digital marketing — journalism, SEO, website content and social media.$en$),
  ($en$og_title_en$en$, $en$Hadeer Ismail | A Journey in Digital Marketing$en$),
  ($en$og_description_en$en$, $en$Hadeer Ismail’s journey in digital marketing — journalism, SEO, website content and social media.$en$),
  ($en$loader_text_en$en$, $en$Getting the journey ready...$en$),
  ($en$cover_pre_en$en$, $en$This is where it begins$en$),
  ($en$cover_line1_en$en$, $en$This is not a game,$en$),
  ($en$cover_line2_en$en$, $en$it's my journey$en$),
  ($en$cover_line3_en$en$, $en$in Digital Marketing$en$),
  ($en$cover_cta_en$en$, $en$Start the journey$en$),
  ($en$board_start_label_en$en$, $en$START$en$),
  ($en$board_end_label_en$en$, $en$FINISH$en$),
  ($en$board_labels_en$en$, $en${"news":"Journalistic Writing","seo":"SEO Articles","website":"Website Content","social":"Social Media Content","offline":"Offline Marketing Content","billboards":"Billboards & Outdoor Ads","video":"Video Scripting & Creative Direction","final":"FINISH"}$en$),
  ($en$kind_ladder_en$en$, $en$Ladder$en$),
  ($en$kind_snake_en$en$, $en$Snake$en$),
  ($en$kind_normal_en$en$, $en$Regular square$en$),
  ($en$kind_end_en$en$, $en$FINISH$en$),
  ($en$tooltip_prefix_en$en$, $en$Square$en$),
  ($en$nav_prev_label_en$en$, $en$Previous$en$),
  ($en$nav_next_label_en$en$, $en$Next$en$),
  ($en$back_label_en$en$, $en$Back to the board$en$),
  ($en$track_prefix_en$en$, $en$Square$en$),
  ($en$portfolio_slide_en$en$, $en${"title":"MY PORTFOLIO","name":"Hadeer Ismail Ibrahim","role":"Content Creator","tags":"Content Writing · Content Strategy · Creative Thinking","line":"Here is part of my journey between the love of writing and the joy of making ideas."}$en$)
on conflict (key) do update set value = excluded.value
where public.site_settings.value is null or public.site_settings.value = $en$$en$;
