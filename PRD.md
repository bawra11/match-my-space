# Product Requirements Document (PRD)
## Match My Space (MMS)
### For UI/UX Design Reference

**Version:** 1.0
**Last Updated:** 2024
**Status:** In Development
**Audience:** UI/UX Designers, Product Designers

---

## 1. Product Vision

**Match My Space** is an AI-powered interior design matchmaking platform that connects homeowners with verified interior designers. The platform uses conversational AI to capture project requirements and intelligently match homeowners with designers based on budget, style preferences, location, and project scope.

### Core Value Propositions
- **AI-Powered Matchmaking**: Intelligent concierge that understands requirements and finds perfect designer matches
- **Quality Assurance**: Curated, verified designers with transparent pricing
- **Seamless Experience**: Intuitive, beautiful interface across all devices
- **Time-Saving**: Automated matching process reduces time from weeks to minutes

---

## 2. Target Users

### Primary Users

#### Homeowners
- **Who they are:** Individuals seeking interior design services for residential or commercial spaces
- **Goals:** Find designers matching their budget, style, and location preferences quickly
- **Pain points:** Overwhelmed by too many options, unclear pricing, difficulty verifying quality
- **Tech comfort:** Moderate to high smartphone/device usage

#### Interior Designers
- **Who they are:** Professional interior designers seeking new clients
- **Goals:** Showcase portfolio, receive qualified leads, manage client inquiries
- **Pain points:** Difficulty reaching right clients, time spent on unqualified leads
- **Tech comfort:** Moderate to high, comfortable with digital portfolios

---

## 3. User Flows & Screen Breakdowns

### Flow 1: New Homeowner Journey - Finding a Designer

#### Step 1: Landing Page
**Screen Purpose:** Introduce the product and guide users to start

**Visual Elements:**
- **Hero Section:** Large gradient container with headline "Design your perfect space. Powered by AI + top designers."
- **Subheadline:** Brief value proposition text
- **Feature Chips:** Three chips showing "AI Concierge", "Verified Designers", "Cross-platform"
- **How It Works Section:** Four-step list with checkmark icons
  - Step 1: Chat with AI to capture requirements
  - Step 2: Review curated designer matches
  - Step 3: Browse portfolios, then chat or call
  - Step 4: Book and track in dashboard
- **Value Cards:** Three cards in a row showing:
  - Fast matchmaking (with flash icon)
  - Quality assurance (with verified icon)
  - Stay on track (with dashboard icon)
- **Primary CTA Button:** "Login / Register" button (changes to "Go to Dashboard" if logged in)
- **Floating Action Button:** "AI Chat" button with smart toy icon, positioned bottom-right

**User Actions:**
- Scroll to read information
- Tap "AI Chat" FAB to start conversation
- Tap "Login / Register" to authenticate

**Visual States:**
- Default: All content visible
- Authenticated: Button text changes to "Go to Dashboard"

---

#### Step 2: AI Chat Screen
**Screen Purpose:** Capture project requirements through natural conversation

**Visual Layout:**
- **App Bar:**
  - Back arrow (navigates to landing)
  - Title: "Match My Space Assistant"
  - User avatar button (top right)
- **Header Section:**
  - Title: "Tell us about your project"
  - Subtitle: "The AI concierge captures requirements and finds designer matches."
  - Optional "Clear Chat" text button (only visible when chat history exists)
- **Message List Area:**
  - Scrollable list of messages
  - User messages: Right-aligned, primary container color, rounded corners
  - AI messages: Left-aligned, surface container color, rounded corners
  - Each message in a rounded container with padding
- **Input Area:**
  - Text field with hint: "Describe your style, budget, city..."
  - Send button (icon button) next to text field
  - Send button disabled when text field is empty
  - Loading indicator appears when AI is responding (left-aligned, shows "Thinking..." with spinner)
- **Matches CTA:**
  - "See Matches" button appears below input when matches are available
  - Full-width, tonal button style

**User Interactions:**
- Type message in text field
- Tap send button or press enter to send
- Scroll to view chat history
- Tap "Clear Chat" to reset conversation
- Tap "See Matches" to view results

**Visual States:**
- **Empty State:** Only initial AI greeting message visible
- **Active Chat:** Multiple messages, scrollable
- **Loading State:** "Thinking..." indicator at bottom of message list
- **Matches Available:** "See Matches" button appears

**Message Design:**
- User messages: Primary container background, right-aligned
- AI messages: Surface container background, left-aligned
- Consistent padding and rounded corners (14px radius)
- Text uses body medium style

---

#### Step 3: Matches Screen
**Screen Purpose:** Display matched designers in swipeable card format

**Visual Layout:**
- **App Bar:**
  - Back arrow (returns to chat)
  - Title: "Find My Match"
  - Refresh icon button (top right)
  - Dashboard icon button (top right)
- **Content Area:**
  - Horizontal PageView with cards
  - Cards use 88% viewport width (0.88 viewport fraction)
  - Cards have padding and vertical spacing
  - Swipe left/right to navigate between matches

**Designer Card Components:**
- **Designer Image:** Large hero image at top, rounded corners
- **Designer Name:** Prominent title
- **Location Tag:** Chip showing city
- **Style Tags:** Multiple chips showing design styles (Modern, Minimal, etc.)
- **Rating:** Star rating display
- **Bio Preview:** Truncated bio text
- **Action Buttons:**
  - "See More" button (outlined style)
  - "Contact" button (filled style)

**User Interactions:**
- Swipe horizontally to browse matches
- Tap "See More" to view full portfolio
- Tap "Contact" to initiate contact (shows login modal if not authenticated)
- Tap refresh to reload matches
- Tap dashboard icon to view dashboard

**Visual States:**
- **Loading:** Centered spinner with "Loading matches..." text
- **Empty State:**
  - Large search-off icon
  - "No matches found" heading
  - "Complete the AI chat to get designer matches." description
  - "Start AI Chat" button
- **Error State:**
  - Error icon
  - "Failed to load matches" heading
  - Error message text
  - "Retry" button
- **Success:** PageView with designer cards

---

#### Step 4: Portfolio Screen
**Screen Purpose:** Detailed view of individual designer profile

**Visual Layout:**
- **App Bar:**
  - Back arrow (returns to matches)
  - Designer name as title
  - Bookmark icon button (top right)
- **Scrollable Content:**
  - **Hero Image:** Large image (220px height), rounded corners (18px radius)
  - **Tags Row:**
    - City chip (secondary container color)
    - Style chips (secondary container color)
    - Horizontal scrollable if many tags
  - **Bio Section:** Full bio text, body large style
  - **Gallery Section:**
    - Section header: "Gallery" with subtitle "Recent work highlights"
    - Horizontal scrollable image list
    - Images: 180px width, 12px spacing, rounded corners (12px)
    - Shows 3 sample images
  - **Pricing Section:**
    - Section header: "Pricing & Expertise" with subtitle
    - Card showing:
      - Price range (e.g., "₹50K - ₹2.5L")
      - Service types (e.g., "Modular, Turnkey, Styling")
      - Role-specific note
  - **Action Buttons Row:**
    - "Save Profile" button (outlined style, half width)
    - "Contact Now" button (filled style, half width)
    - 12px spacing between buttons

**User Interactions:**
- Scroll to view all content
- Tap bookmark to save (shows login modal if not authenticated)
- Tap "Save Profile" (shows login modal if not authenticated)
- Tap "Contact Now" (shows login modal if not authenticated, or navigates to dashboard if authenticated)
- Tap gallery images to view full size (future enhancement)

**Visual States:**
- **Loading:** Centered spinner
- **Error:** Error icon with message
- **Success:** Full portfolio content displayed

---

#### Step 5: Login/Register Modal
**Screen Purpose:** Authenticate user to access protected features

**Visual Design:**
- **Modal Style:** Bottom sheet, slides up from bottom
- **Background:** Semi-transparent dark overlay (black54)
- **Modal Container:**
  - Rounded top corners (24px radius)
  - White/surface color background
  - Dynamic height: 30% for login, 75% for register
  - Scrollable content
  - Keyboard-aware (moves up when keyboard appears)

**Login Mode:**
- **Header:**
  - Title: "Login"
  - Subtitle: "Sign in to continue"
- **Form Fields:**
  - Mobile number field
  - Password field (obscured)
- **Footer:**
  - "Don't have an account? Register here" link
  - Cancel button (outlined, half width)
  - Login button (filled, half width)

**Register Mode:**
- **Header:**
  - Title: "Register"
  - Subtitle: "Create a new account"
- **Form Fields (Homeowner):**
  - Name, Mobile, Email, Password, City
- **Form Fields (Designer):**
  - Name, Company Name, Mobile, Email, Password, City
  - Styles (comma-separated), Min Budget, Max Budget
  - Experience Years, About (multi-line), Image URL (optional)
- **Footer:**
  - "Existing user? Login here" link
  - Cancel button (outlined, half width)
  - Register button (filled, half width)

**Success State:**
- Animated success view replaces form
- Large checkmark icon in circle (100px, primary container color)
- "Registration Successful!" or "Login Successful!" heading
- Success message text
- For registration: "Ready to get started? Login now" link
- Smooth fade transition (400ms)

**User Interactions:**
- Tap outside modal to dismiss
- Fill form fields
- Tap "Register here" / "Login here" to switch modes
- Tap Cancel to close
- Tap Login/Register to submit
- See success animation, then modal closes (login) or shows login prompt (register)

**Visual States:**
- **Loading:** Buttons show loading spinner, disabled state
- **Error:** Toast notification appears, form fields remain
- **Success:** Success animation, then auto-close or show login prompt

---

### Flow 2: Authenticated Homeowner - Dashboard

#### Dashboard Screen
**Screen Purpose:** Central hub for managing conversations and saved designers

**Visual Layout:**
- **App Bar:**
  - Back arrow (returns to chat)
  - Title: "Homeowner Dashboard"
  - Logout icon button (top right)
- **Scrollable Content:**
  - **Chats Section:**
    - Section header: "Chats" with subtitle "Stay connected with designers"
    - "View all" text button (top right of header)
    - List of chat items:
      - Designer avatar (circular, network image)
      - Designer name
      - Style tags (comma-separated)
      - Chat bubble icon (trailing)
    - Empty state: "No matches yet. Complete the AI chat to get designer matches."
  - **Saved Profiles Section:**
    - Section header: "Saved profiles"
    - Card showing:
      - Bookmark icon
      - "Saved designers show up here" text
      - "Powered by Riverpod state" subtitle

**User Interactions:**
- Tap chat item to open conversation (future)
- Tap "View all" to see all chats (future)
- Tap logout to sign out
- Scroll to view all sections

**Visual States:**
- **Loading:** Centered spinner
- **Empty:** Empty state messages shown
- **Populated:** Lists of chats and saved items

---

### Flow 3: Designer Registration & Dashboard

#### Designer Registration
**Same modal as homeowner registration, but with additional fields:**
- Company Name field
- Styles field (comma-separated input)
- Budget range (two number fields: Min and Max)
- Experience Years (number field)
- About (multi-line text field)
- Image URL (optional URL field)

**Visual Design:** Same as homeowner registration, just more fields in scrollable form

---

#### Designer Dashboard
**Screen Purpose:** Manage leads and view project analytics

**Visual Layout:**
- **App Bar:**
  - Back arrow
  - Title: "Designer Dashboard"
  - Logout icon button
- **Scrollable Content:**
  - **Leads Section:**
    - Section header: "Leads" with subtitle "New homeowner inquiries"
    - "View all" text button
    - List of lead items:
      - Location indicator
      - "Lead from [City]" title
      - "Budget: ₹1L - ₹3L" subtitle
      - Trending up icon (trailing)
  - **Project Summaries Section:**
    - Section header: "Project summaries"
    - Card showing:
      - Bookmark icon
      - "Your project stats and conversion will appear here" text

**User Interactions:**
- Tap lead item to view details (future)
- Tap logout to sign out
- Scroll to view all sections

---

## 4. Design System & Components

### 4.1 Design Principles
- **Material Design 3:** Follow Material Design 3 guidelines
- **Accessibility:** WCAG 2.1 AA compliance
- **Responsive:** Adaptive layouts for phones, tablets, desktop
- **Consistent:** Reusable components throughout
- **Modern:** Edge-to-edge design, smooth animations

### 4.2 Color System
- **Primary Colors:** Material Design 3 color scheme
- **Surface Colors:** Surface, surface container variants
- **Semantic Colors:** Error, success states
- **Dark Mode:** Full dark theme support

### 4.3 Typography
- **Headlines:** Large, bold for hero sections
- **Titles:** Medium weight for section headers
- **Body:** Regular weight for content
- **Labels:** Small, medium weight for form fields and buttons

### 4.4 Component Library

#### Buttons
- **Filled Button:** Primary action, solid background
- **Outlined Button:** Secondary action, border only
- **Text Button:** Tertiary action, text only
- **Icon Button:** Icon with optional label
- **States:** Default, hover, pressed, disabled, loading

#### Cards
- **Designer Card:** Large image, name, tags, actions
- **Value Card:** Icon, title, description
- **Info Card:** Text content with optional image

#### Input Fields
- **Text Field:** Standard Material Design 3 text field
- **Validation:** Error states with message below field
- **Password Field:** Obscured text with show/hide toggle

#### Chips/Tags
- **Location Chip:** Secondary container color
- **Style Chip:** Secondary container color
- **Feature Chip:** Primary container color

#### Modals
- **Bottom Sheet:** Slides from bottom, rounded top corners
- **Overlay:** Semi-transparent dark background
- **Dismissible:** Tap outside or swipe down to close

#### Navigation
- **App Bar:** Standard Material AppBar with back button
- **Floating Action Button:** Circular, prominent, bottom-right
- **Bottom Navigation:** (Future enhancement)

### 4.5 Spacing & Layout
- **Padding:** 16px standard, 20px for screens
- **Margins:** 12px between elements, 24px between sections
- **Border Radius:** 12px standard, 14px for messages, 18px for large images, 24px for modals
- **Grid:** Responsive grid system for cards and lists

### 4.6 Animations & Transitions
- **Screen Transitions:** 300ms slide/fade
- **Modal Animations:** 300ms slide up from bottom
- **Success Animation:** 600ms elastic scale for checkmark
- **Loading States:** Spinner animations, skeleton screens (future)
- **Micro-interactions:** Button press feedback, hover states

---

## 5. Screen States & Error Handling

### 5.1 Loading States
- **Spinner:** Centered circular progress indicator
- **Skeleton Screens:** (Future) Placeholder content while loading
- **Button Loading:** Spinner replaces button text, button disabled

### 5.2 Empty States
- **No Matches:** Large icon, heading, description, CTA button
- **No Chats:** Informative message with guidance
- **No Saved Items:** Placeholder with explanation

### 5.3 Error States
- **API Errors:** Error icon, heading, error message, retry button
- **Form Validation:** Inline error messages below fields
- **Network Errors:** User-friendly message with retry option

### 5.4 Success States
- **Registration:** Animated checkmark, success message, CTA
- **Login:** Brief success message, auto-navigation
- **Actions:** Toast notifications for save, contact, etc.

---

## 6. User Experience Guidelines

### 6.1 Interaction Patterns
- **Tap Targets:** Minimum 44x44px for touch targets
- **Swipe Gestures:** Horizontal swipe for matches, vertical scroll for content
- **Pull to Refresh:** (Future) Pull down to refresh matches
- **Long Press:** (Future) Context menus, quick actions

### 6.2 Feedback & Confirmation
- **Toast Notifications:** Brief messages for actions (success, error)
- **Loading Indicators:** Show progress for async operations
- **Haptic Feedback:** (Future) Vibration for important actions
- **Visual Feedback:** Button press states, hover effects

### 6.3 Navigation Patterns
- **Back Navigation:** Always available via app bar back button
- **Deep Linking:** Direct links to portfolios, matches
- **Breadcrumbs:** (Future) Show navigation path
- **Tab Navigation:** (Future) Bottom navigation for main sections

### 6.4 Accessibility
- **Screen Readers:** All interactive elements labeled
- **Keyboard Navigation:** Full keyboard support for web
- **Color Contrast:** WCAG AA compliant
- **Text Scaling:** Support for system text size preferences
- **Focus Indicators:** Clear focus states for keyboard navigation

---

## 7. Responsive Design

### 7.1 Breakpoints
- **Mobile:** < 600px width
- **Tablet:** 600px - 960px width
- **Desktop:** > 960px width

### 7.2 Adaptive Layouts
- **Cards:** Single column on mobile, multi-column on tablet/desktop
- **Navigation:** Bottom sheet on mobile, side panel on desktop (future)
- **Forms:** Full width on mobile, constrained width on desktop
- **Images:** Responsive sizing, maintain aspect ratios

### 7.3 Platform-Specific Considerations
- **iOS:** Follow iOS design guidelines for native feel
- **Android:** Follow Material Design guidelines
- **Web:** Desktop-optimized layouts, hover states
- **macOS:** Native window controls, menu bar integration

---

## 8. Key User Journeys Summary

### Journey 1: First-Time Homeowner
1. **Landing Page** → Read about product
2. **AI Chat** → Describe project requirements
3. **Matches** → Browse matched designers
4. **Portfolio** → View designer details
5. **Login Modal** → Register/Login when trying to contact
6. **Dashboard** → Manage conversations and saved designers

### Journey 2: Returning Homeowner
1. **Landing Page** → Quick access via "Go to Dashboard"
2. **Dashboard** → View active chats and saved designers
3. **Matches** → Browse new matches or refresh
4. **Portfolio** → Revisit saved designer profiles

### Journey 3: Designer Onboarding
1. **Landing Page** → Click "Login / Register"
2. **Register Modal** → Fill designer registration form
3. **Success** → See success animation
4. **Login** → Switch to login mode and authenticate
5. **Dashboard** → View leads and project summaries

---

## 9. Future Enhancements (Design Considerations)

### Phase 2 Features
- **In-App Messaging:** Chat interface with message bubbles, typing indicators
- **Project Management:** Timeline view, milestone tracking, file sharing
- **Payment Integration:** Payment forms, transaction history
- **Reviews & Ratings:** Star rating input, review submission form
- **Notifications:** Notification center, badge indicators
- **Advanced Search:** Filter panel, search results grid

### Phase 3 Features
- **Video Calls:** Video call interface, screen sharing
- **3D Visualization:** AR/VR viewer, 3D model controls
- **Project Gallery:** Image grid, lightbox viewer
- **Analytics Dashboard:** Charts, graphs, data visualization
- **Referral Program:** Referral code input, reward display

---

## 10. Design Deliverables Checklist

### Required Design Assets
- [ ] High-fidelity mockups for all screens
- [ ] Component library/style guide
- [ ] User flow diagrams
- [ ] Interaction specifications
- [ ] Animation guidelines
- [ ] Responsive breakpoint designs
- [ ] Dark mode designs
- [ ] Accessibility audit results
- [ ] Icon library
- [ ] Illustration style guide (if applicable)

### Design Review Points
- [ ] Visual hierarchy is clear
- [ ] CTAs are prominent and clear
- [ ] Error states are user-friendly
- [ ] Loading states provide feedback
- [ ] Empty states guide users
- [ ] Forms are easy to complete
- [ ] Navigation is intuitive
- [ ] Mobile experience is optimized
- [ ] Accessibility requirements met

---

**Document Owner:** Product Design Team
**Primary Audience:** UI/UX Designers
**Review Cycle:** Monthly
**Last Updated:** 2024
