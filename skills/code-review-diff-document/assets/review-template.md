# Code Review Document

## 📋 Change Summary

**Change Type:** [Feature/Bugfix/Refactor/Performance/Security]

**Scope of Impact:**
- Files modified: X
- Files added: X
- Files deleted: X
- Lines changed: +XXX -XXX

**Key Files:**
- `path/to/file1.js` - Brief description
- `path/to/file2.py` - Brief description

**Dependency Changes:**
- [ ] New dependencies
- [ ] Updated dependencies
- [ ] Configuration changes

---

## 🔄 Business Flow Analysis

### Feature Description
[Briefly describe the feature this change implements or the problem it solves]

### Business Flow
```
User Action → Frontend Processing → API Call → Backend Logic → Database Operation → Response Returned
```

**Detailed Flow:**
1. **Step 1:** [Description]
   - Components/modules involved:
   - Data flow:

2. **Step 2:** [Description]
   - Components/modules involved:
   - Data flow:

3. **Step 3:** [Description]
   - Components/modules involved:
   - Data flow:

### Data Flow Diagram
```
[Input Data] → [Processing] → [Output Data]
```

---

## 🔍 Key Code Analysis

### 1. `File Path 1`

**Change Type:** [Added/Modified/Deleted]
**Lines Changed:** +XXX -XXX

#### Changes
```diff
- Removed code
+ Added code
```

#### Code Explanation
[Explain what this code does, how it is implemented, and why it was changed this way]

#### Points of Attention
- [ ] **Logic Correctness:** [Explanation]
- [ ] **Edge Case Handling:** [Explanation]
- [ ] **Error Handling:** [Explanation]
- [ ] **Performance Impact:** [Explanation]

---

### 2. `File Path 2`

**Change Type:** [Added/Modified/Deleted]
**Lines Changed:** +XXX -XXX

#### Changes
```diff
- Removed code
+ Added code
```

#### Code Explanation
[Explain what this code does, how it is implemented, and why it was changed this way]

#### Points of Attention
- [ ] **Logic Correctness:** [Explanation]
- [ ] **Edge Case Handling:** [Explanation]
- [ ] **Error Handling:** [Explanation]
- [ ] **Performance Impact:** [Explanation]

---

### 3. `File Path 3`

[Continue adding analysis for other key files...]

---

## ⚠️ Risk Assessment

### High Risk
- [ ] **[Risk Description]**
  - **Scope of Impact:** [Explanation]
  - **Potential Issues:** [Explanation]
  - **Recommended Actions:** [Explanation]

### Medium Risk
- [ ] **[Risk Description]**
  - **Scope of Impact:** [Explanation]
  - **Potential Issues:** [Explanation]
  - **Recommended Actions:** [Explanation]

### Low Risk
- [ ] **[Risk Description]**
  - **Notes:** [Explanation]

---

## 🎯 Focus Areas

### Large File Changes
> **Criteria:** More than 200 lines in a single file, or a core business logic file

#### `File Name` (±XXX lines)
- **Reason for Change:** [Explanation]
- **Main Changes:** [Explanation]
- **Testing Status:** [Explanation]
- **Recommendation:** [Explanation]

### Key Backend Changes
> **Special Attention:** API changes, database operations, permission logic, third-party integrations

#### API Changes
- [ ] Endpoint path changes
- [ ] Request parameter changes
- [ ] Response format changes
- [ ] Error code changes

#### Database Operations
- [ ] Schema changes
- [ ] Query optimization
- [ ] Index changes
- [ ] Migration scripts

#### Permission Logic
- [ ] Permission check changes
- [ ] Role definition changes
- [ ] Access control changes

---

## ✅ Review Recommendations

### Code Quality
**Rating:** ⭐⭐⭐⭐☆ (X/5)

**Strengths:**
- ✅ [List good practices]
- ✅ [List good practices]

**Needs Improvement:**
- ⚠️ [List areas that need improvement]
- ⚠️ [List areas that need improvement]

**Suggestions:**
- 💡 [Specific improvement suggestion]
- 💡 [Specific improvement suggestion]

---

### Architecture
**Rating:** ⭐⭐⭐⭐☆ (X/5)

**Strengths:**
- ✅ [List good design choices]
- ✅ [List good design choices]

**Needs Improvement:**
- ⚠️ [List design issues]
- ⚠️ [List design issues]

**Suggestions:**
- 💡 [Specific improvement suggestion]
- 💡 [Specific improvement suggestion]

---

### Functionality
**Rating:** ⭐⭐⭐⭐☆ (X/5)

**Verified:**
- ✅ [Feature point 1]
- ✅ [Feature point 2]

**Needs Verification:**
- ❓ [Scenario to test 1]
- ❓ [Scenario to test 2]

**Suggestions:**
- 💡 [Testing suggestion]
- 💡 [Testing suggestion]

---

### Security
**Rating:** ⭐⭐⭐⭐☆ (X/5)

**Security Measures:**
- ✅ [Security measure implemented]
- ✅ [Security measure implemented]

**Potential Risks:**
- 🔒 [Security risk 1]
- 🔒 [Security risk 2]

**Suggestions:**
- 💡 [Security hardening suggestion]
- 💡 [Security hardening suggestion]

---

### Performance
**Rating:** ⭐⭐⭐⭐☆ (X/5)

**Performance Optimizations:**
- ✅ [Optimization implemented]
- ✅ [Optimization implemented]

**Potential Issues:**
- ⚡ [Performance issue 1]
- ⚡ [Performance issue 2]

**Suggestions:**
- 💡 [Performance optimization suggestion]
- 💡 [Performance optimization suggestion]

---

## 📝 Overall Assessment

### Overall Rating
**Total Score:** ⭐⭐⭐⭐☆ (X/5)

### Key Strengths
1. [Summarize main strength]
2. [Summarize main strength]
3. [Summarize main strength]

### Main Issues
1. [Summarize main issue]
2. [Summarize main issue]
3. [Summarize main issue]

### Final Recommendations
- **Must Fix:**
  - [ ] [Critical issue 1]
  - [ ] [Critical issue 2]

- **Should Fix:**
  - [ ] [Important issue 1]
  - [ ] [Important issue 2]

- **Nice to Have:**
  - [ ] [Optimization suggestion 1]
  - [ ] [Optimization suggestion 2]

### Merge Recommendation
- [ ] ✅ **Approve** - Code quality is good, ready to merge
- [ ] ⚠️ **Conditional Approval** - Can be merged after critical issues are fixed
- [ ] ❌ **Changes Required** - Major issues found, needs another review

---

## 📚 Additional Information

### Test Coverage
- Unit tests: [Explanation]
- Integration tests: [Explanation]
- E2E tests: [Explanation]

### Documentation Updates
- [ ] API documentation
- [ ] User manual
- [ ] Developer documentation
- [ ] Changelog

### Deployment Notes
- [ ] Configuration changes
- [ ] Data migration
- [ ] Service restart
- [ ] Rollback plan

---

**Generated At:** YYYY-MM-DD HH:mm:ss
**Reviewer:** Code Review Assistant
**Version:** 1.0
