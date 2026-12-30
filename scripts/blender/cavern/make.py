"""Builds the models named on the command line: blender -b -P make.py -- <out> [names]"""
import os
import sys

sys.dont_write_bytecode = True
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
import cave
import mine
import rock
import visit

cave.run({**visit.MODELS, **rock.MODELS, **mine.MODELS})
