const minimumRestSeconds = 5;
const maximumRestSeconds = 10 * 60;

bool isValidRestDuration(int seconds) =>
    seconds >= minimumRestSeconds && seconds <= maximumRestSeconds;

bool shouldSaveCustomRest({required int saved, required int draft}) =>
    isValidRestDuration(draft) && draft != saved;
