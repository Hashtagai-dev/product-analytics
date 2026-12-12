# privacy module

**Owns:** deletion and exports.

- **Delete a person:**
  1. Mark them deleted (the capture drops their distinct ids).
  2. Delete the mapping and the properties.
  3. Queue the event deletion (ClickHouse lightweight deletes in batches).
  4. Remove them from the cohorts.
  5. Write the status for the requester.
- **Export:** all the events and the properties for one person as JSON (a data subject request).
