from __future__ import annotations


class FilterModule:
    def filters(self):
        return {"python_repr": self.python_repr}

    @staticmethod
    def python_repr(value):
        return repr(value)
