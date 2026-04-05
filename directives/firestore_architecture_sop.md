# Firestore Database Architecture & Query Structure SOP

**Status**: Active  
**Component**: Database Architecture & Modeling  
**Applies To**: Firestore Data Structuring, Routing, and Query Modeling

This directive applies whenever you are tasked with designing, storing, fetching, or structuring new data within Firebase/Firestore. You must adhere to the 3-layer architecture by optimizing data structure explicitly for deterministic application efficiency.

## 1. Always Decouple Payload Data vs. Query Indexes
When deciding where to store information, **you must prioritize efficiency** and logically separate generic document payload data from searchable parameters. 

### Payload Data (Data Tab / Standard Collections)
*   **What it is:** Information strictly used to render strings, URLs, long-form bios, and static UI elements.
*   **Where it lives:** Heavy generic collections (e.g. `users`).
*   **Rule:** Never query the system using these payload fields directly, reducing read overhead.

### Query Indexes (Search Vector Collections)
*   **What it is:** Essential metrics (booleans, nested lists, references, locations) that determine if a document should be dynamically served to the application.
*   **Where it lives:** Segregated, lightweight snapshot collections specifically engineered for single-source querying (e.g. `available_contractors` instead of streaming all `users`).
*   **Rule:** Whenever dynamic `List` or `Map` datasets need filtering, segregate the searchable vectors out into a specialized collection to keep client-side pull sizes aggressively small. 

## 2. Always Recommend the Most Efficient Query Topology
Whenever a user asks for a new dynamic feature, you must **actively recommend the most efficient querying structure**, defaulting to performant solutions natively.

*   **Filter Streaming vs. Pull-to-Refresh:** Continuously streaming heavy snapshot queries (e.g. `.snapshots()`) across wildcard parameters wastes device performance and burns Firebase read quotas. Actively suggest moving to localized `FutureBuilder` requests (e.g. `RefreshIndicator`) whenever live sub-second streaming isn't strictly necessary.
*   **Composite Indexing Prerequisites:** If you are drafting a compound query mapping multiple fields together (e.g. `role == 'contractor'` AND `skills array-contains 'Plumbing'`), you must explicitly document the required visual **Composite Index** the developer needs to build natively inside the Firebase Console Indexes tab for the query to actually execute without throwing a `FailedPrecondition` exception. 
*   **Flat Over Nested:** If a data point requires robust multi-faceted searching, keep it flat as a first-class citizen of a dedicated collection. Avoid deep nesting inside array Maps without solid deterministic justification.
