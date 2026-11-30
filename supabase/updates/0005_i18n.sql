-- ============================================================
-- Update 0005: Full English version (i18n)
-- DO NOT RUN AUTOMATICALLY — the client runs this in Supabase.
-- Idempotent: adds columns and fills English copy only when empty.
-- Arabic columns/keys stay untouched.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Columns
-- ------------------------------------------------------------
alter table public.chapters
  add column if not exists title_en text,
  add column if not exists badge_text_en text,
  add column if not exists story_html_en text,
  add column if not exists next_html_en text;

alter table public.skills
  add column if not exists name_en text,
  add column if not exists description_en text;

alter table public.projects
  add column if not exists title_en text,
  add column if not exists marker_en text,
  add column if not exists subtitle_en text,
  add column if not exists cta_label_en text,
  add column if not exists result_text_en text,
  add column if not exists brand_group_en text;

alter table public.brands
  add column if not exists name_en text;

-- ------------------------------------------------------------
-- 2. Chapters
-- ------------------------------------------------------------
update public.chapters set
  title_en = $en$Journalistic Writing$en$,
  badge_text_en = $en$↑ Ladder · A positive move$en$,
  story_html_en = $en$<p>This was the first time I dealt with writing as <span class="hl-soft">real work</span>. News had to be written on time, information had to be verified, and real sources had to be handled properly.</p>
<p>I worked on news, reports and field coverage in different places, and every time I learned how to <span class="hl-ladder">gather information, review it, and turn it into clear and accurate content.</span></p>
<p>With the field coverage, I also learned something completely different from writing on my own: how to work within a team and be part of a real workflow. I had to <span class="hl-soft">understand what was needed</span>, <span class="hl-ladder">respect deadlines, know who to ask, and know what information I needed</span>, and be responsible for my part.</p>
<div class="story-highlight-box">That is when I understood that writing is not just a skill; it is a workflow built on <span class="hl-soft">accuracy, commitment and responsibility.</span></div>$en$,
  next_html_en = $en$<div class="next-card">
  <p class="next-big-lead">That was <span class="hl-ladder">the first move in the game,</span></p>
  <p class="next-sub">Maybe I did not know where I was going then, but I had started moving.</p>
  <div class="next-divider"></div>
  <p class="next-white-big">Want to know where I went?</p>
  <p class="next-soft-bigger hl-soft">Then come and see.</p>
</div>$en$
where slug = $en$news$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$SEO Articles$en$,
  badge_text_en = $en$↓ Snake · It pushed me a little back$en$,
  story_html_en = $en$<p>Here I met <span class="hl-snake">the first snake of the journey</span>. After news writing, I entered the world of <span class="hl-soft">SEO</span>, and discovered that writing has another game with different rules.</p>
<p>An article did not only have to be well written; I had to understand what people were searching for, how to use <span class="hl-ladder">keywords</span>, and how to get the content to the right person.</p>
<p>At first I made many mistakes and was corrected often. I attended lectures, studied, tried what I learned, and had a weekly evaluation that showed me what to work on. It was a stage full of experiments, and sometimes I felt I was going one step back, but <span class="hl-ladder">with every edit and evaluation I understood more and learned to write differently.</span></p>
<div class="story-highlight-box">That is when I understood that content is not just well-written words; it needs <span class="hl-soft">a goal, research, and a real understanding of the people we write for.</span></div>$en$,
  next_html_en = $en$<div class="next-card">
  <p class="next-sub">This snake <span class="hl-snake">pushed me a little back</span>, but it taught me to play differently. That is when I saw the game was bigger than writing alone.</p>
  <div class="next-divider"></div>
  <p class="next-soft-big hl-soft">And I moved on to the third square.</p>
  <p class="next-white-big">That was a whole new stage.</p>
</div>$en$
where slug = $en$seo$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$Website Content$en$,
  badge_text_en = $en$↑ Ladder · It moved me to freelancing$en$,
  story_html_en = $en$<p>Here I started writing for websites, but not articles. After <span class="hl-soft">SEO</span>, I worked on a different kind of content: <span class="hl-ladder">website content.</span></p>
<p>This was bigger than writing a good page; I had to understand the website, the service, the brand, and the people who would read the content.</p>
<p>I worked on websites for brands in <span class="hl-key hl-scale-up">Saudi Arabia and Egypt</span>, and wrote different pages depending on each website's needs — from the homepage and service pages to about pages and brand introductions.</p>
<p>With every website, I learned how to write content that is <span class="hl-ladder">clear, convincing and consistent with the brand identity</span>, while helping the visitor know where they are and what step they can take next.</p>
<div class="story-highlight-box">Here I understood that content is not only what we say, but also <span class="hl-soft">where we say it and the journey the reader goes through.</span></div>$en$,
  next_html_en = $en$<div class="next-card">
  <p class="next-big-lead">And here a bigger move happened.</p>
  <p class="next-sub">This work opened a new door away from the agency environment. I started working <span class="hl-ladder">freelance</span> directly with <span class="hl-soft">Saudi clients</span>, handling the brand from start to finish — from understanding the need to delivering the content.</p>
  <p class="next-highlight hl-ladder">This ladder moved me for the first time from working inside a team to working directly with clients.</p>
  <div class="next-highlight-box">We are still talking about articles, websites and news, right? Let us move to something completely different.</div>
  <p class="next-soft-big hl-soft">Ready for the fourth square?</p>
  <p class="next-snake-small hl-snake">The journey is getting harder.</p>
</div>$en$
where slug = $en$website$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$Social Media Content$en$,
  badge_text_en = $en$↑ Ladder · A whole new stage$en$,
  story_html_en = $en$<p>Here a new story began in a completely different way, and I really started seeing content differently. After SEO and websites, I entered the world of <span class="hl-soft">social media</span>, and writing became part of a picture I had never imagined would grow this big.</p>
<p>Content needed an idea, a goal, a voice that suited the brand, and a way to make people stop. I worked on content for different brands — post ideas, reels and campaigns — and learned how to turn a <span class="hl-soft">brief</span> into an idea people could see, hear and interact with.</p>
<p>Over time I also joined the part that comes before the writing itself: strategies, content plans and proposals. Before writing I started asking myself: <span class="hl-ladder">What are we saying? To whom? Why? And how do we say it so the person cares?</span></p>
<div class="story-highlight-box">That is when I understood that the same idea can be said in many ways, but what matters is finding the way that suits the brand, the audience and the platform. I worked with brands in <span class="hl-key">Egypt, Kuwait, Saudi Arabia and Qatar.</span></div>$en$,
  next_html_en = $en$<div class="next-card">
  <p class="next-sub">Here writing started to turn from just words into <span class="hl-ladder">content people see, hear and interact with.</span></p>
  <div class="next-divider"></div>
  <p class="next-soft-big hl-soft">And that is when many other things began.</p>
  <p class="next-small">Come and meet them — stay with me, because this is a story with a ladder and a snake.</p>
</div>$en$
where slug = $en$social$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$Offline Marketing Content$en$,
  story_html_en = $en$<p class="chapter-tagline hl-ladder">From a screen... to something in the customer's hands</p>
<p>Here I started working on a different kind of content, away from social platforms. I wrote <span class="hl-soft">a card placed with the product and a flyer</span> for a brand, and learned how to deliver the brand message in a few words that still express it and feel like part of the customer's experience.</p>
<div class="story-highlight-box">That is when I understood that content is not only on a screen; it can be part of a real experience the customer lives and holds in their hands.</div>$en$
where slug = $en$offline$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$Billboards & Outdoor Ads$en$,
  story_html_en = $en$<p class="chapter-tagline hl-ladder">From a customer's hands... to millions in the street</p>
<p>In this experience we moved from a customer's hands to outdoor ads seen by millions. The same content, but a different experience and a completely different space, in a matter of seconds.</p>
<p>That is when I understood that writing for outdoor ads needs <span class="hl-soft">the idea to land fast</span> and to leave <span class="hl-soft">an impact</span> even if the audience sees it for only a few seconds.</p>$en$
where slug = $en$billboards$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$Video Production$en$,
  story_html_en = $en$<p class="chapter-tagline hl-ladder">From the idea and script... to videos that make the client feel the experience before living it.</p>
<p>At this stage I started working with content differently — not just words on a page, but an idea turning into a visual experience.</p>
<p>I wrote video scripts, defined the ideas and angles we could tell the story from, and directed the shoot to serve the message we wanted to deliver.</p>
<p>I thought about every detail: <span class="hl-soft">What appears in the video?</span> <span class="hl-soft">How do we tell the experience?</span> <span class="hl-soft">What feeling should reach the viewer?</span></p>
<p>That is when I understood that video is not just nice shots; it is a way of telling a story and making the client <span class="hl-ladder">imagine the experience and feel it before living it.</span></p>$en$
where slug = $en$video$en$ and (title_en is null or title_en = $en$$en$);

update public.chapters set
  title_en = $en$The Next Move?$en$
where slug = $en$final$en$ and (title_en is null or title_en = $en$$en$);

-- ------------------------------------------------------------
-- 3. Skills
-- ------------------------------------------------------------
update public.skills set name_en = $en$Research & Verification$en$, description_en = $en$How I reach information and verify it before I write it.$en$ where name = $en$البحث والتحقق$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Working with Sources$en$, description_en = $en$How I ask, listen and find the information I need.$en$ where name = $en$التعامل مع المصادر$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Field Coverage$en$, description_en = $en$How I report an event while being part of it, not just watching from afar.$en$ where name = $en$التغطية الميدانية$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Teamwork$en$, description_en = $en$How I take a clear role inside a team where everyone is part of the picture.$en$ where name = $en$العمل وسط فريق$en$ and (name_en is null or name_en = $en$$en$);

update public.skills set name_en = $en$Keyword Research$en$, description_en = $en$How I understand what people search for before I start writing.$en$ where name = $en$البحث عن الكلمات المفتاحية$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$SEO-Friendly Writing$en$, description_en = $en$How I balance natural writing with search engine requirements.$en$ where name = $en$كتابة محتوى متوافق مع SEO$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Editing & Improvement$en$, description_en = $en$How I turn feedback into a real improvement in my work.$en$ where name = $en$التعديل والتطوير$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Continuous Evaluation$en$, description_en = $en$How I spot my mistakes and work on them instead of repeating them.$en$ where name = $en$التقييم المستمر$en$ and (name_en is null or name_en = $en$$en$);

update public.skills set name_en = $en$Understanding the Brand$en$, description_en = $en$How I understand the nature of a brand before writing about it.$en$ where name = $en$فهم البراند$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Website Page Writing$en$, description_en = $en$How I write every page with a purpose, not just words that fill a space.$en$ where name = $en$كتابة صفحات المواقع$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Content Structuring$en$, description_en = $en$How I keep information organised, clear and easy to read.$en$ where name = $en$تنظيم المحتوى$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Writing for the Audience$en$, description_en = $en$How I adapt the writing to the brand and market, whether Egyptian or Saudi.$en$ where name = $en$الكتابة للجمهور$en$ and (name_en is null or name_en = $en$$en$);

update public.skills set name_en = $en$Idea Development$en$, description_en = $en$How I turn a brief into an executable content idea.$en$ where name = $en$صناعة الأفكار$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Social Media Copywriting$en$, description_en = $en$From hooks and scripts to reels and campaigns.$en$ where name = $en$Social Media Copywriting$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Brand Voice$en$, description_en = $en$How I give content a clear and consistent personality.$en$ where name = $en$صوت البراند$en$ and (name_en is null or name_en = $en$$en$);
update public.skills set name_en = $en$Audience Understanding$en$, description_en = $en$How I write something that speaks to people, not just something I like.$en$ where name = $en$فهم الجمهور$en$ and (name_en is null or name_en = $en$$en$);

-- ------------------------------------------------------------
-- 4. Projects
-- ------------------------------------------------------------
update public.projects set title_en = $en$News Coverage$en$, marker_en = $en$Article · Al Wafd$en$, subtitle_en = $en$alwafd.news · News & report$en$, cta_label_en = $en$Read the article$en$ where title = $en$تغطية إخبارية$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Report & Coverage$en$, marker_en = $en$Report · Dar Al Hilal$en$, subtitle_en = $en$daralhilal.com · Field$en$, cta_label_en = $en$Read the article$en$ where title = $en$تقرير وتغطية$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$On the Ground$en$, marker_en = $en$Field coverage$en$, subtitle_en = $en$Various field coverage$en$, cta_label_en = $en$Read the article$en$ where title = $en$حدث على الأرض$en$ and (title_en is null or title_en = $en$$en$);

update public.projects set title_en = $en$SEO Articles$en$, marker_en = $en$SEO · Men's magazines$en$, subtitle_en = $en$Majlat Al Rajol · Alam Al Rajol$en$, cta_label_en = $en$Read the article$en$ where title = $en$مقالات SEO$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Health Articles$en$, marker_en = $en$SEO · Health content$en$, subtitle_en = $en$manycares · Your guide$en$, cta_label_en = $en$Read the article$en$ where title = $en$مقالات صحية$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Travel & Tourism Content$en$, marker_en = $en$SEO · Travel content$en$, subtitle_en = $en$Destination · Strive me · Arabian Drive$en$, cta_label_en = $en$Read the article$en$ where title = $en$محتوى سياحي وسفر$en$ and (title_en is null or title_en = $en$$en$);

update public.projects set title_en = $en$Website Pages$en$, marker_en = $en$Web · Saudi brands$en$, subtitle_en = $en$Home · About · Services$en$, cta_label_en = $en$Open the website$en$ where title = $en$صفحات المواقع$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Brand Pages$en$, marker_en = $en$Web · Egyptian brands$en$, subtitle_en = $en$EG · KSA · Brand Identity$en$, cta_label_en = $en$Open the website$en$ where title = $en$Brand Pages$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Brief → Final Delivery$en$, marker_en = $en$Freelance · Direct clients$en$, subtitle_en = $en$From understanding the need to delivery$en$, cta_label_en = $en$See the details$en$ where title = $en$Brief → Final Delivery$en$ and (title_en is null or title_en = $en$$en$);

update public.projects set title_en = $en$Reels · Posts · Campaigns$en$, marker_en = $en$Social · KSA$en$, subtitle_en = $en$From the brief to execution$en$, cta_label_en = $en$See examples$en$, brand_group_en = $en$Saudi Brand|KSA · Beauty$en$ where brand_group = $en$براند سعودي|KSA · Beauty$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Reels · Posts · Campaigns$en$, marker_en = $en$Social · EG$en$, subtitle_en = $en$EG · F&B$en$, cta_label_en = $en$See examples$en$, brand_group_en = $en$Egyptian Brand|EG · F&B$en$ where brand_group = $en$براند مصري|EG · F&B$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Reels · Posts · Campaigns$en$, marker_en = $en$Social · KW$en$, subtitle_en = $en$KW · Fashion$en$, cta_label_en = $en$See examples$en$, brand_group_en = $en$Kuwaiti Brand|KW · Fashion$en$ where brand_group = $en$براند كويتي|KW · Fashion$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Reels · Posts · Campaigns$en$, marker_en = $en$Social · QA$en$, subtitle_en = $en$QA · Services$en$, cta_label_en = $en$See examples$en$, brand_group_en = $en$Qatari Brand|QA · Services$en$ where brand_group = $en$براند قطري|QA · Services$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Strategies · Plans · Proposals$en$, marker_en = $en$Strategy$en$, subtitle_en = $en$Before the writing itself$en$, cta_label_en = $en$See the details$en$, brand_group_en = $en$Saudi Brand|KSA · Health$en$ where brand_group = $en$براند سعودي|KSA · Health$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Idea Development$en$, marker_en = $en$Brief → Idea$en$, subtitle_en = $en$Brief → an executable idea$en$, cta_label_en = $en$See the details$en$, brand_group_en = $en$Egyptian Brand|EG · Tech$en$ where brand_group = $en$براند مصري|EG · Tech$en$ and (title_en is null or title_en = $en$$en$);

update public.projects set title_en = $en$Packaging Card$en$, marker_en = $en$05$en$, subtitle_en = $en$From a screen... to something in the customer's hands$en$, result_text_en = $en$I wrote a packaging card for a Saudi perfume brand, and the card was part of the unboxing experience, from the moment the customer opened the box to the moment they read the message inside. The challenge was different: how to write something short that still keeps the brand's spirit and feels part of the product experience?$en$ where title = $en$Packaging Card$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Outdoor Ads$en$, marker_en = $en$06$en$, subtitle_en = $en$From a customer's hands... to millions in the street$en$, result_text_en = $en$In this experience we moved from a customer's hands to outdoor ads seen by millions. The same content, but a different experience and a completely different space, in a matter of seconds.$en$ where title = $en$إعلانات الشارع$en$ and (title_en is null or title_en = $en$$en$);
update public.projects set title_en = $en$Spa Experience · Fitaro · Aurora$en$, marker_en = $en$07$en$, subtitle_en = $en$Fitaro · Aurora$en$, result_text_en = $en$After outdoor ads I took on a new challenge: conveying a spa experience so the client would want to go and try it, without feeling pushed into the service. Copy that sells without selling.$en$ where title = $en$تجربة Spa · فيتارو · أورورا$en$ and (title_en is null or title_en = $en$$en$);

-- ------------------------------------------------------------
-- 5. Brands
-- ------------------------------------------------------------
update public.brands set name_en = $en$Saudi Brand$en$ where name = $en$براند سعودي$en$ and (name_en is null or name_en = $en$$en$);
update public.brands set name_en = $en$Egyptian Brand$en$ where name = $en$براند مصري$en$ and (name_en is null or name_en = $en$$en$);
update public.brands set name_en = $en$Kuwaiti Brand$en$ where name = $en$براند كويتي$en$ and (name_en is null or name_en = $en$$en$);
update public.brands set name_en = $en$Qatari Brand$en$ where name = $en$براند قطري$en$ and (name_en is null or name_en = $en$$en$);

-- ------------------------------------------------------------
-- 6. site_settings (English keys are separate rows: <key>_en)
-- ------------------------------------------------------------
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
  ($en$cover_lede_1_en$en$, $en$I chose to tell it as a game of ladders and snakes, because my career followed the same idea: it did not always move in one direction. There were steps that took me <span class="hl-ladder">forward</span>, steps that <span class="hl-snake">pushed me back a little</span>, and times I found myself standing in the same place trying to work out <span class="hl-soft">what the next move was?</span> But every time, I learned something new.$en$),
  ($en$cover_lede_2_en$en$, $en$<span class="hl-key">I will take you with me on a journey of passion, experiments, successes and falls.</span> Every move taught me something: the ladder took me a step <span class="hl-ladder">forward</span>, the snake took me <span class="hl-snake">a little back</span>, but every time I came back <span class="hl-soft">knowing how to play better than before.</span>$en$),

  ($en$about_heading_en$en$, $en$Let me tell you who I am.$en$),
  ($en$about_body_html_en$en$, $en$<p>I am <span class="hl-soft">Hadeer Ismail</span>, a media graduate from Ain Shams University, journalism department, and a content writer who began with news writing on websites such as Al Wafd and Dar Al Hilal. Although that was very enjoyable and I learned a lot from it — from <span class="hl-ladder">research, proofreading and verifying information</span> — over time I discovered that <span class="hl-snake">writing on its own was not enough.</span></p>
<p>Then I moved to another kind of marketing that drew me more: <span class="hl-soft">SEO</span>. That was the real beginning of my entry into the world of digital marketing. I worked in it for a long time, learned a lot, and failed a lot too; I experimented, made mistakes, and realised that the point was not just writing a good article, but knowing what people are searching for and how to deliver the right content at the right time.</p>
<p>Over time, the ladder came that moved me to a new stage: <span class="hl-ladder">social media</span>. From there I started seeing the bigger picture. Writing became part of something bigger: an idea, an audience, a brand, a goal, and a way of telling that story.</p>
<div class="about-highlight-box">That is when my move shifted from writing alone to understanding content as part of a bigger picture.</div>
<p>And here is my CV so you can see my moves more clearly.</p>$en$),
  ($en$about_cv_label_en$en$, $en$MY CV$en$),
  ($en$id_monogram_en$en$, $en$H.I$en$),
  ($en$id_name_en$en$, $en$Hadeer Ismail$en$),
  ($en$id_role_html_en$en$, $en$Content Writer<br>SEO · Social Media · Brand$en$),
  ($en$id_meta_1_en$en$, $en$Media graduate · Ain Shams$en$),
  ($en$id_meta_2_en$en$, $en$EG · KSA · KW · QA$en$),
  ($en$id_tag_1_en$en$, $en$4+ Years of Experience$en$),
  ($en$id_tag_2_en$en$, $en$Content Strategist$en$),

  ($en$board_hint_label_en$en$, $en$Shall we play?$en$),
  ($en$board_hint_title_en$en$, $en$This was my journey.$en$),
  ($en$board_hint_sub_html_en$en$, $en$Every stop here represents a real step in my path... look for the highlighted squares and tap any <strong class="hl-key">glowing square</strong> to see more details.$en$),
  ($en$board_start_label_en$en$, $en$START$en$),
  ($en$board_end_label_en$en$, $en$FINISH$en$),
  ($en$board_labels_en$en$, $en${"news":"Journalistic Writing","seo":"SEO Articles","website":"Website Content","social":"Social Media Content","offline":"Offline Marketing Content","billboards":"Billboards & Outdoor Ads","video":"Video Scripting & Creative Direction","final":"FINISH"}$en$),
  ($en$board_extra_squares_en$en$, $en$[]$en$),
  ($en$kind_ladder_en$en$, $en$Ladder$en$),
  ($en$kind_snake_en$en$, $en$Snake$en$),
  ($en$kind_normal_en$en$, $en$Regular square$en$),
  ($en$kind_end_en$en$, $en$FINISH$en$),
  ($en$tooltip_prefix_en$en$, $en$Square$en$),

  ($en$tab_story_en$en$, $en$Story$en$),
  ($en$tab_skills_en$en$, $en$Skills from this square$en$),
  ($en$tab_next_en$en$, $en$The next move$en$),
  ($en$tab_work_en$en$, $en$My work$en$),
  ($en$skills_title_news_en$en$, $en$What I took from this move:$en$),
  ($en$skills_title_seo_en$en$, $en$What I took from this snake:$en$),
  ($en$skills_title_website_en$en$, $en$What I took from this move:$en$),
  ($en$skills_title_social_en$en$, $en$What I took from this move:$en$),
  ($en$showcase_prev_label_en$en$, $en$Previous$en$),
  ($en$showcase_next_label_en$en$, $en$Next$en$),
  ($en$brand_section_label_en$en$, $en$Brand logos · tap for details$en$),

  ($en$skills_slide_en$en$, $en${"title":"So, what can I do?","subtitle":"From a brief to content with a goal, a shape and a clear voice.","years_badge":"4+ Years of Experience in Digital Marketing","groups":[{"number":"01","title":"Content Writing","items":["SEO Articles","Website Content","Social Media Copywriting","Captions & Scripts","Advertising Copy"]},{"number":"02","title":"Content Strategy","items":["Social Media Strategies","Content Plans & Calendars","Content Pillars","Audience Research & Personas","Competitor Analysis","Content Proposals"]},{"number":"03","title":"Creative Thinking","items":["Content Ideas & Concepts","Campaign Concepts","Creative Hooks","Brand Tone of Voice","Storytelling","Visual Direction & Photography Concepts"]},{"number":"04","title":"Research & Planning","items":["Keyword Research","SEO Research","Market & Competitor Research","Content Audits"]}],"footer":"These are the <span class=\"hl-soft\">tools</span> I play with, and you will see how I used them in every move of my journey."}$en$),

  ($en$beyond_slide_en$en$, $en${"title":"Beyond The Published Work","tagline":"Not all work sees the light of day.","paragraphs":["Not every idea reaches execution, and not every effort is visible in the final result.","Ideas were written, strategies were built, proposals were submitted, and projects were worked on that were never published or never reached execution.","I wanted to share part of that work with you — not only the visible result, but also the thinking and effort behind it."],"prompt":"Pick one to explore:","options":[{"id":"ideas","label":"Ideas & Concepts","icon":"bulb","url":""},{"id":"content","label":"Content & Copy","icon":"document","url":""},{"id":"strategies","label":"Strategies","icon":"chart","url":""},{"id":"proposals","label":"Proposals","icon":"presentation","url":""}]}$en$),

  ($en$final_heading_html_en$en$, $en$That's it.<br>The game <span class="accent">isn't over.</span>$en$),
  ($en$final_body_html_en$en$, $en$<p class="final-soft-big hl-soft">And still... the game isn't over.</p>
<p>Because every new project could be a new move, it could be a <span class="hl-ladder">ladder</span>, and it could even be a <span class="hl-snake">snake</span>.</p>
<p>But surely there is a new square waiting for me.</p>
<p>And who knows... maybe <span class="hl-ladder">the next move is with you</span>.</p>$en$),
  ($en$final_question_en$en$, $en$Do you have a move we can play together?$en$),
  ($en$final_cta_en$en$, $en$Let's talk$en$),

  ($en$contact_whatsapp_label_en$en$, $en$WhatsApp$en$),
  ($en$contact_linkedin_label_en$en$, $en$LinkedIn$en$),
  ($en$nav_prev_label_en$en$, $en$Previous$en$),
  ($en$nav_next_label_en$en$, $en$Next$en$),
  ($en$back_label_en$en$, $en$Back to the board$en$),
  ($en$track_prefix_en$en$, $en$Square$en$),
  ($en$portfolio_slide_en$en$, $en${"title":"MY PORTFOLIO","name":"Hadeer Ismail Ibrahim","role":"Content Creator","tags":"Content Writing · Content Strategy · Creative Thinking","line":"Here is part of my journey between the love of writing and the joy of making ideas."}$en$)
on conflict (key) do update set value = excluded.value
where public.site_settings.value is null or public.site_settings.value = $en$$en$;

-- Reminder: URLs, emails, the phone number and brand/client names are
-- intentionally not translated. See translations-review.md for the allowlist.
