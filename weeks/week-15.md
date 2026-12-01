# Week 15 — December 8 and December 11

[← Course home](../README.md)

The last week of class. No new material: Tuesday is for getting your project deployed and
your presentation ready, Friday is the presentations, and the report follows on Wednesday.

| | |
|---|---|
| **Tue 12/8** | **Project work day.** No lecture. Sit with your team, get the deploy green, fix what is broken, and rehearse. **Homework 10 due, 11:59 PM.** |
| **Fri 12/11** | **Final presentations.** Ten minutes per team: eight to present, two for questions. |
| **Wed 12/16, 9:00 AM** | **Final report due**, in your team repo and on the LMS. |

**What is graded this week**

1. [Homework 10](../homework/hw10/README.md), due Tue 12/8 at 11:59 PM, as its page says.
2. The final presentation on Fri 12/11: 30% of the project grade.
3. The final report on Wed 12/16 at 9:00 AM: 35% of the project grade.

Nothing new is collected on Tuesday. Attendance is taken on both days.

---

## Tue 12/8 — the work day

Work through this list in order. Stop at the first line that is not true for your team, and
fix that before you go on.

1. **Your project is live.** The latest **deploy** run on `main` is green, and Homework 10's
   deploy check says `11 passed` against your `https://` address.
2. **Homework 10 is finished.** `README.md` has your address and the check output, and your
   hub submission lists every teammate. It is due at 11:59 PM tonight.
3. **The hub login is in.** [Week 14's in-class page](../inclass/wk14/README.md), through
   Check 2. Your project needs it before it can go on the showcase.
4. **The minimum works on the deployed copy.** A user registers, logs in and creates your
   core resource. An admin does one thing the user cannot. All three test suites are green.
5. **The presentation is planned.** Decide who says which part, then run it once against a
   timer. Eight minutes is short.
6. **The report is started.** Write the sections on the system and on running it while the
   details are fresh.

Something broken? Bring the exact error message. The instructor and the TAs come round to
every team, and most deploy problems are in the Troubleshooting tables of
[Homework 10](../homework/hw10/README.md#troubleshooting) and
[week 14's page](../inclass/wk14/README.md#troubleshooting).

**Before you leave on Tuesday**, your team should be able to say yes to three things:

- our deployed copy does everything we plan to show on Friday;
- everyone knows which part they present;
- we know who tags `v1.0`, and when.

---

## Fri 12/11 — final presentations

Each section has one class of 1 hour 50 minutes, and the larger section has eight teams. So
every team gets a **ten-minute slot: eight minutes to present and two for questions**, with
about two minutes to change over. Teams present in team-number order.

| Minutes | Part | What to show |
|---|---|---|
| 4 | **The demo: the deployed app, live** | At its public address. Walk through it as a real person would: a user logs in, creates your core resource and uses the main pages, and an admin does something the user cannot. |
| 3 | **Beyond the minimum** | What you chose to build, and the evidence that it works or that it mattered: a number, a test, a user's reaction. This is the main part. |
| 1 | **Next steps** | What you would build or fix next, and why. |
| 2 | **Questions** | Asked to individual team members. |

**The rules**

1. Eight minutes is a hard stop. Rehearse with a timer.
2. Every member speaks.
3. Present from one laptop. Plug it into the projector and check it before class starts.
4. Tag the release `v1.0` and push the tag before class. That tag is what is graded.
5. Slides are optional. The app and the evidence are the presentation.
6. Stay for the whole class. You are the audience for the other teams.

If the deployed copy fails during your slot, show the same steps from `docker compose watch`
on your laptop and say what went wrong.

Two things are not shown live, because they take longer than the slot: the clean-clone check
(`docker compose watch` on a fresh copy of your repo) and the three test suites. Both are
checked afterwards, from the `v1.0` tag, so have them green when you tag.

---

## Wed 12/16, 9:00 AM — the final report

`REPORT.md`, six to eight pages, with the sections fixed by the template in your team repo.
[The project page](../project/README.md#exam-period--final-report) says what each section
holds.

It is due at **9:00 AM on Wednesday 12/16**, not at 11:59 PM, and it goes in two places:

1. committed to `main` in your team repo, as `REPORT.md`;
2. submitted on the LMS.

Both must be there by 9:00 AM.

---

## Due this week

| | Due |
|---|---|
| **Homework 10** (team) — your project live on Azure, and submitted on the course platform ([the assignment](../homework/hw10/README.md)) | **Tue 12/8, 11:59 PM** |
| **Final presentation** — ten minutes per team, `v1.0` tagged before class | **Fri 12/11, in class** |
| **Final report** — `REPORT.md` in your team repo, and on the LMS | **Wed 12/16, 9:00 AM** |
