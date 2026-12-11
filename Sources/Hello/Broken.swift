// QA: compile error on purpose (line 4)
public enum QABroken {
    public static func value() -> Int {
        return "not an int"
    }
}
