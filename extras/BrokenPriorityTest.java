package by.edu.example.taskmanager.service;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

/** ВРЕМЕННЫЙ тест для негативного сценария. После скриншотов УДАЛИТЬ и не пушить в main. */
class BrokenPriorityTest {
    @Test
    void priorityShouldBeNormal() {
        String actual = "LOW";
        assertEquals("NORMAL", actual);
    }
}
