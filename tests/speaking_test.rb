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

  def test_invited_talks_are_presented_as_delivered_career_highlights
    assert_match(/class="speaking-eyebrow">Career highlights/, @html)
    assert_match(/invited conference sessions I have delivered/, @html)
    assert_match(/sharing my expertise/, @html)
    [@html, @home].each do |html|
      assert_match(/class="talk-role">Invited speaker<\/span>/, html)
    end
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
