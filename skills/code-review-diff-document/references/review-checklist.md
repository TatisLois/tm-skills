# Code Review Checklist

## Code Quality

### Readability
- [ ] Are variable, function, and class names clear and meaningful?
- [ ] Is the code logic easy to understand?
- [ ] Are there necessary comments (complex logic, business rules)?
- [ ] Does the code formatting follow project conventions?

### Complexity
- [ ] Are functions too long (>50 lines) or too complex?
- [ ] Is there deep nesting (>3 levels)?
- [ ] Is there duplicated code that can be extracted?
- [ ] Can loops and conditional logic be simplified?

### Best Practices
- [ ] Does it follow the DRY (Don't Repeat Yourself) principle?
- [ ] Does it follow the SOLID principles?
- [ ] Is error handling appropriate?
- [ ] Is logging sufficient?

## Architecture & Design

### Modularity
- [ ] Are responsibilities clearly divided?
- [ ] Is the coupling between modules reasonable?
- [ ] Is the interface design reasonable?
- [ ] Are there circular dependencies?

### Extensibility
- [ ] Is the design easy to extend with new features?
- [ ] Are appropriate design patterns used?
- [ ] Is configuration externalized?
- [ ] Are there hardcoded values that should be made configurable?

### Data Flow
- [ ] Is the direction of data flow clear?
- [ ] Is state management reasonable?
- [ ] Is there unnecessary data passing?
- [ ] Is the data transformation logic correct?

## Functionality

### Business Logic
- [ ] Does the feature meet the requirements?
- [ ] Are edge cases handled correctly?
- [ ] Are business rules fully implemented?
- [ ] Are there any missed scenarios?

### Error Handling
- [ ] Are all exceptional cases caught?
- [ ] Are error messages clear and useful?
- [ ] Is there an appropriate fallback strategy?
- [ ] Is rollback on failure correct?

### Data Consistency
- [ ] Is data consistent under concurrency?
- [ ] Are transaction boundaries correct?
- [ ] Are there data race issues?
- [ ] Are cache updates correct?

## Security

### Input Validation
- [ ] Is all user input validated?
- [ ] Is it protected against SQL injection?
- [ ] Is it protected against XSS attacks?
- [ ] Is it protected against CSRF attacks?

### Access Control
- [ ] Are permission checks performed?
- [ ] Is there a risk of unauthorized access?
- [ ] Do sensitive operations require secondary verification?
- [ ] Is API access rate limited?

### Data Security
- [ ] Is sensitive data stored encrypted?
- [ ] Are passwords/keys exposed in plaintext?
- [ ] Is sensitive information leaked (logs, error messages)?
- [ ] Is data transmission encrypted?

## Performance

### Database
- [ ] Do SQL queries have N+1 problems?
- [ ] Are appropriate indexes used?
- [ ] Are there slow queries?
- [ ] Are batch operations optimized?

### Resource Usage
- [ ] Are there memory leaks?
- [ ] Are large files/data processed in chunks?
- [ ] Are there unreleased resources (connections, file handles)?
- [ ] Are there unnecessary operations inside loops?

### Caching Strategy
- [ ] Should caching be used?
- [ ] Is the cache invalidation strategy reasonable?
- [ ] Is there a risk of cache penetration/avalanche?
- [ ] How is cache consistency guaranteed?

## Testing

### Test Coverage
- [ ] Are there unit tests?
- [ ] Are critical paths covered by tests?
- [ ] Are edge cases tested?
- [ ] Are exceptional cases tested?

### Test Quality
- [ ] Are the test cases meaningful?
- [ ] Are tests independent and repeatable?
- [ ] Are mocks/stubs used reasonably?
- [ ] Does the test data cover typical scenarios?

## Compatibility

### Backward Compatibility
- [ ] Are API changes backward compatible?
- [ ] Are database schema changes compatible?
- [ ] Are there migration scripts?
- [ ] Are older client versions affected?

### Dependency Management
- [ ] Are new dependencies necessary?
- [ ] Are dependency versions stable?
- [ ] Are there dependency conflicts?
- [ ] Are licenses compatible?

## Operations

### Observability
- [ ] Are key operations logged?
- [ ] Is there performance monitoring instrumentation?
- [ ] Do errors trigger alerts?
- [ ] Is distributed tracing supported?

### Deployment
- [ ] Are configuration changes needed?
- [ ] Is data migration needed?
- [ ] Is the rollback plan feasible?
- [ ] Is there a required deployment order?

## Documentation

### Code Documentation
- [ ] Is complex logic commented?
- [ ] Are public APIs documented?
- [ ] Is the reason for special handling explained?
- [ ] Are TODOs/FIXMEs reasonable?

### External Documentation
- [ ] Does the API documentation need updating?
- [ ] Does the user manual need updating?
- [ ] Does the operations documentation need updating?
- [ ] Is the change log complete?
