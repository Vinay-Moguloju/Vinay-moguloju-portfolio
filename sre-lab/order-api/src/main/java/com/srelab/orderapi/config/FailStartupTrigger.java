package com.srelab.orderapi.config;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/**
 * Intentional startup failure for SRE lab Scenario B1 (CrashLoopBackOff practice).
 * Set environment variable FAIL_STARTUP=true to activate.
 */
@Component
@ConditionalOnProperty(name = "app.fail-startup", havingValue = "true")
public class FailStartupTrigger {

  public FailStartupTrigger() {
    throw new IllegalStateException(
        "Intentional startup failure: FAIL_STARTUP=true (SRE lab scenario B1)");
  }
}
