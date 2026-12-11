export type Activity = {
  id: string; title: string; detail: string; amount: number;
  direction: "in" | "out"; date: string; status: "Completed" | "Pending";
};

export const demoBalance = 2480.5;
export const demoUser = { name: "Dev", initials: "D", handle: "demo@fastpay.test" };
export const activity: Activity[] = [
  { id: "FP-1042", title: "Coffee House", detail: "Demo merchant", amount: 180, direction: "out", date: "Today, 10:42 AM", status: "Completed" },
  { id: "FP-1041", title: "Monthly allowance", detail: "Demo credit", amount: 1200, direction: "in", date: "Yesterday", status: "Completed" },
  { id: "FP-1040", title: "Book Store", detail: "Demo merchant", amount: 349, direction: "out", date: "10 Dec 2026", status: "Completed" },
  { id: "FP-1039", title: "Demo cashback", detail: "Sample reward", amount: 25, direction: "in", date: "09 Dec 2026", status: "Pending" }
];
