# VX-1110 — release 1.6 step 0: the scripted first-run walk (the walker's log)

The brief: `notes/plans/vx-1110/release-1-6.md`, "The brief — STEP 0's WALK". The app: the Debug build of the release
code (`App/Variorum/DerivedData/vx1110-step0/Build/Products/Debug/Variorum.app` in this worktree; bundle
`io.lduarte.Variorum.debug`, 1.6, build 14055). The account: `std`, both arms. The claim: `vx-1110`, held by the
orchestrator (claimed 04:44:19, 50 minutes). The walker's evidence folder (gitignored):
`App/Variorum/DerivedData/first-run-walk/walker-vx1110-20261129T0446/` in this worktree.

## Step 1 — the floor (04:45:20 MST)

- `pgrep -fl 'Variorum.app/Contents/MacOS'`: nothing (exit 1) — zero instances.
- `Tools/stage status`: `STAGE HELD by 'vx-1110' — VX-1110 release 1.6 STEP 0: first-run-walk std on Debug 14055
  (91812f834 code), prod test road (claimed 2026-11-29 04:44:19, ~49 min left)`.
- This worktree at `8fea478da` (the release record's commit on top of `91812f834`); `git diff 91812f834 HEAD -- Tools/`
  is empty and the worktree's `Tools/` is clean.
- **An environment fact met before any move:** this worktree has NO `.env.supabase.local` (checked by existence only,
  never read), so G8 cannot hold from this worktree's script. The main checkout (`~/dev/variorum`, clean at `91812f834`)
  has one, and its tracked `Tools/` is byte-identical to this worktree's (`diff -rq`: only the untracked build products
  `Tools/Release/vendor` and `Tools/WalkKit/wl2` differ). See step 3.

## Step 2 — the dev slot aside WHOLE

The slot: `~/Library/Containers/io.lduarte.Variorum.debug/Data/Library/Application Support/Variorum-dev/` (the DEBUG
container's — the README's "Two folders are named Variorum-dev" bullet). Before the set-aside: folder inode 198725396;
12 entries at the top (Backups · Previous Libraries · two stale `variorum-keys-*.json` · `variorum-library-keys.json`
· `variorum-library-lived-here` · `variorum-restore-hold.json` · `variorum.sqlite` + `-shm` + `-wal`); 243 files, 0
links; the key file's libraryID begins `e11e5233`; the hold marker present. The dev defaults domain: 1,379 keys,
`appearanceChoice` = dark (exported to the evidence folder as `prefs-before.plist`).

The md5 of every file (paths relative to the slot; the full list also in the evidence folder as `slot-md5-before.txt`):

<details><summary>243 files</summary>

```
fb5ee3b03ef161fca6e097046b345d17 ./Backups/16966ed0/90f7e960/variorum-backup-2026-10-18-173039-3d731128.keys.json
9a0677d2427106101ffd30203ea07041 ./Backups/16966ed0/90f7e960/variorum-backup-2026-10-18-173039-3d731128.sqlite
f3a2dd9a6d54eb488e7ec108a9d2619e ./Backups/19693f71/c1f793b9/variorum-backup-2026-10-22-191117-e61ea338.keys.json
6248e2c0cbb413d29351d8021cf7391e ./Backups/19693f71/c1f793b9/variorum-backup-2026-10-22-191117-e61ea338.sqlite
7ba049224da9cc89eab9a79f9e83194d ./Backups/19693f71/c1f793b9/variorum-backup-2026-10-22-191753-e61ea338.keys.json
d5c613362446f7e697555bbe9ca1c579 ./Backups/19693f71/c1f793b9/variorum-backup-2026-10-22-191753-e61ea338.sqlite
1b434f273c33cc8c68a6ef8e4ce9e47d ./Backups/30bdfbf1/1148d8de/variorum-backup-2026-10-19-170808-baf94026.keys.json
1e6c9b99a4230c6b9dc16965846ad2da ./Backups/30bdfbf1/1148d8de/variorum-backup-2026-10-19-170808-baf94026.sqlite
89ab40b5f56d4d5e3f25717e71c278bb ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-183735-7a465ecd.keys.json
5cb4468cbca79918dd085e691cad9b1d ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-183735-7a465ecd.sqlite
5cf7f15b75673dc395cfd15d7d3ae880 ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-184145-7a465ecd.keys.json
98d4710c8f19291e9de443122a0f48f7 ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-184145-7a465ecd.sqlite
5cf7f15b75673dc395cfd15d7d3ae880 ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-184207-7a465ecd.keys.json
c11750b52f214adb0a1f2a17b7295d5f ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-184207-7a465ecd.sqlite
5cf7f15b75673dc395cfd15d7d3ae880 ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-184450-7a465ecd.keys.json
0036012e66abe5fa1ebfe9f4cd6f01cf ./Backups/3c41e650/4825ab20/variorum-backup-2026-10-19-184450-7a465ecd.sqlite
724c946b98d72407f7419f52b8ecec71 ./Backups/818912e0/06853752/variorum-backup-2026-10-18-172606-88173013.keys.json
b2e8d5f35cc52e6ef139e4b0cf8d0b36 ./Backups/818912e0/06853752/variorum-backup-2026-10-18-172606-88173013.sqlite
ef6b81e1977a1d1c2e86d868f1ed59d1 ./Backups/818912e0/c7592aa6/variorum-backup-2026-10-18-144548-88173013.keys.json
f8de845570702649f70cda2e78ec7722 ./Backups/818912e0/c7592aa6/variorum-backup-2026-10-18-144548-88173013.sqlite
b7c14ec6110fa820ca6b65f5aec85911 ./Backups/818912e0/c7592aa6/variorum-backup-2026-10-18-144548-88173013.sqlite-shm
d41d8cd98f00b204e9800998ecf8427e ./Backups/818912e0/c7592aa6/variorum-backup-2026-10-18-144548-88173013.sqlite-wal
b224f9f6fcda423c6ee699773c5fa6af ./Backups/86a82b4f/53608082/variorum-backup-2026-10-18-173517-3f3a561c.keys.json
53d14755420b873b1fc1ccc046f3c7f2 ./Backups/86a82b4f/53608082/variorum-backup-2026-10-18-173517-3f3a561c.sqlite
b224f9f6fcda423c6ee699773c5fa6af ./Backups/86a82b4f/53608082/variorum-backup-2026-10-18-191111-3f3a561c.keys.json
06a62b197156717133aad0cc63b459ce ./Backups/86a82b4f/53608082/variorum-backup-2026-10-18-191111-3f3a561c.sqlite
bb9d3e6ef44229282a1f0f01b2a001d3 ./Backups/86a82b4f/a39ae6d7/variorum-backup-2026-10-20-084103-932efaeb.keys.json
33ab513216d2f3da904de01a8485bcbf ./Backups/86a82b4f/a39ae6d7/variorum-backup-2026-10-20-084103-932efaeb.sqlite
bb9d3e6ef44229282a1f0f01b2a001d3 ./Backups/86a82b4f/a39ae6d7/variorum-backup-2026-10-20-084146-932efaeb.keys.json
9819a54717803a8d64679a8bef3bafcf ./Backups/86a82b4f/a39ae6d7/variorum-backup-2026-10-20-084146-932efaeb.sqlite
abb71b26163178496a2c2ef6fd279405 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060023-091fb1a8.keys.json
b0d8c418d43c25b767b0041f86a00315 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060023-091fb1a8.sqlite
abb71b26163178496a2c2ef6fd279405 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060301-091fb1a8.keys.json
c19bb25542011cdd51fdb7113cce4857 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060301-091fb1a8.sqlite
c8f7ede0bbb809225cd8f965a702ea38 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060349-1c7b742a.keys.json
1c70a3749c0f87d4200e0cc9a98c58c5 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060349-1c7b742a.sqlite
c8f7ede0bbb809225cd8f965a702ea38 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060603-1c7b742a.keys.json
ec32cc33c6c5b4a474513a4050ee87a7 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060603-1c7b742a.sqlite
67b42c3c2e87f33853af1092fecc2b89 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060909-3e40f871.keys.json
b56eabb21e49ba05b1e61169b335e94e ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-060909-3e40f871.sqlite
e735538cef648481a1d68b44b8892d34 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-062036-835c7c4c.keys.json
8d2742475f79f858a0572d916ab6d3cd ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-062036-835c7c4c.sqlite
7f4fd24350b061e3d9786c15520530ff ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-072347-35d2eaa5.keys.json
af527cadf9e94532ba26836ed9865236 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-072347-35d2eaa5.sqlite
8695621e0451e312435b82b8e976d2e8 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-072610-f015fd4b.keys.json
525e461e0e2aafb1ecaa0e9967bf0dca ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-072610-f015fd4b.sqlite
8c1d4278db28863a57c980cef999df2f ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-170015-c57e4eb6.keys.json
23f66f9438c9e9139da2ba0dbf3db2c4 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-170015-c57e4eb6.sqlite
bb9d3e6ef44229282a1f0f01b2a001d3 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-170335-932efaeb.keys.json
589b562ad297fdbdc4554bafc3a81120 ./Backups/86a82b4f/c31a4daf/variorum-backup-2026-10-19-170335-932efaeb.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/02f4f86a/variorum-backup-2026-11-05-231838-cb9ee1a1.keys.json
3da2c19a55bbad033994db9dbc637a4d ./Backups/e11e5233/02f4f86a/variorum-backup-2026-11-05-231838-cb9ee1a1.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/02f4f86a/variorum-backup-2026-11-08-054407-cb9ee1a1.keys.json
379cd875d3b3e4b3f5caae8039c65bd1 ./Backups/e11e5233/02f4f86a/variorum-backup-2026-11-08-054407-cb9ee1a1.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/10277d0f/variorum-backup-2026-11-02-130324-77f4a14d.keys.json
83210e655e2bd1541e0c1360a6f3de19 ./Backups/e11e5233/10277d0f/variorum-backup-2026-11-02-130324-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/10277d0f/variorum-backup-2026-11-04-051058-77f4a14d.keys.json
b80ffef465f606b376f886f02cc1ddd7 ./Backups/e11e5233/10277d0f/variorum-backup-2026-11-04-051058-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/1652b2b0/variorum-backup-2026-10-30-082551-77f4a14d.keys.json
939f142bf0a1a1740a32d32a95834252 ./Backups/e11e5233/1652b2b0/variorum-backup-2026-10-30-082551-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/27abf205/variorum-backup-2026-10-28-010326-77f4a14d.keys.json
e92d7eb4c3718ff3370eee561cdee452 ./Backups/e11e5233/27abf205/variorum-backup-2026-10-28-010326-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/29a773a4/variorum-backup-2026-10-29-121625-77f4a14d.keys.json
2f489aa3072ae56fe37c90b037416dcc ./Backups/e11e5233/29a773a4/variorum-backup-2026-10-29-121625-77f4a14d.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/35ce630e/variorum-backup-2026-11-25-085207-cb9ee1a1.keys.json
4fc8ee8b4be2a09807d62be0d8a09a56 ./Backups/e11e5233/35ce630e/variorum-backup-2026-11-25-085207-cb9ee1a1.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/35ce630e/variorum-backup-2026-11-29-000526-cb9ee1a1.keys.json
24588f3bc047a90b792e49ca61fb699e ./Backups/e11e5233/35ce630e/variorum-backup-2026-11-29-000526-cb9ee1a1.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/3891665c/variorum-backup-2026-11-08-160443-cb9ee1a1.keys.json
8a4e78b34c9737357d16a1617d86d7a8 ./Backups/e11e5233/3891665c/variorum-backup-2026-11-08-160443-cb9ee1a1.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/3891665c/variorum-backup-2026-11-09-163027-cb9ee1a1.keys.json
b1ea9ad107bcb506bf2500ca94444e1d ./Backups/e11e5233/3891665c/variorum-backup-2026-11-09-163027-cb9ee1a1.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/3ffeb5f3/variorum-backup-2026-10-29-052338-77f4a14d.keys.json
3f8143549f43010f77719a8137dc0953 ./Backups/e11e5233/3ffeb5f3/variorum-backup-2026-10-29-052338-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/4967d2e5/variorum-backup-2026-10-23-083150-77f4a14d.keys.json
7101b911af799c0ba068dc5b3a313968 ./Backups/e11e5233/4967d2e5/variorum-backup-2026-10-23-083150-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/59198c57/variorum-backup-2026-10-27-104752-77f4a14d.keys.json
e8a779ace13beb8ee86a083d9fe07f75 ./Backups/e11e5233/59198c57/variorum-backup-2026-10-27-104752-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/5b6bf3a0/variorum-backup-2026-10-28-095113-77f4a14d.keys.json
7d7d1057335e68e51cfa43bb171abd49 ./Backups/e11e5233/5b6bf3a0/variorum-backup-2026-10-28-095113-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/a47c2aa6/variorum-backup-2026-10-22-225505-77f4a14d.keys.json
0fedf843ac3acaf4b21aaad6dde463bc ./Backups/e11e5233/a47c2aa6/variorum-backup-2026-10-22-225505-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/ab92154a/variorum-backup-2026-10-22-192330-77f4a14d.keys.json
73cd91c9c4ca09fc38a7f6c1a8ba1913 ./Backups/e11e5233/ab92154a/variorum-backup-2026-10-22-192330-77f4a14d.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/bf26533b/variorum-backup-2026-11-19-115635-cb9ee1a1.keys.json
ce5a2e1cd765ac0f2cce972adfb6298b ./Backups/e11e5233/bf26533b/variorum-backup-2026-11-19-115635-cb9ee1a1.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/c7320a05/variorum-backup-2026-10-24-072701-77f4a14d.keys.json
b3e516a663b76c1b4a15e2542d376010 ./Backups/e11e5233/c7320a05/variorum-backup-2026-10-24-072701-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/ca27c5bb/variorum-backup-2026-11-02-005525-77f4a14d.keys.json
703980afdeca57529bcad1c89db1b197 ./Backups/e11e5233/ca27c5bb/variorum-backup-2026-11-02-005525-77f4a14d.sqlite
5a6b214babb6110ea74931b034ff95ff ./Backups/e11e5233/d6059496/variorum-backup-2026-10-20-085330-1787a29e.keys.json
73c122be92eaca629da35655472013d3 ./Backups/e11e5233/d6059496/variorum-backup-2026-10-20-085330-1787a29e.sqlite
9a1728dcdd65e2df0c25b7df3beab900 ./Backups/e11e5233/d6059496/variorum-backup-2026-10-20-085614-7b4159d4.keys.json
614c76722c10ca58422f508868a02963 ./Backups/e11e5233/d6059496/variorum-backup-2026-10-20-085614-7b4159d4.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/d6059496/variorum-backup-2026-10-20-085904-77f4a14d.keys.json
d5c6a5945d77f79a77ad00a60dc2ecce ./Backups/e11e5233/d6059496/variorum-backup-2026-10-20-085904-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/d9fea94f/variorum-backup-2026-11-05-090347-77f4a14d.keys.json
368c4eec4bf4f1d48430a69985b3e255 ./Backups/e11e5233/d9fea94f/variorum-backup-2026-11-05-090347-77f4a14d.sqlite
249d7e4045ce190b4fb78813f7479f4a ./Backups/e11e5233/d9fea94f/variorum-backup-2026-11-05-123036-16bae9dc.keys.json
799475466ae533db5f71b81b8960ddf7 ./Backups/e11e5233/d9fea94f/variorum-backup-2026-11-05-123036-16bae9dc.sqlite
249d9f22cd6225cea3f448d2eec9fa2e ./Backups/e11e5233/d9fea94f/variorum-backup-2026-11-05-123506-cb9ee1a1.keys.json
7307fcab1e8456fd52f69a2df7c2462d ./Backups/e11e5233/d9fea94f/variorum-backup-2026-11-05-123506-cb9ee1a1.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/da4a38e4/variorum-backup-2026-10-23-120259-77f4a14d.keys.json
5128c7c5d92b56e7fc652ab1ab935458 ./Backups/e11e5233/da4a38e4/variorum-backup-2026-10-23-120259-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/e4e64a56/variorum-backup-2026-10-24-122125-77f4a14d.keys.json
4c4b52a4c06688a09acc0e28d6d61ab0 ./Backups/e11e5233/e4e64a56/variorum-backup-2026-10-24-122125-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/e5276ad5/variorum-backup-2026-10-25-051505-77f4a14d.keys.json
0065eed5af8baebc0f153519cd6b0501 ./Backups/e11e5233/e5276ad5/variorum-backup-2026-10-25-051505-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/e5276ad5/variorum-backup-2026-10-27-085100-77f4a14d.keys.json
823fb461d889ee5dbe0c27d42e9b67b0 ./Backups/e11e5233/e5276ad5/variorum-backup-2026-10-27-085100-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/f0e550fc/variorum-backup-2026-10-22-190828-77f4a14d.keys.json
61c928572f1c03c14ce9562c7858ba84 ./Backups/e11e5233/f0e550fc/variorum-backup-2026-10-22-190828-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/f6437940/variorum-backup-2026-10-27-180728-77f4a14d.keys.json
a6d0687c30972b8bdb11615b76a4ad27 ./Backups/e11e5233/f6437940/variorum-backup-2026-10-27-180728-77f4a14d.sqlite
e456db10da491880afd08740a3847b20 ./Backups/e11e5233/f71eedfa/variorum-backup-2026-10-30-114737-77f4a14d.keys.json
8ec1ef0ae3601671121b49f33753a9b5 ./Backups/e11e5233/f71eedfa/variorum-backup-2026-10-30-114737-77f4a14d.sqlite
4fbe8e9488bb75a75eb7d0b6aff36148 ./Backups/RESTORE.md
415ce971337351370d6111f1f5ffa4ad ./Backups/safety-copies/castle-W1-20261013/variorum-keys-b831b428ce0d67b1.json
cbb1a3aa8c3eee6d9e1db007bd02cbce ./Backups/safety-copies/castle-W1-20261013/variorum-keys-e86ed514dc8dab5a.json
5bfc4f0476999ce9bb9f67a8e6b8053a ./Backups/safety-copies/castle-W1-20261013/variorum.sqlite
c93cb242c5f05319eb21a538ad5f58b9 ./Backups/safety-copies/castle-W1-20261013/variorum.sqlite-shm
816389b74da79f0311e5f96ac3b50fc5 ./Backups/safety-copies/castle-W1-20261013/variorum.sqlite-wal
fb5ee3b03ef161fca6e097046b345d17 ./Backups/safety-copies/variorum-adopt-safety-2026-10-18-173453/variorum-library-keys.json
c48b7005062a9ce47ebdd71568409f53 ./Backups/safety-copies/variorum-adopt-safety-2026-10-18-173453/variorum.sqlite
80defb8919b62f885d3b25563a71d214 ./Backups/safety-copies/variorum-adopt-safety-2026-10-18-173453/variorum.sqlite-wal
415ce971337351370d6111f1f5ffa4ad ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/moved-variorum-keys-b831b428ce0d67b1.json.orig
10a3a447ee0f017597886d7a2126b64d ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/moved-variorum-keys-e86ed514dc8dab5a.json.orig
49df38a3e785f9bd3f9a5d1b1f728095 ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/moved-variorum.sqlite-shm.orig
4aaf3df257871a834a128b9bdcb36724 ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/moved-variorum.sqlite-wal.orig
953a1940e78d3de848d5250db6394e40 ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/moved-variorum.sqlite.orig
415ce971337351370d6111f1f5ffa4ad ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/variorum-keys-b831b428ce0d67b1.json
10a3a447ee0f017597886d7a2126b64d ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/variorum-keys-e86ed514dc8dab5a.json
953a1940e78d3de848d5250db6394e40 ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/variorum.sqlite
49df38a3e785f9bd3f9a5d1b1f728095 ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/variorum.sqlite-shm
4aaf3df257871a834a128b9bdcb36724 ./Backups/safety-copies/variorum-vx306-predesign-2026-10-18-144152/variorum.sqlite-wal
79e6f5734aaf3d34cab92be28c27d125 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum-keys-3f3a561c436e6d3a.json
d10677a27e8809fc7800bcd4258537c8 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum-keys-881730135471ec9f.stale-1792344917.json
bb9d3e6ef44229282a1f0f01b2a001d3 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum-library-keys.json
d8995f307fd99727fb99fb0a5fc9e619 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum-library-lived-here
9c116680010d180913c06a1deed5fb64 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum-restore-hold.json
45cda208c4be66d199bdd7f03195cd93 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum.sqlite
f713472a62cb85922498e17c0e319774 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum.sqlite-shm
094c58bec048892a27ef6f3458d81ae9 ./Backups/safety-copies/variorum-vx309-walk-2026-10-20T083513Z/variorum.sqlite-wal
d10677a27e8809fc7800bcd4258537c8 ./Backups/safety-copies/variorum-vx348-freshlibrary-2026-10-18-155235/variorum-keys-881730135471ec9f.json
e37b772ef73436250ddb6d2c842dbaac ./Backups/safety-copies/variorum-vx348-freshlibrary-2026-10-18-155235/variorum-library-keys.json
d8995f307fd99727fb99fb0a5fc9e619 ./Backups/safety-copies/variorum-vx348-freshlibrary-2026-10-18-155235/variorum-library-lived-here
2b28bd423f92060b553ea719c1558ca0 ./Backups/safety-copies/variorum-vx348-freshlibrary-2026-10-18-155235/variorum.sqlite
6af70b11ced1bc1f347f527c2c1963e6 ./Backups/safety-copies/variorum-vx348-freshlibrary-2026-10-18-155235/variorum.sqlite-shm
62ef2e252d72b38894c4dc3d2b9acf06 ./Backups/safety-copies/variorum-vx348-freshlibrary-2026-10-18-155235/variorum.sqlite-wal
e9b955941498cf09792f2b4e91c12687 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum-keys-1787a29ea0d545b9.json
79e6f5734aaf3d34cab92be28c27d125 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum-keys-3f3a561c436e6d3a.stale-1792486410.json
d10677a27e8809fc7800bcd4258537c8 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum-keys-881730135471ec9f.stale-1792344917.json
e456db10da491880afd08740a3847b20 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum-library-keys.json
d8995f307fd99727fb99fb0a5fc9e619 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum-library-lived-here
e5ce71ecf894b7b2ea96d23fcfc7bf57 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum-restore-hold.json
866df81813b892755e5863a44bbae5ef ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum.sqlite
65abb64df94e4c38ae058c354265fbcb ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum.sqlite-shm
a7e9c57918aad58981d0636a535e92c4 ./Backups/safety-copies/variorum-vx502-walk-2026-10-27T102019Z/variorum.sqlite-wal
e9b955941498cf09792f2b4e91c12687 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum-keys-1787a29ea0d545b9.json
79e6f5734aaf3d34cab92be28c27d125 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum-keys-3f3a561c436e6d3a.stale-1792486410.json
d10677a27e8809fc7800bcd4258537c8 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum-keys-881730135471ec9f.stale-1792344917.json
e456db10da491880afd08740a3847b20 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum-library-keys.json
d8995f307fd99727fb99fb0a5fc9e619 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum-library-lived-here
e5ce71ecf894b7b2ea96d23fcfc7bf57 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum-restore-hold.json
1d76c6416829569819ff7ab2f7166899 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum.sqlite
b86087b443899c32c85465ae5147b6b0 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum.sqlite-shm
6122a6004c773292520a5efda5dc57e6 ./Backups/safety-copies/vx818-walk-asfound-2026-11-05T122407Z/variorum.sqlite-wal
f0fb6657dd398628c97b70063ca88a9f ./Backups/variorum-backup-2026-07-19-065846.sqlite-journal
828c3e0fc5ff7ff585c1652b1fb68398 ./Backups/variorum-backup-2026-07-19-065908.sqlite-journal
d41d8cd98f00b204e9800998ecf8427e ./Backups/variorum-backup-2026-08-24-091257.sqlite-journal
27d34c9d9e50808d837ccedfea00845c ./Backups/variorum-backup-2026-08-24-091428.sqlite-journal
b7c14ec6110fa820ca6b65f5aec85911 ./Backups/variorum-backup-2026-08-24-100907.sqlite-shm
82c0688d522318acb56368915675cd1d ./Backups/variorum-backup-2026-08-24-111440.sqlite-journal
cc14c92fc76bed6ad4b4fe6819a663f3 ./Backups/variorum-backup-2026-08-24-121039.sqlite-journal
a3be411a01afdb1ab2e3581740f44ef8 ./Backups/variorum-backup-2026-08-25-071232.sqlite-journal
6243361083db0b384909539055150ad1 ./Backups/variorum-backup-2026-08-30-145805.sqlite-journal
be54520d12db17d37b07b79f06f5d258 ./Backups/variorum-backup-2026-08-30-231656.sqlite-journal
587c83bf5d198dd93b0c5eb277f100ed ./Backups/variorum-backup-2026-09-15-173940-54909c07.keys.json
587c83bf5d198dd93b0c5eb277f100ed ./Backups/variorum-backup-2026-09-15-195613-54909c07.keys.json
b5fc55cfbd69309eb8525666569e777f ./Backups/variorum-backup-2026-09-21-015921-54909c07.sqlite-journal
10a3a447ee0f017597886d7a2126b64d ./Backups/variorum-backup-2026-10-14-151739-e86ed514.keys.json
061081d1cf38cda7e241c1aeda47aac0 ./Backups/variorum-backup-2026-10-14-151739-e86ed514.sqlite
10a3a447ee0f017597886d7a2126b64d ./Backups/variorum-backup-2026-10-15-213233-e86ed514.keys.json
1dc3932a8e0e076527766afc88631897 ./Backups/variorum-backup-2026-10-15-213233-e86ed514.sqlite
10a3a447ee0f017597886d7a2126b64d ./Backups/variorum-backup-2026-10-18-010328-e86ed514.keys.json
6fa9b4cc8bc93663304fc140282e67ef ./Backups/variorum-backup-2026-10-18-010328-e86ed514.sqlite
d10677a27e8809fc7800bcd4258537c8 ./Backups/variorum-backup-2026-10-18-144548-88173013.keys.json
6790767f7f4ab78f39e4670de5ec85ac ./Backups/variorum-backup-2026-10-18-144548-88173013.sqlite
d10677a27e8809fc7800bcd4258537c8 ./Backups/variorum-backup-2026-10-18-172606-88173013.keys.json
e23ded581dbac206cfd91ce5f985e76f ./Backups/variorum-backup-2026-10-18-172606-88173013.sqlite
77d4e8e43868186cc60a5e77679794fd ./Backups/variorum-backup-2026-10-18-173039-3d731128.keys.json
ba24911a8780a0ce8083fa1423f6d6c2 ./Backups/variorum-backup-2026-10-18-173039-3d731128.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-backup-2026-10-18-191111-3f3a561c.keys.json
59e9eba334921c98f1ba56b7893a436c ./Backups/variorum-backup-2026-10-18-191111-3f3a561c.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-backup-2026-10-19-060301-091fb1a8.keys.json
0a2866980706ee5f2d8a01f4d12c7c62 ./Backups/variorum-backup-2026-10-19-060301-091fb1a8.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-backup-2026-10-19-060603-1c7b742a.keys.json
63959a647d0aeac989a5845ffbc4c681 ./Backups/variorum-backup-2026-10-19-060603-1c7b742a.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-backup-2026-10-20-071319-932efaeb.keys.json
689e445a5d48cef010fd2244ca1c9f71 ./Backups/variorum-backup-2026-10-20-071319-932efaeb.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-backup-2026-10-20-084103-932efaeb.keys.json
2d4bd0069e37a55004302b890a160131 ./Backups/variorum-backup-2026-10-20-084103-932efaeb.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-backup-2026-10-20-084146-932efaeb.keys.json
843e7f6d576f26b40f2320bd553f0981 ./Backups/variorum-backup-2026-10-20-084146-932efaeb.sqlite
f611337deffc94c970bbaeabeb4e072e ./Backups/variorum-backup-seed-drill-2026-07-18T080813Z.sqlite
529317f16c9c4a4c5c10e8032f4cf2d8 ./Backups/variorum-backup-seed-drill-2026-07-18T080813Z.sqlite-shm
3fe63fbacd4132d9206c0831aee852f1 ./Backups/variorum-backup-seed-drill-2026-07-18T080813Z.sqlite-wal
91f2b85239bb9b5ad37cbbf75abf9ecd ./Backups/variorum-backup-seed-drill-2026-07-18T080838Z.sqlite
6ada0399994500c5501adaea00d046a6 ./Backups/variorum-backup-seed-drill-2026-07-18T080838Z.sqlite-shm
db9df2c8557e79437bd932324f809aca ./Backups/variorum-backup-seed-drill-2026-07-18T080838Z.sqlite-wal
6f74c0183896185060ad7bee91c7ee67 ./Backups/variorum-backup-seed-drill-2026-07-18T095149Z.sqlite
e3669135d79eb5b9ed42edcb2a8e976f ./Backups/variorum-backup-seed-drill-2026-07-18T095149Z.sqlite-shm
f26f0445c301931b623bd332996dd8a0 ./Backups/variorum-backup-seed-drill-2026-07-18T095149Z.sqlite-wal
4f17ca6c53a04203ca8287111a3f4ce3 ./Backups/variorum-keys-04436a26080cc4eb.json
e9b955941498cf09792f2b4e91c12687 ./Backups/variorum-keys-1787a29ea0d545b9.json
77d4e8e43868186cc60a5e77679794fd ./Backups/variorum-keys-3d731128bcb20534.json
79e6f5734aaf3d34cab92be28c27d125 ./Backups/variorum-keys-3f3a561c436e6d3a.json
e0e11780668da6d4431a75c447204025 ./Backups/variorum-keys-54909c0749de983c.json
cfa1ed9aaa305daaf4183ce80d439e72 ./Backups/variorum-keys-5688c52ba157aaea.json
a59321f42735a8eec558f2df71c6f07d ./Backups/variorum-keys-7a465ecd9ca4934d.json
d10677a27e8809fc7800bcd4258537c8 ./Backups/variorum-keys-881730135471ec9f.json
5eb04e796d516f12253f7236663e390a ./Backups/variorum-keys-88581b512c465d87.json
a45e71406c20dc2f8c57ad5769b74da2 ./Backups/variorum-keys-8c6a748c6a747094.json
7d8b484d468181f92a70146e9ec19a61 ./Backups/variorum-keys-b08495dfc664a54b.json
a7d2fe75bcd1e1f4fbfb04318b0bc659 ./Backups/variorum-keys-b831b428ce0d67b1.json
cbb1a3aa8c3eee6d9e1db007bd02cbce ./Backups/variorum-keys-e86ed514dc8dab5a.json
017aff9b3d202c8af74560f4637426b8 ./Backups/variorum-keys-f8c77d4753a0d223.json
587c83bf5d198dd93b0c5eb277f100ed ./Previous Libraries/2026-10-08-035453/variorum-keys-54909c0749de983c.json
c015f2f30d17ee4df318c434a649e934 ./Previous Libraries/2026-10-08-035453/variorum.sqlite
ce84910a5c4b8adf4ac10bae3236d873 ./Previous Libraries/2026-10-08-035453/variorum.sqlite-shm
d41d8cd98f00b204e9800998ecf8427e ./Previous Libraries/2026-10-08-035453/variorum.sqlite-wal
724c946b98d72407f7419f52b8ecec71 ./Previous Libraries/2026-10-18-173517/variorum-library-keys.json
9013513314a7a8e5f9e2758cc1d3b5d0 ./Previous Libraries/2026-10-18-173517/variorum.sqlite
bb9d3e6ef44229282a1f0f01b2a001d3 ./Previous Libraries/2026-10-20-085330/variorum-library-keys.json
1a4c25bb496e66a8da1175b46210bbd1 ./Previous Libraries/2026-10-20-085330/variorum.sqlite
79e6f5734aaf3d34cab92be28c27d125 ./variorum-keys-3f3a561c436e6d3a.stale-1792486410.json
d10677a27e8809fc7800bcd4258537c8 ./variorum-keys-881730135471ec9f.stale-1792344917.json
249d9f22cd6225cea3f448d2eec9fa2e ./variorum-library-keys.json
d8995f307fd99727fb99fb0a5fc9e619 ./variorum-library-lived-here
e5ce71ecf894b7b2ea96d23fcfc7bf57 ./variorum-restore-hold.json
d8d25b83c4863ac5b13fc01e81a361d2 ./variorum.sqlite
3ea21178f21e07240307fb0ad97c9670 ./variorum.sqlite-shm
74731812bfdd031bf2c7e0932ee9515a ./variorum.sqlite-wal
```

</details>

**The set-aside (04:46:55):** zero instances re-checked; `mv -n Variorum-dev Variorum-dev.aside-vx1110-step0` — ONE
whole-folder rename in the same Application Support folder; the aside's inode 198725396 (unchanged); the slot absent.
Untouched beside it: the container's other folders (`Variorum`, `CrashReporter`, the three links). The real container
was never touched.

## Step 3 — the dry runs

- **From this worktree (04:46:59), exit 5:** `first-run-walk REFUSES: G8 — Tools/prod-read.sh or .env.supabase.local is
  missing` — the fact step 1 found. The README does not name this one the walker's; nothing was created here (no link,
  no copy).
- **The road taken (the 1.5 release's own recorded road — `notes/plans/vx-1045-nov-24-sitting.md`, its 17:46 line:
  "The walk will run from the main checkout's script (byte-identical `Tools/`), pointed at this worktree's build,
  because the walk's guard needs main's `.env.supabase.local` and this worktree has none; the 2026-11-19 run took the
  same road"):** the main checkout's `Tools/WalkKit/first-run-walk.sh`, byte-identical to this worktree's (step 1),
  with `--app` this worktree's Debug build. Nothing moved or created for it. Its run folder therefore lands under the
  MAIN checkout's gitignored `App/Variorum/DerivedData/first-run-walk/`.
- **From the main checkout's script (04:47:06), exit 0:** `first-run-walk DRY RUN — every guard holds for 'std', arm
  'both' (the slot folder absent at G7).` then the P1…E3 plan. G9's grants held; no consent dialog appeared.
- The dev domain's `variorum.whatsNew.lastVersion` already reads 1.6 = the build's version (no What's New sheet due).

## Step 4 — the live walk: STOPPED at J6 (04:47:28 → 04:49:24, exit 4)

`Tools/WalkKit/first-run-walk.sh std --app <this worktree's Debug build>` from the main checkout (step 3's road),
`--arm both`. The whole output: `walk-live.out` in the evidence folder; the walk's own run folder is the MAIN checkout's
`App/Variorum/DerivedData/first-run-walk/run-20261129T114730Z-std/` (walk.log, app.log, app-join.log,
reset-prestep.log, captures.txt). Every capture was WITHHELD by the words guard (`AXError -25200` — the README's known
class), so the logs are the evidence.

- **P1–P2:** the frame guard deleted `NSWindow Frame variorum-main-AppWindow-1`; pid 72740; `PROD TEST ROAD (VX-510):
  ARMED for this launch …`; the window `229 155 1270 840` inside the display.
- **P3 / P3r (the pre-step):** the account exists and is confirmed; the helper read it `ALREADY AT REST — nothing
  written` (BEFORE: vault 0 · kp 0 · cursors 0 · purged 0 · seq 0 · challenges 0 · budget 0 · data 0 · entitlement 1
  · auth user 1).
- **P4–P6:** signed in; the words stashed (never printed); `pressed 'Turn on sync…'` at **04:48:28**; the passphrase
  twice and the words typed by the helper; `pressed 'Turn on sync'` at **04:48:53**.
- **P7:** the sheet's "Synced. Your library is on your account now." found by 04:48:56 (the synced-sheet capture's
  line), `pressed 'Done'` 04:48:59, the row read "Synced" by **04:49:00** (the synced-row capture's line), same pid.
- **P8, verbatim:**
  ```
  [04:49:02] P8: key_vault: [{"mode":"standard","revision":1,"proof":true}]
  [04:49:02] P8: kp secret: [{"n":1}]
  [04:49:02] P8: device cursors: [{"n":1}]
  [04:49:02] P8: data rows (setting + container): [{"n":3}]
  [04:49:02] P8: the set-up arm PASSED — the sheet confirmed, the row Synced, the server holds the vault, the proof, a cursor and rows
  ```
- **J1–J5:** quit by identity, zero instances (04:49:06); `the set-up arm's library daf442ec set aside WHOLE →
  Variorum-dev-walk-20261129T114730Z-setup`; a fresh launch (pid 73785), ARMED, the window on screen; J4 the fresh
  library's row read the not-yet line still signed in; J5 `key_vault before: [{"mode":"standard","revision":1}]` ·
  `device cursors before: [{"n":1}]`.
- **J6 — THE STOP, verbatim:**
  ```
  [04:49:19] J6: pressed 'Protection'
  [04:49:24] J6: pressed 'Sync this library…'
  [04:49:24] J6: STOPPED — the author check failed (her app is running, or someone is at the machine) — never retried
  [04:49:24] J6: capture 'stopped' WITHHELD — withheld (the pid stopped answering mid-scan — AXError -25200)
  first-run-walk STOPPED at J6: the author check failed (her app is running, or someone is at the machine) — never retried (the app is left running — pid 73785; production left as it stands — the next run's pre-step resets it; captures in <main checkout>/App/Variorum/DerivedData/first-run-walk/run-20261129T114730Z-std)
  ```
  The stop fell in `focus "Your account's passphrase"` — its `author()` check (`Tools/WalkKit/guard.sh --author`), right
  after the join's confirm opened; nothing was typed into it.

## Step 6 — the stop diagnosed (04:50)

- **Which half of the author check:** her app was NOT running (`pgrep -fl '/Applications/Variorum.app'`: nothing; the
  only Variorum process the walk's pid 73785). So it was the other half — HID idle under 2 s.
- **What reset HID idle:** at 04:50:13 `pmset -g assertions` carried WindowServer's `UserIsActive` assertion, 51 s old,
  named `com.apple.iohideventsystem.queue.tickle … service:AppleHIDKeyboardEventDriverV2 product:Apple Internal
  Keyboard / Trackpad eventType:3`, and `ioreg`'s HIDIdleTime read 48–51 s — one HARDWARE event from the Pro's built-in
  keyboard/trackpad at about **04:49:22**, two seconds before the check. Nothing in the walk posts a HID event there:
  between P6's typing (04:48:47) and the stop, every act was an `AXPress` (`vis-ax`), an `open`, an osascript
  frontmost/menu act, or a read. Since then the machine has been idle (HIDIdleTime climbing, no further tickle).
- **The guard did its job:** "someone at the machine" is a STOP, never retried (`guard.sh`'s exit 4 rule). This is NOT
  one of the README's step-0 environment traps (the slot set aside whole · a stopped run left signed in · the empty fresh
  birth · the words guard's -25200 · the two `Variorum-dev` folders), and NOT a product stop: the set-up arm passed
  whole, and the join arm stopped before its passphrase was typed. Per the brief: no rerun; sign out, quit, restore.
- **A full-screen diagnostic shot** (the README's investigator shot; kept in the evidence folder as
  `diag-stop-fullscreen.png`, never committed): the walk app frontmost; Settings ▸ Protection with the "Sync this
  library" confirm up, its passphrase field empty and focused; the footer "Sync isn't on for this library yet ·
  Protection…". No consent dialog, no Problem Reporter dialog. `~/Library/Logs/DiagnosticReports` holds no Variorum
  report from tonight's walk.

## Step 6 — after the stop: signed out, quit, the slot restored (04:51–04:53)

Every act below ran `Tools/WalkKit/guard.sh --author` first (each held: idle 131–163 s, her app absent), as an
`AXPress` through the walk's own `vis-ax` (no synthetic HID event), with the walk's 2.6 s gap; nothing was typed.

- 04:51:42 the join confirm's **Cancel** (the confirm closed; nothing had been typed into it).
- 04:51:48 Settings ▸ Protection ▸ **Sign out…** → its confirm → 04:51:55 **Sign Out** → 04:51:56 "Sign in…" on screen,
  "Sign out…" gone; the footer row's first text read **"Signed out"** (System Events, by value) — the signed-out face
  (trap 2's cure done BEFORE any quit, so a rerun meets "Sign in…").
- 04:52:06 Settings closed; 04:52:08 quit **by identity** (`tell application id "io.lduarte.Variorum.debug" to quit` —
  accepted); 04:52:10 pid 73785 gone; `pgrep -fl 'Variorum.app/Contents/MacOS'` and `pgrep -lx Variorum`: nothing —
  **zero instances**.
- **The walk's two libraries** (proven by their key files' libraryID AND the app logs' `road: created — library …`
  lines): the slot `Variorum-dev` = **7b8a840f** (app-join.log, the join arm's fresh library) and
  `Variorum-dev-walk-20261129T114730Z-setup` = **daf442ec** (app.log; its `turnOnSync` line too) → each moved WHOLE into
  the walker's evidence folder `debris/` (`lib-7b8a840f-join`, `lib-daf442ec-setup`) — the VX-623 walker's precedent;
  nothing deleted.
- 04:52:25 **the reverse rename**: `mv -n Variorum-dev.aside-vx1110-step0 Variorum-dev`; folder inode **198725396**
  (unchanged).
- **The md5 check:** 243 files after; the sorted md5 list is **byte-identical** to step 2's (`cmp`: no difference); the
  full tree listing identical (297 entries); the top level's `ls -lTi` identical (every inode, size and mtime). The
  key file's libraryID still begins e11e5233; the hold marker in place. **The dev slot is back byte-identical.**
- **The dev defaults domain** (outside the slot; `prefs-before/after/final.plist` in the evidence folder): the walk had
  ADDED three `variorum.calmAsks.…` keys named for the debris libraries (7b8a840f, daf442ec) and **EMPTIED the Open list**
  — `openNotes.remembered.ids` and `openNotes.remembered.recency` went from nine note ids each to `[]` (the walk's fresh
  libraries do not hold the arranged store's notes, and the keys are not library-scoped). At zero instances the walker
  wrote the two Open-list arrays back exactly as found and deleted the three debris keys (the VX-623 precedent for
  those). Final export vs the pre-walk one: 1,379 → 1,379 keys, 0 added, 0 removed, both Open-list arrays equal; three
  values remain changed, all walk bookkeeping left as the precedent left them: `NSWindow Frame
  variorum-main-AppWindow-1` (`0 0 1725 1052 …` → `229 122 1270 840 …` — the frame guard's D-4 rule restores nothing),
  `IdleCommitSweepMark.Variorum-dev` (a newer timestamp), `variorum.backup.log` (5,295 → 5,407 bytes). `appearanceChoice`
  still dark.
- **Production stands as the stop left it** (no production command of the walker's; from the walk's own reads): the
  std account holds the set-up arm's Standard vault (revision 1, its proof), its `kp:` secret, ONE device cursor and 3
  data rows; the join library was signed in from 04:49:07 to 04:51:55 (a signed-in app mints challenge rows on its own)
  and never pressed "Sync this library". The next run's pre-step resets it (P3r).
- The stage at 04:53:30: `STAGE HELD by 'vx-1110' … ~41 min left` — never claimed, renewed or released by the walker.

## Step 7's timings (from the walk's own logs; the set-up arm only — the walk did not PASS, the join arm never pressed)

- Set-up arm: `pressed 'Turn on sync…'` **04:48:28** (opens the confirm); the confirm's `pressed 'Turn on sync'`
  **04:48:53**; app.log `set_up_sync: begun` 04:48:54.562 → `done` 04:48:54.770 → `road: turnOnSync — library daf442ec
  now names account …` 04:48:54.772; the sheet's "Synced. Your library is on your account now." found by **04:48:56**;
  `pressed 'Done'` 04:48:59; the row read "Synced" by **04:49:00** (the walk reads the row only after Done, so this is
  an upper bound for the row's first "Synced", not its moment).
- Join arm: none — the stop came before its "Sync this library" press.
- Observation, not a finding: app.log carries ~400 SQLCipher `hmac check failed for pgno=1` lines; the 1.5 release's
  passing run (`run-20261125T004956Z-std`) carries 385 of the same.

## Outcome

**STOPPED** at J6 on the walk's presence guard — a hardware keyboard/trackpad event at about 04:49:22 — after the
set-up arm PASSED whole. Not a README environment trap and not a product stop, so the walker did not rerun (the brief's
step 6). Restored: the dev slot byte-identical (md5-verified), the Open list as found, the walk app signed out, zero
instances. A rerun is the orchestrator's word: either `--arm both` (the pre-step heals the account; the slot set aside
again first) or `--arm join` alone (the account's Standard vault stands), from the main checkout's script as in step 3.

## Rerun (the orchestrator's word, relayed 04:5x: the stop's cause was the author at the Mac at about 04:49; the
## main-checkout road ACCEPTED; ONE rerun, `--arm both`, the same fences)

- **04:54:55 — the floor:** zero instances; `STAGE HELD by 'vx-1110' … ~40 min left`; HID idle 330 s; the main
  checkout's `git status --porcelain` empty (0 lines).
- **The md5 list taken again:** 243 files, `cmp` against step 2's pre-walk list — IDENTICAL; the top level's `ls -lTi`
  identical. The dev domain exported again (`prefs-rerun-before.plist`).
- **04:55:04 — the slot aside WHOLE again:** zero instances re-checked; `mv -n Variorum-dev
  Variorum-dev.aside-vx1110-step0` — one rename, inode 198725396, the slot absent.
- **04:55:05 — the dry run** (the main checkout's script, `--app` this worktree's build): `first-run-walk DRY RUN —
  every guard holds for 'std', arm 'both' (the slot folder absent at G7).` exit 0.
- **04:55:10 — right before the launch:** zero instances; the claim `HELD by 'vx-1110' … ~40 min left`; HID idle 345 s.

### The rerun: PASSED (04:55:10 → 04:57:49, exit 0)

The run folder: the main checkout's gitignored `App/Variorum/DerivedData/first-run-walk/run-20261129T115511Z-std/`
(walk.log, app.log, app-join.log, reset-prestep.log, reset-cleanup.log); the whole output `walk-rerun.out` in the
evidence folder. Every capture again WITHHELD (`AXError -25200`, the known class) — the logs are the evidence.

- **P3r, the pre-step, healed the stopped state** (verbatim, the account id elided):
  ```
  prod-reset std: BEFORE: vault 1 (mode standard, rev 1) · kp 1 · cursors 1 · purged 0 · seq 1 · challenges 4 · budget 1 · data 3 (setting 3) · entitlement 1 · auth user 1
  prod-reset std: RESET — one atomic statement over 12 family row(s)
  prod-reset std: the statement took: data_rows=3 device_cursor=1 purged_row=0 sync_tenant_seq=1 key_proof_challenge=4 sync_write_budget=1 kp=1 vault=1
  prod-reset std: AFTER: vault 0 (mode -, rev -) · kp 0 · cursors 0 · purged 0 · seq 0 · challenges 0 · budget 0 · data 0 · entitlement 1 · auth user 1
  prod-reset std: AT REST — the account exists, confirmed as it was, vaultless and rowless; its entitlement kept
  ```
- **The set-up arm — PASSED** (P1 pid 75775, ARMED, the window `229 155 1270 840`; signed in; the words stashed;
  Turn on sync; the sheet; Done; the row Synced, same pid). P8 verbatim:
  ```
  [04:56:44] P8: key_vault: [{"mode":"standard","revision":1,"proof":true}]
  [04:56:44] P8: kp secret: [{"n":1}]
  [04:56:44] P8: device cursors: [{"n":1}]
  [04:56:44] P8: data rows (setting + container): [{"n":3}]
  [04:56:44] P8: the set-up arm PASSED — the sheet confirmed, the row Synced, the server holds the vault, the proof, a cursor and rows
  ```
- **The join arm — PASSED** (J1 quit by identity, zero instances; J2 `the set-up arm's library 24fd5c73 set aside WHOLE
  → Variorum-dev-walk-20261129T115511Z-setup`; J3 pid 76857, ARMED, the window on screen; J4 the not-yet line, still
  signed in; J6 the passphrase by the helper; J7 the words notice → OK → the sheet → Done → the row Synced, same pid).
  J5/J8 verbatim:
  ```
  [04:56:54] J5: key_vault before: [{"mode":"standard","revision":1}]
  [04:56:54] J5: device cursors before: [{"n":1}]
  [04:57:27] J8: key_vault after: [{"mode":"standard","revision":1}]
  [04:57:27] J8: device cursors after: [{"n":2}]
  [04:57:27] J8: the join arm PASSED — the sheet confirmed, the row Synced, one device cursor more, the account's lock unmoved
  ```
- **The end — PASSED:** E1 Protection ▸ Sign out… → Sign Out (04:57:41); E2 quit by identity, zero instances
  (04:57:46); E3 the cleanup leg (verbatim, the account id elided):
  ```
  prod-reset std: BEFORE: vault 1 (mode standard, rev 1) · kp 1 · cursors 2 · purged 0 · seq 1 · challenges 8 · budget 1 · data 3 (setting 3) · entitlement 1 · auth user 1
  prod-reset std: RESET — one atomic statement over 17 family row(s)
  prod-reset std: the statement took: data_rows=3 device_cursor=2 purged_row=0 sync_tenant_seq=1 key_proof_challenge=8 sync_write_budget=1 kp=1 vault=1
  prod-reset std: AFTER: vault 0 (mode -, rev -) · kp 0 · cursors 0 · purged 0 · seq 0 · challenges 0 · budget 0 · data 0 · entitlement 1 · auth user 1
  prod-reset std: AT REST — the account exists, confirmed as it was, vaultless and rowless; its entitlement kept
  [04:57:49] done: PASSED — 'std', arm 'both'; signed out, quit, and the account at rest (exists, confirmed, vaultless, rowless)
  first-run-walk PASSED for 'std' (arm 'both'; captures and log: <main checkout>/App/Variorum/DerivedData/first-run-walk/run-20261129T115511Z-std).
  ```

### The rerun's close (04:57:49 → 04:58:16)

- Zero instances (both pgrep forms) — the walk signed out and quit itself.
- The walk's two libraries, proven by key file AND app log (`road: created` + `road: turnOnSync`): the slot
  `Variorum-dev` = **d834a687** (app-join.log) and `Variorum-dev-walk-20261129T115511Z-setup` = **24fd5c73** (app.log)
  → moved WHOLE into the evidence folder's `debris/` (`lib-d834a687-join-rerun`, `lib-24fd5c73-setup-rerun`); nothing
  deleted.
- 04:57:59 **the reverse rename** `mv -n Variorum-dev.aside-vx1110-step0 Variorum-dev`; inode 198725396.
- **The md5 check:** 243 files; the sorted list `cmp`-IDENTICAL to step 2's pre-walk list; the tree identical; the top
  level's `ls -lTi` identical (inodes, sizes, mtimes). **The dev slot is back byte-identical.**
- **The dev domain:** the rerun again emptied the Open list and ADDED FOUR `variorum.calmAsks.…` keys this time (the
  passphrase launches AND the words-recorded mark for each of 24fd5c73 and d834a687). At zero instances: both Open-list
  arrays written back exactly as found (nine ids each) and the four debris keys deleted. Final export vs the pre-walk
  one: 1,379 → 1,379 keys, 0 added, 0 removed, the Open-list arrays equal; the same three bookkeeping values changed as
  after the first run (the window frame, `IdleCommitSweepMark.Variorum-dev`, `variorum.backup.log`); `appearanceChoice`
  dark.
- The main checkout's `git status --porcelain`: **0 lines**. No new report in `~/Library/Logs/DiagnosticReports`; no
  dialog met. The claim at 04:58:16: `HELD by 'vx-1110' … ~37 min left`.

### Step 7's timings, both arms (the walk's own logs)

- **Set-up arm:** `pressed 'Turn on sync…'` **04:56:09** (opens the confirm) · the confirm's `pressed 'Turn on sync'`
  04:56:34 · app.log `set_up_sync: begun` 04:56:36.059 → `done` 04:56:36.369 → `road: turnOnSync — library 24fd5c73`
  04:56:36.371 · the sheet's "Synced." found by 04:56:38 · `pressed 'Done'` 04:56:41 · the row read **"Synced" at
  04:56:41** (the synced-row capture's line).
- **Join arm:** `pressed 'Sync this library…'` **04:57:05** (opens the confirm) · the confirm's `pressed 'Sync this
  library'` 04:57:16 · app-join.log `enroll: begun` 04:57:17.607 → `done` 04:57:17.741 → `road: turnOnSync — library
  d834a687` 04:57:17.742 · the words notice → `pressed 'OK'` 04:57:21 · the sheet's "Synced." by 04:57:22 · `pressed
  'Done'` 04:57:25 · the row read **"Synced" at 04:57:26**.
- The row is read only after Done in both arms, so the row times are UPPER bounds on its first "Synced" (the walk
  never reads the row earlier).
- SQLCipher `hmac check failed` noise: 413 lines (app.log) and 600 (app-join.log) — the same class the 1.5 run carried.

## Outcome (final)

**PASSED on the rerun, both arms, one record** (`run-20261129T115511Z-std`, exit 0). The first run's STOP stands above
as the record of a presence-guard stop (the author at the Mac). The dev slot byte-identical, the dev domain as found
(bookkeeping aside), the walk app signed out, zero instances, the std account at rest.
