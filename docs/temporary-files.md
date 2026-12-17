# Temporary files on M1 Max

The two idle Xcode build directories below can be regenerated from source after release acceptance.

- `/Users/sim/ProgrammingProjects/1-macOS/LLM-UsageStatus/dist/0.5.1/DerivedData` — clean-source distribution build.
- `/Users/sim/ProgrammingProjects/1-macOS/LLM-UsageStatus/01_Project/build/Candidate051/DerivedData` — local signing candidate build.

Keep the published artifacts and receipts in `/Users/sim/ProgrammingProjects/1-macOS/LLM-UsageStatus/dist/0.5.1` for distribution support. Keep the validation logs in `/Users/sim/ProgrammingProjects/1-macOS/LLM-UsageStatus/01_Project/build/Fix051-1797514053972` and `/Users/sim/ProgrammingProjects/1-macOS/LLM-UsageStatus/01_Project/build/Candidate051` while investigating any release regression.

The following staging paths can be retired after website and hosted-test evidence review.

- `/private/tmp/llm051-production` — isolated website checkout.
- `/private/tmp/llm051-live` — predeployment website copies.
- `/private/tmp/llm051-deploy` — verified deployment files.
- `/private/tmp/usage051.momxQr` — hosted-test transport and local staging.
