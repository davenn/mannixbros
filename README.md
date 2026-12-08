# Mannix Bros: how to ship an idea

Your site: **https://mannixbros.com**

You describe an app, Claude Code builds it, you say "deploy", and a minute
later it's live. You don't need to write any code.

## One-time setup

1. **Accept the GitHub invite** to `davenn/mannixbros`. It's in your email, or
   at github.com/notifications.
2. **Open Claude Code on this repo**, whichever way you like:
   - **Web or phone:** go to claude.ai/code, pick the `davenn/mannixbros`
     repo, and start a session. If it asks, connect your GitHub account.
   - **Computer:** in a terminal, run
     ```
     git clone https://github.com/davenn/mannixbros.git
     cd mannixbros
     claude
     ```

## Every new idea

1. **Describe it in plain words.** For example:
   *"Make a new app: a tip calculator that splits the bill between friends."*
2. **Look at it.** On a computer, open the new file from `site/` in your
   browser. On the web, ask *"show me a screenshot"*.
3. **Ask for changes** until you like it: *"make the buttons bigger"*,
   *"add a sound when you win"*, *"save my last 5 results"*.
4. **Say "deploy".**
5. **About a minute later it's live** at `mannixbros.com/<app-name>.html`,
   with a card on your home page.

## Other things you can say

- *"Change the home page tagline, then deploy."*
- *"Delete the tip calculator and deploy."*
- *"Undo the last change and deploy."*
- *"What apps do I have so far?"*

## If something goes wrong

- **The deploy failed.** You'll see a red ❌ on the repo's **Actions** tab.
  Tell Claude *"the deploy failed, fix it"*. It will tell you if it's
  something only Davenn can fix (like the FTP login).
- **The live page looks old.** Refresh: pull down on a phone, or
  Ctrl/Cmd + Shift + R on a computer.

## Idea starters

Scorekeeper for a game you play · countdown to a trip · random team picker ·
quiz about a topic you know cold · workout timer · "what should we eat"
spinner · reaction or memory game · unit converter for something you measure
a lot.

## House rules (Claude already knows these)

- Apps can save things on your phone, or in the site's own database when
  everyone should see the same thing (high scores, shared lists). Just say
  what you want saved; Claude picks the right one.
- Never paste a password or API key into a chat or a file.
