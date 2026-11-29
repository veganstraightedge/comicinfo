# Looking Up Details in Online Databases

A metadata source is how a comic's details are looked up in an online comics database. This gem defines what one looks like and the pieces it works with; each database gets its own gem that provides a source.

## Looking up an issue

```ruby
require 'comicinfo'

def look_up issue, source:
  # Some databases need more than a series and number to search, such as a year.
  missing = source.missing_details issue
  return puts(missing) if missing

  # The issues that might be this one, best first.
  matches = source.matches issue
  chosen  = matches.first # usually a person picks
  return unless chosen

  # Everything the database knows, added to what the comic already has.
  found = source.issue chosen
  issue.with_blanks_filled_from found
end
```

- `ComicInfo::Match` is one search result: the database's `id` for the issue, a `heading` such as "Saga (2012) #1", `details` to tell matches apart, and the issue's page on the database's site, `site_url`.
- `issue.rank matches` orders matches best first: a series named exactly as the issue's, then a cover dated in its year. Sources call it themselves.
- `issue.with_blanks_filled_from found` keeps every field the comic already has and fills the blank ones. Pages are never changed.

## Looking up a pasted URL

A person may have the issue's page on a database's site open already. `issue_at(url)` reads the issue straight from that URL, with no search, and is `nil` for a URL that isn't one of the source's issue pages. Given several sources, the first that owns the URL answers:

```ruby
def read_issue_at url, sources:
  sources.each do |source|
    next unless source.respond_to? :issue_at

    found = source.issue_at url
    return [source, found] if found
  end

  nil
end

source, found = read_issue_at url, sources: [comic_vine, metron, grand_comics_database]
updated = issue.with_blanks_filled_from found if found # credit source.name
```

## Credit

Every database asks that what is shown from it credits and links to it. Show `source.name`, linked to `source.home_url`, wherever its data appears.

## Writing a source

Ruby has no protocols, so a source is any object that answers these methods:

| Method                   | Returns                                                                                       |
|--------------------------|-----------------------------------------------------------------------------------------------|
| `name`                   | The database's name, such as "Comic Vine", for the credit                                     |
| `home_url`               | The database's home page, as a string, for the credit                                         |
| `missing_details(issue)` | A sentence saying what the issue still needs before it can be searched for, or `nil`          |
| `matches(issue)`         | The search results, each mapped to a `ComicInfo::Match`, in the order `issue.rank` gives them |
| `issue(match)`           | A `ComicInfo::Issue` with everything the database knows about the match's issue               |

In `issue(match)`, build the issue from ComicInfo XML with `ComicInfo.load`, and leave out the fields the database doesn't know, so `with_blanks_filled_from` keeps what the comic already has.

A source may also answer `issue_at(url)`, optionally: recognize the database's own issue page URLs, given as a string, and read the issue from one as a `ComicInfo::Issue`, or return `nil` for any other URL. Without it, a source reads no URLs.
