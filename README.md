# PeerReview AI

**Founder:** Fahim Shakil Rahman  
**Status:** Early frontend prototype — not a production review service.

PeerReview AI is intended to help authors prepare manuscripts for journal submission through structured reviewer-style feedback, editorial screening, citation/reference checks, journal-fit intelligence and responsible research-integrity support.

## Current status

- Responsive static landing page and manuscript-preparation interface.
- Four review perspectives are described: methods/design, data/statistics, novelty/literature, and associate-editor screening.
- Users can select manuscript/supporting files in the browser and preview a static checklist.
- **No files are uploaded or transmitted. No AI review, journal matching, citation verification, similarity scan, or journal-metric lookup is connected yet.**

## Important limitations

- A similarity score is not a plagiarism verdict. This project does not access Turnitin's proprietary student-paper or subscription-content databases and must not claim Turnitin equivalence.
- AI-writing detectors are unreliable and must never be used as proof of AI authorship or misconduct.
- Journal scope fit is a relevance estimate, not an acceptance probability.
- Scopus coverage, Journal Impact Factor, CiteScore, acceptance rates and editorial timelines must be sourced, dated and clearly labelled. Do not invent unavailable metrics. Scopus and Clarivate data may require licensed access.
- OpenAlex/Crossref metadata can assist discovery and DOI/reference checks; presence in those databases is not proof of Scopus indexing or journal quality.

## Production architecture still required

GitHub Pages can host this static frontend, but it cannot securely run the private AI backend or store manuscripts. Before accepting real manuscripts, implement:

1. A server-side API/backend and background job queue.
2. Authentication, authorization, rate limits and fair-use quotas.
3. Private object storage with encryption in transit and at rest, short-lived signed access, malware/file validation, retention controls and verified deletion.
4. Server-side secrets management. Never place provider API keys in browser JavaScript or commit them to Git.
5. Clear consent, privacy policy, data-processing disclosures and a way to delete user files/account data.
6. Auditable source/date metadata for journal intelligence and citation checks.
7. Human oversight and clear disclaimers for all AI-generated feedback.

## Run locally

Open `index.html` in a modern browser. No build step is needed.

## Deployment

Enable GitHub Pages for the `main` branch and repository root after reviewing the privacy and prototype notices. Do not advertise file upload or AI-review functionality as live until the backend is implemented and security-tested.
