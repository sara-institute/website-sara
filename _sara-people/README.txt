SARA PEOPLE PAGE: how to add it to your Quarto site

COPY INTO YOUR SITE'S ROOT FOLDER
  people.qmd            the People page (filter bar + grid)
  _people-grid.ejs      card template used by people.qmd
  person-profile.lua    builds each profile header (photo, role, social links)
  people.scss           all styling (2 columns on phones, 3-4 on tablets, 5 on desktop)
  people/               one .qmd per person + images/ + _metadata.yml + _template.qmd

CHANGE IN _quarto.yml
  1. theme: add people.scss after your own scss
         theme: [litera, custom.scss, people.scss]
  2. project: add so that profile photos are published
         resources:
           - people/images/*
  3. navbar: add   - href: people.qmd
                     text: People

ADD A PERSON
  Copy people/_template.qmd to people/firstname-lastname.qmd, fill the top part,
  write the biography below it, put the photo in people/images/ (portrait, about 4:5, under 300 KB).
  group: trustee | volunteer | speaker
  volunteers: status: present | past
  speakers:   year: 2026   (the year chips appear automatically)

REMOVE THE SAMPLE PEOPLE
  Delete people/sample-*.qmd and people/images/sample-*.jpg before publishing.

RENDER:  quarto render   (or quarto preview)
