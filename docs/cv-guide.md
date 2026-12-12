# Writing a CV and cover letter that work: a guide for engineers in Europe

This guide collects what research, European career services and parser vendors
say about CVs and cover letters. It favours European sources (VDAB, Europass,
EURES, Dutch and Belgian career services, Textkernel) and uses American
studies only where nothing comparable exists; those are marked. Much of the
evidence on CVs is thin: small samples, simulations, or surveys by companies
that sell CV services. Where that is the case, the guide says so.

## 1. Two readers: software and a person

Your CV is read twice: first by software that turns the PDF into fields, then
by a person who decides in seconds whether to read on.

**What the software does.** An applicant tracking system (ATS) stores your
application; a parser inside it extracts the text layer of your PDF and maps
it onto fields such as name, job titles and dates. Textkernel, the Amsterdam
parser used by many European ATS vendors, names corrupt PDFs, text inside
images and vertical or rotated text as the main causes of poor results
([Textkernel docs](https://developer.textkernel.com/tx-platform/v9/resume-parser/overview/getting-started/)).
It also explains that a plain top-to-bottom reading of a multi-column CV mixes
up content from different columns, which is why it built special handling for
them ([Textkernel blog](https://textkernel.com/learn-support/blog/improving-extraction-from-column-resumes)).
A layout that never needs that special handling is the safer bet.

**What the software does not do.** The claim that "75% of CVs are rejected by
a robot" has no traceable source. In interviews with 25 recruiters, 92% said
their system does not reject CVs automatically on formatting, design or
missing keywords; all of them used knockout questions (work permit, required
diploma) and only 2 used content-based auto-rejection
([Enhancv, 2025](https://enhancv.com/blog/does-ats-reject-resumes/); small
sample, commercial source). In practice, early rejections come from those
knockout questions and from the volume a recruiter has to get through.

**AI screening in the EU.** Tools that rank or filter candidates are
high-risk systems under the EU AI Act (Annex III, point 4(a)), even when a
recruiter can override them
([AI Act Service Desk](https://ai-act-service-desk.ec.europa.eu/en/employment-0)).
Employers must keep a human in the loop and inform candidates, and you can ask
for a human review of a decision
([EURES](https://eures.europa.eu/jobseekers-know-your-rights-age-ai-hiring-2026-08-27_en)).
For your CV the consequence is simple: clean text, standard headings and
concrete facts are what both a parser and a language model read best.

**What this template does about it.** Icons are vector drawings, not font
characters; each date shares a line with its job; there is one reading column;
contact details are in the body; there is no hyphenation; the PDF metadata is
filled in. The tag chips sit close enough together that extractors read them as
one line. Run `tools/ats-check.py` on your PDF to confirm all of it.

## 2. The first half minute

In a Dutch survey of 1,013 HR professionals, recruiters took about 30 seconds
to decide whether a CV deserved more attention, and 96.6% said the layout
influences that decision
([Jobseeker HR trends 2026](https://www.jobseeker.com/nl/cv/artikelen/recruitment-hr-trends)).
An eye-tracking study by Ladders (US, 2018) found an average first scan of 7.4
seconds. CVs with a simple layout, clear headings, a short overview at the
top, bold job titles and bulleted achievements held attention longest.
Cluttered layouts with long sentences, multiple columns and very little white
space did worst ([Ladders, press release](https://onrec.com/node/118330)). So
a dense page is fine, a crammed one is not: cut content before you cut the
space between entries.

So put the things a recruiter scans for where the eye lands first:

- your name and the job you want (the tagline) at the top;
- job title, employer and dates on one line per role;
- the strongest, most recent experience first.

**Conventional beats striking.** In a Norwegian study, the CVs of twelve
candidates for one real job were rated in three layouts with the same content:
formal, on pastel paper, and "creative". The formal version had almost twice
the interview chance of the creative one
([BI Norwegian Business School](https://partner.sciencenorway.no/bi-forskningno-job/thumbs-down-for-creative-rsums/1374873),
reporting Arnulf, Tegner and Larssen, 2010; 90 raters, half of them students).
A CV looks clean
when its parts are grouped and aligned, not when it has more decoration. This
template follows a few rules for that; they come from typography, not from
CV research:

- a heading sits closer to its own content than to the section above it;
- all content shares one left edge, and all dates are right-aligned on one
  axis, with figures of equal width so the years line up;
- contact details are set in aligned columns;
- one accent colour, used only for your name, headings, job titles and icons;
- nothing carries meaning through graphics alone: no skill bars, no icons
  without a word next to them.

## 3. Length and order

VDAB advises one to two pages, in this order: personal details, a short
"about me" of at most five lines, work experience (most recent first),
education, skills
([VDAB](https://www.vdab.be/jobs/solliciteren/cv/tips-en-voorbeelden)). Dutch
career services give the same two-page ceiling
([CNV](https://www.cnv.nl/themas/jouw-loopbaan/solliciteren/zo-maak-je-een-goed-cv/)).

- **Student or first job:** one page is usually enough. Put education first if
  it is your strongest asset, and use internships, student-team projects and
  holiday jobs as experience.
- **A few years of experience or more:** two pages. In a hiring simulation,
  recruiters preferred two-page CVs, more strongly for senior roles
  ([ResumeGo, US simulation](https://resumego.net/research/one-or-two-page-resumes));
  Jobscan argues that real interview rates favour shorter CVs for entry-level
  applicants ([Jobscan](https://www.jobscan.co/blog/page-length-is-not-what-recruiters-say-they-prefer/)).
  Both point the same way: length should follow relevant content.
- Leave out "references available on request". Recruiters assume it.

## 4. Personal details: what is normal where

There is no single European norm. Europass treats date of birth and
nationality as optional and tells you to check local practice
([Europass instructions](https://www.eeas.europa.eu/sites/default/files/europass_cv_instructions.pdf)).

| Country | Photo | Date of birth |
|---|---|---|
| Belgium | optional; often left off unless relevant or asked ([EURES](https://eures.europa.eu/living-and-working/living-and-working-conditions/living-and-working-conditions-belgium_nl)) | optional; VDAB's example includes it |
| Netherlands | optional | optional |
| Germany, Austria, Switzerland | expected | expected |
| France | mixed; increasingly left off | mixed |
| UK, Ireland | no | no |

Rows other than Belgium are conventions reported by career sites
([example](https://www.bliply.eu/blog/cv-conventions-across-europe)); check
recent vacancies in your field. Discrimination on age and origin is a known
problem in Belgium, and some agencies now forward anonymised CVs
([The Brussels Times](https://www.brusselstimes.com/357920/only-anonymous-resumes-to-be-shared-by-employment-agency-accent)).
When the norm leaves you a choice, leaving out photo and date of birth costs
nothing. In the template, `photo=false` removes the photo and `\details{...}`
holds whatever personal line you do want (driving licence, work permit).

Never include: marital status, national ID number, or health information.
VDAB advises not to mention illness on a CV; explain a gap in one neutral
sentence instead.

Use an e-mail address with your name in it, a phone number in international
format (+32 ...), your city rather than your full address, and a LinkedIn
profile that says the same as your CV.

## 5. Bullet points for engineers

Every bullet answers: what did you do, how, and what came of it. MIT calls this
a PAR statement (problem, action, result) and asks you to quantify the result
where you can
([MIT UPOP](https://upop.mit.edu/wp-content/uploads/2024/02/UPOP_Resume_Guidelines.pdf)).
Start with a strong verb and drop "responsible for" and "duties included"
([Boston University, College of Engineering](https://www.bu.edu/eng/files/2022/07/Better-Bullet-Points-for-Resumes.pdf)).
Do not inflate; an interviewer will ask about every number
([MIT CommLab](https://mitcommlab.mit.edu/meche/commkit/cv-resume/)).

| Weak | Strong |
|---|---|
| Responsible for protection studies | Designed protection schemes for 14 medium-voltage substation retrofits (10–36 kV) |
| Worked with Python | Automated short-circuit studies with Python and the PowerFactory API, cutting study time from three days to half a day |
| Helped with commissioning | Led the commissioning of three battery storage sites (4 to 20 MWh), up to acceptance by the grid operator |
| Did a thesis on control | Reduced frequency deviation after a 30% load step by 35% with a grid-forming controller, validated on a 15 kW HIL bench |

Numbers that work for engineers: size (kV, MW, kN, m³/h), count (sites,
machines, drawings), time or cost saved, error or scrap rate, test coverage,
people coached. Three to five bullets for a recent role, one or two for older
ones.

## 6. Showing who you are

Recruiters form a picture of your personality from your CV whether you help
them or not. In a US study with 244 recruiters, those pictures agreed poorly
with each other and with the applicants' own personality scores, yet they
still predicted how employable the recruiter found the applicant
([Cole et al., 2009](https://doi.org/10.1007/s10869-008-9086-9)). Adjectives
do not steer that picture; facts do. European experiments show which facts
help:

- **Signs of social skills.** 579 German HR managers chose between pairs of
  fictitious CVs. Next to grades, signals of social skills and of maturity
  (such as a longer internship) raised the chance of an interview. For
  school leavers, volunteering was the strongest social signal; for
  university graduates it was a team sport, as opposed to an individual one
  ([Piopiunik et al., 2020](https://www.iza.org/publications/dp/11283),
  European Economic Review).
- **Volunteering.** In a field experiment in Flanders with fictitious
  applications to real vacancies, candidates who mentioned volunteering got
  about one third more interview invitations than candidates who did not
  ([Baert & Vujić, 2018](https://www.iza.org/publications/dp/9649),
  Journal of Population Economics).
- **Sports you do with others.** In Sweden, men whose application mentioned
  leisure sports got about 2 percentage points more callbacks. The effect
  came mainly from sports such as football and golf, not from running or
  swimming, which suggests that employers read it as a sign of social skills
  rather than fitness
  ([Rooth, 2011](https://www.iza.org/publications/dp/4684), Labour Economics).

What to do with this:

- **Give each activity a role and a fact.** "I plan the Sunday rides of a
  40-member club" tells a reader something; "cycling" does not. The same
  goes for a student team, a job fair you organised, or juniors you coach.
- **Show growth.** A promotion gets its own entry with its own dates
  (Power Systems Engineer, then Senior Power Systems Engineer at the same
  employer). It shows progress, and a parser stores both titles.
- **Say what you want.** End the summary with one first-person sentence on
  the work you are looking for and why. That is the only place where
  motivation belongs on the CV; the letter does the rest.
- **Leave out the adjectives.** "Team player", "motivated", "gedreven",
  "stressbestendig": VDAB advises backing every quality with an example
  instead ([VDAB](https://www.vdab.be/jobs/solliciteren/cv/tips-en-voorbeelden)).
  `tools/cv-lint.py` flags the common ones in English and Dutch.

## 7. Skills and languages

- Group skills by domain (Power systems, Automation, Programming) and name
  tools exactly as the vacancy does: "TIA Portal", "EPLAN Electric P8",
  "SolidWorks", not "CAD software".
- Back skills up with experience; VDAB gives the example "customer-oriented:
  three years in a call centre". The tags under each job in this template do
  that link for you.
- Avoid rating bars and dots. A self-assigned "80%" tells a reader nothing, and
  the graphic carries no text for a parser
  ([Jobscan](https://www.jobscan.co/blog/levels-of-skill-on-resume); opinion
  rather than research, but there is no evidence for the bars either).
- Give languages as CEFR levels (A1 to C2). Employers across Europe know the
  scale, and some test it in the first call
  ([Europass](https://www.eeas.europa.eu/sites/default/files/europass_cv_instructions.pdf)).
  Be honest about the level.

## 8. Projects, certificates and publications

For engineers these are evidence, not filler. A student-team project, a thesis
in a company, an open-source tool or a test bench you built shows how you work.
Link to the code or a report. List certificates that employers screen for,
for example VCA safety certificates in Belgium and the Netherlands, BA4/BA5
electrical qualifications (AREI) in Belgium and NEN 3140 in the Netherlands. Researchers add publications and talks.

## 9. Tailoring and keywords

Read the vacancy and use its words where they are true for you: the same tool
names, the same standards, the same job title in your tagline. Recruiters
search the ATS database with those words, and an AI ranking tool compares your
text with the vacancy. The checker helps:

```powershell
python tools/ats-check.py build/cv-en.pdf --job vacancy.txt
```

It lists the technical terms and word pairs from the vacancy that are not in
your CV. Add only what you can defend in an interview.

## 10. Sending it

- **Proofread.** In an experiment with 445 recruiters in Flanders, a CV with
  a few spelling errors was 7.3 percentage points less likely to lead to an
  interview, and one full of errors 18.5 points. Recruiters read the errors
  as a sign of lower conscientiousness, social skills and mental ability
  ([Sterkens et al., 2023](https://doi.org/10.1371/journal.pone.0283280), PLOS
  ONE). Run a spell checker, run `tools/cv-lint.py`, and let one other
  person read it.
- Send a PDF unless the employer asks for Word. Name it
  `Firstname-Lastname-CV.pdf`.
- Fill in the application form completely, even if it repeats your CV: the
  form fields feed the knockout questions.
- In Belgium, keep your VDAB profile up to date; employers searching VDAB
  only see that profile, not your PDF
  ([VDAB](https://www.vdab.be/jobs/solliciteren/cv)).

## 11. The cover letter

**Does it matter?** In a field experiment with 7,287 applications, a tailored
letter got a 16.4% callback rate, a generic one 12.5% and no letter 10.7%
([ResumeGo](https://www.resumego.net/research/cover-letters/); US, 2019–2020,
commercial source). The gain comes from tailoring: a generic letter adds
little.

**Length.** One page at most: VDAB advises one page
([VDAB](https://www.vdab.be/jobs/solliciteren/motivatiebrief/tips-en-voorbeelden)),
Dutch career sites suggest about 300 to 400 words
([YoungCapital](https://www.youngcapital.nl/sollicitatietips/motivatiebrief/opmaak-motivatiebrief/hoe-lang-moet-een-motivatiebrief-zijn)),
and in a recruiter survey half a page was the most common preference
([Zety](https://zety.com/blog/recruiting-preferences); commercial survey).

**Structure** (following VDAB):

1. **Header and subject.** Your details, the employer's, and a subject line
   with the job title and reference number. The template's letter shares the
   CV header, so the two look like one application.
2. **Salutation by name** if the vacancy names a contact person
   ("Dear Ms Willems," / "Geachte mevrouw Willems,").
3. **A specific opening.** Say which job and why this employer, in a way that
   could not be copied into another letter. VDAB lists "I saw your vacancy and
   it seemed interesting" and "I am very motivated" as openings to avoid.
4. **Evidence, mapped to the vacancy.** Take two or three requirements from
   the vacancy and give, for each, one concrete result from your experience.
   Recruiters prefer reading about relevant experience over general motivation
   ([Zety](https://zety.com/blog/recruiting-preferences)). Do not retell the
   CV; pick and explain.
5. **Close.** Offer to explain more in an interview, mention availability if
   it matters, and end with "Kind regards," / "Met vriendelijke groet,".

Short paragraphs, active sentences, first person. Read it aloud once; cut every
sentence that would fit any company.

## Checklist

- [ ] Name and target job at the top; contact details in the body.
- [ ] Most recent experience first; every role with title, employer, place and
      dates on one line.
- [ ] Bullets start with a verb and end with a result; numbers where possible.
- [ ] Skills named as in the vacancy; languages as CEFR levels.
- [ ] Volunteering, teams and interests with a role and a fact; no adjectives
      about yourself.
- [ ] Photo and date of birth only where that is the local norm.
- [ ] One or two pages; no empty half page of filler.
- [ ] `tools/ats-check.py` passes, and `--job` shows no true skill missing.
- [ ] `tools/cv-lint.py` gives no advice you disagree with; spell-checked and
      read by one other person.
- [ ] Letter: named salutation, specific opening, two or three proofs mapped
      to the vacancy, one page at most.
- [ ] File named `Firstname-Lastname-CV.pdf`; form fields filled in.
