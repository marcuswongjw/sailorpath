/** @vitest-environment jsdom */
import { act, renderHook, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
const confirmMock = vi.hoisted(() => vi.fn().mockResolvedValue(true));
vi.mock('next/navigation', () => ({useRouter: () => ({push: vi.fn(),replace: vi.fn(),refresh: vi.fn()})}));
vi.mock('@/components/ui/FeedbackProvider', () => ({useFeedback: () => ({toast:{error:vi.fn(), success:vi.fn(), info:vi.fn()}, confirm:confirmMock})}));
vi.mock('@/lib/supabase/browser', () => ({createBrowserSupabase: vi.fn()}));
import { useSailorProfileState } from './useSailorProfileState';
import type { SailorProfileViewProps, SeriesStandingProps } from './types';

const standing = (boatClass: string, overallRank: number): SeriesStandingProps => ({boatClass,overallRank,fleet:'Open',fleetSize:20,best3of5:25,rScores:[],periodLabel:`${boatClass} · 2026`,trendNote:''});
const props: SailorProfileViewProps = {
  initialSailor:{id:'s1',name:'Mixed rig sailor',handle:'mixed',nationality:'SGP'},
  initialEquipment:{},
  initialResults:[
    {id:'opti',regattaId:'opti',regattaName:'Old Optimist',boatClass:'Optimist',regattaDate:'2023-01-01',rank:1,geography:'SGP'},
    {id:'4',regattaId:'4',regattaName:'Youth Four',boatClass:'ILCA 4',regattaDate:'2024-01-01',rank:4,geography:'SGP'},
    {id:'6',regattaId:'6',regattaName:'Radial Six',boatClass:'Laser Radial',regattaDate:'2025-01-01',rank:6,geography:'SGP'},
    {id:'6-th',regattaId:'6-th',regattaName:'Radial Abroad',boatClass:'ILCA 6',regattaDate:'2025-02-01',rank:16,geography:'THA'},
    {id:'7',regattaId:'7',regattaName:'Standard Seven',boatClass:'ILCA 7',regattaDate:'2026-01-01',rank:7,geography:'SGP'},
  ],
  initialIlcaStandings:{ilca4:standing('ILCA 4',4),ilca6:standing('ILCA 6',6),ilca7:standing('ILCA 7',7)},
};
describe('separate ILCA profile flows', () => {
  it('selects the most recent rig and switches results, statistics, standing and country trend together', () => {
    const {result} = renderHook(() => useSailorProfileState(props));
    expect(result.current.resultsTab).toBe('ilca7');
    expect(result.current.classChoices.map((choice)=>[choice.label,choice.count])).toEqual([['Optimist',1],['ILCA 4',1],['ILCA 6',2],['ILCA 7',1]]);
    for (const [key,label,ids,rank,trendRanks] of [
      ['ilca4','ILCA 4',['4'],4,[4]],
      ['ilca6','ILCA 6',['6-th','6'],6,[6,16]],
      ['ilca7','ILCA 7',['7'],7,[7]],
    ] as const) {
      act(()=>result.current.setResultsTab(key));
      expect(result.current.selectedClassLabel).toBe(label);
      expect(result.current.activeResultsList.map(row=>row.id)).toEqual(ids);
      expect(result.current.ilcaKeyStats.regattaCount).toBe(ids.length);
      expect(result.current.activeStanding?.overallRank).toBe(rank);
      expect(result.current.trendPoints.map(point=>point.rank)).toEqual(trendRanks);
      expect(result.current.trendCaption).toContain(`last 10 ${label} regattas`);
    }
    act(()=>result.current.setResultsTab('ilca6'));
    act(()=>result.current.setTrendCountry('THA'));
    expect(result.current.trendPoints.map(point=>point.rank)).toEqual([16]);
    expect(result.current.activeResultsList).toHaveLength(2);
  });
  it('never borrows another class standing when the selected rig has none', () => {
    const {result} = renderHook(() => useSailorProfileState({...props,initialIlcaStandings:undefined,initialIlcaStanding:standing('ILCA 4',2)}));
    expect(result.current.resultsTab).toBe('ilca7');
    expect(result.current.activeStanding).toBeNull();
    act(()=>result.current.setResultsTab('ilca6'));
    expect(result.current.activeStanding).toBeNull();
    act(()=>result.current.setResultsTab('ilca4'));
    expect(result.current.activeStanding?.boatClass).toBe('ILCA 4');
  });
  it('handles ILCA 6-only profiles without relabelling them or requiring Optimist history', () => {
    const {result} = renderHook(() => useSailorProfileState({...props,initialResults:props.initialResults.filter(row=>row.id==='6')}));
    expect(result.current.resultsTab).toBe('ilca6');
    expect(result.current.classChoices).toEqual([{id:'ilca6',label:'ILCA 6',count:1}]);
    expect(result.current.primaryIsIlca).toBe(true);
    expect(result.current.activeResultsList.map(row=>row.id)).toEqual(['6']);
  });
  it('removes profile avatar completely and exposes no photo visibility toggle setting', async () => {
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({
        ok: true,
        sailor: {
          id: 's1',
          avatarUrl: null,
        },
      }),
    });
    global.fetch = fetchMock;

    const { result } = renderHook(() =>
      useSailorProfileState({
        ...props,
        initialSailor: {
          ...props.initialSailor,
          avatarUrl: 'https://example.com/photo.jpg',
          showProfilePhotoOnPublicProfile: false,
        },
      })
    );

    expect('showProfilePhotoOnPublicProfile' in result.current.publicVisibility).toBe(false);
    expect(result.current.displaySailor.avatarUrl).toBe('https://example.com/photo.jpg');

    await act(async () => {
      await result.current.removeAvatar();
    });

    expect(confirmMock).toHaveBeenCalledTimes(1);
    expect(fetchMock).toHaveBeenCalledWith(
      '/api/account/sailor',
      expect.objectContaining({
        method: 'PATCH',
        body: JSON.stringify({
          sailorId: 's1',
          avatarUrl: null,
        }),
      })
    );
    expect(result.current.displaySailor.avatarUrl).toBeNull();
  });
  it('saves updated bio text cleanly via PATCH /api/account/sailor', async () => {
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({
        ok: true,
        sailor: {
          id: 's1',
          bio: 'Competitive youth racer.',
        },
      }),
    });
    global.fetch = fetchMock;

    const { result } = renderHook(() => useSailorProfileState(props));
    await act(async () => {
      const ok = await result.current.saveBio('  Competitive youth racer.  ');
      expect(ok).toBe(true);
    });

    expect(fetchMock).toHaveBeenCalledWith(
      '/api/account/sailor',
      expect.objectContaining({
        method: 'PATCH',
        body: JSON.stringify({
          sailorId: 's1',
          bio: 'Competitive youth racer.',
        }),
      })
    );
    expect(result.current.displaySailor.bio).toBe('Competitive youth racer.');
    expect(result.current.form.bio).toBe('Competitive youth racer.');
  });

  it('defaults international sailors with abroad-only regattas to All countries and lets multi-country sailors aggregate', () => {
    const { result: intl } = renderHook(() =>
      useSailorProfileState({
        ...props,
        initialSailor: { id: 'pol-1', name: 'Kamil Manowiecki', handle: 'kamil', nationality: 'POL' },
        initialResults: [
          { id: 'x15-1', regattaId: 'r1', regattaName: 'Tour Stop 1', boatClass: 'X-15', regattaDate: '2026-06-01', rank: 2, geography: 'BRA' },
          { id: 'x15-2', regattaId: 'r2', regattaName: 'Worlds 2026', boatClass: 'X-15', regattaDate: '2026-11-04', rank: 1, geography: 'ESP' },
        ],
        initialIlcaStandings: undefined,
      })
    );

    expect(intl.current.trendCountry).toBe('ALL');
    expect(intl.current.trendCountryOptions[0]).toEqual({ code: 'ALL', name: 'All countries' });
    expect(intl.current.trendPoints.map((point) => point.rank)).toEqual([2, 1]);
    expect(intl.current.trendCaption).toContain('All countries');

    const { result: multi } = renderHook(() => useSailorProfileState(props));
    act(() => multi.current.setResultsTab('ilca6'));
    expect(multi.current.trendCountry).toBe('ALL');
    expect(multi.current.trendCountryOptions[0]).toEqual({ code: 'ALL', name: 'All countries' });
    act(() => multi.current.setTrendCountry('ALL'));
    expect(multi.current.trendPoints.map((point) => point.rank)).toEqual([6, 16]);
  });
});


describe('X-15 rider profiles', () => {
  it('opens the X-15 result history with no borrowed Optimist or ILCA standing', () => {
    const {result} = renderHook(() => useSailorProfileState({...props,initialResults:[{id:'x15-worlds',regattaId:'x15-worlds',regattaName:'X-15 Worlds',boatClass:'X-15',regattaDate:'2026-11-04',rank:1,geography:'ESP'}]}));
    expect(result.current.resultsTab).toBe('x15');
    expect(result.current.selectedClassLabel).toBe('X-15');
    expect(result.current.classChoices).toEqual([{id:'x15',label:'X-15',count:1}]);
    expect(result.current.activeResultsList.map(row=>row.id)).toEqual(['x15-worlds']);
    expect(result.current.onBoardClass).toBe(true);
    expect(result.current.activeStanding).toBeNull();
  });
});

describe('claim deep link', () => {
  it('auto-opens the claim panel when initialClaimOpen and canClaim are true', () => {
    const { result } = renderHook(() =>
      useSailorProfileState({ ...props, canClaim: true, initialClaimOpen: true })
    );
    expect(result.current.claimPanelOpen).toBe(true);

    const { result: denied } = renderHook(() =>
      useSailorProfileState({ ...props, canClaim: false, initialClaimOpen: true })
    );
    expect(denied.current.claimPanelOpen).toBe(false);
  });
});

const capabilityRows: SailorProfileViewProps['initialResults'] = [
  {
    id: 'display-personal', resultId: 'owner-result', regattaId: 'owner-event',
    regattaName: 'Personal ILCA Cup', regattaSlug: 'not-a-log-slug',
    boatClass: 'ILCA 7', regattaDate: '2026-01-01', geography: 'SGP',
    rank: 2, countsForRanking: false, verificationStatus: 'verified',
    raceResults: [{raceNumber: 1, score: 2, rawValue: '2', discarded: false}],
    participants: [{sailorId: 's1', sourceName: 'Sailor', role: 'solo', displayOrder: 0}],
  },
  {
    id: 'imported-result', regattaId: 'imported-event', regattaName: 'Imported Cup',
    regattaSlug: 'log-misleading-import', boatClass: 'ILCA 7',
    regattaDate: '2026-02-01', rank: 4, countsForRanking: false,
  },
  {
    id: 'missing-result', regattaId: 'missing-event', regattaName: 'Legacy Cup',
    boatClass: 'ILCA 7', regattaDate: '2026-03-01', rank: 6, countsForRanking: false,
  },
];
const ownerProps: SailorProfileViewProps = {
  ...props, initialResults: capabilityRows, isOwner: true, isLoggedIn: true,
};
function deferred<T>() {
  let resolve!: (value: T) => void;
  const promise = new Promise<T>((done) => { resolve = done; });
  return { promise, resolve };
}
const response = (data: unknown, ok = true) => ({ok, json: async () => data}) as Response;
const capabilityData = {
  results: [
    {id: 'owner-result', canEditPersonalResult: true, rank: 999, regattaName: 'Do not overwrite', raceResults: []},
    {id: 'imported-result', canEditPersonalResult: false},
    {id: 'missing-result'},
    {id: 'not-in-public-snapshot', canEditPersonalResult: true},
  ],
};

describe('owner-only result capability integration', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    confirmMock.mockResolvedValue(true);
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(response(capabilityData)));
  });
  afterEach(() => vi.unstubAllGlobals());

  it('merges only the explicit capability by result identity, preserving all published facts, races and crew', async () => {
    const {result} = renderHook(() => useSailorProfileState(ownerProps));
    expect(result.current.results.every(row => row.canEditPersonalResult === false)).toBe(true);
    await waitFor(() => expect(result.current.results[0].canEditPersonalResult).toBe(true));
    expect(fetch).toHaveBeenCalledExactlyOnceWith('/api/account/results?sailorId=s1', expect.objectContaining({
      credentials: 'include', cache: 'no-store', signal: expect.any(AbortSignal),
    }));
    expect(result.current.results).toEqual(capabilityRows.map((row, index) => ({...row, canEditPersonalResult: index === 0})));
    expect(result.current.results[0].raceResults).toBe(capabilityRows[0].raceResults);
    expect(result.current.results[0].participants).toBe(capabilityRows[0].participants);
    expect(result.current.activeResultsList.find(row => row.resultId === 'owner-result')?.canEditPersonalResult).toBe(true);
    expect(result.current.results).toHaveLength(3);
  });

  it.each([
    {isOwner: false, isLoggedIn: false, demoMode: false},
    {isOwner: true, isLoggedIn: false, demoMode: false},
    {isOwner: false, isLoggedIn: true, demoMode: false},
    {isOwner: true, isLoggedIn: true, demoMode: true},
  ])('does not fetch capabilities or delete for anonymous/nonowner/demo access: %j', async (access) => {
    const {result} = renderHook(() => useSailorProfileState({
      ...ownerProps, ...access,
      initialResults: capabilityRows.map(row => ({...row, canEditPersonalResult: true})),
    }));
    await act(async () => { await result.current.deletePersonalResult({id: 'owner-result'}); });
    expect(fetch).not.toHaveBeenCalled();
    expect(confirmMock).not.toHaveBeenCalled();
    expect(result.current.results.every(row => row.canEditPersonalResult === false)).toBe(true);
  });

  it.each([true, false, undefined])('deletes only a loaded true capability (%s), ignoring caller-supplied permission', async (flag) => {
    vi.mocked(fetch).mockImplementation(async (_url, init) => init?.method === 'DELETE'
      ? response({ok: true})
      : response({results: [{id: 'owner-result', canEditPersonalResult: flag}]}));
    const {result} = renderHook(() => useSailorProfileState(ownerProps));
    await act(async () => {});
    const supplied = {id: 'owner-result', regattaName: 'Personal ILCA Cup', canEditPersonalResult: true};
    await act(async () => { await result.current.deletePersonalResult(supplied); });
    const deletes = vi.mocked(fetch).mock.calls.filter(([, init]) => init?.method === 'DELETE');
    if (flag === true) {
      expect(confirmMock).toHaveBeenCalledOnce();
      expect(deletes).toHaveLength(1);
      expect(JSON.parse(String(deletes[0][1]?.body))).toEqual({resultId: 'owner-result'});
      expect(result.current.results.some(row => row.resultId === 'owner-result')).toBe(false);
      expect(result.current.personalMsg).toBe('Removed');
    } else {
      expect(confirmMock).not.toHaveBeenCalled();
      expect(deletes).toHaveLength(0);
      expect(result.current.results).toHaveLength(3);
    }
  });

  it('rejects an unknown result even when the callback caller supplies a true flag', async () => {
    const {result} = renderHook(() => useSailorProfileState(ownerProps));
    await waitFor(() => expect(result.current.results[0].canEditPersonalResult).toBe(true));
    await act(async () => { await result.current.deletePersonalResult({id: 'not-in-public-snapshot'}); });
    expect(confirmMock).not.toHaveBeenCalled();
    expect(fetch).toHaveBeenCalledTimes(1);
  });

  it('masks capabilities and blocks even a captured delete callback in public preview', async () => {
    const {result} = renderHook(() => useSailorProfileState(ownerProps));
    await waitFor(() => expect(result.current.results[0].canEditPersonalResult).toBe(true));
    const capturedDelete = result.current.deletePersonalResult;
    const signal = vi.mocked(fetch).mock.calls[0][1]?.signal;
    act(() => result.current.setPreviewPublic(true));
    expect(result.current.ownerView).toBe(false);
    expect(result.current.hasPrivateAccess).toBe(false);
    expect(result.current.results.every(row => row.canEditPersonalResult === false)).toBe(true);
    expect(signal?.aborted).toBe(true);
    await act(async () => { await capturedDelete({id: 'owner-result'}); });
    expect(confirmMock).not.toHaveBeenCalled();
    expect(fetch).toHaveBeenCalledTimes(1);
  });

  it('rechecks access after confirmation, so preview cannot trigger a pending deletion', async () => {
    const confirmation = deferred<boolean>();
    confirmMock.mockReturnValueOnce(confirmation.promise);
    const {result} = renderHook(() => useSailorProfileState(ownerProps));
    await waitFor(() => expect(result.current.results[0].canEditPersonalResult).toBe(true));
    let deletion!: Promise<void>;
    act(() => { deletion = result.current.deletePersonalResult({id: 'owner-result'}); });
    expect(confirmMock).toHaveBeenCalledOnce();
    act(() => result.current.setPreviewPublic(true));
    await act(async () => { confirmation.resolve(true); await deletion; });
    expect(vi.mocked(fetch).mock.calls.some(([, init]) => init?.method === 'DELETE')).toBe(false);
  });

  it.each(['sailor', 'snapshot'] as const)('cancels stale capability responses after a %s change, even if transport ignores abort', async (change) => {
    const first = deferred<unknown>();
    const second = deferred<unknown>();
    vi.mocked(fetch)
      .mockResolvedValueOnce({ok: true, json: () => first.promise} as Response)
      .mockResolvedValueOnce({ok: true, json: () => second.promise} as Response);
    const {result, rerender} = renderHook((input: SailorProfileViewProps) => useSailorProfileState(input), {initialProps: ownerProps});
    const oldSignal = vi.mocked(fetch).mock.calls[0][1]?.signal;
    const nextProps = {
      ...ownerProps,
      initialSailor: {...ownerProps.initialSailor, id: change === 'sailor' ? 's2' : 's1'},
      initialResults: capabilityRows.map(row => ({...row, regattaName: 'New published snapshot'})),
    };
    rerender(nextProps);
    expect(oldSignal?.aborted).toBe(true);
    expect(fetch).toHaveBeenCalledTimes(2);
    await act(async () => { second.resolve({results: [{id: 'owner-result', canEditPersonalResult: false}]}); });
    expect(result.current.results[0].regattaName).toBe('New published snapshot');
    expect(result.current.results[0].canEditPersonalResult).toBe(false);
    await act(async () => { first.resolve(capabilityData); });
    expect(result.current.results[0].canEditPersonalResult).toBe(false);
    expect(result.current.results[0].regattaName).toBe('New published snapshot');
    expect(result.current.results[0].raceResults).toBe(capabilityRows[0].raceResults);
  });

  it.each(['preview', 'logout'] as const)('ignores a pending read after %s and never fetches in that view', async (change) => {
    const pending = deferred<unknown>();
    vi.mocked(fetch).mockResolvedValueOnce({ok: true, json: () => pending.promise} as Response);
    const {result, rerender} = renderHook((input: SailorProfileViewProps) => useSailorProfileState(input), {initialProps: ownerProps});
    const signal = vi.mocked(fetch).mock.calls[0][1]?.signal;
    if (change === 'preview') act(() => result.current.setPreviewPublic(true));
    else rerender({...ownerProps, isLoggedIn: false});
    await act(async () => { pending.resolve(capabilityData); });
    expect(signal?.aborted).toBe(true);
    expect(fetch).toHaveBeenCalledTimes(1);
    expect(result.current.results.every(row => row.canEditPersonalResult === false)).toBe(true);
  });

  it('aborts pending capability hydration on unmount', async () => {
    const pending = deferred<unknown>();
    vi.mocked(fetch).mockResolvedValueOnce({ok: true, json: () => pending.promise} as Response);
    const {unmount} = renderHook(() => useSailorProfileState(ownerProps));
    const signal = vi.mocked(fetch).mock.calls[0][1]?.signal;
    unmount();
    expect(signal?.aborted).toBe(true);
    await act(async () => { pending.resolve(capabilityData); });
    expect(fetch).toHaveBeenCalledTimes(1);
  });

  it.each(['forbidden', 'malformed', 'network'] as const)('fails closed and retains race data after a %s capability response', async (failure) => {
    if (failure === 'network') vi.mocked(fetch).mockRejectedValueOnce(new Error('offline'));
    else vi.mocked(fetch).mockResolvedValueOnce(response(failure === 'malformed' ? {results: null} : capabilityData, failure !== 'forbidden'));
    const {result} = renderHook(() => useSailorProfileState(ownerProps));
    await act(async () => {});
    expect(result.current.results.every(row => row.canEditPersonalResult === false)).toBe(true);
    expect(result.current.results[0].raceResults).toBe(capabilityRows[0].raceResults);
    await act(async () => { await result.current.deletePersonalResult({id: 'owner-result'}); });
    expect(confirmMock).not.toHaveBeenCalled();
  });
});
