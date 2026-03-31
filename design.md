# Daily Tracker Design System

A premium dark-themed design system optimized for readability, focus, and a sleek modern aesthetic.

## 🎨 Color Palette

### Base Colors
- **Core Background**: `Colors.black` (#000000) — Zero-point background for high contrast.
- **Surface Elevation**: `Colors.grey[900]` (#212121) — Used for cards, dialogs, and menu tiles.
- **Primary Accent**: `Colors.redAccent` (#FF5252) — High-action elements, icons, and focus states.
- **Secondary Accent**: `Colors.red[900]` (#B71C1C) — Sub-surfaces, primary button fills (low opacity).

### Hierarchy (White Scale)
- **Primary**: `Colors.white` — Headers, active counts, and main labels.
- **Secondary**: `Colors.white70` — Sub-labels, body text, and inactive states.
- **Tertiary**: `Colors.white54` — Captions, unit labels (e.g., 'kg', 'sessions').
- **Muted**: `Colors.white38` / `Colors.white10` — Icons, borders, and hint text.

### Status Indicators (BMI)
- 🔵 **Underweight**: `Colors.blue[400]`
- 🟢 **Normal**: `Colors.green[400]`
- 🟠 **Overweight**: `Colors.orange[400]`
- 🔴 **Obese**: `Colors.red[400]`

---

## 📐 Shape & Spacing

### Radii
- **Cards & Dialogs**: `BorderRadius.circular(16)` — Soft, modern corners.
- **Menu Tiles**: `BorderRadius.circular(14)` — Slightly tighter for interactive rows.
- **Button Fills**: `BorderRadius.circular(8)` — Used for small icons or nested actions.

### Spacing Patterns
- **Standard Margin**: `20.0` — Uniform horizontal gaps for all main containers and screen edges.
- **Vertical Gaps**:
  - Between Sections: `25.0`
  - Between Menu Items: `12.0`
  - Internal Padding: `20.0` (inside cards/dialogs).

---

## 🧱 Component Styles

### 1. The Premium Card
- **Background**: `Colors.grey[900]`
- **Border**: `Border.all(color: Colors.white10, width: 1.0)`
- **Shadow**: Avoid heavy drop shadows; use subtle borders or very faint glows (`Colors.red.withOpacity(0.3)`) for primary focus.

### 2. Modern Menu Button
- **Height**: `60.0`
- **Design**:
  - Horizontal Row: Icon Container (Left) → Title (Center-Left) → Chevron (Right).
  - Background: `grey[900]` (standard) OR `red[900]` @ 15% opacity (primary).
  - Subtle `white10` border.

### 3. Logo App Bar
- **Background**: Solid `Colors.black`.
- **Title**: White, Bold, `letterSpacing: 1.2`, with a `redAccent` glow (`Shadow`).
- **Divider**: A `1.0` height line at the bottom (`Colors.red.withOpacity(0.5)`).

### 4. Dialogs & Modals
- **Style**: Match the cards (`grey[900]`, `radius: 16`).
- **Inputs**: `UnderlineInputBorder` with `white38` base and `redAccent` focus.

---

## ⚡ Visual Guidelines
- **Contrast**: Maintain readability by using `white70` on `grey[900]`. Pure `white` is reserved for numbers or active headers.
- **Depth**: Use `Colors.white10` borders to define boundaries instead of varying grey shades.
- **Action Feed**: Always use `Icons.chevron_right` on the right side of tap-able tiles to indicate navigation.
