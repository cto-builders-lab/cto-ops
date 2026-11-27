---
name: ui-flow-audit
description: Trace every button, toggle and form in a screen through its full sequence of state changes to find bugs where each function works alone but together they cancel out, run in the wrong order, or leave the screen in a state the label did not promise. Works for React (useState, context, Zustand, Redux) and Flutter (setState, Provider, Riverpod, Bloc). Use when a button "does nothing", a screen flickers back, a form resets itself, a modal closes on its own, or before release of a screen with shared state.
---

# ui-flow-audit

Reading each function is not enough. Follow what each tap actually does to shared state, in order.

## Step 1. Map the state

For every store, context, provider or bloc the screen uses, list each action and what it writes, including side effects:

```
STORE cart
  addItem(item)      sets {items}
  selectStore(id)    sets {storeId, items: []}   RESETS items   <- clears state it does not own
  checkout()         async: sets {status: 'paying'} then {status: 'done' | 'failed'}
```

Mark every action that resets fields owned by another action. These cause most of the bugs.

## Step 2. Trace each touchpoint

```
TOUCHPOINT "Reorder" in OrderCard.tsx:84
  1. selectStore(order.storeId)   -> items = []
  2. addItem(...order.items)      -> items = order.items
  3. navigate('/cart')
EXPECTED  cart shows the old order
ACTUAL    ok
VERDICT   pass
```

Do this for every interactive element in scope, including keyboard submit and back navigation.

## Step 3. Check the bug patterns

1. **Undo in sequence.** A later call resets what an earlier call set.
2. **Async race.** Two requests resolve out of order and the older result wins.
3. **Stale closure.** A handler reads state captured before the last update.
4. **Missing transition.** The loading or error state is never set or never cleared.
5. **Conditional dead path.** A guard makes the main action unreachable for some users or roles.
6. **Effect loop.** An effect or listener writes the value it watches.
7. **Double submit.** The button stays enabled while the request runs.
8. **Lost on navigation.** State lives in a widget or component that unmounts before it is read.

## Step 4. Report

```
Screen: <name and file>
Touchpoints traced: <n>
Bugs:
- <label> <file:line>: <pattern>. Expected <x>, actual <y>. Fix: <one line>
Passed: <labels>
```

Offer a failing test for each bug before fixing it.
