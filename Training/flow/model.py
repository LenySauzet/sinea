import numpy as np
import torch
from torch import nn
from torch.nn import functional as F

from flow import corpus, keyboard

Rotary = tuple[torch.Tensor, torch.Tensor]


class Featurizer(nn.Module):
    def __init__(self, layout: str = "azerty", width: float = 0.55):
        super().__init__()
        centers = keyboard.key_centers(layout)
        self.register_buffer("centers", torch.from_numpy(np.stack([centers[c] for c in keyboard.LETTERS])))
        self.register_buffer("scale", torch.tensor([5.0, 1.5]), persistent=False)
        self.width = width

    def forward(self, points: torch.Tensor) -> torch.Tensor:
        position = (points - self.scale) / self.scale
        step = points[:, 1:] - points[:, :-1]
        step = torch.cat([step[:, :1], step], dim=1)
        direction = step / step.norm(dim=-1, keepdim=True).clamp_min(1e-4)
        turn = torch.cat([direction[:, :1], direction[:, :-1]], dim=1)
        bend = torch.stack(
            [(direction * turn).sum(-1), direction[..., 0] * turn[..., 1] - direction[..., 1] * turn[..., 0]], dim=-1
        )
        distance = (points[:, :, None, :] - self.centers[None, None]).pow(2).sum(-1)
        proximity = torch.exp(-distance / (2 * self.width**2))
        return torch.cat([position, direction, bend, proximity], dim=-1)


class FeedForward(nn.Module):
    def __init__(self, width: int, dropout: float):
        super().__init__()
        self.net = nn.Sequential(
            nn.LayerNorm(width),
            nn.Linear(width, width * 4),
            nn.SiLU(),
            nn.Dropout(dropout),
            nn.Linear(width * 4, width),
            nn.Dropout(dropout),
        )

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        return self.net(x)


class Convolution(nn.Module):
    def __init__(self, width: int, kernel: int, dropout: float):
        super().__init__()
        self.norm = nn.LayerNorm(width)
        self.expand = nn.Conv1d(width, width * 2, 1)
        self.depthwise = nn.Conv1d(width, width, kernel, padding=kernel // 2, groups=width)
        self.group = nn.GroupNorm(1, width)
        self.project = nn.Conv1d(width, width, 1)
        self.dropout = nn.Dropout(dropout)

    def forward(self, x: torch.Tensor, mask: torch.Tensor | None) -> torch.Tensor:
        y = self.norm(x)
        if mask is not None:
            y = y.masked_fill(~mask[..., None], 0)
        y = y.transpose(1, 2)
        y = F.glu(self.expand(y), dim=1)
        y = F.silu(self.group(self.depthwise(y)))
        return self.dropout(self.project(y).transpose(1, 2))


class Attention(nn.Module):
    def __init__(self, width: int, heads: int, dropout: float):
        super().__init__()
        self.norm = nn.LayerNorm(width)
        self.heads = heads
        self.qkv = nn.Linear(width, width * 3)
        self.out = nn.Linear(width, width)
        self.dropout = dropout

    def forward(self, x: torch.Tensor, mask: torch.Tensor | None, rotary: Rotary) -> torch.Tensor:
        b, t, w = x.shape
        q, k, v = self.qkv(self.norm(x)).view(b, t, 3, self.heads, w // self.heads).permute(2, 0, 3, 1, 4)
        q, k = rotate(q, rotary), rotate(k, rotary)
        scores = q @ k.transpose(-1, -2) * (q.shape[-1] ** -0.5)
        if mask is not None:
            scores = scores.masked_fill(~mask[:, None, None, :], float("-inf"))
        weights = F.dropout(scores.softmax(-1), self.dropout, self.training)
        y = weights @ v
        return F.dropout(self.out(y.transpose(1, 2).reshape(b, t, w)), self.dropout, self.training)


def rotary_table(length: int, dimension: int, device: torch.device) -> Rotary:
    frequencies = 1.0 / (10000 ** (torch.arange(0, dimension, 2, device=device).float() / dimension))
    angles = torch.arange(length, device=device).float()[:, None] * frequencies[None]
    return angles.cos(), angles.sin()


def rotate(x: torch.Tensor, table: Rotary) -> torch.Tensor:
    cos, sin = table
    a, b = x[..., 0::2], x[..., 1::2]
    return torch.stack([a * cos - b * sin, a * sin + b * cos], dim=-1).flatten(-2)


class Block(nn.Module):
    def __init__(self, width: int, heads: int, kernel: int, dropout: float):
        super().__init__()
        self.first = FeedForward(width, dropout)
        self.attention = Attention(width, heads, dropout)
        self.convolution = Convolution(width, kernel, dropout)
        self.second = FeedForward(width, dropout)
        self.norm = nn.LayerNorm(width)

    def forward(self, x: torch.Tensor, mask: torch.Tensor | None, rotary: Rotary) -> torch.Tensor:
        x = x + 0.5 * self.first(x)
        x = x + self.attention(x, mask, rotary)
        x = x + self.convolution(x, mask)
        x = x + 0.5 * self.second(x)
        return self.norm(x)


class ConvBlock(nn.Module):
    def __init__(self, width: int, kernel: int, dropout: float):
        super().__init__()
        self.convolution = Convolution(width, kernel, dropout)
        self.feed = FeedForward(width, dropout)

    def forward(self, x: torch.Tensor, mask: torch.Tensor | None, rotary: Rotary) -> torch.Tensor:
        x = x + self.convolution(x, mask)
        return x + self.feed(x)


class FlowModel(nn.Module):
    def __init__(
        self,
        width: int = 192,
        depth: int = 6,
        heads: int = 4,
        kernel: int = 15,
        dropout: float = 0.1,
        attention: list[int] | None = None,
    ):
        super().__init__()
        self.featurizer = Featurizer()
        self.embed = nn.Linear(32, width)
        self.subsample = nn.Sequential(
            nn.Conv1d(width, width, 5, stride=2, padding=2),
            nn.SiLU(),
            nn.Conv1d(width, width, 5, stride=2, padding=2),
            nn.SiLU(),
        )
        attended = set(range(depth)) if attention is None else set(attention)
        self.blocks = nn.ModuleList(
            Block(width, heads, kernel, dropout) if i in attended else ConvBlock(width, kernel, dropout)
            for i in range(depth)
        )
        self.head = nn.Linear(width, keyboard.CLASSES)
        self.heads = heads

    @staticmethod
    def output_lengths(lengths: torch.Tensor) -> torch.Tensor:
        for _ in range(2):
            lengths = (lengths + 1) // 2
        return lengths

    def forward(
        self, points: torch.Tensor, lengths: torch.Tensor | None = None
    ) -> tuple[torch.Tensor, torch.Tensor | None]:
        x = self.embed(self.featurizer(points))
        x = self.subsample(x.transpose(1, 2)).transpose(1, 2)
        frames = None if lengths is None else self.output_lengths(lengths)
        mask = None if frames is None else torch.arange(x.shape[1], device=x.device)[None] < frames[:, None]
        rotary = rotary_table(x.shape[1], x.shape[2] // self.heads, x.device)
        for block in self.blocks:
            x = block(x, mask, rotary)
        return self.head(x).log_softmax(-1), frames


def load(name: str, device: str = "cpu") -> tuple[FlowModel, int]:
    state = torch.load(corpus.WORK / f"{name}.pt", map_location=device, weights_only=True)
    model = FlowModel(**state["config"])
    model.load_state_dict(state["model"])
    return model.eval(), state["step"]
