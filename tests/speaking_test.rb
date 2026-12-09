require_relative "test_helper"

class SpeakingTest < Minitest::Test
  def setup
    @html = File.read("#{SITE}/speaking/index.html")
    @home = File.read("#{SITE}/index.html")
  end

  def test_conference_talk_is_published_with_verified_details
    assert_match(/When Everyone Can Code, Who Owns Production\?/, @html)
    assert_match(/QCon San Francisco 2026/, @html)
    assert_match(/<time datetime="2026-11-18">November 18, 2026<\/time>/, @html)
    assert_match(%r{href="https://qconsf.com/presentation/nov2026/when-everyone-can-code-who-owns-production"}, @html)
    refute_match(/Liquid (Error|Warning)|\{\{|\{%/, @html)
  end

  def test_unavailable_media_links_are_omitted
    card = @html[/<article class="talk-card">.*?<\/article>/m]
    refute_nil card
    refute_match(/Watch recording|>Slides<|<iframe|href=""/, card)
  end

  def test_talks_are_newest_first_and_haproxy_shows_presentation_date
    cards = @html.scan(/<article class="talk-card">.*?<\/article>/m)
    assert_equal 4, cards.size
    assert_match(/When Everyone Can Code, Who Owns Production\?/, cards.first)
    assert_match(/Beyond Zero Trust: Continuous Validation for Modern Enterprise Security/, cards[1])
    assert_match(/Hard-Earned Lessons in Access Control at Scale/, cards[2])
    card = cards.last
    assert_match(/Modernizing LinkedIn&#39;s Traffic Stack/, card)
    assert_match(/HAProxyConf 2022/, card)
    assert_match(/<time datetime="2022-11-08">November 8, 2022<\/time>/, card)
    refute_match(/November 9|conference dates/, card)
    assert_match(%r{href="https://www.haproxy.com/user-spotlight-series/modernizing-linkedins-traffic-stack">Slides &amp; transcript}, card)
    assert_match(%r{href="https://www.youtube.com/watch\?v=Pr1b2UdyZLk">Watch recording}, card)
  end

  def test_rsac_recording_discloses_free_membership_requirement
    card = @html.scan(/<article class="talk-card">.*?<\/article>/m)[1]
    assert_match(/<time datetime="2026-03-23">March 23, 2026<\/time>/, card)
    assert_match(/Co-presented with Mitendra Mahto/, card)
    assert_match(%r{href="https://portal.onersac.com/link/library/F149449DBDF84126A0F5A6B2BFC45D29">Watch on RSAC \(free membership\)}, card)
  end

  def test_invited_talks_are_presented_as_delivered_sessions
    assert_match(/invited sessions and conference presentations I have delivered/, @html)
    assert_match(/sharing my expertise/, @html)
    [@html, @home].each do |html|
      assert_match(/class="talk-role">Invited speaker<\/span>/, html)
    end
  end

  def test_ieee_paper_presentation_links_to_the_dated_program_entry
    card = @html.scan(/<article class="talk-card">.*?<\/article>/m)[2]
    assert_match(/IEEE ICCST 2025/, card)
    assert_match(/Paper presenter/, card)
    refute_match(/Invited speaker/, card)
    assert_match(/<time datetime="2025-10-17">October 17, 2025<\/time>/, card)
    assert_match(/San Antonio, TX/, card)
    assert_match(%r{href="https://swri-assets.s3.us-east-1.amazonaws.com/library/email/2025/iccst-conference-proceedings-2025.pdf#page=31">Conference program \(PDF\)}, card)
  end

  def test_homepage_features_talk_and_links_to_speaking_page
    section = @home[/<section class="selected-talks".*?<\/section>/m]
    refute_nil section
    assert_match(/When Everyone Can Code, Who Owns Production\?/, section)
    assert_match(%r{href="/speaking/"}, section)
    navigation = @home[/<nav\b.*?<\/nav>/m]
    refute_nil navigation
    assert_match(%r{href="/speaking/".*?Speaking & Media}mi, navigation)
  end

  def test_featured_talk_is_not_repeated_on_paginated_blog_pages
    pages = Dir.glob("#{SITE}/page*/index.html")
    refute_empty pages, "Expected paginated blog pages for this site's posts"
    pages.each do |path|
      refute_match(/class="selected-talks"/, File.read(path))
    end
  end
end
