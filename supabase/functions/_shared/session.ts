import { HttpError } from "../journal-feedback/backend.ts";
export function key(name: string) {
  const value = Deno.env.get(name);
  if (!value) throw new Error("Missing configuration: " + name);
  return value;
}
export async function session(request: Request) {
  const authorization = request.headers.get("Authorization");
  if (!authorization || !/^Bearer [^\s]+$/i.test(authorization)) {
    throw new HttpError(401, "Login required");
  }
  const user = await fetch(key("SUPABASE_URL") + "/auth/v1/user", {
    headers: {
      Authorization: authorization,
      apikey: key("SUPABASE_ANON_KEY"),
    },
  });
  if (!user.ok) {
    throw new HttpError(
      user.status >= 500 ? 503 : 401,
      "Could not verify session",
    );
  }
  const { id } = await user.json();
  if (typeof id !== "string" || !id) {
    throw new HttpError(401, "Invalid session");
  }
  return { id, authorization };
}
