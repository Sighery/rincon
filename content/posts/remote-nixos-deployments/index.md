+++
date = "2026-11-30T23:45:26+01:00"
draft = true
title = "Remote NixOS deployments"
summary = ""
series = ["NixOS", "deployment", "ncro", "nix-serve"]
+++

<!-- {{< figure
	src="feature.webp"
	alt=""
	caption=""
	loading="eager"
	fetchpriority="high"
>}} -->

Everything in NixOS is a derivation, a pure build task that takes in input and
produces an output. This includes obvious things like the Nginx package, but
it also includes things such as the Nginx configuration.

This might seem convoluted, but think about it. If the same input always
produces the same output, this will allow you to:

Easily compare
: If you want to check whether something has changed, you have only to compare
  the output.
