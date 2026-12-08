# -*- coding: utf-8 -*-
# vim: ft=sls

{#- Get the `tplroot` from `tpldir` #}
{%- set tplroot = tpldir.split('/')[0] %}

include:
{%- if grains.kernel == "Linux" %}
  - postman-api.config.lin_clean
{%- elif grains.kernel == "Windows" %}
  - postman-api.config.win_clean
{%- endif %}

Avoid being a null-router (config/clean) - Postman API:
  test.nop: []
