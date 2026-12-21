import numpy as np


def align(points: np.ndarray, targets: np.ndarray) -> tuple[np.ndarray, float]:
    distance = np.linalg.norm(points[None, :, :] - targets[:, None, :], axis=2)
    m, n = distance.shape
    cost = np.empty_like(distance)
    back = np.zeros((m, n), dtype=np.int64)
    cost[0] = distance[0]
    for i in range(1, m):
        previous = np.concatenate([[np.inf], cost[i - 1][:-1]])
        running, where = np.inf, 0
        for j in range(n):
            if previous[j] < running:
                running, where = previous[j], j
            back[i, j] = where
        cost[i] = np.minimum.accumulate(previous) + distance[i]
    indices = np.zeros(m, dtype=np.int64)
    indices[-1] = int(np.argmin(cost[-1]))
    for i in range(m - 1, 0, -1):
        indices[i - 1] = back[i, indices[i]]
    return indices, float(cost[-1, indices[-1]]) / m
