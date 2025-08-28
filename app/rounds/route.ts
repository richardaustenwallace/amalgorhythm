
import { NextRequest, NextResponse } from "next/server";
export function GET(req: NextRequest) {
  const id = req.nextUrl.searchParams.get("id");
  return NextResponse.redirect(new URL(id ? `/rounds/${id}` : "/", req.url));
}
