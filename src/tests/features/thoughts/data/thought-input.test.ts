import { validateNewThought, validateThoughtText } from '@/features/thoughts/data/thought-input';

const valid = { situation: 'Before the exam', anxiousThought: "I'll fail", rating: 7 };

describe('thought input validation', () => {
  it('accepts a complete thought and trims the text', () => {
    const result = validateNewThought({
      ...valid,
      situation: '  Before the exam ',
      anxiousThought: " I'll fail  ",
    });

    expect(result).toEqual({
      success: true,
      data: { situation: 'Before the exam', anxiousThought: "I'll fail", rating: 7 },
    });
  });

  it('TC-002: rejects an empty situation', () => {
    const result = validateNewThought({ ...valid, situation: '' });

    expect(result).toEqual({ success: false, errors: { situation: 'Describe the situation' } });
  });

  it('TC-003: rejects an empty anxious thought', () => {
    const result = validateNewThought({ ...valid, anxiousThought: '' });

    expect(result).toEqual({ success: false, errors: { anxiousThought: 'Write the thought' } });
  });

  // The slider always supplies a rating, so this is only a safety net, not a user-facing scenario.
  it('rejects a missing rating', () => {
    expect(validateNewThought({ ...valid, rating: null })).toEqual({
      success: false,
      errors: { rating: 'Choose a rating' },
    });
    expect(validateNewThought({ situation: 'a', anxiousThought: 'b' })).toEqual({
      success: false,
      errors: { rating: 'Choose a rating' },
    });
  });

  it('TC-005: treats spaces-only text as empty', () => {
    const result = validateNewThought({ ...valid, situation: '   ', anxiousThought: '\n\t ' });

    expect(result).toEqual({
      success: false,
      errors: { situation: 'Describe the situation', anxiousThought: 'Write the thought' },
    });
  });

  it('reports every missing field at once', () => {
    const result = validateNewThought({ situation: '', anxiousThought: '', rating: null });

    expect(result).toEqual({
      success: false,
      errors: {
        situation: 'Describe the situation',
        anxiousThought: 'Write the thought',
        rating: 'Choose a rating',
      },
    });
  });

  it('accepts the whole numbers 0 to 10 and nothing else', () => {
    for (const rating of [0, 5, 10]) {
      expect(validateNewThought({ ...valid, rating }).success).toBe(true);
    }
    for (const rating of [-1, 11, 2.5]) {
      expect(validateNewThought({ ...valid, rating }).success).toBe(false);
    }
  });

  it('text-only validation (editing) ignores the rating', () => {
    expect(validateThoughtText({ situation: 'a', anxiousThought: 'b' }).success).toBe(true);
    expect(validateThoughtText({ situation: ' ', anxiousThought: 'b' })).toEqual({
      success: false,
      errors: { situation: 'Describe the situation' },
    });
  });
});
