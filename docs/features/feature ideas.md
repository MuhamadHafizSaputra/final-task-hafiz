# Feature ideas

## Accepted for the prototype

- **Weight chart on each sheep’s profile.** Plot official weights in kilograms by measurement date and retain the existing list view. Use the same permanent sheep ID to show results before and after an RFID tag replacement. [iLivestock weighing and weight history](https://help.ilivestock.com/en/articles/12942259-weighing-with-eweigh-eweighds-or-a-compatible-digital-weigh-head)
- **Weight-history continuity after RFID tag replacement.** Assign the new tag to the same sheep profile and preserve the official weights and tag assignments already recorded. Retain a pass that finishes uploading after its tag was replaced for reconciliation. [Project handoff](../project-handoff-context.md#rfid-replacement-and-late-uploads) · [Prior art](../research/sheep-farm-feature-research.md#indonesian-prior-art-for-connected-weighing-and-retagging--24-november-2026)
- **Automatic retry for unstable readings.** Keep the same pass active and notify the farmer while the ESP32 continues checking for a stable weight. [Weighing workflow](../project-handoff-context.md#weighing-and-recording-workflow)

## Open options for the farmer app

- **Weighing-session summary.** Show the sheep with official weights and the number of received passes still pending or held for review. Show upload status only when the app has evidence from the device or server. [iLivestock weighing sessions](https://help.ilivestock.com/en/articles/12942259-weighing-with-eweigh-eweighds-or-a-compatible-digital-weigh-head)
- **Body-condition prompt at weighing.** Show how an identified ewe’s official weight has changed since a comparable weighing, using measurement dates. Beside the trend, show the last hands-on body condition score (BCS), its date, and the ewe’s reproductive stage when known. Let the farmer record a fresh score while the ewe is at the scale. A candidate alert would prioritize sheep for inspection. Its trigger needs validation against independent assessments on the partner farm. [Sheep weighing study](https://www.mdpi.com/1424-8220/26/12/3732) · [Ewe body condition study](https://www.mdpi.com/2076-2615/10/7/1182) · [AgriWebb handling workflow](https://help.agriwebb.com/en/articles/3547935-live-session-walkthrough-iam)
- **Indonesian voice notes.** Attach a spoken observation and a farmer-confirmed follow-up to the current sheep and weighing. [AgriWebb Farm Diary](https://help.agriwebb.com/en/articles/16062695-agriwebb-farm-diary)
- **Camera reading of printed ear tags.** Suggest the printed ID for the farmer to verify when RFID fails or when looking up an animal away from the scale.
- **QR lookup in the pen.** Scan an individual animal’s QR code to open its profile, or scan a pen’s QR code to open its photo roster.
- **Sheep face or muzzle recognition.** Use a phone photo to suggest a profile for an enrolled sheep when the ear tag is missing or unreadable. Whole-face and muzzle-only matching are candidate approaches. [Sheep Android prototype](https://www.mdpi.com/2076-2615/13/11/1824) · [Sheep image dataset](https://data.mendeley.com/datasets/rb2z9mhkjj/1)
- **Feed cost per kilogram gained by a pen.** Match feed expenditure and weight gain for the same animals and period. [Farm-feature research](../research/sheep-farm-feature-research.md#1-how-much-did-the-feed-cost-for-each-kilogram-this-pen-gained)
- **Feed-leftover scoring.** Record how much feed remains in a trough to support the next feeding decision.
- **Age-aware comparison at weaning.** Show each lamb’s measured weight and age alongside comparable peers. [Farm-feature research](../research/sheep-farm-feature-research.md)
- **Growth forecasting and selection of sheep to weigh.** Use recorded weights to estimate progress toward a target and suggest which sheep to weigh next. Previous daily gain and weighing quality are possible inputs.
- **Health and breeding prompts.** Explore screening prompts, expected birth dates, and alerts for the onset of labor.

## Open options for weighing and data recovery

- **Session roster check.** Compare the expected pen roster with detected crossings and unique sheep with accepted weights. Flag missing, untagged, ambiguous, or repeated crossings before the group leaves the scale.
- **Operator-triggered reweigh.** Let the farmer retry a reading when they suspect the accepted weight is wrong. [iLivestock reweigh workflow](https://help.ilivestock.com/en/articles/12942259-weighing-with-eweigh-eweighds-or-a-compatible-digital-weigh-head)
- **Selective recovery of interrupted uploads.** Compare full replay with a single request for all missing sample ranges or staged requests up to the first qualifying stable window. [Project handoff](../project-handoff-context.md#thesis-contribution-and-evaluation)

## Future marketplace ideas

- **Separate sheep marketplace.** Let farmers create listings and choose which approved measurements to publish. [Marketplace scope](../project-handoff-context.md#future-marketplace)
- **Dispatch support and animal identity checks for orders.** Help staff match the sheep prepared for delivery to the sheep recorded on each order. [Marketplace scope](../project-handoff-context.md#future-marketplace)
