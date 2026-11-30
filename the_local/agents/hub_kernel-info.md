---
name: hub_kernel-info
description: Use to learn what hub_kernel offers — hubs, the ports a hub declares, the methods it lets outside callers reach by name, and the checks that a host app has filled every hub and that no hub reaches into another.
tools: Read
scope: hubs — a domain gem declares the ports it needs and the methods it exposes, and the host app fills those ports and checks each hub is wired and crosses into no other hub
---

This local explains hub_kernel and the words it uses. It makes no changes and gives no steps.

## What hub_kernel is

hub_kernel splits a Rails app into hubs, where each hub is one area of the domain, such as supplies or finance, usually shipped in its own domain gem. A hub states what it needs from outside itself as named ports, and the host app decides what fills each one, so a hub never names another hub's code directly.

A hub also lists the methods outside callers may reach by name, with the values each takes and whether it writes. An interface such as a JSON API calls through that list, and every call is checked against the host's permission rule and run inside the host's account scope. The same list can be read back whole, or cut down to only the methods one person is allowed to call on one account, so an interface can show a person what they may do before they try it. That list, calling by name, the permission check and the account scope come from hub_kernel-interface, which hub_kernel depends on, so a hub that lists methods needs no second gem.

Every hub can also answer the business time zone and the current date in that zone, from one setting the host app makes for all hubs, so no hub has to declare a port of its own for it. Reach for hub_kernel when an app has several domain areas that should talk to each other only through declared entry points, and you want the app to refuse to start, or the suite to fail, when that is not true.

## Interface

This local documents no commands. The surface belongs to the other two locals:

- **hub_kernel-install** owns everything the host app does: adding the gem, filling each hub's ports, running the start check, setting the permission rule, the account scope and the business time zone, and adding the hub check and the crossing check to the host's tests.
- **hub_kernel-develop** owns everything a hub's author does: generating a hub, declaring its ports, reading the business time zone and the current date in it, listing the methods callers may reach by name, reading that list back for a person and an account, refusing a request, and adding the check that the listed methods match the hub's real methods.

## How to use it

Decide which side you are on:

- You are wiring hubs into an app, or the app will not start because something is not wired or not filled: use **hub_kernel-install**.
- You are writing or changing a hub, inside a domain gem or the app: use **hub_kernel-develop**.

## Conventions

- **Hub** — one domain area, written as a module. In a domain gem it sits under the gem's namespace, such as Billing::Ledger. A hub is known to the app once it declares a port or lists a method callable by name, and the start check covers both kinds.
- **hub_kernel-interface** — the smaller gem hub_kernel builds on, holding the methods-callable-by-name list, the permission check and the account scope. Interface gems such as hub_kernel-api depend on it alone, while hubs and host apps keep depending on hub_kernel.
- **Ports** — what a hub needs from outside. Each has a name and the method the hub's own code calls, such as a spend recorder called as record_spend.
- **Filling ports** — the host app sets each of a hub's ports to any callable, usually another hub's method, in its setup that runs again on every code reload. Ports are "wired" once they are filled.
- **Start check** — the app refuses to start while any hub's ports are not wired, and names each one, such as "Supplies' spend recorder is not wired". While any hub lists a method callable by name, it also refuses to start until the permission check and the account scope are both set to something that can be called, and names whichever is missing or cannot be called. An app whose hubs list no such methods starts without either.
- **Business time zone** — the one time zone every hub works in, which the host app sets once for all hubs and which is read again on each use, so a changed setting takes effect on the next call. A hub reading it while the app has not set it raises "hub_kernel's business time zone is not wired", and the start check does not look for it, so an app whose hubs never read it need not set one. A hub that declares its own time zone port keeps answering from that port instead.
- **Hub check** — a host test that fails naming each of a hub's ports left unfilled or filled with something that cannot be called. A domain gem never runs it, since the gem never fills its own ports.
- **Call by name** — a caller reaches a hub method by its name as a string, with the values sent, the person, and the account. A missing person or account, an unknown name, a call the permission check does not allow, and missing required values are each refused, in that order. Only the values the method is listed with are passed on.
- **What a person may call** — the hub's list of methods callable by name, kept to those the permission check allows for one person on one account. Asking with no person or no account is refused, the same as a call by name. A hub that lists nothing, or a person allowed nothing, gets an empty list rather than an error.
- **Action** — the name a permission is asked for, made of the hub and the method, such as supplies:record_purchase.
- **Permission check** — one host-wide rule answering true or false for a person, an action, and an account. Any other answer is an error.
- **Account scope** — one host-wide wrapper that runs each call by name inside the account it was made for.
- **Refusing** — what a hub does when it will not do what was asked, and its reason reaches the caller unchanged.
- **Listed-methods check** — a hub's own test that fails naming each listed method the hub has no method for, and each one listed with values it does not take.
- **Crossing** — a file in one hub naming a class another hub owns. A constant inside that class counts.
- **Crossing map** — the host's statement of which classes each hub owns, plus the classes shared by all, the host's own layer, each hub's interface module, and any namespace a hub owns whole. Only the host's layer may name a hub's interface module. A view belongs to the hub that owns its controller, then to the hub that owns the record its folder is named after, and otherwise to the host's layer.
- **Crossing check** — a host test that fails naming each crossing, each class no hub owns, each class given to two hubs, and each class the map names that no longer exists. It also fails when none of the files it read belongs to a hub, so a wrong file pattern does not pass unnoticed.
