+++
date = "2026-12-10T00:00:00+00:00"
draft = false
title = "Migrating sops-nix secrets to Post-Quantum Cryptography"
summary = "No need to panic, the NSA only recommends an immediate transition to PQC"
series = ["NixOS", "sops-nix", "quantum", "cryptography"]
+++

{{< figure
	src="feature.webp"
	loading="eager"
	fetchpriority="high"
>}}

I haven't been using sops-nix long, but in October of this year I wrote about
my setup, [keeping secrets in a private repository][secrets article]. One of
the reasons was my wariness of keeping secrets—even if encrypted—publicly
listed. When I first set up sops-nix there was no documentation whatsoever
about PQC—Post-Quantum Cryptography—support, so I did some research and
discovered it was fairly well supported through [Age]; I wrote about those
findings [here][sops-nix PQC article], and then condensed that information and
[contributed it upstream][sops-nix PQC documentation].

I was therefore planning to migrate to PQC, in a relaxed manner, likely next
year. Then [Age releases a new version][Age v1.4.0] on the 1st of December,
switching to post-quantum keys by default, and deprecating all classical
encryption keys effective immediately.

Then an [NSA advisory comes out on the 2nd of December][NSA advisory]
recommending an "immediate transition to Post-Quantum Cryptography".
Frustratingly, this advisory is very light on what prompted this situation,
other than to say:

> Frontier SI companies have engaged with the U.S. government to responsibly
> disclose recent discoveries that impact the security of some cryptographic
> systems currently in use.

Then Filippo Valsorda—creator of Age—releases
[a new article][Filippo Valsorda NSA article] on the 2nd as well, going over
the NSA advisory. I recommend reading through both the advisory and Filippo's
thoughts on it, but his takeaway is that "256-bit elliptic curves (P-256 and
Curve25519/X25519/Ed25519) are likely broken or significantly weaker than we
thought".

Then Anthropic releases a
[joint statement on the 2nd][Anthropic FAANGs joint statement] alongside
Amazon, Apple, Cloudflare, Google, Meta, Microsoft, OpenAI, and Oracle, urging
organisations to move to Post-Quantum Cryptography.

On the 3rd, Cloudflare publish an article about
[Project Quantum Leap][Cloudflare Project Quantum Leap]. They were planning to
use PQC across all their products by 2029. Suddenly, they are prioritising
this to be ready in 2027.

On that same day, [Google announces][Chrome ECDSA drop] that "[a]s of March
15, 2027, Chrome intends to stop trusting Certification Authority (CA) keys
using ECDSA P-256 (secp256r1)".

Tailscale also announces
[post-quantum key exchange support][Tailscale PQ key exchange].

On the 4th, [a GitHub employee states][GitHub ssh-mldsa44-ed25519] they are
"tracking support for `ssh-mldsa44-ed25519` internally and it's something we
definitely want to ship, both for SSH authentication and Git signing." As a
reminder, this is a hybrid composite key, introduced in [OpenSSH 10.6p2],
only released at the beginning of last month.

Then OpenAI and Anthropic release a
[joint statement on the 5th][OpenAI Anthropic joint statement], stating they
independently "found weaknesses in some of the cryptography that protects the
internet" and that "[t]he government referred to these discoveries in its
December 2 announcement".


## What to make of this?

I have no inside knowledge, and I am also not a security researcher. Anthropic
and OpenAI are financially invested in marketing their models' capabilities.
Case in point: their recent papers on lattice cryptography, which prompted
plenty of speculation and scary rumours before their release. The Cryptography
Incident Review Group [concluded][CIRG lattice assessment] that "Anthropic's
attack algorithm requires vastly more computation than the best previously
known attacks. Those earlier attacks are already far beyond practical reach,
and the scale of the new attack is galactic."

Most organisations had already laid out plans to migrate to PQC by 2029 or
2030. What is unprecedented is the sudden priority, and the amount of manpower
assigned to making this migration _right now_.

Again, I am no security or cryptography researcher, nor do I have any inside
knowledge. I am generally sceptic, but seeing the amount of headlines and the
urgency in all these big corporations, I thought it would be smart to err on
the side of caution and also move up my plans to migrate to PQC.


## What should I use in sops-nix?

Right now, the most practical option is [Age]. While OpenSSH is now
introducing hybrid signature keys, support for them is unclear, as sops-nix is
mostly a wrapper over [Sops]. [GnuPG 2.5.19], introduced a PQC algorithm in
April of this year; this
[might be usable from sops-nix with some tweaks][sops-nix custom GPG]—but is
wholly undocumented.


## Generating new PQ Age keys

First, check your Age version. PQ keys were first introduced in v1.3.0 and
required passing the `-pq` flag. From v1.4.0 PQ key generation is the default
and the flag is unneeded—though still accepted:

```sh { caption="Yes, PQ public keys are that long" }
$ age-keygen --version
v1.3.2
$ age-keygen -pq
# created: 2026-12-08T07:25:36+00:00
# public key: age1pq1skre65mvh5uvsy9m3j2q995ldmkq0cyuhlzvyfqjcq3v4q95vttu6vdrsa7vk3mc3jmuu73f3kqku5vf0qn0xule5v3rp4rkt97rvd4csrzf5eky7vvmzaycu7qh03f8w7p9xc6rhvmd5pzyhg5qd38vhe00py7p8v2yyn9wt9wxug5e498g4vv6kfhkz3635a34yutyd8w2cukkadmar2swvhztt4hf5vwjdxds3v5dvsc6vefh8c3nn99jzgd7janvmgfh2sjy7awh2gn6cjpv2wp29hpqde3ualukt0kfhde2uqvu6kmtslfmrlwkdn0msuhlk9xvaw3hngf860kzpcqxc8f8qphwuq6eucptx4uctwcld82zu4zazh9djmcfdm86ctm3xxgaw2dfnegagyzztqpvnq0tpjnz3q0wu94vqv5fzqjpcyqxtxkafs24y7z9fnnq60u4ygr6408ar2fpluglruuck49vrj7rh0wfqtx4d4jcne2cdxsv8zv9wzj5eypsvtqqqsmmq3w5cvey2h4f2jpepjulettqdrk8h7tpcvpg7f6mlx7qcpdrzk46yuun808zzazwm3n5z8xqpzchf3nyn8du6djkvgj8m6ayjta2qjpyzedrv64akxpuyqzsgvx2xpyxj52r02tjjvggf5wx0m32kzwmp2qpx4wrxcfn3qnu259rkwg0g0tg8x3zksv6d5yecr2mga7cxq6gn9f8vpqv5lj95up2vnayhtxkkxpcmypj8dax032trcmqdnxwwewt077d6ujt60pmq2pqj4ky2g3wds47fgdeaptfw0mp9djpkz0sskpa25jjhtznsmpeqtajquvc22dyhqxpn7vyq7rd3xy7ug6h0quw455n3h06ecvqknexxw4s2pksagwyzx0tjfvx934z4fhxr2gxshpqhuaeqewde0gsm8zmx4ypgtv96llvcpt75c5mgyjwsyam7qmgaevtdapjpz8mze3mfyngvjc4xfjt35any4030yds9wwwuh6s6mz9hdrdz5vxmgc5mhyv2ee6px6mfp5cwxdxpfmht44p8qxrddmjducn3s3h4v5wkaxt4aspp7z90u985nfwj3yslvry4rqns8tgr85lrn7gvggew6tdhjukggqkpzjccy5tezw7ddu0gw3exqtztde8w0spadhgydqeuvaf95qgstzq28pwqa0qwpfgn4cuy5v9vmr24nv2fxc6ag9v4xjuyqpv27dft05my9ev6ksc5rmhmec3j88ejcjsed0p3zm83vcs4s09f8sj4w6p4xaurjfpv6fk2usm0tjr036w4z79ms3rc2mnkh6e8cfvjjxls7y8eadjq8nsqqxyw8xz4slm8g73tdm98sdpr3keeqfavv7pvjjray6n2mpy7l359tj9klpu6325t7t4f42tu84xfffyfwtpvk5um77dj5z49yh2c6gacd5reqec97j256w8sv7hhst3xkjrcy596v3tflt4mwdcjsgw5xkkpg8pm9f4uf9yxvvtz63ek976slp8zd6lkr4mxafjyzk4nt39dvwlr5eppcdjn9f3fdukhtrqr36zvge8lpykv5t3f3sqks2ausmwte5ppuwqqgemk0cx3rs60dd4pcgch2du0rk55qw8z8jks6vx4xq5c3czxm2xfzaqtwrn0s454tyljf6nzsf3xxzlgc8rd3yklxea7hpe5lfjwz4fp89yfvjsusgv0t9tjspsg357h3tpzdw97cph3vdg2vs2fr5kg0mptf04yy5ce3dkw2luspynwlrgggmudsd6laqgqcrgrwgmwvx0s36c72l5yquesnp79pgyfqrmv49hdufxuyvxx2euwd7fdhxgquz4jhrcpyqaccvnvcyh3phkx3mucjn078phw39dp6u5q0gthm8u77dyws7rxzj2
AGE-SECRET-KEY-PQ-1WCHW4QHFCDCCYT6KL8L7UAGU9X4ZP8SPJE425U5H358J26Y99HLS5K0ES3
```


## How to set up your secrets

There is no objective best way of how to organise your secrets, but this is
the structure I prefer:

```yaml { file=".sops.yaml" }
keys:
  - &admin_1 age1qau7d9g5fua92vejhc5m2yhv54ep58smz03w988ysu086qmrfdjszejp9f
  - &host_a age169ar54lxa7x9hq28ylh9yufrge27v6lnl74sv2f8mw6tpe8trptqmye77q
  - &host_b age13sr0gftmvmtkh9au9r8jqfnmu5pgd4pqmy09f3vncnjhrdhfja0schaurr
  - &host_c age1espvuaayxcstpkzf98c0naugfvm8s0uhrc8l5rt4xyc4dupqnf3qjwj3vu

creation_rules:
  - path_regex: secrets/host_a/[^/]+\.(yaml|json|env|ini)$
    key_groups:
      - age:
        - *admin_1
        - *host_a

  - path_regex: secrets/host_b/[^/]+\.(yaml|json|env|ini)$
    key_groups:
      - age:
        - *admin_1
        - *host_b

  - path_regex: secrets/host_c/[^/]+\.(yaml|json|env|ini)$
    key_groups:
      - age:
        - *admin_1
        - *host_c

  - path_regex: secrets/common/home-networking.yaml$
    key_groups:
      - age:
        - *admin_1
        - *host_a
        - *host_b
        - *host_c
```

### Limit decryption access to the minimum amount of hosts

Each secret should only be decryptable by the hosts that need it, and **only**
the hosts that need it. By separating secrets per host, you can easily
enforce this constraint, and the recipients ensure none of the other hosts can
decrypt the file.

Any secrets that should be shared between multiple hosts gets its own
`path_regex` rule, and the list of recipients indicate which hosts make use of
the secret. If a host doesn't need the secret, do not add it to the recipients
list.

### Each host gets its own key

Do not share keys between hosts. Think of it like OpenSSH host keys, each
machine gets their own. If you deploy a new host, generate its Age key,
declare it as a new recipient in your `.sops.yaml`, then add new secrets and
new `creation_rules` as needed.

### Use separate admin keys for editing

Recipients—the keys listed under `key_groups.age`—list which keys can decrypt
a given secret, but likewise also indicate who can _encrypt_ a given secret.
So if you were editing a secret for `host_b`, from `host_a`, you could
copy over `host_b`'s private key, make the edit, and then dispose of it. This
is quite annoying, not to mention a pain to do securely.

Instead, we can generate admin keys that are set as recipients to all the
secrets. By using the admin's private key, we can edit any host's secrets.
While this improves the ergonomics, it is imperative that **admin keys are not
deployed to any host**. These keys should live in your password manager, and
only temporarily used when you edit secrets.

You can use the environment variables `SOPS_AGE_KEY_FILE` or
`SOPS_AGE_KEY_CMD` to specify a path to your admin private key, or a command
that outputs the private key. So to edit `host_a`'s secrets through the
`admin_1` key:

```sh
$ cat admin_1.priv
AGE-SECRET-KEY-1W0A53ET8X7W20E0VJG6ZWH6D97NKDY59Y5QVWAM6GRWJM2T23L5SKHP87Z

# Enter the editor
$ SOPS_AGE_KEY_FILE=admin_1.priv sops secrets/host_a/main.yaml

# Dump decrypted to stdout
$ SOPS_AGE_KEY_FILE=admin_1.priv sops decrypt secrets/host_a/main.yaml
secret_a: value1

# Update encrypted files (e.g. after changing recipients)
$ SOPS_AGE_KEY_FILE=admin_1.priv sops updatekeys **/*.yaml
2026/12/08 07:43:38 Syncing keys for file /migrating-pq/secrets/host_a/main.yaml
2026/12/08 07:43:38 File /migrating-pq/secrets/host_a/main.yaml already up to date
2026/12/08 07:43:38 Syncing keys for file /migrating-pq/secrets/host_b/main.yaml
2026/12/08 07:43:38 File /migrating-pq/secrets/host_b/main.yaml already up to date
2026/12/08 07:43:38 Syncing keys for file /migrating-pq/secrets/host_c/main.yaml
2026/12/08 07:43:38 File /migrating-pq/secrets/host_c/main.yaml already up to date
2026/12/08 07:43:38 Syncing keys for file /migrating-pq/secrets/common/home-networking.yaml
2026/12/08 07:43:38 File /migrating-pq/secrets/common/home-networking.yaml already up to date
```

### You don't (necessarily) need user-level secrets

Sops-nix offers a [home-manager module][sops-nix home-manager module] that you
can use to decrypt secrets at the user-level. While it is a good option to
have, you don't necessarily need it.

The sops-nix Home Manager module works quite differently from the NixOS
module. The most annoying change is that your host's key will not work with
the HM module. This is obvious in hindsight: the host's key is owned by
root—and should be set to `600`, so a user-level module will never have the
permissions necessary to read the host's key.

Therefore if you wanted to decrypt secrets at the user level, you would need
to generate a new key per user, declare it in your `.sops.yaml`, and add it as
a recipient to whichever files. Personally, I find this too much of a hassle;
most of my secrets are at the system-level anyway.

A better option, if you use NixOS together with Home Manager, is to declare
the secret decryption at the system-level, with the target user as the owner,
and simply reference it in your Home Manager configuration through
[`osConfig`][home-manager osConfig]:

```nix { file="host_a/configuration.nix" }
{ ... }:

{
  sops.defaultSopsFile = "./secrets/host_a/main.yaml";
  sops.age.keyFile = "/var/lib/sops-nix/pq-key.txt";

  sops.secrets."syncthing/gui_pass" = {
    owner = "sighery";
    mode = "0400";
  };
}
```

```nix { file="host_a/hm_config.nix" }
{ osConfig, ... }:

{
  services.syncthing = {
    enable = true;

    guiCredentials = {
      username = "sighery";
      passwordFile = osConfig.sops.secrets."syncthing/gui_pass".path;
    };
  };
}
```


## Migrating to PQ Age keys

Here I will assume you go from a setup that already separates secrets per host
and already uses admin keys, but the advice is generic enough that it will
apply regardless. The whole process will be quite manual, and it will require
multiple stages.

### Stage 1: Add new PQ recipients

First, you should generate a new PQ key for every classical key you use.
Afterwards, declare the new PQ keys, and add them as recipients to all the
relevant targets. **Do not remove the classical recipients just yet**, those
will be used to re-encrypt the files with the new PQ recipients.

```diff { file=".sops.yaml" caption="I shortened the PQ public keys for display" }
diff --git a/migration-pq/.sops.yaml b/migrating-pq/.sops.yaml
index 87f8481..7a65822 100644
--- a/migration-pq/.sops.yaml
+++ b/migration-pq/.sops.yaml
@@ -1,32 +1,46 @@
 keys:
   - &admin_1 age1qau7d9g5fua92vejhc5m2yhv54ep58smz03w988ysu086qmrfdjszejp9f
+  - &pq_admin_1 age1pq1ahc96h...
   - &host_a age169ar54lxa7x9hq28ylh9yufrge27v6lnl74sv2f8mw6tpe8trptqmye77q
+  - &pq_host_a age1pq1k02x5q...
   - &host_b age13sr0gftmvmtkh9au9r8jqfnmu5pgd4pqmy09f3vncnjhrdhfja0schaurr
+  - &pq_host_b age1pq1mrcyrp...
   - &host_c age1espvuaayxcstpkzf98c0naugfvm8s0uhrc8l5rt4xyc4dupqnf3qjwj3vu
+  - &pq_host_c age1pq1zepehf...
 
 creation_rules:
   - path_regex: secrets/host_a/[^/]+\.(yaml|json|env|ini)$
     key_groups:
       - age:
         - *admin_1
+        - *pq_admin_1
         - *host_a
+        - *pq_host_a
 
   - path_regex: secrets/host_b/[^/]+\.(yaml|json|env|ini)$
     key_groups:
       - age:
         - *admin_1
+        - *pq_admin_1
         - *host_b
+        - *pq_host_b
 
   - path_regex: secrets/host_c/[^/]+\.(yaml|json|env|ini)$
     key_groups:
       - age:
         - *admin_1
+        - *pq_admin_1
         - *host_c
+        - *pq_host_c
 
   - path_regex: secrets/common/home-networking.yaml$
     key_groups:
       - age:
         - *admin_1
+        - *pq_admin_1
         - *host_a
+        - *pq_host_a
         - *host_b
+        - *pq_host_b
         - *host_c
+        - *pq_host_c
```

```diff { caption="Do not pass <code>\-\-yes</code>, use the interactive mode" }
$ SOPS_AGE_KEY_FILE=admin sops updatekeys --yes **/*.yaml
2026/12/08 22:03:11 Syncing keys for file /migration-pq/secrets/common/home-networking.yaml
The following changes will be made to the file's groups:
Group 1
    age1qau7d9g5fua92vejhc5m2yhv54ep58smz03w988ysu086qmrfdjszejp9f
    age169ar54lxa7x9hq28ylh9yufrge27v6lnl74sv2f8mw6tpe8trptqmye77q
    age13sr0gftmvmtkh9au9r8jqfnmu5pgd4pqmy09f3vncnjhrdhfja0schaurr
    age1espvuaayxcstpkzf98c0naugfvm8s0uhrc8l5rt4xyc4dupqnf3qjwj3vu
+++ age1pq1ahc96h...
+++ age1pq1k02x5q...
+++ age1pq1mrcyrp...
+++ age1pq1zepehf...
2026/12/08 22:03:11 File /migration-pq/secrets/common/home-networking.yaml synced with new keys
2026/12/08 22:03:11 Syncing keys for file /migration-pq/secrets/host_a/main.yaml
The following changes will be made to the file's groups:
Group 1
    age1qau7d9g5fua92vejhc5m2yhv54ep58smz03w988ysu086qmrfdjszejp9f
    age169ar54lxa7x9hq28ylh9yufrge27v6lnl74sv2f8mw6tpe8trptqmye77q
+++ age1pq1ahc96h...
+++ age1pq1k02x5q...
2026/12/08 22:03:11 File /migration-pq/secrets/host_a/main.yaml synced with new keys
2026/12/08 22:03:11 Syncing keys for file /migration-pq/secrets/host_b/main.yaml
The following changes will be made to the file's groups:
Group 1
    age1qau7d9g5fua92vejhc5m2yhv54ep58smz03w988ysu086qmrfdjszejp9f
    age13sr0gftmvmtkh9au9r8jqfnmu5pgd4pqmy09f3vncnjhrdhfja0schaurr
+++ age1pq1ahc96h...
+++ age1pq1mrcyrp...
2026/12/08 22:03:11 File /migration-pq/secrets/host_b/main.yaml synced with new keys
2026/12/08 22:03:11 Syncing keys for file /migration-pq/secrets/host_c/main.yaml
The following changes will be made to the file's groups:
Group 1
    age1qau7d9g5fua92vejhc5m2yhv54ep58smz03w988ysu086qmrfdjszejp9f
    age1espvuaayxcstpkzf98c0naugfvm8s0uhrc8l5rt4xyc4dupqnf3qjwj3vu
+++ age1pq1ahc96h...
+++ age1pq1zepehf...
2026/12/08 22:03:11 File /migration-pq/secrets/host_c/main.yaml synced with new keys
```

### Stage 2: Deploy the new PQ keys to the hosts

Again this is subjective, but I like to place the PQ Age key in
`/var/lib/sops-nix/age_key`. Whether you use this path or some other is
irrelevant, since you can pass any path to sops-nix. What is important is to
make sure **the directory and file have the proper permissions**:

```sh
$ sudo ls -al /var/lib/sops-nix/
total 12
drwx-----T  2 root root 4096 Dec  5 03:38 .
drwxr-xr-x 24 root root 4096 Dec  9 00:00 ..
-rw-------  1 root root   78 Dec  5 03:36 age_key
```

The containing directory should be set to `700`—or `1700` if you want to set
the sticky bit—and owned by `root`, so no other user can traverse the
directory. The Age key should likewise be owned by `root` and set to `600` to
allow only `root` to read and write the file—or `400` to allow only read.

To ensure these permissions are always set, you can declare them as `tmpfiles`
rules in your NixOS configuration. This will be run at boot, or you can
manually trigger it by running `systemd-tmpfiles --create`:

```nix
{
  systemd.tmpfiles.rules = [
    "d /var/lib/sops-nix 1700 root root - -"
    "e /var/lib/sops-nix 1700 root root - -"
    "z /var/lib/sops-nix/age_key 0600 root root - -"
  ];
}
```

### Stage 3: Configure sops-nix to use the PQ key

If you were using SSH—or GPG—keys before, this will switch to an Age key, and
optionally disable SSH and GPG key scanning. Rebuild the system and make sure
all the secrets continue to get decrypted, this time using the new PQ keys.

```nix
{ config, ... }:

{
  sops.defaultSopsFile = "./secrets/${config.networking.hostName}/main.yaml";
  sops.age.keyFile = "/var/lib/sops-nix/age_key";

  # Disable key generation to ensure it always uses your key or fails fast
  sops.age.generateKey = false;

  # Disable SSH/GPG key scanning
  sops.age.sshKeyPaths = [ ];
  sops.gnupg.sshKeyPaths = [ ];
}
```

### Stage 4: Remove classical recipients

Once the encrypted files have been updated with the new PQ recipients, the new
PQ keys have been deployed to the hosts, and the systems have been rebuilt to
decrypt secrets using the new PQ keys, you can go back and remove all the
classical recipients from your `.sops.yaml`. Mind that you will need to run
`sops updatekeys` once more, this time using the `pq_admin_1` private key.

### Stage 5: Rotate your secrets

If you have stored your secrets in any medium that exposes history—like Git,
you should rotate your secrets: regenerate and change any values stored in the
encrypted files.

If you don't rotate your secrets, an attacker that gains access to the history
would simply target a previous version using classical cryptography,
completely bypassing the post-quantum crytography recipients.

### Stage 6: Be mindful of the Git history

For migrations like this I like to do it all in a single commit so it exposes
the least amount of information. You can keep it in separate commits, but then
you have to be smart about the order: first migrate to PQ recipients, then
remove the classical recipients, _and then_ rotate the secrets. This order is
paramount, otherwise there would be a version in history where the new secrets
were encrypted with the classical recipients.

### Tip: Fetching a local copy when your secrets are in another repository

If, like me, you keep your secrets in a different repository, you can override
your secrets input to point to a local path while you are migrating:

```sh { class="code-wrap" caption="Assuming your secrets repository is imaginatively declared as the input <code>secrets</code> in <code>flake.nix</code>" }
# Deploying the current system
$ nixos-rebuild --flake .# --sudo --override-input secrets /migration-pq switch

# Building locally and deploying remotely to another host
$ nixos-rebuild --flake .#remote_host --target remote@192.168.1.101 --sudo --ask-sudo-password --override-input secrets /migration-pq switch
```


## What about SSH, GPG, and TLS?

Great question, and very much out of the scope of this article. That being
said, plenty of people have covered these technologies in the days since the
advisory released, so I will link some articles I have found useful:

[How to find and upgrade SSH and PGP keys using P‑256, ED25519, and Curve25519][sethmlarson SSH/PGP article]
by Seth Larson.  
[Post-Quantum GitHub SSH][paulbauer GitHub SSH article] by Paul Bauer.  
[Forcing Nginx to use post-quantum key exchange][Nginx PQC key exchange article]
by Alex.  



[secrets article]: ../nixos-secrets-private-flake/
[Age]: https://age-encryption.org/
[sops-nix PQC article]: ../exploring-post-quantum-support-in-sops-nix/
[sops-nix PQC documentation]: https://github.com/Mic92/sops-nix/pull/1013
[Age v1.4.0]: https://github.com/FiloSottile/age/releases/tag/v1.4.0
[NSA advisory]: https://www.nsa.gov/Press-Room/Press-Releases-Statements/Press-Release-View/Article/4662430/nsa-advises-immediate-transition-to-post-quantum-cryptography-to-protect-nation/
[Filippo Valsorda NSA article]: https://words.filippo.io/nsa-advisory/
[Anthropic FAANGs joint statement]: https://www.anthropic.com/news/joint-statement-post-quantum-cryptography
[Cloudflare Project Quantum Leap]: https://blog.cloudflare.com/project-quantum-leap/
[Tailscale PQ key exchange]: https://tailscale.com/blog/pqc-key-exchange
[Chrome ECDSA drop]: https://blog.google/security/keeping-https-connections-safe-in-chrome/
[GitHub ssh-mldsa44-ed25519]: https://github.com/orgs/community/discussions/214623#discussioncomment-20144230
[OpenSSH 10.6p2]: https://www.openssh.org/txt/release-10.6p2
[OpenAI Anthropic joint statement]: https://openai.com/index/joint-statement-recent-advances-cryptography/
[CIRG lattice assessment]: https://cirg.org/statements/1/
[Sops]: https://getsops.io/
[GnuPG 2.5.19]: https://lists.gnupg.org/pipermail/gnupg-announce/2026q2/000504.html
[sops-nix custom GPG]: https://github.com/Mic92/sops-nix/pull/888
[sops-nix home-manager module]: https://github.com/Mic92/sops-nix/blob/c60841d57ffe90c58b845298e873b63cca15afdd/README.md#use-with-home-manager
[home-manager osConfig]: https://nix-community.github.io/home-manager/installation/nixos.html?highlight=osConfig
[sethmlarson SSH/PGP article]: https://sethmlarson.dev/how-to-find-and-upgrade-256-bit-curve-keys
[paulbauer GitHub SSH article]: https://bauer.codes/post/2026/12/post-quantum-github-ssh/
[Nginx PQC key exchange article]: https://thinglab.org/2026/04/nginx_post_quantum_kex/
