/** @vitest-environment jsdom */
import { useState } from "react";
import { describe, expect, it } from "vitest";
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { FeedbackProvider, useFeedback } from "./FeedbackProvider";

function Ask() {
  const { choose } = useFeedback();
  const [result, setResult] = useState("waiting");
  return (
    <>
      <button
        type="button"
        onClick={() => {
          void choose({
            title: "This regatta matches an existing one",
            message: "Saving now would replace that regatta's details.",
            choices: [
              { value: "separate", label: "Create as a separate regatta", tone: "primary" },
              { value: "update", label: "Update the existing regatta" },
            ],
          }).then((value) => setResult(value ?? "cancelled"));
        }}
      >
        Ask
      </button>
      <p>{result}</p>
    </>
  );
}

describe("FeedbackProvider choose", () => {
  it("returns the choice the user picks, or cancel", async () => {
    const user = userEvent.setup();
    render(
      <FeedbackProvider>
        <Ask />
      </FeedbackProvider>
    );

    await user.click(screen.getByRole("button", { name: "Ask" }));
    expect(
      screen.getByRole("dialog", { name: "This regatta matches an existing one" })
    ).toBeInTheDocument();
    await user.click(
      screen.getByRole("button", { name: "Create as a separate regatta" })
    );
    expect(screen.getByText("separate")).toBeInTheDocument();

    await user.click(screen.getByRole("button", { name: "Ask" }));
    await user.click(
      screen.getByRole("button", { name: "Update the existing regatta" })
    );
    expect(screen.getByText("update")).toBeInTheDocument();

    await user.click(screen.getByRole("button", { name: "Ask" }));
    await user.click(screen.getByRole("button", { name: "Cancel" }));
    expect(screen.getByText("cancelled")).toBeInTheDocument();
  });
});

function AskEvidence() {
  const { prompt } = useFeedback();
  const [result, setResult] = useState("waiting");
  return (
    <>
      <button
        type="button"
        onClick={() => {
          void prompt({
            title: "Identity check",
            label: "Source evidence or reason (10–2000 characters)",
            minLength: 10,
            maxLength: 2000,
            confirmLabel: "Continue",
          }).then((value) => setResult(value ?? "cancelled"));
        }}
      >
        Ask evidence
      </button>
      <p>{result}</p>
    </>
  );
}

describe("FeedbackProvider prompt", () => {
  it("returns the entered evidence, or cancel", async () => {
    const user = userEvent.setup();
    render(
      <FeedbackProvider>
        <AskEvidence />
      </FeedbackProvider>
    );

    await user.click(screen.getByRole("button", { name: "Ask evidence" }));
    expect(screen.getByRole("dialog", { name: "Identity check" })).toBeInTheDocument();
    await user.click(screen.getByRole("button", { name: "Continue" }));
    expect(screen.getByRole("alert")).toHaveTextContent("Enter 10–2000 characters.");

    await user.type(
      screen.getByLabelText("Source evidence or reason (10–2000 characters)"),
      "Official results list both names."
    );
    await user.click(screen.getByRole("button", { name: "Continue" }));
    expect(screen.getByText("Official results list both names.")).toBeInTheDocument();

    await user.click(screen.getByRole("button", { name: "Ask evidence" }));
    await user.click(screen.getByRole("button", { name: "Cancel" }));
    expect(screen.getByText("cancelled")).toBeInTheDocument();
  });
});
