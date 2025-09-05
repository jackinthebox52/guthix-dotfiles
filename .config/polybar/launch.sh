#!/bin/bash
killall -q polybar
polybar --config=$HOME/.config/polybar/config.ini left &
polybar --config=$HOME/.config/polybar/config.ini middle &
polybar --config=$HOME/.config/polybar/config.ini right &
