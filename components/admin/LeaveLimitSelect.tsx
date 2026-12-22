"use client";

const OPTIONS = [0, 1, 2, 3, 5, 10] as const;

/** Po ilu opuszczeniach okna egzamin się zatrzymuje. 0 = uczeń dostaje tylko ostrzeżenia. */
export function LeaveLimitSelect({
  id,
  value,
  onChange,
  disabled,
  className = "input",
}: {
  id: string;
  value: number;
  onChange: (value: number) => void;
  disabled?: boolean;
  className?: string;
}) {
  const known = (OPTIONS as readonly number[]).includes(value);
  return (
    <select id={id} className={className} value={value} disabled={disabled} onChange={(e) => onChange(Number(e.target.value))}>
      {!known && <option value={value}>{value}</option>}
      {OPTIONS.map((n) => (
        <option key={n} value={n}>
          {n === 0 ? "bez limitu" : n}
        </option>
      ))}
    </select>
  );
}
