# KAAM DOWN

CONTRACTOR WORKFLOW

**1\. Onboarding & Setup**

* The contractor begins at the Splash & Value Prop Screen.  
* They choose the 'Contractor' role on the Role Selection Screen.  
* Registration or login is completed via email, Google, or Facebook.  
* They must review and accept terms on the Legal & Agreements Screen to enter the platform.

**2\. The Dashboard Experience**

* **Market Tab:** This acts as the main feed, displaying a lazy-loaded list of open jobs that match the contractor's skills. It also features an "Available Now" toggle switch at the top.  
* **Projects Tab (My Jobs):** This section uses a segmented control to help contractors organize their pipeline by Applied, Active, and History.  
* **Profile Tab:** Contractors use this screen to edit their bio, skills, and portfolio photos, as well as view their qualifications.

**3\. Finding & Applying for Work**

* When a contractor finds an interesting post, they open the Job Detail View to read the full description provided by the client.  
* They initiate a bid by clicking the "Apply" button.  
* This triggers the Application Modal (The Quote), where the contractor submits a Price (or Range) along with a text description.

**4\. The Handshake & Contact Swap**

• MVP: After both sides accept, the app reveals a Facebook profile link (or Messenger deep link) so they can coordinate off-platform.

• Privacy: The app does not collect or display phone numbers or street addresses. Only City, State, and Zip are collected for location.

* If the client accepts the contractor's bid, the job posting is closed.  
* Contact information is unlocked, allowing the contractor to view the client's Facebook link.

**5\. Post-Job Closing**

* Once the service is completed, the contractor accesses a shared Review & Rating screen.

* They rate the client using a star rating and criteria toggles, and can add notes in a 500-character text box.  
* Finally, there is a checkbox for a Donate Option presented with a toggle defaulted to $10, allowing an input between $1 and $50.

 

CLIENT WORKFLOW

**1\. Onboarding & Setup**

* The client begins at the Splash & Value Prop Screen, which highlights the mission to connect hosts with local helpers.  
* They choose the 'Client' role on the Role Selection Screen.  
* Registration or login is completed via a modern interface using email, Google, or Facebook.  
* They must review and accept terms on the Legal & Agreements Screen to enter the platform.

**2\. The Dashboard Experience**

* **Market Tab:** This acts as the default view, displaying a lazy-loaded list of available contractors alongside a filter and search bar to help them find the right fit.  
* **Projects Tab (My Projects):** This section uses a segmented control to help clients organize their postings by "Open Posts," "Active Jobs," and "Job History".  
* Profile Tab (Client Settings): Clients use this screen to manage their account information, specifically editing their name and location details (City, State, Zipcode).

**3\. Creating Jobs & Reviewing Bids**

* To request a service, the client opens the Create Job Post screen and fills out the form fields for Category, Description, and Budget Type.  
* Once posted, the client navigates to the Job Detail View. In "State A (Open)," they can see the job status and a list of Candidate applications that have been submitted by contractors.  
* The client can click on a candidate to view their Contractor Profile View, which is a read-only screen displaying the contractor's bio and reviews.

**4\. The Handshake & Contact Swap**

• MVP: After both sides accept, the app reveals a Facebook profile link (or Messenger deep link) so they can coordinate off-platform.

• Privacy: The app does not collect or display phone numbers or street addresses. Only City, State, and Zip are collected for location.

* When the client finds the right fit, they initiate "The Handshake" by accepting the Contractor Candidate, which officially closes the job posting.  
* The Job Detail View shifts to "State B (In Progress)" where the "Unlock Contact Info" feature is triggered.  
* At this stage, the client is allowed to view the selected contractor's Facebook link (and vice versa) to facilitate direct communication.

**5\. Post-Job Closing**

* Once the service is completed, the client accesses a shared Review & Rating screen.  
* They rate the contractor using a star rating and criteria toggles, and can leave specific feedback in a 500-character text box.  
* Finally, the client is presented with a Donate Option, which defaults to a $10 toggle but allows for an inputted amount between $0 and $50.

JOB LISTING STATE A TO STATE B

**1\. State A: The "Open" Layout**

When the client first taps into their active listing, the interface prioritizes reviewing applicants.

* **Header Module:** Clearly shows the job status as "Open" at the top of the screen.  
* **Job Summary Card:** A compact, static view of the original form fields, including the Category, Description, and Budget Type.  
* **Candidate Feed (Bottom Half):** The focal point of State A is the list of Candidate applications. This area displays the incoming bids for the client to review.

**2\. The Interaction: "The Handshake"**

The UI transition is triggered when the client makes a final hiring decision.

* **Profile Inspection:** The client taps a specific candidate to open a read-only view of that contractor’s reviews and bio.  
* **The Decision:** The client presses the primary action button to accept the contractor candidate.  
* **Confirmation:** This action acts as the official "Handshake" for confirming the job.  
* **System Action:** Once confirmed, the system officially closes the job posting, ending the open market phase.

**3\. State B: The "In Progress" Layout**

Immediately after confirmation, the screen dynamically re-renders. The goal of the UI shifts from candidate selection to direct communication.

* **Header Module Update:** The job status indicator updates to show the project is now "In Progress".  
* **UI Replacement:** The list of other candidate applications is entirely removed from the view.  
* **The "Unlock Contact Info" Module:** In place of the candidate feed, the screen now displays the "Unlock Contact Info" section.

• Contact Swap Scope (MVP): Only Facebook link is revealed. No phone numbers or street addresses are exchanged inside the app.

* **Direct Connection:** This new panel features a prominent button or card that allows the client to view the accepted contractor's Facebook link.

REVIEW AND RATING SYSTEM

**UI Elements: Shared Review & Rating Screen**

While this screen looks similar for both user types, the UI dynamically adjusts the text to ask about either the "Host" (Client) or the "Helper" (Contractor).

* **Dynamic Header:** A title that changes based on who is viewing the screen, asking for feedback on the specific Host or Helper involved in the project.  
* **Overall Star Rating Component:** A standard interactive element for the user to provide an overall score. Tapping a star fills it in with the \#80AA50 accent color.

• Verified Reviews (no in-app payments): A review can be marked 'Verified' only after both sides confirm the job was completed (double-confirm)

* **Criteria Toggles:** A set of quick-tap buttons or switches allowing the user to select specific traits.  
* **Feedback Text Box:** A multi-line text input area for detailed written feedback, clearly constrained by a 500-character limit.  
* **Tip Option Module:** A dedicated section for contributing funds.  
   “KAAM’d Down? Let us know how our app helped you today\! Please feel free to tip the app to keep this community service running\!”  
   This will be an In-App Purchase

• Tip/Donate is optional and is never required to connect. Tipping does not affect ratings, review visibility, or search ranking. If shown on a profile, it appears only as a neutral 'Supporter' badge (not featured reviews).

* This includes a predefined toggle set to a $10 amount.  
  * It also features an input control strictly enforcing a minimum of $0 and a maximum of $50.

**Submit Button:** A prominent button at the bottom of the screen to lock in the review and finalize the project history.

* 

# ADDITIONAL FEATURES

### **1\. Contractor Dashboard (Market Tab)**

* **Where it goes:** Add it to the feed of open jobs matching their skills.  
* **The Logic:** Before the system renders the lazy-loaded list, it takes the Contractor's Profile Location (City, State, Zip) and compares it against the Client's Job Posting Location (City, State, Zip).  
* **The UI Result:** Each job card in the Contractor's feed will display a badge or text line (e.g., "📍 3.2 miles away").

### **2\. Client Dashboard (Market Tab)**

* **Where it goes:** Add it to the list of available contractors.  
* **The Logic:** The system takes the Client's default Profile Location (or the location of their currently active open job post) and compares it to the City, State, and Zip of the available Contractors in the lazy-loaded list.  
* **The UI Result:** Each contractor card the Client sees will show how far away that helper is based on their profile settings.

