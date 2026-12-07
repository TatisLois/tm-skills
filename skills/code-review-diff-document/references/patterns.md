# Common Code Patterns to Watch For

## Anti-Patterns

### 1. God Object / God Class
**Warning signs:**
- A single class/module exceeds 500 lines
- The class has too many responsibilities (>5 unrelated methods)
- Many other modules depend on it

**Risks:**
- Hard to maintain and test
- High coupling: touching one part affects everything

### 2. Magic Numbers / Strings
**Warning signs:**
```javascript
if (status === 1) { ... }
if (type === "USER_LOGIN") { ... }
setTimeout(callback, 5000)
```

**Recommendations:**
- Use named constants
- Extract into a config file

### 3. Deep Nesting
**Warning signs:**
- Nesting depth >3
- Conditionals that are hard to understand at a glance

**Recommendations:**
- Return early (early return)
- Extract helper functions
- Use the strategy pattern

### 4. Copy-Paste Code
**Warning signs:**
- Several nearly identical code blocks
- Only a few parameters differ

**Recommendations:**
- Extract a shared function
- Use a config-driven approach

### 5. Shotgun Surgery
**Warning signs:**
- One small change requires modifying many files
- Related logic is scattered everywhere

**Risks:**
- Easy to miss a place that needs changing
- Higher chance of introducing errors

## Security Patterns

### 1. SQL Injection
**Dangerous patterns:**
```javascript
// ❌ Dangerous
const query = `SELECT * FROM users WHERE id = ${userId}`
db.query(query)

// ❌ Dangerous
db.query("SELECT * FROM users WHERE name = '" + userName + "'")
```

**Safe patterns:**
```javascript
// ✅ Safe
db.query('SELECT * FROM users WHERE id = ?', [userId])

// ✅ Safe
db.query('SELECT * FROM users WHERE name = :name', { name: userName })
```

### 2. XSS (Cross-Site Scripting)
**Dangerous patterns:**
```javascript
// ❌ Dangerous
element.innerHTML = userInput

// ❌ Dangerous
eval(userInput)

// ❌ Dangerous (React)
<div dangerouslySetInnerHTML={{__html: userInput}} />
```

**Safe patterns:**
```javascript
// ✅ Safe
element.textContent = userInput

// ✅ Safe (React)
<div>{userInput}</div>

// ✅ If HTML is needed, use a sanitizer
import DOMPurify from 'dompurify'
element.innerHTML = DOMPurify.sanitize(userInput)
```

### 3. Hardcoded Secrets
**Dangerous patterns:**
```javascript
// ❌ Dangerous
const API_KEY = "sk_live_abc123xyz"
const DB_PASSWORD = "admin123"
const JWT_SECRET = "my-secret-key"
```

**Safe patterns:**
```javascript
// ✅ Safe
const API_KEY = process.env.API_KEY
const DB_PASSWORD = process.env.DB_PASSWORD
const JWT_SECRET = process.env.JWT_SECRET
```

### 4. Insufficient Input Validation
**Dangerous patterns:**
```javascript
// ❌ Insufficient
app.post('/api/user', (req, res) => {
  const user = req.body
  db.insert(user)  // Inserts unvalidated data directly
})
```

**Safe patterns:**
```javascript
// ✅ Complete validation
app.post('/api/user', (req, res) => {
  const schema = Joi.object({
    username: Joi.string().alphanum().min(3).max(30).required(),
    email: Joi.string().email().required(),
    age: Joi.number().integer().min(0).max(120)
  })

  const { error, value } = schema.validate(req.body)
  if (error) return res.status(400).json({ error: error.details })

  db.insert(value)
})
```

## Performance Patterns

### 1. N+1 Query Problem
**Dangerous patterns:**
```javascript
// ❌ N+1 queries
const users = await db.query('SELECT * FROM users')
for (const user of users) {
  user.posts = await db.query('SELECT * FROM posts WHERE user_id = ?', [user.id])
}
```

**Optimized patterns:**
```javascript
// ✅ JOIN or batch query
const users = await db.query(`
  SELECT u.*, p.*
  FROM users u
  LEFT JOIN posts p ON u.id = p.user_id
`)

// ✅ Or use the ORM's eager loading
const users = await User.findAll({ include: [Post] })
```

### 2. Inefficient Loops
**Dangerous patterns:**
```javascript
// ❌ Queries on every iteration
for (let i = 0; i < items.length; i++) {
  const config = getConfig()  // Fetched repeatedly
  processItem(items[i], config)
}

// ❌ Repeated computation
for (let i = 0; i < array.length; i++) {  // length is computed every time
  // ...
}
```

**Optimized patterns:**
```javascript
// ✅ Move it outside the loop
const config = getConfig()
for (const item of items) {
  processItem(item, config)
}

// ✅ Cache the length
const len = array.length
for (let i = 0; i < len; i++) {
  // ...
}
```

### 3. Memory Leaks
**Common scenarios:**
```javascript
// ❌ Event listener not cleaned up
useEffect(() => {
  window.addEventListener('resize', handleResize)
  // Missing cleanup function
}, [])

// ❌ Timer not cleaned up
useEffect(() => {
  const timer = setInterval(update, 1000)
  // Missing cleanup
}, [])

// ❌ Closure holds a reference to a large object
function createHandler() {
  const largeData = fetchLargeData()  // Large object
  return () => {
    console.log(largeData.length)  // Closure holds the reference
  }
}
```

**Correct patterns:**
```javascript
// ✅ Clean up the event listener
useEffect(() => {
  window.addEventListener('resize', handleResize)
  return () => window.removeEventListener('resize', handleResize)
}, [])

// ✅ Clean up the timer
useEffect(() => {
  const timer = setInterval(update, 1000)
  return () => clearInterval(timer)
}, [])

// ✅ Avoid unnecessary closure references
function createHandler() {
  const length = fetchLargeData().length  // Keep only the value you need
  return () => {
    console.log(length)
  }
}
```

### 4. Synchronous Heavy Operations
**Dangerous patterns:**
```javascript
// ❌ Blocks the main thread
const data = fs.readFileSync('large-file.json')
const result = JSON.parse(data)  // Parsing a large file

// ❌ Heavy synchronous computation
for (let i = 0; i < 1000000; i++) {
  heavyComputation(i)
}
```

**Optimized patterns:**
```javascript
// ✅ Asynchronous processing
const data = await fs.promises.readFile('large-file.json')
const result = JSON.parse(data)

// ✅ Batch processing
async function processInBatches(items, batchSize = 100) {
  for (let i = 0; i < items.length; i += batchSize) {
    const batch = items.slice(i, i + batchSize)
    await Promise.all(batch.map(item => heavyComputation(item)))
    await new Promise(resolve => setTimeout(resolve, 0))  // Yield the main thread
  }
}
```

## Architecture Patterns

### 1. Circular Dependencies
**Warning signs:**
```
A imports B
B imports C
C imports A  // Circular dependency
```

**Risks:**
- Module loading problems
- Hard to test and maintain

**Solutions:**
- Extract a shared interface
- Use dependency injection
- Redesign module boundaries

### 2. Tight Coupling
**Dangerous patterns:**
```javascript
// ❌ Tight coupling
class OrderService {
  createOrder(data) {
    // Depends directly on concrete implementations
    const db = new MySQLDatabase()
    const payment = new StripePayment()
    const email = new SendGridEmail()

    db.insert(data)
    payment.charge(data.amount)
    email.send(data.email)
  }
}
```

**Loose coupling patterns:**
```javascript
// ✅ Dependency injection
class OrderService {
  constructor(database, paymentService, emailService) {
    this.db = database
    this.payment = paymentService
    this.email = emailService
  }

  createOrder(data) {
    this.db.insert(data)
    this.payment.charge(data.amount)
    this.email.send(data.email)
  }
}
```

### 3. Missing Abstraction
**Warning signs:**
- Directly manipulating low-level implementation details
- Repeated data transformation logic
- Calls that skip across layers

**Recommendations:**
- Introduce an adapter layer
- Create domain models
- Use the repository pattern

### 4. Premature Optimization
**Warning signs:**
- Complex optimization code without any performance problem
- Heavy abstraction with only one implementation
- Complex caching strategy for data that rarely changes

**Principles:**
- Ensure correctness first
- Measure before optimizing
- Weigh complexity against benefit

## Reliability Patterns

### 1. Missing Error Handling
**Dangerous patterns:**
```javascript
// ❌ No error handling
async function fetchUserData(id) {
  const response = await fetch(`/api/users/${id}`)
  const data = await response.json()
  return data.user
}

// ❌ Swallowing errors
try {
  riskyOperation()
} catch (e) {
  // Empty catch block
}
```

**Correct patterns:**
```javascript
// ✅ Complete error handling
async function fetchUserData(id) {
  try {
    const response = await fetch(`/api/users/${id}`)

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}: ${response.statusText}`)
    }

    const data = await response.json()

    if (!data.user) {
      throw new Error('User data not found in response')
    }

    return data.user
  } catch (error) {
    logger.error('Failed to fetch user data', { id, error })
    throw new UserFetchError(`Cannot fetch user ${id}`, { cause: error })
  }
}

// ✅ Meaningful error handling
try {
  riskyOperation()
} catch (e) {
  logger.error('Operation failed', e)
  notifyAdmin(e)
  return fallbackValue()
}
```

### 2. Race Conditions
**Dangerous patterns:**
```javascript
// ❌ Race condition
let counter = 0

async function increment() {
  const current = counter
  await delay(100)
  counter = current + 1  // May be overwritten by another call
}

// ❌ Inconsistent state
if (this.isLoading) return
this.isLoading = true
await fetchData()  // If called again in the meantime, the state gets corrupted
this.isLoading = false
```

**Safe patterns:**
```javascript
// ✅ Use atomic operations
let counter = 0
const lock = new Mutex()

async function increment() {
  await lock.acquire()
  try {
    counter++
  } finally {
    lock.release()
  }
}

// ✅ Debounce or cancel requests
let currentRequest = null

async function fetchData() {
  // Cancel the previous request
  if (currentRequest) {
    currentRequest.cancel()
  }

  currentRequest = axios.get('/api/data', {
    cancelToken: new axios.CancelToken(c => {
      currentRequest.cancel = c
    })
  })

  const response = await currentRequest
  return response.data
}
```

### 3. Resource Leaks
**Common scenarios:**
- Database connections not closed
- File handles not released
- Event listeners not removed
- Timers not cleared

**Checkpoints:**
- Does every `open()` have a matching `close()`?
- Does every `addEventListener()` have a matching `removeEventListener()`?
- Does every `setInterval()` have a matching `clearInterval()`?
- Are resources released correctly when an exception occurs?

## Testing Patterns

### 1. Flaky Tests
**Warning signs:**
- Sometimes passes, sometimes fails
- Depends on execution order
- Depends on external state or time

**Common causes:**
- Async operations not awaited
- Shared state pollution
- Time dependence (Date.now())
- Dependence on network requests

### 2. Weak Assertions
**Dangerous patterns:**
```javascript
// ❌ Too broad
expect(result).toBeTruthy()
expect(array.length).toBeGreaterThan(0)

// ❌ Doesn't check important properties
expect(user).toBeDefined()  // But doesn't check the actual contents
```

**Strong assertions:**
```javascript
// ✅ Precise assertions
expect(result).toBe(true)
expect(array).toHaveLength(3)

// ✅ Check specific values
expect(user).toEqual({
  id: 1,
  name: 'John',
  email: 'john@example.com'
})
```

### 3. Missing Edge Cases
**Scenarios that should be tested:**
- Empty values (null, undefined, "", [], {})
- Boundary values (0, -1, MAX_INT)
- Special characters (emoji, HTML, SQL)
- Large data volumes
- Concurrency
- Network failures
- Insufficient permissions

## Large File Changes

### Large File Changes That Need Special Attention

**Warning signs:**
- A single file changes by >200 lines
- A new file >500 lines
- Large-scale changes to core business logic files

**Key checks:**
1. **Reason for the change** - Is it necessary? Could it be done in steps?
2. **Backward compatibility** - Does it affect existing functionality?
3. **Test coverage** - Do large changes have matching tests?
4. **Documentation updates** - Are API changes reflected in the docs?
5. **Performance impact** - Does it introduce performance problems?

**Backend files need special attention for:**
- Database operation changes
- API interface changes
- Permission logic changes
- Config file changes
- Third-party service integrations
