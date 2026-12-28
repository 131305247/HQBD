"""Compatibility shims for the configured Anthropic-compatible gateway."""

from __future__ import annotations

from typing import Any


def install_anthropic_thinking_compat() -> None:
    """Tolerate streaming thinking blocks whose ``signature`` is missing.

    The gateway emits reasoning as a streaming ``thinking`` block without a
    signature.  The Anthropic SDK accepts ``signature=None``, while Inspect's
    Anthropic provider assumes it is a string when constructing
    ``ContentReasoning``.  Normalize only the missing signature to an empty
    string so reasoning summaries still parse and can be replayed.
    """
    import inspect_ai.model._providers.anthropic as anthropic_provider

    if getattr(anthropic_provider, "_hqbd_missing_thinking_signature_patch", False):
        return

    original = anthropic_provider.content_and_tool_calls_from_assistant_content_blocks

    def content_and_tool_calls_compat(
        blocks: Any, tools: Any, *args: Any, **kwargs: Any
    ) -> Any:
        normalized = []
        for block in blocks:
            if (
                getattr(block, "type", None) == "thinking"
                and getattr(block, "signature", None) is None
            ):
                try:
                    block = block.model_copy(update={"signature": ""})
                except Exception:
                    pass
            elif (
                isinstance(block, dict)
                and block.get("type") == "thinking"
                and block.get("signature") is None
            ):
                block = {**block, "signature": ""}
            normalized.append(block)
        return original(normalized, tools, *args, **kwargs)

    anthropic_provider.content_and_tool_calls_from_assistant_content_blocks = (
        content_and_tool_calls_compat
    )
    anthropic_provider._hqbd_missing_thinking_signature_patch = True
