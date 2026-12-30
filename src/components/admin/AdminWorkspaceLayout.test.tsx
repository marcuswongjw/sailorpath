/** @vitest-environment jsdom */
import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { AdminWorkspaceLayout } from "./AdminWorkspaceLayout";

describe("AdminWorkspaceLayout", () => {
  it("renders the shared sidebar, page title, and skip link", () => {
    render(
      <AdminWorkspaceLayout title="Editorial" sidebar={{ activeArea: "editorial" }}>
        <p>Drafts</p>
      </AdminWorkspaceLayout>,
    );
    expect(screen.getByRole("link", { name: "Skip to content" })).toHaveAttribute(
      "href",
      "#admin-main",
    );
    expect(screen.getByRole("heading", { name: "Editorial" })).toHaveAttribute(
      "id",
      "admin-page-title",
    );
    expect(screen.getByRole("navigation", { name: "Admin" })).toBeInTheDocument();
    expect(screen.getByText("Drafts")).toBeInTheDocument();
  });
});
