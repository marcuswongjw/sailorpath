/** Serialize Next.js searchParams into a query string, including the leading `?`. */
export function searchParamsToQuery(
  params: Record<string, string | string[] | undefined> | undefined,
): string {
  if (!params) return "";
  const query = new URLSearchParams();
  for (const [key, value] of Object.entries(params)) {
    if (Array.isArray(value)) {
      for (const item of value) query.append(key, item);
    } else if (value != null) {
      query.set(key, value);
    }
  }
  const serialized = query.toString();
  return serialized ? `?${serialized}` : "";
}
