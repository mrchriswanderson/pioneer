---
name: deals-with-pirates
description: "The three deals that a player can make with a band of pirates, what each side promises, and what breaks a deal. New in r3 of this fork."
metadata:
  status: current
  title: "Deals with pirates"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-29
  license: CC-BY-SA-3.0
---

# Deals with pirates

> **This page is about our fork, from release r3 on,** not about the original Pioneer. It is not a copy from the official wiki. Please do not report problems with
> these parts to the Pioneer team.

A band that thinks well of you makes deals. The game checks that both sides keep them.

**How to make one:** fly to the area of the band and open **What they think of you** in the AI copilot window. A deal that the band would make has a button there. You
see the terms before you say yes. An AI copilot can also propose a deal, but it asks you first, unless you have set **AI asks about** to **Nothing: full autonomy**.

## The three deals

| Deal | You need | Lasts | They | You |
| --- | --- | --- | --- | --- |
| **Free passage** | 10, Known | 30 days | Ask for no toll and do not attack | Pay $500 |
| **Mutual help** | 40, Friend | 90 days | Come when you are attacked | Come when they call |
| **A shared enemy** | 40, Friend | 90 days | Pay you $500 for each ship of their rivals that you destroy | Pay no toll to those rivals |

[Groups and reputation](groups-and-reputation.md) says how to get to 10 and to 40. In the last ten days of a deal you can make it again, and the new time is added.

## When you are attacked

- With mutual help, two or three of their ships arrive close to you and fight on your side.
- They come at most once a day. In their own area they always come, elsewhere in about half of the star systems, and never in the area of their rivals.
- They do not help you against the police.
- **Near a station or a police ship, the law sees who helps you.** The faction then thinks 10 worse of you. In r3 that has no effect yet.

## When they call

Sometimes one of their ships is chased and calls you. Get nearer than 40 km within 15 minutes.

| You | Then |
| --- | --- |
| Come | +10 when the fight is over. You may join in |
| Do not come | -5, and the deal of mutual help ends |

## What breaks a deal

- You fire first at one of their ships, or destroy one.
- You pay a toll to a shared enemy.
- You say that the deal is over.

Then **all** your deals with that band end, and they think 40 worse of you. Other bands hear of it and think 5 worse of you, except their rivals.
A stray shot at a ship that is helping you breaks nothing.
