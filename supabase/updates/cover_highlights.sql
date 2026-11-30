-- ============================================================
-- One-off update: Highlight spans in cover lede texts
-- (Do NOT run automatically; user will run it in Supabase)
-- ============================================================

update public.site_settings
set value = 'اخترت أحكيها على شكل لعبة السُّلَّم والتعبان؛ لأن رحلتي في الشغل كانت واخدة نفس المبدأ زي اللعبة، مكنتش دايما ماشية في اتجاه واحد. فيه خطوات بتاخدني <span class="hl-ladder">لقدام</span>، وخطوات <span class="hl-snake">ترجعني شوية</span>، ومرات الاقي نفسي واقفة في نفس المكان بحاول أعرف إيه النقلة <span class="hl-snake">الجاية؟</span> بس في كل مرة، كنت بتعلم حاجة جديدة.'
where key = 'cover_lede_1';

update public.site_settings
set value = '<span class="hl-key">هاخدك معايا في رحلة فيها شغف، وتجارب، ونجاحات، ووقعات.</span> رحلة كل نقلة فيها كانت بتعلمني حاجة؛ السُّلَّم كان بياخدني خطوة <span class="hl-ladder">لقدام</span>، والتعبان كان بيرجعني <span class="hl-snake">لورا شوية</span>، بس كل مرة كنت برجع وأنا بعرف ألعب أحسن من الأول.'
where key = 'cover_lede_2';
