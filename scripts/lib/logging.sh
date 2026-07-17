#!/usr/bin/env bash
# shellcheck shell=bash

# ANSI colours
_CLR_RESET=$'\033[0m'
_CLR_RED=$'\033[31m'
_CLR_YELLOW=$'\033[33m'
_CLR_GREEN=$'\033[32m'
_CLR_BLUE=$'\033[34m'

log_info()  { printf '%s[INFO]%s %s\n' "$_CLR_BLUE"   "$_CLR_RESET" "$*"; }
log_ok()    { printf '%s[ OK ]%s %s\n' "$_CLR_GREEN"  "$_CLR_RESET" "$*"; }
log_warn()  { printf '%s[WARN]%s %s\n' "$_CLR_YELLOW" "$_CLR_RESET" "$*" >&2; }
log_error() { printf '%s[ERR ]%s %s\n' "$_CLR_RED"    "$_CLR_RESET" "$*" >&2; }
log_die()   { log_error "$*"; exit 1; }
