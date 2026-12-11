# app.R
# =============================================================================
# Layout only: the navbar and which page goes where.
# Each page lives in its own file in R/ (Shiny loads that folder automatically).
# Shared helpers: R/helpers.R · story page template: R/page_story.R
# (charts are written in each page file)
#
# The navbar has four items: Home, Story (the guided pages in reading order:
#   1-5 -> Over Time -> Beating Expectations -> Forecast & Models ->
#   Conclusion), Explore (Explorer, World Map) and About.
# Story pages are guided: fixed figures with headline findings, no choices.
# Each ends with a "Next ->" button; the `value` of each nav_panel
# ("wealth", "inequality", ...) is what those buttons use.
# Explore (Explorer, World Map) is for free exploration.
#
# Run the app: open this file in RStudio and click "Run App",
# or run shiny::runApp() in the console from the project folder.
# =============================================================================

# Look of the whole site ------------------------------------------------------
# Fonts: a serif for headings and a clean sans-serif for text (the "data
# journalism article" look). font_google() downloads them the first time the
# app runs and keeps a copy, so it needs internet once.
# bs_add_rules() adds our own CSS on top of Bootstrap: the takeaway pull-quote,
# the key-number badges on figures, and softer cards. $primary etc. are
# Bootstrap's variables, so the CSS follows the theme colours.
app_theme <- bs_theme(
  version = 5,
  primary = "#1c5cab",
  base_font = font_google("Inter"),
  heading_font = font_google("Fraunces", wght = c(500, 600))
) %>%
  bs_add_rules("
    .story-page h2 { font-size: 2.4rem; margin-bottom: .25rem; }
    .story-page .lead { color: #55595e; }
    .takeaway {
      border-left: 6px solid $primary; background: rgba($primary, .05);
      border-radius: 0 10px 10px 0; padding: 1rem 1.4rem; margin: 1.5rem 0 2rem;
      font-family: $headings-font-family; font-size: 1.35rem; line-height: 1.45;
    }
    .takeaway-label {
      display: block; font-family: $font-family-sans-serif; font-size: .72rem;
      font-weight: 600; letter-spacing: .08em; text-transform: uppercase;
      color: $primary; margin-bottom: .3rem;
    }
    .card { border-color: #e6e6e3; box-shadow: 0 1px 3px rgba(0, 0, 0, .05); }
    .card-header { background: transparent; border-bottom-color: #efefec; }
    .figure-stat {
      background: rgba($primary, .1); color: $primary; font-weight: 600;
      border-radius: 999px; padding: .2rem .7rem; font-size: .8rem; white-space: nowrap;
    }
    .figure-caption { color: #4a4d52; }
    .stat-box { border: 1px solid #e6e6e3; border-radius: 10px; padding: .7rem 1rem; height: 100%; }
    .stat-box .stat-value { font-family: $headings-font-family; font-size: 1.7rem; color: $primary; }
    .stat-box .stat-label { font-size: .8rem; color: #6b6f75; }

    /* Big banner at the top of Home and About us, with an SVG illustration */
    .page-hero {
      display: flex; align-items: center; gap: 2rem;
      background: linear-gradient(135deg, #0d366b 0%, #1c5cab 70%, #2a78d6 100%);
      color: #fff; border-radius: 18px; padding: 2.6rem 2.8rem; margin-bottom: 2rem;
      overflow: hidden;
    }
    .page-hero h1 { color: #fff; font-size: 2.5rem; line-height: 1.15; margin: .3rem 0 1rem; }
    .page-hero .chapter-kicker { color: #bcd6f6; }
    .hero-text { flex: 1 1 55%; }
    .hero-art { flex: 1 1 45%; }
    .hero-art img { width: 100%; max-height: 330px; }
    .hero-lead { font-size: 1.12rem; color: #e3eefb; max-width: 36rem; }
    .hero-course { color: #bcd6f6; font-size: .9rem; margin: 0; }
    .hero-buttons { display: flex; gap: .8rem; flex-wrap: wrap; margin-top: 1.4rem; }
    .page-hero-small { padding: 2rem 2.4rem; }
    .page-hero-small .hero-art img { max-height: 220px; }
    @media (max-width: 768px) {
      .page-hero { flex-direction: column; padding: 1.8rem; }
      .page-hero h1 { font-size: 1.8rem; }
    }

    /* Chapter header band at the top of every story page */
    .chapter-band {
      display: flex; align-items: center; justify-content: space-between; gap: 1.5rem;
      background-color: rgba($primary, .06);
      background-image: radial-gradient(rgba($primary, .14) 1.2px, transparent 1.2px);
      background-size: 16px 16px;
      border-radius: 16px; padding: 1.8rem 2.2rem; margin-bottom: 1.5rem;
    }
    .chapter-band h1 { font-size: 2.4rem; margin: .2rem 0 .4rem; }
    .chapter-kicker {
      display: inline-block; font-size: .75rem; font-weight: 600; letter-spacing: .1em;
      text-transform: uppercase; color: $primary;
    }
    .chapter-question { font-size: 1.15rem; color: #44484e; margin: 0; max-width: 40rem; }
    .chapter-icon {
      flex: 0 0 auto; width: 88px; height: 88px; border-radius: 50%;
      display: flex; align-items: center; justify-content: center;
      background: $primary; color: #fff; font-size: 2.3rem;
      box-shadow: 0 6px 18px rgba($primary, .3);
    }

    /* Home: key numbers, chapter cards, data strip, team preview */
    .key-numbers {
      display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
      gap: 1rem; margin-bottom: 2.5rem;
    }
    .key-number { border-top: 4px solid $primary; padding-top: .8rem; }
    .key-value { font-family: $headings-font-family; font-size: 2.2rem; color: $primary; line-height: 1.1; }
    .key-text { font-size: .9rem; color: #55595e; margin-top: .3rem; }
    .section-title { margin: 2.2rem 0 1rem; }
    .chapter-grid {
      display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1rem;
    }
    a.chapter-card {
      display: flex; gap: 1rem; align-items: flex-start; text-decoration: none; color: inherit;
      border: 1px solid #e6e6e3; border-radius: 14px; padding: 1.1rem 1.2rem;
      background: #fff; transition: transform .15s ease, box-shadow .15s ease, border-color .15s;
    }
    a.chapter-card:hover {
      transform: translateY(-3px); border-color: rgba($primary, .4);
      box-shadow: 0 8px 22px rgba(13, 54, 107, .12); color: inherit;
    }
    a.chapter-card h5 { margin: .1rem 0 .3rem; }
    a.chapter-card p { font-size: .88rem; color: #55595e; margin: 0; }
    .chapter-card-icon {
      flex: 0 0 auto; width: 44px; height: 44px; border-radius: 12px;
      display: flex; align-items: center; justify-content: center;
      background: rgba($primary, .1); color: $primary; font-size: 1.2rem;
    }
    .chapter-card-kicker { font-size: .7rem; font-weight: 600; letter-spacing: .08em;
                           text-transform: uppercase; color: #8a8f96; }
    .data-strip {
      display: flex; flex-wrap: wrap; justify-content: space-around; gap: 1rem;
      background: #f5f6f8; border-radius: 14px; padding: 1.3rem; margin: 2.5rem 0 1.5rem;
    }
    .data-strip div { text-align: center; }
    .data-strip b { display: block; font-family: $headings-font-family; font-size: 1.6rem; color: #0d366b; }
    .data-strip span { font-size: .85rem; color: #55595e; }
    .team-preview {
      display: flex; align-items: center; justify-content: space-between; gap: 1rem;
      flex-wrap: wrap; border: 1px solid #e6e6e3; border-radius: 14px; padding: 1.2rem 1.5rem;
      margin-bottom: 2rem;
    }
    .team-preview h4 { margin: 0 0 .2rem; }
    .team-preview p { margin: 0; color: #55595e; }

    /* About us */
    .team-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1.2rem; }
    .team-card { text-align: center; border: 1px solid #e6e6e3; border-radius: 16px; padding: 1.6rem 1.2rem; }
    .avatar { width: 110px; height: 110px; border-radius: 50%; object-fit: cover; margin-bottom: .8rem; }
    .team-role { color: $primary; font-weight: 600; font-size: .9rem; margin-bottom: .4rem; }
    .team-bio { color: #55595e; font-size: .92rem; }
    .feature-icon {
      width: 48px; height: 48px; border-radius: 12px; display: flex; align-items: center;
      justify-content: center; background: rgba($primary, .1); color: $primary;
      font-size: 1.3rem; margin-bottom: .7rem;
    }
    .feature p { color: #55595e; font-size: .92rem; }

    /* Conclusion */
    .finding-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 1rem; }
    .one-sentence {
      background: linear-gradient(135deg, #0d366b, #1c5cab); color: #fff; border-radius: 16px;
      padding: 1.6rem 2rem; margin: 2.5rem 0 1rem;
    }
    .one-sentence .takeaway-label { color: #bcd6f6; }
    .one-sentence p { font-family: $headings-font-family; font-size: 1.4rem; line-height: 1.45; margin: 0; }

    /* Data & Methods */
    .source-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 1rem; }
    .source-card { border: 1px solid #e6e6e3; border-top: 4px solid $primary; border-radius: 12px; padding: 1.1rem; }
    .source-card h5 { margin: .2rem 0 .4rem; }
    .source-card p { font-size: .88rem; color: #55595e; margin-bottom: .5rem; }
    .source-card .source-facts { font-weight: 600; color: #0d366b; }
    .source-card .source-cite { font-size: .78rem; color: #7a7f86; margin: 0; }
    .pipeline { background: #fff; border: 1px solid #e6e6e3; border-radius: 14px; padding: 1rem; margin-bottom: .6rem; }
    .pipeline img { width: 100%; }
    .explain-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(270px, 1fr)); gap: 1rem; margin-top: 1rem; }
    .explain-card { background: #f5f6f8; border-radius: 12px; padding: 1rem 1.2rem; }
    .explain-card h5 { color: #0d366b; font-size: 1.05rem; }
    .explain-card p { font-size: .9rem; color: #44484e; margin: 0; }
    .indicator-table table { font-size: .85rem; }
    .limits li { margin-bottom: .5rem; }
    .download-row { display: flex; flex-wrap: wrap; gap: .8rem; margin-bottom: 1rem; }

    /* End-of-chapter link */
    .next-chapter a {
      display: block; text-decoration: none; border-radius: 14px; padding: 1.2rem 1.5rem;
      background: linear-gradient(135deg, #0d366b, #1c5cab); color: #fff;
      transition: transform .15s ease;
    }
    .next-chapter a:hover { transform: translateY(-2px); color: #fff; }
    .next-kicker { font-size: .72rem; letter-spacing: .1em; text-transform: uppercase; color: #bcd6f6; }
    .next-title { font-family: $headings-font-family; font-size: 1.5rem; }

    /* Footer on every page */
    .site-footer {
      background: #0d366b; color: #c9d9ef; padding: 2rem 0 1rem; margin-top: 3rem; font-size: .9rem;
    }
    .site-footer b { color: #fff; }
    .site-footer a { color: #fff; }
    .footer-note { border-top: 1px solid rgba(255, 255, 255, .15); padding-top: .8rem; margin-top: .5rem;
                   font-size: .8rem; color: #9fb7d8; }
  ")

ui <- page_navbar(
  id = "main_nav",
  title = "Beyond Wealth",
  theme = app_theme,
  # Dark blue navbar with light text
  navbar_options = navbar_options(bg = "#0d366b", theme = "dark"),
  # Pages scroll normally. The Explorer and map could stretch to the window
  # instead: fillable = c("explorer", "map")
  fillable = FALSE,
  # Footer on every page (site_footer() in helpers.R)
  footer = site_footer(),
  # When the page changes from code ("Next chapter", Home's chapter cards),
  # Bootstrap opens the parent menu (e.g. "Story") and leaves it open. This
  # closes any open navbar menu after every page change, and scrolls to the top
  # so the new page starts at its header.
  # (The menu is marked open with a "show" class without going through
  # Bootstrap's dropdown, so the class is removed directly, just after the
  # page switch finishes.)
  header = tags$script(HTML("
    $(document).on('shown.bs.tab', '.navbar', function () {
      setTimeout(function () {
        document.querySelectorAll('.navbar .dropdown-menu.show, .navbar .dropdown-toggle.show')
          .forEach(function (el) { el.classList.remove('show'); });
        document.querySelectorAll('.navbar .dropdown-toggle[aria-expanded=\"true\"]')
          .forEach(function (el) { el.setAttribute('aria-expanded', 'false'); });
        // 'instant': Bootstrap's smooth scrolling gets interrupted while the
        // new page's charts load, leaving you halfway down
        window.scrollTo({ top: 0, behavior: 'instant' });
      }, 0);
    });
  ")),

  nav_panel("Home", homeUI("home"), value = "home"),
  nav_panel("About us", aboutUsUI("about_us"), value = "about_us"),

  # The whole guided story in one menu, in reading order. "----" draws a
  # divider line inside the menu.
  nav_menu(
    "Story",
    nav_panel("1. Wealth",          wealthUI("wealth"),             value = "wealth"),
    nav_panel("2. Inequality",      inequalityUI("inequality"),     value = "inequality"),
    nav_panel("3. Public Spending", spendingUI("spending"),         value = "spending"),
    nav_panel("4. Wellbeing",       wellbeingUI("wellbeing"),       value = "wellbeing"),
    nav_panel("5. Institutions",    institutionsUI("institutions"), value = "institutions"),
    "----",
    nav_panel("Over Time",            overTimeUI("over_time"),        value = "over_time"),
    nav_panel("Beating Expectations", expectationsUI("expectations"), value = "expectations"),
    nav_panel("Forecast & Models",    forecastUI("forecast"),         value = "forecast"),
    "----",
    nav_panel("Conclusion",           conclusionUI("conclusion"),     value = "conclusion")
  ),

  nav_menu(
    "Explore",
    nav_panel("Explorer",  explorerUI("explorer"), value = "explorer"),
    nav_panel("World Map", mapUI("map"),           value = "map")
  ),

  nav_panel("Data & Methods", aboutUI("about"), value = "about")
)

server <- function(input, output, session) {
  # Story pages get the main session so their buttons and links can switch tabs
  homeServer("home", parent_session = session)
  aboutUsServer("about_us")
  wealthServer("wealth", parent_session = session)
  inequalityServer("inequality", parent_session = session)
  spendingServer("spending", parent_session = session)
  wellbeingServer("wellbeing", parent_session = session)
  institutionsServer("institutions", parent_session = session)
  overTimeServer("over_time", parent_session = session)
  expectationsServer("expectations", parent_session = session)
  forecastServer("forecast", parent_session = session)
  conclusionServer("conclusion", parent_session = session)

  explorerServer("explorer")
  mapServer("map")
  aboutServer("about")
}

shinyApp(ui, server)
