import argparse
import json
from pathlib import Path

import coremltools as ct
import torch
from torch import nn

from flow import corpus, keyboard, model
from flow.model import FlowModel

STRIDE = 4


class Deployed(nn.Module):
    def __init__(self, network: FlowModel):
        super().__init__()
        self.network = network

    def forward(self, points: torch.Tensor) -> torch.Tensor:
        log_probs, _ = self.network(points)
        return log_probs


def write_geometry(path: Path) -> None:
    centers = {letter: [float(v) for v in center] for letter, center in keyboard.key_centers().items()}
    path.write_text(json.dumps({"layout": "azerty", "centers": centers}, indent=1, sort_keys=True))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--name", default="base-best")
    parser.add_argument("--output", default=str(corpus.WORK / "FlowDecoder.mlpackage"))
    parser.add_argument("--maximum", type=int, default=4096)
    options = parser.parse_args()

    network, _ = model.load(options.name)
    deployed = Deployed(network).eval()
    example = torch.rand(1, 400, 2) * torch.tensor([10.0, 3.0])
    frames = torch.export.Dim("frames", min=2, max=options.maximum // STRIDE)
    program = torch.export.export(
        deployed, (example,), dynamic_shapes={"points": {1: STRIDE * frames}}
    ).run_decompositions({})
    converted = ct.convert(program, minimum_deployment_target=ct.target.macOS15, compute_precision=ct.precision.FLOAT16)
    spec = converted.get_spec()
    ct.utils.rename_feature(spec, spec.description.output[0].name, "keys")
    converted = ct.models.MLModel(spec, weights_dir=converted.weights_dir)
    converted.short_description = "Sinea continuous gesture decoder: resampled trace points to key log-probabilities"
    converted.save(options.output)
    write_geometry(Path(options.output).with_name("keyboard.json"))
    print(f"export ok : {options.output}")


if __name__ == "__main__":
    main()
