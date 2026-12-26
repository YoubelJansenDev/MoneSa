package service

import (
	"testing"
	"time"
)

func TestWeeklyAutoDeductionAndProjection(t *testing.T) {
	weekStart := StartOfCurrentWeekWIB(time.Date(2026, 12, 26, 12, 0, 0, 0, time.UTC))

	// Scenario: Uang jajan Rp 275.000, pengeluaran Cafe A Rp 59.000 -> sisa Rp 216.000
	proj := BuildProjection(216000, weekStart, 275000, 59000, nil)

	if proj.Weekly.WeeklyRemaining != 216000 {
		t.Fatalf("expected weekly remaining 216000, got %d", proj.Weekly.WeeklyRemaining)
	}
	if proj.Weekly.PercentLeft != 78 {
		t.Fatalf("expected percent left 78, got %d", proj.Weekly.PercentLeft)
	}
	if proj.Projected2WeeksGain != 432000 {
		t.Fatalf("expected 2-week gain 432000, got %d", proj.Projected2WeeksGain)
	}
	if proj.Projected2WeeksTotal != 648000 {
		t.Fatalf("expected 2-week total 648000, got %d", proj.Projected2WeeksTotal)
	}
	if proj.Projected1MonthGain != 864000 {
		t.Fatalf("expected 1-month gain 864000, got %d", proj.Projected1MonthGain)
	}
	if proj.Projected1MonthTotal != 1080000 {
		t.Fatalf("expected 1-month total 1080000, got %d", proj.Projected1MonthTotal)
	}
}

func TestWeeklyRemainingClampsToZero(t *testing.T) {
	weekStart := StartOfCurrentWeekWIB(time.Now())
	proj := BuildProjection(0, weekStart, 275000, 350000, nil)

	if proj.Weekly.WeeklyRemaining != 0 {
		t.Fatalf("expected weekly remaining clamped to 0, got %d", proj.Weekly.WeeklyRemaining)
	}
	if proj.Projected2WeeksGain != 0 || proj.Projected1MonthGain != 0 {
		t.Fatalf("expected zero projected gain when budget exceeded")
	}
}
