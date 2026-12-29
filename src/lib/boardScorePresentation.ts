export type BoardPresentedRaceScore = {
  score: number;
  isDiscarded?: boolean;
  code?: string;
};

export function formatBoardRaceScore(race: BoardPresentedRaceScore): string {
  const value =
    race.code && race.score !== 1 ? `${race.score}${race.code}` : String(race.score);
  return race.isDiscarded ? `(${value})` : value;
}

export function boardSailorDetail(options: {
  sailNumber?: string;
  category?: string;
}): string {
  return [
    options.sailNumber ? `Sail #${options.sailNumber}` : null,
    options.category,
  ]
    .filter(Boolean)
    .join(" · ");
}
