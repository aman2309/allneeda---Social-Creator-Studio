---
name: Profile Country and Saved Reels
overview: Add auto-update of user country via IP lookup when the user enters the app, and ensure the Saved tab in the profile uses the existing getSavedReelsByAuth and saveOrUnsaveUserPost APIs (which are already integrated).
todos: []
isProject: false
---

# Profile Country Auto-Update and Saved Reels Integration

## Current State

- **Update profile API** (`PUT /api/v2/user/updateProfile`): Already integrated in [user_profile_remote_data_source_impl.dart](lib/features/user_profile/data/datasources/user_profile_remote_data_source_impl.dart). The `country` field is **not** currently sent in the request body.
- **Save/Unsave post API** (`PUT /api/v2/Reel/unSavedAndSavedUserPost/{id}`): Already integrated and used in [explore_detail_page.dart](lib/core/presentation/pages/home/explore_detail_page.dart) (save button), [social_profile_page.dart](lib/core/presentation/pages/social/profile/social_profile_page.dart) (unsave from Saved tab), and [social_more_options_bottom_sheet.dart](lib/core/presentation/pages/social/other/social_more_options_bottom_sheet.dart).
- **Get saved reels API** (`GET /api/v2/Reel/getSavedReelsByAuth`): Already integrated in [social_profile_page.dart](lib/core/presentation/pages/social/profile/social_profile_page.dart). The Saved tab (4th tab) displays `_savedReels` from this API via `_ProfileGalleryGrid`.

The Saved tab under the profile is already wired to the APIs. The main work is adding the **country auto-update** flow.

---

## 1. Add ip_country_lookup Package

Add to [pubspec.yaml](pubspec.yaml):

```yaml
dependencies:
  ip_country_lookup: ^1.0.3
```

---

## 2. Add Country to Profile Update Flow

### 2.1 UpdateUserProfileParams

Add optional `country` to [lib/features/user_profile/domain/usecases/update_user_profile.dart](lib/features/user_profile/domain/usecases/update_user_profile.dart):

```dart
this.country,  // Add to constructor
final String? country;  // Add field
```

### 2.2 User Profile Remote Data Source

In [lib/features/user_profile/data/datasources/user_profile_remote_data_source_impl.dart](lib/features/user_profile/data/datasources/user_profile_remote_data_source_impl.dart), include `country` in the update request:

```dart
if (params.country != null && params.country!.isNotEmpty) 'country': params.country,
```

### 2.3 ProfileProvider

In [lib/core/presentation/providers/profile/profile_provider.dart](lib/core/presentation/providers/profile/profile_provider.dart):

- Add optional `country` parameter to `updateProfile()`.
- Add `updateCountryFromIpLookup()` that:
  1. Uses `IpCountryLookup().getIpLocationData()` to get country name.
  2. If country is non-empty and profile exists, calls `updateProfile(country: countryName)`.
- Call `updateCountryFromIpLookup()` from `_initialize()` after a successful `fetchUserProfileFromAPI()`, or from `loadProfile()` when the profile is first loaded. Use a guard (e.g. `SharedPreferences` flag or profile field) so it runs only once per session or when profile country is empty.

---

## 3. Trigger Country Update on App Entry

**Option A (recommended):** In `ProfileProvider._initialize()`, after `fetchUserProfileFromAPI()` succeeds and we have `_userProfile`, call `updateCountryFromIpLookup()` in the background. Only update if profile country is empty or missing.

**Option B:** Call `updateCountryFromIpLookup()` when `SocialMainNavigationPage` becomes visible (e.g. in `didChangeDependencies` or `RouteObserver.didPopNext`). Requires access to `ProfileProvider` from that page.

Use Option A to keep logic in one place. Flow:

```mermaid
flowchart TD
    A[App Start] --> B[ProfileProvider._initialize]
    B --> C[fetchUserProfileFromAPI]
    C --> D{Profile loaded?}
    D -->|Yes| E[updateCountryFromIpLookup]
    D -->|No| F[End]
    E --> G[IpCountryLookup.getIpLocationData]
    G --> H{Country empty in profile?}
    H -->|Yes| I[updateProfile with country]
    H -->|No| F
    I --> F
```



---

## 4. Saved Tab Verification

The Saved tab in [social_profile_page.dart](lib/core/presentation/pages/social/profile/social_profile_page.dart) already:

- Loads saved reels via `_loadSavedReels()` → `_reelRepository.getSavedReelsByAuth()`.
- Renders them in `_ProfileGalleryGrid(posts: _savedReels, ...)`.
- Supports unsave via `_handleUnsavePost()` → `saveOrUnsaveUserPost()`.

No changes needed unless you want different behavior (e.g. pull-to-refresh, empty state copy).

---

## 5. Files to Modify


| File                                                                                                                              | Changes                                                                                           |
| --------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| [pubspec.yaml](pubspec.yaml)                                                                                                      | Add `ip_country_lookup: ^1.0.3`                                                                   |
| [update_user_profile.dart](lib/features/user_profile/domain/usecases/update_user_profile.dart)                                    | Add `country` to `UpdateUserProfileParams`                                                        |
| [user_profile_remote_data_source_impl.dart](lib/features/user_profile/data/datasources/user_profile_remote_data_source_impl.dart) | Send `country` in update request                                                                  |
| [profile_provider.dart](lib/core/presentation/providers/profile/profile_provider.dart)                                            | Add `country` to `updateProfile`, add `updateCountryFromIpLookup()`, call it from `_initialize()` |


---

## 6. Edge Cases

- **IP lookup failure:** Catch errors and skip the update; do not block app startup.
- **Profile not loaded:** Skip country update until profile is available.
- **Rate limiting:** Run country update once per session or when country is empty to avoid repeated API calls.
- **User entity:** `UserProfile` has `countryId` (int), not `country` (string). The API accepts `country` as string. If the backend returns a `country` field, consider adding it to the entity/model for display; otherwise, the update flow can work without it.

