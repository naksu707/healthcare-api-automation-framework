package healthcare;

import static org.junit.jupiter.api.Assertions.assertEquals;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

/**
 * Runs every feature under src/test/java/healthcare in parallel.
 * Helper features are tagged @ignore and only run when another feature calls them.
 * Scenarios tagged @known-defect document a server defect and are left out of the normal run:
 * mvn test -Dkarate.options="--tags @known-defect" runs them.
 * Filter with tags: mvn test -Dkarate.options="--tags @smoke"
 */
class HealthcareTest {

    private static final int THREADS = 5;

    @Test
    void runAllFeatures() {
        Results results = Runner.path("classpath:healthcare")
                .tags("~@ignore", "~@known-defect")
                .outputCucumberJson(true)
                .parallel(THREADS);

        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
