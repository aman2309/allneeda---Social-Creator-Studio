# Live Recording Implementation & Verification

This document describes the flow for recording a live session locally on the host's device, uploading it, and attaching it to the live session upon ending.

## Recording Flow (Host Only)

1. **Start Recording**: 
   - Triggered automatically in `LiveStreamingService.startStreaming()` after the Agora channel is joined.
   - Logs: `[LIVE_RECORDING][START_SUCCESS] path=...`
   - File Path: App's temporary directory (`getTemporaryDirectory()`).
   - Format: MP4 via Agora `MediaRecorder`.

2. **Verify Recording (Runtime)**:
   - 3 seconds after start, the service checks if the file exists and has size > 0.
   - Logs: `[LIVE_RECORDING][VERIFY_START] exists=true size=... bytes`

3. **End & Upload (Host Choice)**:
   - When the host taps "End LIVE", they are prompted to "Post Replay".
   - If "Post Replay" is chosen:
     - `stopAndUploadRecording()` is called.
     - `stopLocalRecording()` finalizes the MP4 file (includes a 1.5s flush delay).
     - Logs: `[LIVE_RECORDING][STOP_RESULT] exists=true size=...`
     - Multipart upload starts to `auth/api/v2/upload/loadfile`.
     - Logs: `[LIVE_RECORDING][UPLOADING] path=...`
     - Logs: `[LIVE_RECORDING][UPLOAD_URL_EXTRACTED] url=...`

4. **Persist to Backend**:
   - The received `recordingUrl` is passed to the `DELETE /social/api/v2/SocialMedia_Live/delete/{id}` request.
   - Body: `{ "recordingUrl": "https://..." }`

## Troubleshooting / Logs

To verify the process, filter your console logs for `[LIVE_RECORDING]`.

| Log Tag | Meaning |
|---|---|
| `[LIVE_RECORDING][PATH_GENERATED]` | The exact local path where the MP4 is being written. |
| `[LIVE_RECORDING][VERIFY_SIZE]` | Confirms that data is actually being written to the file during the live. |
| `[LIVE_RECORDING][UPLOAD_BODY]` | The full JSON response from the upload API. |
| `[LIVE_REPLAY][BACKEND_END_START]` | The final DELETE call with the `recordingUrl`. |

## Backend Integration Points

- **Upload API**: `POST auth/api/v2/upload/loadfile` (Multipart `file` field).
- **End Live API**: `DELETE social/api/v2/SocialMedia_Live/delete/{id}` (Optional JSON body `{ "recordingUrl": string }`).
- **Discovery API**: `GET social/api/v2/SocialMedia_Live/getAll` (Returns `recordingUrl` for ended lives).

## Local Persistence
The recorded MP4 file is **NOT auto-deleted** after upload. It remains in the app's cache directory (shown in `[LIVE_RECORDING][PATH_GENERATED]`) for debugging or manual recovery.
