---
_organized: true
change_id: '4817581'
story_title: 30 Min Timeout Redirect URL Not Working
topics:
- timeout
- redirect
- url
- configuration
- stage
- production
domain: ops-portal
components_affected: []
date: '2026-01-01'
log_type: workflow-summary
agent: orchestrator
verdict: in-progress
ac_count: 10
type: "Work Item"
change_ids: ["4817581"]
---

## Bug: 30 Min Timeout Redirect URL Not Working in Stage/Prod  
  
### Description  
The 30-minute inactivity timeout redirect is not functioning correctly in Stage and Production environments. The redirect URL appears to contain a typo or is misconfigured, resulting in users being directed to an unreachable page.  
  
### Acceptance Criteria  
- [ ] Verify the timeout redirect URL configuration in Stage environment  
- [ ] Verify the timeout redirect URL configuration in Prod environment  
- [ ] Correct any URL typos or misconfigurations  
- [ ] Test the 30-minute inactivity timeout flow end-to-end in both environments  
- [ ] Confirm users are redirected to a valid, reachable URL after timeout  
  
### Definition of Done  
- [ ] URL configuration corrected and verified  
- [ ] E2E tests pass for timeout redirect flow  
- [ ] Tested in Stage environment  
- [ ] Tested in Prod environment  
- [ ] No console errors related to redirect