# Gulf outreach, round 6 (17 Dec 2026)

[CONTACTS.md](CONTACTS.md) lists 43 new companies:

| Country | Companies |
|---|---|
| Qatar | 9 |
| Kuwait | 6 |
| UAE | 9 |
| Oman | 6 |
| Saudi | 8 |
| Bahrain | 5 |

- Every contact comes from the company's own website.
- None of these companies were contacted in rounds 1–5. They were checked against company names, domains, emails and numbers.
- Each row in `contacts.json` has its source page and a caveat.
- [outreach.html](outreach.html) has one-tap WhatsApp and email links.
- The template now says "relocate to Manama" for Bahrain, not "Bahrain, Bahrain". Round 5's template is fixed the same way.

## Best fits (follow up first)
| Company | Why |
|---|---|
| **Qatar Computer Services (QCS)** (Qatar) | Careers page has a **Senior Full Stack Engineer** role open until 31 Dec 2026. Emailed hr@. Worth also applying on their careers page. |
| **QAI Lab** (Qatar) | Doha AI and software studio. A job board showed it hiring a Full-Stack Software Engineer. |
| **NymCard, Bayzat, Alaan, TruKKer** (UAE) | Product companies and fintechs with careers or recruitment inboxes. |
| **Grubtech, Klaim** (UAE) | Hub71 startups. Grubtech has advertised Full Stack Developer roles. |
| **Rihal** (Oman) | Data and software company with developer roles on its careers page. |
| **CXCoast** (Bahrain) | AI voice agents and Arabic NLP. Best GenAI fit this round. |
| **JODAYN** (Saudi), **Gyrate Digital** (Bahrain) | AI consultancies and agencies. |
| **iWesabe** (Saudi) | 31 openings on its jobs page, including Odoo Developer. |
| **Bynd** (Kuwait), **CentrixPlus** (Kuwait) | Bynd has an HR@ inbox. CentrixPlus does Odoo plus AI voice agents. |

**Weaker fits:**
- Most Kuwait and Oman entries are Odoo partners (Walnut, Dynamic Solutions, Baramej, Capital Cloud, Atheer IT), which suits Python and ERP work more than React or GenAI.
- Synergy (an infrastructure integrator) and CTM360 (cybersecurity) are weaker fits too.
- Geidea, Mrsool and Salasa only publish general inboxes.

## Outreach log, 17 Dec
### Email
21 sent from ak2311581@gmail.com:

**15 round-6 best fits:**
- QCS
- QAI Lab
- NymCard
- TruKKer
- Bayzat
- Alaan
- Grubtech
- Klaim
- Rihal
- CXCoast
- JODAYN
- Gyrate Digital
- CentrixPlus
- Bynd
- iWesabe

**6 round-5 companies held from yesterday:**
- Techno Q
- CliqTechno
- Icetulip
- Onsor
- Abdulaal IT
- Braxtone

The other 28 round-6 companies are held for 18 Dec, to stay under about 40 emails a day. They are `mail6.sh` indexes 2–10, 13, 14, 21–23, 25–29, 32–37 and 40–42.

**Gmail note:** Gmail on the phone had started opening new emails from ak9346052261@gmail.com, the account used for the BeFocus emails. The send script caught the wrong sender and stopped before sending. `gmail-send.sh` now scrolls to the top of the email before it checks and switches the sender.

### WhatsApp
15 new chats were sent, 12:07 to 12:30, 1–2 minutes apart. None were restricted.

**Round 6 (9):**
- CXCoast
- iWesabe
- QAI Lab
- Bynd
- Dynamic Solutions Kuwait
- Wingital
- Capital Cloud
- Top Cliff
- MicroSolutions Kuwait

**Round 4 companies still waiting (6):**
- Creative Web Design
- Vibes
- Nuance Digital
- Keifac
- Wavai
- RedSpider

The old drafts in the Keifac, Wavai and RedSpider chats were replaced cleanly.

Two round-6 numbers were not messaged. Walnut's is landline-style, and Baramej's may not be on WhatsApp.

## To do, 18 Dec
- **Email:** the 28 held round-6 companies: `bash mail6.sh 2 3 4 5 6 7 8 9 10 13 14 21 22 23 25 26 27 28 29 32 33 34 35 36 37 40 41 42`.
- **WhatsApp (about 7):** the rest of the round-4 companies still waiting:
  - Prism Digital
  - Digital Graphiks
  - Hike Tech
  - Appness
  - FRESME
  - Horizontal Digital
  - Spark
- **QCS:** consider applying for the Senior Full Stack Engineer role on its careers page before 31 Dec.

### Contacts
All 43 were saved to Google Contacts under ak2311581@gmail.com, named `<Company> HR (<Country>)`, with the note `Gulf job search R6 - <Country>`.

## Replies since round 5
- No company has replied.
- Automated welcome replies came from Programi, Digibots and Hirodots.
- A round-4 email to info@abwabdig… bounced because the recipient's inbox was full.
