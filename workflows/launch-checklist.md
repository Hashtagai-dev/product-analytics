# Launch checklist

- [ ] Capture accepts 2,000 events/s per instance with p99 < 50 ms and loses none on a consumer restart.
- [ ] The JS SDK adds < 10 KB gzipped and the page keeps working with the capture host blocked.
- [ ] Flag results identical across the JS and Node SDKs and the API for 100,000 ids (shared test vectors).
- [ ] A funnel over 30 days of 100 M events returns in < 5 s.
- [ ] Deleting a person removes their events and properties within 48 h (verified).
- [ ] Raw IP addresses never stored (grep the tables).
- [ ] Every screen has loading, empty, error and content states. Keyboard and contrast are
      checked.
- [ ] Backups with a tested restore. Error tracking, uptime checks and alerts on failed jobs.
- [ ] `guides/security.md` release checklist is done.
